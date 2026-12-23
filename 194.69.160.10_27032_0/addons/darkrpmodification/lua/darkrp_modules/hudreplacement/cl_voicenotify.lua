-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_modules/hudreplacement/cl_voicenotify.lua
-- LockDown : notifications des autres joueurs, sur la liste vocale native.
local UI = LDUI
if not UI then return end

local C = UI.C
local S = UI.S
local PORTRAIT_LIMIT = 4
local COMPACT_LIMIT = 8

-- Cadre la tête du modèle client (DModelPanel, Entity), même sans os humanoïde.
local function frameHead(panel, ent)
	local seq = ent:LookupSequence("idle_all_01")
	if seq < 0 then seq = ent:LookupSequence("idle") end
	if seq >= 0 then ent:ResetSequence(seq) end
	ent:SetCycle(0)
	ent:SetAngles(angle_zero)
	ent:InvalidateBoneCache()
	ent:SetupBones()

	local low, high = ent:GetRenderBounds()
	local height = math.max(high.z - low.z, 1)
	local look = Vector((low.x + high.x) * 0.5, (low.y + high.y) * 0.5, high.z - height * 0.15)
	local direction = Vector(1, 0, 0)
	local eyes = ent:LookupAttachment("eyes")
	local attachment = eyes and eyes > 0 and ent:GetAttachment(eyes)
	if attachment then
		look = attachment.Pos - Vector(0, 0, 2)
		direction = attachment.Ang:Forward()
	else
		local bone = ent:LookupBone("ValveBiped.Bip01_Head1")
		local matrix = bone and ent:GetBoneMatrix(bone)
		if matrix then look = matrix:GetTranslation() end
	end

	local distance = math.Clamp(height * 0.38, 22, 56)
	panel:SetLookAt(look)
	panel:SetCamPos(look + direction * distance + Vector(0, 0, 1))
end

-- Synchronise l'apparence du joueur sur son portrait client. Retourne un booléen.
local function syncPortrait(panel, ply)
	if not IsValid(ply) then return false end
	local path = ply:GetModel()
	if not path or path == "" then return false end

	local changed = panel.LDModelPath ~= path
	if changed then
		if not util.IsValidModel(path) then return false end
		panel.LDModelPath = path
		panel:SetModel(path)
	end

	local ent = panel:GetEntity()
	if not IsValid(ent) or ent:GetModel() == "models/error.mdl" then
		panel.LDModelPath = nil
		return false
	end

	ent:SetSkin(ply:GetSkin())
	for i = 0, ply:GetNumBodyGroups() - 1 do
		ent:SetBodygroup(i, ply:GetBodygroup(i))
	end
	ent.LDVoiceColor = ply:GetPlayerColor()
	if changed then
		ent.GetPlayerColor = function(self) return self.LDVoiceColor end
		frameHead(panel, ent)
	end
	return true
end

-- Libère le modèle client d'une rangée (Panel) lorsqu'elle passe en mode compact.
local function removePortrait(row)
	if IsValid(row.LDPortrait) then row.LDPortrait:Remove() end
	row.LDPortrait = nil
	row.LDNextPortraitSync = nil
end

-- Met à jour le portrait (Panel), sa taille et son apparence sans recréer le modèle à chaque frame.
local function updatePortrait(row, now)
	local portrait = row.LDPortrait
	if not IsValid(portrait) then
		portrait = vgui.Create("DModelPanel", row)
		portrait.LayoutEntity = function() end
		portrait:SetFOV(38)
		portrait:SetAnimated(false)
		portrait:SetMouseInputEnabled(false)
		portrait:SetKeyboardInputEnabled(false)
		row.LDPortrait = portrait
	end

	local pad = S(5)
	local w, h = S(42), row:GetTall() - pad * 2
	if portrait:GetWide() ~= w or portrait:GetTall() ~= h then
		portrait:SetPos(pad, pad)
		portrait:SetSize(w, h)
	end
	if now >= (row.LDNextPortraitSync or 0) then
		row.LDNextPortraitSync = now + 0.5
		portrait:SetVisible(syncPortrait(portrait, row.ply))
	end

	-- DModelPanel utilise son alpha propre pour le rendu 3D.
	local alpha = row:GetAlpha()
	if portrait:GetAlpha() ~= alpha then portrait:SetAlpha(alpha) end
	local showAvatar = not portrait:IsVisible() and IsValid(row.ply)
	if row.Avatar:IsVisible() ~= showAvatar then row.Avatar:SetVisible(showAvatar) end
	if showAvatar then
		if row.Avatar:GetWide() ~= w or row.Avatar:GetTall() ~= w then row.Avatar:SetSize(w, w) end
		local ax, ay = row.Avatar:GetPos()
		local avatarY = pad + math.floor((h - w) * 0.5)
		if ax ~= pad or ay ~= avatarY then row.Avatar:SetPos(pad, avatarY) end
	end
end

-- Dessine une rangée vocale (Panel, largeur et hauteur en pixels).
local function paintRow(row, w, h)
	local ply = row.ply
	local valid = IsValid(ply)
	local jammed = valid and ply:GetNWBool("SCPR_VoiceJammed", false)
	local name = valid and ply:Nick() or ("Joueur " .. tostring(row.plyIndex))
	UI.PaintBevel(0, 0, w, h, S(5), C.card, C.border)

	if row.LDCompact then
		surface.SetDrawColor(jammed and C.warn or C.red)
		surface.DrawRect(S(5), S(5), S(2), h - S(10))
		draw.SimpleText(UI.Truncate(name, "LD.Body", w - S(jammed and 92 or 66)), "LD.Body", S(12), h * 0.5,
			C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(jammed and "Brouillé" or "parle", "LD.Caption", w - S(9), h * 0.5,
			jammed and C.warn or C.red, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		return
	end

	local pad = S(5)
	local textX = pad + S(42) + S(10)
	local maxW = w - textX - S(8)
	surface.SetDrawColor(C.inset)
	surface.DrawRect(pad, pad, S(42), h - pad * 2)
	if not valid then
		draw.SimpleText("?", "LD.Subhead", pad + S(21), h * 0.5, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local role = valid and (ply:getDarkRPVar("job") or team.GetName(ply:Team())) or "OPÉRATEUR"
	if row.LDVoiceRole ~= role then
		row.LDVoiceRole = role
		row.LDVoiceRoleLabel = UI.Upper(role)
	end
	draw.SimpleText(UI.Truncate(row.LDVoiceRoleLabel, "LD.Overline", maxW), "LD.Overline", textX, S(13), C.muted,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(UI.Truncate(name, "LD.Subhead", maxW), "LD.Subhead", textX, h * 0.5, C.text,
		TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	if jammed then
		draw.SimpleText("Brouillage en cours", "LD.Caption", textX, h - S(13), C.warn, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	else
		local cursor = math.floor(RealTime() * 2) % 2 == 0 and "_" or ""
		draw.SimpleText("> parle" .. cursor, "LD.Mono", textX, h - S(13), C.red, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end

-- Ligne de balayage au-dessus du portrait, après le rendu du modèle.
local function paintScan(row, _, h)
	if row.LDCompact then return end
	local pad = S(5)
	local w, height = S(42), h - pad * 2
	local phase = (1 - math.cos(RealTime() * 2.4)) * 0.5
	local thickness = math.max(S(2), 1)
	local y = pad + math.floor((height - thickness) * phase)
	surface.SetDrawColor(C.border)
	surface.DrawOutlinedRect(pad, pad, w, height, 1)
	surface.SetDrawColor(C.red)
	surface.DrawRect(pad, y, w, thickness)
end

-- Initialise uniquement la présentation de VoiceNotify, en conservant ses événements natifs.
local function styleRow(row)
	row:Dock(NODOCK)
	row.Avatar:Dock(NODOCK)
	row.LabelName:SetVisible(false)
	row.Avatar:SetVisible(false)
	row:SetMouseInputEnabled(false)
	row:SetKeyboardInputEnabled(false)
	row.LDVoiceStyled = true
end

-- Indique les intervenants supplémentaires au-dessus des rangées visibles.
local function paintOverflow(list, w)
	local extra = list.LDVoiceExtra or 0
	if extra == 0 then return end
	local h = S(22)
	UI.PaintBevel(0, 0, w, h, S(4), C.card, C.border)
	local label = extra == 1 and "+ 1 autre intervenant" or ("+ " .. extra .. " autres intervenants")
	draw.SimpleText(label, "LD.Caption", w * 0.5, h * 0.5, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

-- Adapte la liste native au nombre de voix sans intercepter PlayerStartVoice/PlayerEndVoice.
hook.Add("Think", "LD_DarkRP_VoiceNotify", function()
	local list = g_VoicePanelList
	if not IsValid(list) then return end
	list.PaintOver = paintOverflow
	if list:ChildCount() == 0 then
		list.LDVoiceExtra = 0
		return
	end
	local rows, fading = {}, {}
	for _, row in ipairs(list:GetChildren()) do
		if row.plyIndex == nil or not IsValid(row.LabelName) or not IsValid(row.Avatar) then continue end

		-- Un panneau masqué ne reçoit plus Think : laisser son animation native se terminer.
		if row.LDVoiceHidden and row.fadeAnim then row.fadeAnim:Run() end
		if not IsValid(row) then continue end
		local destination = row.fadeAnim and fading or rows
		destination[#destination + 1] = row
	end
	for _, row in ipairs(fading) do rows[#rows + 1] = row end

	local count = #rows
	local compact = count > PORTRAIT_LIMIT
	local visible = math.min(count, COMPACT_LIMIT)
	local extra = count - visible
	list.LDVoiceExtra = extra
	if count == 0 then return end

	local w = S(compact and 184 or 218)
	local h = S(compact and 24 or 60)
	local gap = S(4)
	local listHeight = visible * h + (visible - 1) * gap + (extra > 0 and S(22) + gap or 0)
	local _, chatY = chat.GetChatBoxPos()
	local bottom = math.Clamp(chatY - S(34), listHeight + S(12), math.floor(ScrH() * 0.86))
	local x, y = ScrW() - S(28) - w, bottom - listHeight
	if list:GetWide() ~= w or list:GetTall() ~= listHeight then list:SetSize(w, listHeight) end
	local lx, ly = list:GetPos()
	if lx ~= x or ly ~= y then list:SetPos(x, y) end

	local now = RealTime()
	for i, row in ipairs(rows) do
		if not row.LDVoiceStyled then styleRow(row) end
		row.Paint = paintRow
		row.PaintOver = paintScan
		row.LDCompact = compact
		local show = i <= visible
		row.LDVoiceHidden = not show
		if row:IsVisible() ~= show then row:SetVisible(show) end

		if row.LDVoiceHidden then
			removePortrait(row)
			continue
		end

		local rowY = listHeight - i * h - (i - 1) * gap
		local rx, ry = row:GetPos()
		if rx ~= 0 or ry ~= rowY then row:SetPos(0, rowY) end
		if row:GetWide() ~= w or row:GetTall() ~= h then row:SetSize(w, h) end
		if compact then
			removePortrait(row)
			if row.Avatar:IsVisible() then row.Avatar:SetVisible(false) end
		else
			updatePortrait(row, now)
		end
	end
end)

