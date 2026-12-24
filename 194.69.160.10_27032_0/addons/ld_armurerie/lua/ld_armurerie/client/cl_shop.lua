-- oink.industries
-- lua source: addons/ld_armurerie/lua/ld_armurerie/client/cl_shop.lua
-- LockDown Armurerie - boutique plein ecran (etabli)
-- Ouverture: LDArmory.OpenShop(ent, armory) via OpenMenu / point d'acces.

if not CLIENT then return end

local NET = LDArmory.NET

local P = {
	room = Color(16, 17, 20, 255), frame = Color(52, 56, 62, 255), frameDark = Color(30, 32, 36, 255),
	top = Color(40, 42, 48, 255), topDeep = Color(28, 30, 34, 255), matte = Color(22, 24, 28, 255),
	accent = Color(194, 59, 59, 255),
	led = Color(210, 220, 235, 40), text = Color(240, 242, 246, 255), muted = Color(168, 172, 182, 255),
	dim = Color(108, 112, 122, 255), card = Color(20, 22, 26, 250), cardLine = Color(255, 255, 255, 18),
	hover = Color(48, 52, 60, 255), shadow = Color(0, 0, 0, 160), ok = Color(120, 168, 110, 255),
	warn = Color(210, 170, 80, 255), err = Color(194, 59, 59, 255),
	barBg = Color(255, 255, 255, 12), barFg = Color(180, 184, 194, 255),
	void = Color(8, 9, 12, 255),
	bayDeep = Color(4, 5, 7, 255),
	bayMid = Color(18, 20, 24, 255),
	bayLift = Color(36, 40, 48, 255),
	bayFloor = Color(12, 13, 16, 255),
	bayGlow = Color(210, 218, 232, 255),
	bayAccent = Color(194, 59, 59, 255),
}

local MAT_GRAD_U = Material("vgui/gradient-u")
local MAT_GRAD_D = Material("vgui/gradient-d")
local MAT_GRAD_L = Material("vgui/gradient-l")
local MAT_GRAD_R = Material("vgui/gradient-r")
local MAT_GRAD_C = Material("gui/center_gradient")

local function S(v) return math.floor(v * ScrH() / 1080) end
local min, max, floor = math.min, math.max, math.floor

--- Biseau HG+BD (signature LDUI) ; fallback rect si kit absent.
--- @param x number
--- @param y number
--- @param w number
--- @param h number
--- @param cut number taille coupe
--- @param fill Color
--- @param border Color|nil
local function paintBevel(x, y, w, h, cut, fill, border)
	if LDUI and LDUI.PaintBevel then
		return LDUI.PaintBevel(x, y, w, h, cut, fill, border)
	end
	surface.SetDrawColor(fill)
	surface.DrawRect(x, y, w, h)
	if border then
		surface.SetDrawColor(border)
		surface.DrawOutlinedRect(x, y, w, h, 1)
	end
end

local FONTS_OK = false
local function fonts()
	if FONTS_OK then return end
	FONTS_OK = true
	local f = "Roboto"
	surface.CreateFont("LDArmory.EtabliTitle", {font = f, size = S(28), weight = 600, extended = true})
	surface.CreateFont("LDArmory.EtabliHead", {font = f, size = S(16), weight = 600, extended = true})
	surface.CreateFont("LDArmory.EtabliBody", {font = f, size = S(14), weight = 500, extended = true})
	surface.CreateFont("LDArmory.EtabliSmall", {font = f, size = S(12), weight = 500, extended = true})
	surface.CreateFont("LDArmory.EtabliOver", {font = f, size = S(10), weight = 600, extended = true})
	surface.CreateFont("LDArmory.EtabliPrice", {font = f, size = S(26), weight = 600, extended = true})
	surface.CreateFont("LDArmory.EtabliCat", {font = f, size = S(13), weight = 600, extended = true})
end

---------------------------------------------------------------------------
-- Data / actions
---------------------------------------------------------------------------

local function buildCategories(items, declared)
	local order, seen = {}, {}
	for _, c in ipairs(declared or {}) do
		if c.id and not seen[c.id] then seen[c.id] = true order[#order + 1] = {id = c.id, name = c.name or c.id} end
	end
	for _, item in ipairs(items) do
		local id = item.category or "divers"
		if not seen[id] then seen[id] = true order[#order + 1] = {id = id, name = id} end
	end
	return order
end

local function filterItems(items, catId)
	local out = {}
	for _, item in ipairs(items) do
		if (item.category or "divers") == catId then out[#out + 1] = item end
	end
	return out
end

local function resolvePath(item)
	if LDArmory.ItemModel then return LDArmory.ItemModel(item) end
	if item.model and item.model ~= "" then return item.model end
	local st = weapons.Get(item.class)
	return st and (st.ViewModel or st.WorldModel) or nil
end

local function priceText(n)
	n = floor(tonumber(n) or 0)
	if n <= 0 then return "GRATUIT" end
	return LDArmory.FormatMoney(n)
end

local function durationText(sec)
	return LDArmory.Duration(sec)
end

local function clock(seconds)
	seconds = math.ceil(seconds or 0)
	return string.format("%d:%02d", floor(seconds / 60), seconds % 60)
end

local function canAfford(amount)
	local ply = LocalPlayer()
	if amount <= 0 or not ply.canAfford then return true end
	return ply:canAfford(amount)
end

--- Envoie une action boutique (take/return/ammo) avec garde anti-double envoi.
--- @param ent Entity
--- @param action number
--- @param item table
--- @param gate table
--- @param token number|nil confirmation du serveur
local function sendAction(ent, action, item, gate, token)
	if not IsValid(ent) or not item or not item.id then return end
	if gate._sending then return end
	local request = {}
	gate._sending = request
	gate._takeItem = action == LDArmory.ACTION_TAKE and item.id or nil
	net.Start(NET.ACTION)
	net.WriteEntity(ent)
	net.WriteUInt(action, 2)
	net.WriteString(item.id)
	if token then net.WriteUInt(token, 32) end
	net.SendToServer()
	timer.Simple(1.5, function()
		if gate._sending == request then gate._sending = false end
	end)
end

net.Receive(NET.REPLACEMENT, function()
	local ent = net.ReadEntity()
	local itemId = net.ReadString()
	local token = net.ReadUInt(32)
	local oldName = net.ReadString()
	local shop = LDArmory._shop
	if IsValid(shop) and shop._ent == ent and shop._onReplacement then
		shop._onReplacement(itemId, token, oldName)
	end
end)

---------------------------------------------------------------------------
-- ARC9 modular parts (barrel / stock / mag...) — same pipeline as cl_boutique
---------------------------------------------------------------------------

local function defaultAtt(slot)
	if not ARC9 or not ARC9.Attachments then return end
	if isstring(slot.Installed) and ARC9.Attachments[slot.Installed] then return slot.Installed end
	if isstring(slot.Integral) and ARC9.Attachments[slot.Integral] then return slot.Integral end
	if slot.Integral and slot.Category and ARC9.GetAttsForCats then
		local atts = ARC9.GetAttsForCats(slot.Category)
		table.sort(atts)
		return atts[1]
	end
end

local function defaultParts(st)
	local parts, elements = {}, {}
	if not ARC9 or not ARC9.GetAttTable then return parts, elements end
	local function addElements(list)
		if isstring(list) then elements[list] = true return end
		for _, e in ipairs(istable(list) and list or {}) do elements[e] = true end
	end
	-- Variant elements must be known before resolving inherited slots (e.g. sawed-off stock).
	addElements(st.DefaultElements)
	local function walk(slot, depth)
		local excluded = slot.ExcludeElements
		if isstring(excluded) then excluded = {excluded} end
		for _, element in ipairs(istable(excluded) and excluded or {}) do
			if elements[element] then return end
		end
		local att = defaultAtt(slot)
		local atttbl = att and ARC9.GetAttTable(att)
		if atttbl then
			-- Resolve weapon overrides and the selected folding-stock state, as ARC9 does.
			atttbl = table.Copy(atttbl)
			local overrides = st.AttachmentTableOverrides and st.AttachmentTableOverrides[att]
			if overrides then table.Merge(atttbl, overrides) end
			local toggle = atttbl.ToggleStats and atttbl.ToggleStats[slot.ToggleNum or 1]
			if toggle then table.Merge(atttbl, toggle) end
		end
		if not atttbl then
			addElements(slot.UnInstalledElements)
			return
		end
		addElements(slot.InstalledElements)
		addElements(att)
		addElements(atttbl.ActivateElements)
		addElements(atttbl.Category)
		if not slot.NoDraw then parts[#parts + 1] = {slot = slot, atttbl = atttbl} end
		if depth >= 4 or not istable(atttbl.Attachments) then return end
		for index, sub in ipairs(atttbl.Attachments) do
			local child = table.Copy(sub)
			-- Attachment definitions describe slots; the weapon supplies their installed parts.
			local installed = slot.SubAttachments and slot.SubAttachments[index]
			if installed then table.Merge(child, installed) end
			child.Bone = slot.Bone
			child.Scale = (child.Scale or 1) * (slot.Scale or 1)
			local parentPos = slot.Pos or Vector()
			local parentAng = slot.Ang or Angle()
			local forward, up, right = Angle(0, 0, 0):Forward(), Angle(0, 0, 0):Up(), Angle(0, 0, 0):Right()
			forward:Rotate(-parentAng)
			up:Rotate(-parentAng)
			right:Rotate(-parentAng)
			local sp = (child.Pos or Vector()) * child.Scale
			child.Pos = parentPos + forward * -sp.x + right * -sp.y + up * -sp.z
			child.Ang = parentAng + (child.Ang or Angle())
			walk(child, depth + 1)
		end
	end
	for _, slot in ipairs(istable(st.Attachments) and st.Attachments or {}) do walk(table.Copy(slot), 0) end
	return parts, elements
end

local function applyArc9Look(ent, st, elements)
	ent:SetSkin(st.DefaultSkin or 0)
	ent:SetBodyGroups(st.DefaultBodygroups or "")
	local defs = table.Copy(istable(st.AttachmentElements) and st.AttachmentElements or {})
	local loaded = tonumber(st.ClipSize) or 0
	local parts = defaultParts(st)
	for _, part in ipairs(parts) do
		local att = part.atttbl
		if isnumber(att.ClipSize) then loaded = att.ClipSize end
		if istable(att.Element) then
			defs[att] = att.Element
			elements[att] = true
		end
	end
	for name in pairs(elements) do
		local ele = defs[name]
		if istable(ele) then
			for _, bg in pairs(istable(ele.Bodygroups) and ele.Bodygroups or {}) do
				if istable(bg) and isnumber(bg[1]) then ent:SetBodygroup(bg[1], bg[2] or 0) end
			end
			if ele.Skin then ent:SetSkin(ele.Skin) end
		end
	end
	-- The model contains rounds for the largest magazine, including reload-only rounds.
	for index, bones in ipairs(istable(st.BulletBones) and st.BulletBones or {}) do
		if index > loaded - (st.BulletBonesSub1 and 1 or 0) then
			for _, bone in ipairs(istable(bones) and bones or {bones}) do
				local id = isnumber(bone) and bone or ent:LookupBone(bone)
				if id then ent:ManipulateBoneScale(id, Vector(0, 0, 0)) end
			end
		end
	end
	for _, bone in ipairs(istable(st.HideBones) and st.HideBones or {}) do
		local id = isnumber(bone) and bone or ent:LookupBone(bone)
		if id then ent:ManipulateBoneScale(id, Vector(0, 0, 0)) end
	end
end

local function partTransform(ent, part)
	local slot, atttbl = part.slot, part.atttbl
	local bpos, bang
	local bone = slot.Bone and ent:LookupBone(slot.Bone)
	if bone then
		local matrix = ent:GetBoneMatrix(bone)
		if matrix then bpos, bang = matrix:GetTranslation(), matrix:GetAngles() end
	end
	if not bpos then bpos, bang = ent:GetPos(), ent:GetAngles() end
	local op = slot.Pos or vector_origin
	local oa = (slot.Ang or angle_zero) + (atttbl.ModelAngleOffset or angle_zero)
	local apos = LocalToWorld(Vector(op.x, -op.y, op.z), bang, bpos, bang)
	local aang = Angle(bang.p, bang.y, bang.r)
	local forward, right, up = aang:Forward(), aang:Right(), aang:Up()
	aang:RotateAroundAxis(forward, oa.r)
	aang:RotateAroundAxis(right, oa.p)
	aang:RotateAroundAxis(up, oa.y)
	if atttbl.ModelOffset then
		local mo = atttbl.ModelOffset * (slot.Scale or 1)
		apos = apos + aang:Forward() * mo.x + aang:Right() * mo.y + aang:Up() * mo.z
	end
	return apos, aang
end

local function buildParts(st)
	local out = {}
	local parts, elements = defaultParts(st)
	for _, part in ipairs(parts) do
		local atttbl = part.atttbl
		local model = atttbl.Model
		if isstring(model) and model ~= "" and not atttbl.NoDraw and file.Exists(model, "GAME") then
			local csm = ClientsideModel(model, RENDERGROUP_OPAQUE)
			if IsValid(csm) then
				csm:SetNoDraw(true)
				if atttbl.ModelSkin then csm:SetSkin(atttbl.ModelSkin) end
				if atttbl.ModelBodygroups then csm:SetBodyGroups(atttbl.ModelBodygroups) end
				if atttbl.ModelMaterial then
					for i = 0, 4 do csm:SetSubMaterial(i, atttbl.ModelMaterial) end
				end
				local scale = (atttbl.Scale or 1) * (part.slot.Scale or 1)
				if scale ~= 1 then
					local matrix = Matrix()
					matrix:Scale(Vector(scale, scale, scale))
					csm:EnableMatrix("RenderMultiply", matrix)
				end
				part.model, part.scale = csm, scale
				out[#out + 1] = part
			end
		end
	end
	return out, elements
end

local function removeParts(parts)
	for _, part in ipairs(parts or {}) do
		if IsValid(part.model) then part.model:Remove() end
	end
end

local function drawParts(ent, parts)
	for _, part in ipairs(parts) do
		if not IsValid(part.model) then continue end
		local pos, ang = partTransform(ent, part)
		part.model:SetPos(pos)
		part.model:SetAngles(ang)
		part.model:DrawModel()
	end
end

---------------------------------------------------------------------------
-- Stage backdrop — inspection bay (soft light pool + floor + vignette)
---------------------------------------------------------------------------

--- Dessine le fond derriere l'arme (2D, avant le rendu 3D).
--- @param w number largeur
--- @param h number hauteur
local function paintStageBg(w, h)
	surface.SetDrawColor(P.bayDeep)
	surface.DrawRect(0, 0, w, h)

	surface.SetMaterial(MAT_GRAD_D)
	surface.SetDrawColor(P.bayMid.r, P.bayMid.g, P.bayMid.b, 220)
	surface.DrawTexturedRect(0, 0, w, h * 0.55)

	local poolW, poolH = w * 0.72, h * 0.58
	local poolX, poolY = (w - poolW) * 0.5, h * 0.12
	surface.SetMaterial(MAT_GRAD_C)
	surface.SetDrawColor(P.bayLift.r, P.bayLift.g, P.bayLift.b, 90)
	surface.DrawTexturedRect(poolX, poolY, poolW, poolH)
	surface.SetDrawColor(P.bayGlow.r, P.bayGlow.g, P.bayGlow.b, 28)
	surface.DrawTexturedRect(poolX + poolW * 0.12, poolY + poolH * 0.08, poolW * 0.76, poolH * 0.7)

	local floorY = h * 0.62
	surface.SetDrawColor(P.bayFloor)
	surface.DrawRect(0, floorY, w, h - floorY)
	surface.SetMaterial(MAT_GRAD_U)
	surface.SetDrawColor(P.bayLift.r, P.bayLift.g, P.bayLift.b, 55)
	surface.DrawTexturedRect(0, floorY, w, h * 0.22)
	surface.SetDrawColor(255, 255, 255, 16)
	surface.DrawRect(0, floorY, w, 1)
	surface.SetDrawColor(0, 0, 0, 90)
	surface.DrawRect(0, floorY + 1, w, 2)

	local shadowW, shadowH = w * 0.42, h * 0.07
	surface.SetMaterial(MAT_GRAD_C)
	surface.SetDrawColor(0, 0, 0, 140)
	surface.DrawTexturedRect((w - shadowW) * 0.5, floorY - shadowH * 0.35, shadowW, shadowH)

	surface.SetDrawColor(P.bayAccent.r, P.bayAccent.g, P.bayAccent.b, 55)
	surface.DrawRect(w * 0.28, floorY + S(4), w * 0.44, S(2))
	surface.SetMaterial(MAT_GRAD_C)
	surface.SetDrawColor(P.bayAccent.r, P.bayAccent.g, P.bayAccent.b, 22)
	surface.DrawTexturedRect(w * 0.2, floorY - S(6), w * 0.6, S(18))

	surface.SetDrawColor(255, 255, 255, 10)
	local markY = h * 0.28
	surface.DrawRect(S(18), markY, S(18), 1)
	surface.DrawRect(S(18), markY, 1, S(18))
	surface.DrawRect(w - S(36), markY, S(18), 1)
	surface.DrawRect(w - S(19), markY, 1, S(18))

	surface.SetMaterial(MAT_GRAD_L)
	surface.SetDrawColor(0, 0, 0, 160)
	surface.DrawTexturedRect(0, 0, w * 0.18, h)
	surface.SetMaterial(MAT_GRAD_R)
	surface.DrawTexturedRect(w * 0.82, 0, w * 0.18, h)
	surface.SetMaterial(MAT_GRAD_U)
	surface.SetDrawColor(0, 0, 0, 120)
	surface.DrawTexturedRect(0, 0, w, h * 0.16)
	surface.SetMaterial(MAT_GRAD_D)
	surface.SetDrawColor(0, 0, 0, 180)
	surface.DrawTexturedRect(0, h * 0.78, w, h * 0.22)
end

---------------------------------------------------------------------------
-- Stage 3D — camera / pose from ARC9 DoPresetCapture + default attachments
---------------------------------------------------------------------------

local function rotateAroundAnchor(pos, ang, anchor, yaw)
	if yaw == 0 then return pos, ang end
	local worldAnchor = LocalToWorld(anchor, angle_zero, pos, ang)
	local rel = pos - worldAnchor
	rel:Rotate(Angle(0, yaw, 0))
	pos = worldAnchor + rel
	ang = Angle(ang)
	ang:RotateAroundAxis(Vector(0, 0, 1), yaw)
	return pos, ang
end

local function arc9CustPose(st, yaw)
	local camang = Angle(0, 0, 0)
	local custpos = Vector(st and st.CustomizePos or Vector(20, 32, 4))
	local custang = Angle(st and st.CustomizeAng or Angle(90, 0, 0))
	if st and st.CustomizeSnapshotPos then custpos:Add(st.CustomizeSnapshotPos) end
	if st and st.CustomizeSnapshotAng then custang:Add(st.CustomizeSnapshotAng) end
	custpos.y = custpos.y - 6

	local pos = Vector(0, 0, 1)
	pos:Add(camang:Right() * custpos.x)
	pos:Add(camang:Forward() * custpos.y)
	pos:Add(camang:Up() * custpos.z)

	local ang = Angle(0, 0, 0)
	ang:RotateAroundAxis(camang:Up(), custang.p)
	ang:RotateAroundAxis(camang:Right(), custang.y)
	ang:RotateAroundAxis(camang:Forward(), custang.r)

	if not (st and st.CustomizeNoRotate) then
		local anchor = (st and st.CustomizeRotateAnchor) or Vector(21.5, -4.27, -5.23)
		pos, ang = rotateAroundAnchor(pos, ang, anchor, yaw)
	end

	local fov = (st and tonumber(st.CustomizeSnapshotFOV)) or 90
	return pos, ang, fov
end

local function createStage(parent)
	local view = vgui.Create("DPanel", parent)
	view._yaw = 0
	view._parts = {}
	view:SetMouseInputEnabled(true)
	view:SetCursor("sizewe")

	view.SetWeapon = function(self, item)
		if IsValid(self._ent) then self._ent:Remove() end
		removeParts(self._parts)
		self._ent, self._parts, self._yaw, self._fade, self._st = nil, {}, 0, 0, nil
		self._armor = item and item.type == "armor" and item or nil
		if self._armor then return end
		if not item then return end
		local path = resolvePath(item)
		if not path or path == "" or not file.Exists(path, "GAME") then return end
		util.PrecacheModel(path)
		local ent = ClientsideModel(path, RENDERGROUP_OPAQUE)
		if not IsValid(ent) then return end
		ent:SetNoDraw(true)
		-- Freeze the authored idle pose so magazine / barrel bones are seated.
		local st = weapons.Get(item.class)
		self._st = st
		local idle = st and st.Animations and st.Animations.idle
		local source = idle and idle.Source or "idle"
		if istable(source) then source = source[1] end
		local sequence = isstring(source) and ent:LookupSequence(source)
		if sequence and sequence >= 0 then ent:ResetSequence(sequence) end
		ent:SetCycle(0)
		ent:SetPlaybackRate(0)
		if st and st.ARC9 and ARC9 and ARC9.GetAttTable then
			local parts, elements = buildParts(st)
			self._parts = parts
			applyArc9Look(ent, st, elements)
		else
			local seq = ent:LookupSequence("idle")
			if seq and seq > 0 then ent:ResetSequence(seq) end
		end
		self._ent = ent
	end

	view.OnRemove = function(self)
		if IsValid(self._ent) then self._ent:Remove() end
		removeParts(self._parts)
	end

	view.OnMousePressed = function(self, code)
		if code == MOUSE_LEFT then self._drag = {x = gui.MouseX(), yaw = self._yaw} end
	end

	view.Think = function(self)
		if self._drag then
			if input.IsMouseDown(MOUSE_LEFT) then
				self._yaw = self._drag.yaw + (gui.MouseX() - self._drag.x) * 0.45
			else
				self._drag = nil
			end
		elseif IsValid(self._ent) then
			-- Slow continuous turn when idle (~18 deg/s)
			self._yaw = (self._yaw or 0) + FrameTime() * 18
		end
	end

	view.Paint = function(self, w, h)
		paintStageBg(w, h)
		surface.SetDrawColor(P.cardLine)
		surface.DrawOutlinedRect(0, 0, w, h, 1)

		local ent = self._ent
		if self._armor then
			local ply = LocalPlayer()
			local gain = LDArmory.ArmorGain(ply, self._armor)
			local current, maximum = ply:Armor(), ply:GetMaxArmor()
			local barW = math.min(S(320), w - S(48))
			local x, y = (w - barW) * 0.5, h * 0.5
			draw.SimpleText("+" .. gain .. " points d'armure", "LD.Display", w * 0.5, y - S(44), P.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			surface.SetDrawColor(P.barBg)
			surface.DrawRect(x, y, barW, S(8))
			if maximum > 0 then
				local filled = barW * math.Clamp(current / maximum, 0, 1)
				surface.SetDrawColor(P.barFg)
				surface.DrawRect(x, y, filled, S(8))
				surface.SetDrawColor(P.ok)
				surface.DrawRect(x + filled, y, barW * gain / maximum, S(8))
			end
			draw.SimpleText(current .. " → " .. (current + gain) .. " / " .. maximum, "LD.Body", w * 0.5, y + S(24), P.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			return
		end
		if not IsValid(ent) then
			draw.SimpleText("Choisissez une arme", "LDArmory.EtabliBody", w * 0.5, h * 0.42, P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			return
		end

		self._fade = min(1, (self._fade or 0) + FrameTime() * 3)
		local pos, ang, fov = arc9CustPose(self._st, self._yaw or 0)
		local sx, sy = self:LocalToScreen(0, 0)

		cam.Start3D(vector_origin, angle_zero, fov, sx, sy, w, h, 1, 1024)
			render.ClearDepth()
			render.SuppressEngineLighting(true)
			-- Cool key from above/front, warmer fill from below for bay feel
			render.ResetModelLighting(0.28, 0.29, 0.32)
			render.SetModelLighting(BOX_TOP, 1.05, 1.05, 1.08)
			render.SetModelLighting(BOX_FRONT, 0.9, 0.92, 0.98)
			render.SetModelLighting(BOX_RIGHT, 0.5, 0.52, 0.58)
			render.SetModelLighting(BOX_LEFT, 0.32, 0.33, 0.38)
			render.SetModelLighting(BOX_BOTTOM, 0.22, 0.2, 0.18)
			render.SetModelLighting(BOX_BACK, 0.25, 0.26, 0.3)
			render.SetColorModulation(1, 1, 1)
			render.SetBlend(self._fade)
			ent:SetPos(pos)
			ent:SetAngles(ang)
			ent:SetupBones()
			ent:DrawModel()
			if #self._parts > 0 then drawParts(ent, self._parts) end
			render.SetBlend(1)
			render.SuppressEngineLighting(false)
		cam.End3D()

		draw.SimpleText("glisser pour tourner", "LDArmory.EtabliOver", w * 0.5, h - S(10), Color(P.dim.r, P.dim.g, P.dim.b, 180), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
	end

	return view
end

---------------------------------------------------------------------------
-- Draggable weapon strip (drag anywhere; click without drag = select)
---------------------------------------------------------------------------

local function createWeaponStrip(parent, onSelect)
	local strip = vgui.Create("DPanel", parent)
	strip._off = 0
	strip._cards = {}
	strip._selected = nil
	strip:SetMouseInputEnabled(true)
	strip:SetCursor("sizewe")

	local CARD_W, GAP = S(170), S(10)

	local function contentW()
		return #strip._cards * (CARD_W + GAP) + S(8)
	end

	local function clampOff()
		local maxOff = 0
		local minOff = min(0, strip:GetWide() - contentW())
		strip._off = math.Clamp(strip._off, minOff, maxOff)
	end

	strip.LayoutCards = function(self)
		clampOff()
		for i, card in ipairs(self._cards) do
			if IsValid(card) then
				card:SetPos(S(8) + self._off + (i - 1) * (CARD_W + GAP), S(4))
			end
		end
	end

	strip.ClearCards = function(self)
		for _, card in ipairs(self._cards) do if IsValid(card) then card:Remove() end end
		self._cards = {}
		self._off = 0
	end

	strip.SetItems = function(self, items, selected)
		self:ClearCards()
		self._selected = selected
		local h = self:GetTall() - S(8)
		for i, item in ipairs(items) do
			local card = vgui.Create("DButton", self)
			card:SetText("")
			card:SetSize(CARD_W, h)
			card._item, card._i = item, i
			card:SetCursor("hand")
			card.Paint = function(pnl, w, ch)
				local on = self._selected == pnl._item
				local fill = on and P.hover or P.frameDark
				local border = on and P.accent or P.cardLine
				paintBevel(0, 0, w, ch, S(10), fill, border)
				if on then
					-- Accent strip along bottom, clipped before BD bevel
					surface.SetDrawColor(P.accent)
					surface.DrawRect(S(2), ch - S(3), w - S(12), S(3))
				end
				draw.SimpleText(pnl._item.name or "?", "LDArmory.EtabliBody", S(12), S(14), on and P.text or P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				draw.SimpleText(priceText(pnl._item.price), "LDArmory.EtabliOver", S(12), S(38), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
				local detail = pnl._item.type == "armor" and ("+" .. pnl._item.armorAmount .. " armure") or ("+" .. tostring(pnl._item.ammo or 0) .. " mun.")
				draw.SimpleText(detail, "LDArmory.EtabliSmall", S(12), ch - S(14), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_BOTTOM)
			end
			-- Forward press to strip so drag works even starting on a card
			card.OnMousePressed = function(pnl, code)
				if code ~= MOUSE_LEFT then return end
				self._drag = {
					x = gui.MouseX(), off = self._off, moved = false,
					item = pnl._item, i = pnl._i,
				}
			end
			card.DoClick = function() end -- selection handled on mouse up if no drag
			self._cards[#self._cards + 1] = card
		end
		self:LayoutCards()
	end

	strip.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT then return end
		self._drag = {x = gui.MouseX(), off = self._off, moved = false}
	end

	strip.Think = function(self)
		if not self._drag then return end
		if input.IsMouseDown(MOUSE_LEFT) then
			local dx = gui.MouseX() - self._drag.x
			if math.abs(dx) > 6 then self._drag.moved = true end
			if self._drag.moved then
				self._off = self._drag.off + dx
				self:LayoutCards()
			end
		else
			local d = self._drag
			self._drag = nil
			if not d.moved and d.item then
				self._selected = d.item
				onSelect(d.item, d.i)
				self:InvalidateLayout(true)
			end
		end
	end

	strip.OnMouseWheeled = function(self, delta)
		self._off = self._off + delta * S(48)
		self:LayoutCards()
		return true
	end

	strip.PerformLayout = function(self) self:LayoutCards() end
	strip.Paint = function() end
	return strip
end

---------------------------------------------------------------------------
-- Open (production)
---------------------------------------------------------------------------

--- Ouvre la boutique plein ecran liee a un point d'acces.
--- @param ent Entity locker
--- @param armory table|nil config armurerie
--- @param forced boolean|nil acces intrusion (lockpick)
--- @return Panel|nil
function LDArmory.OpenShop(ent, armory, forced)
	fonts()
	if IsValid(LDArmory._shop) then LDArmory._shop:Remove() end
	if IsValid(LDArmory._frame) then LDArmory._frame:Close() end

	forced = forced == true
	LDArmory.ForcedAccess = forced

	local accent = forced and Color(194, 59, 59, 255) or LDArmory.Accent(armory and armory.dept)
	P.accent = accent
	P.bayAccent = accent

	local W, H = ScrW(), ScrH()
	local root = vgui.Create("EditablePanel")
	root:SetSize(W, H)
	root:SetPos(0, 0)
	root:MakePopup()
	root:SetKeyboardInputEnabled(true)
	root._ent = ent
	root._armoryId = armory and armory.id or nil
	root._forced = forced
	LDArmory._shop = root

	local headerH, catH, pickH = S(64), S(56), S(118)

	if not armory then
		root.Paint = function(_, w, h)
			surface.SetDrawColor(P.room) surface.DrawRect(0, 0, w, h)
			surface.SetDrawColor(P.accent) surface.DrawRect(0, 0, w, S(2))
			draw.SimpleText("ARMURERIE", "LDArmory.EtabliTitle", w * 0.5, h * 0.42, P.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText("Point d'acces non configure. Un staff doit le lier.", "LDArmory.EtabliBody", w * 0.5, h * 0.42 + S(36), P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		end
		local close = vgui.Create("DButton", root)
		close:SetText("")
		close:SetSize(S(44), S(44))
		close:SetPos(W - S(56), S(10))
		close.Paint = function(self, bw, bh)
			surface.SetDrawColor(self:IsHovered() and P.hover or P.frameDark)
			surface.DrawRect(0, 0, bw, bh)
			draw.SimpleText("x", "LDArmory.EtabliTitle", bw * 0.5, bh * 0.42, P.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		close.DoClick = function() root:Remove() end
		if LDArmory.CanEditLocal then
			local cfg = vgui.Create("DButton", root)
			cfg:SetText("")
			cfg:SetSize(S(140), S(40))
			cfg:SetPos(W * 0.5 - S(70), H * 0.42 + S(80))
			cfg.Paint = function(self, bw, bh)
				paintBevel(0, 0, bw, bh, S(8), self:IsHovered() and P.hover or P.frameDark, P.cardLine)
				draw.SimpleText("CONFIGURATION", "LDArmory.EtabliCat", bw * 0.5, bh * 0.5, P.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			cfg.DoClick = function()
				root:Remove()
				LDArmory.OpenMenu(ent, true)
			end
		end
		root.OnKeyCodePressed = function(_, key)
			if key == KEY_ESCAPE then root:Remove() end
		end
		return root
	end

	local allItems = {}
	for _, item in ipairs(armory.items or {}) do
		if not forced or item.type ~= "armor" then allItems[#allItems + 1] = item end
	end
	local cats = buildCategories(allItems, armory.categories)
	-- Drop empty categories
	do
		local nonempty = {}
		for _, c in ipairs(cats) do
			if #filterItems(allItems, c.id) > 0 then nonempty[#nonempty + 1] = c end
		end
		cats = nonempty
	end
	local catId = cats[1] and cats[1].id or "divers"
	local list = filterItems(allItems, catId)
	local selected = list[1]
	local stage, strip, fiche
	local gate = {_sending = false}
	local state, remaining = "ready", nil

	-- La proposition vient du serveur, y compris pour les armes du métier.
	root._onReplacement = function(itemId, token, oldName)
		if gate._takeItem ~= itemId or IsValid(root._replacementConfirm) then return end
		local item = LDArmory.FindItem(armory, itemId)
		if not item then return end
		gate._sending = true
		local kit = _G.LDUI
		local old = kit.Truncate("Arme perdue : " .. oldName, "LD.Body", S(380))
		local new = kit.Truncate("Nouvelle arme : " .. item.name, "LD.Body", S(380))
		root._replacementConfirm = kit.Confirm(root, "Remplacer votre arme ?",
			old .. "\n" .. new .. "\nVotre ancienne arme sera retirée\nsans remboursement.",
			function()
				gate._sending = false
				if IsValid(root) then sendAction(ent, LDArmory.ACTION_REPLACE, item, gate, token) end
			end,
			function()
				gate._sending = false
				gate._takeItem = nil
			end, "REMPLACER")
	end

	local function refreshFiche() end

	local function selectWeapon(item)
		selected = item
		if IsValid(strip) then strip._selected = item end
		if IsValid(stage) then stage:SetWeapon(item) end
		refreshFiche()
	end

	local function selectCategory(id)
		catId = id
		list = filterItems(allItems, catId)
		if IsValid(strip) then strip:SetItems(list, list[1]) end
		selectWeapon(list[1])
	end

	root.Paint = function(_, w, h)
		surface.SetDrawColor(P.room) surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(P.matte) surface.DrawRect(0, 0, w, headerH)
		surface.SetDrawColor(P.accent) surface.DrawRect(0, 0, w, S(2))
		surface.SetDrawColor(P.cardLine) surface.DrawRect(0, headerH - 1, w, 1)
		draw.SimpleText(forced and "INTRUSION" or "ARMURERIE", "LDArmory.EtabliOver", S(28), S(14), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(forced and "Acces force — 1 arme gratuite / 10 min" or "Station d'equipement", "LDArmory.EtabliTitle", S(28), S(30), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		surface.SetDrawColor(P.frameDark) surface.DrawRect(0, headerH, w, catH)
		surface.SetDrawColor(P.led) surface.DrawRect(0, headerH + catH - S(2), w, S(2))

		surface.SetDrawColor(P.matte) surface.DrawRect(0, headerH + catH, w, pickH)
		surface.SetDrawColor(P.cardLine) surface.DrawRect(0, headerH + catH + pickH - 1, w, 1)
		draw.SimpleText("ARMES  ·  glisser pour faire defiler  ·  clic pour selectionner", "LDArmory.EtabliOver", S(28), headerH + catH + S(8), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		local topY = headerH + catH + pickH
		surface.SetDrawColor(P.top) surface.DrawRect(0, topY, w, h - topY)
		surface.SetDrawColor(P.frame) surface.DrawRect(0, h - S(16), w, S(16))
	end

	local close = vgui.Create("DButton", root)
	close:SetText("")
	close:SetSize(S(44), S(44))
	close:SetPos(W - S(56), S(10))
	close.Paint = function(self, bw, bh)
		surface.SetDrawColor(self:IsHovered() and P.hover or P.frameDark)
		surface.DrawRect(0, 0, bw, bh)
		draw.SimpleText("x", "LDArmory.EtabliTitle", bw * 0.5, bh * 0.42, P.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	close.DoClick = function() root:Remove() end

	if LDArmory.CanEditLocal then
		local cfg = vgui.Create("DButton", root)
		cfg:SetText("")
		cfg:SetSize(S(120), S(36))
		cfg:SetPos(W - S(56) - S(128), S(14))
		cfg.Paint = function(self, bw, bh)
			paintBevel(0, 0, bw, bh, S(8), self:IsHovered() and P.hover or P.frameDark, P.cardLine)
			draw.SimpleText("CONFIG", "LDArmory.EtabliCat", bw * 0.5, bh * 0.5, P.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		cfg.DoClick = function()
			root:Remove()
			LDArmory.OpenMenu(ent, true)
		end
	end

	local catBar = vgui.Create("DHorizontalScroller", root)
	catBar:SetPos(S(24), headerH + S(8))
	catBar:SetSize(W - S(48), catH - S(16))
	catBar:SetOverlap(S(-10))
	if IsValid(catBar.btnLeft) then catBar.btnLeft:SetVisible(false) end
	if IsValid(catBar.btnRight) then catBar.btnRight:SetVisible(false) end
	for _, cat in ipairs(cats) do
		local btn = vgui.Create("DButton", catBar)
		btn:SetText("")
		surface.SetFont("LDArmory.EtabliCat")
		local tw = select(1, surface.GetTextSize(string.upper(cat.name)))
		btn:SetWide(max(S(110), tw + S(36)))
		btn:SetTall(catH - S(20))
		btn.Paint = function(self, bw, bh)
			local on = catId == cat.id
			local fill = on and P.accent or (self:IsHovered() and P.hover or P.matte)
			local border = on and nil or P.cardLine
			paintBevel(0, 0, bw, bh, S(8), fill, border)
			draw.SimpleText(string.upper(cat.name), "LDArmory.EtabliCat", bw * 0.5, bh * 0.5, on and P.text or P.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		btn.DoClick = function()
			surface.PlaySound("ui/buttonclick.wav")
			selectCategory(cat.id)
		end
		catBar:AddPanel(btn)
	end

	strip = createWeaponStrip(root, function(item)
		surface.PlaySound("ui/buttonclick.wav")
		selectWeapon(item)
	end)
	strip:SetPos(S(16), headerH + catH + S(28))
	strip:SetSize(W - S(32), pickH - S(36))

	local stageY = headerH + catH + pickH + S(16)
	local ficheW = S(320)
	stage = createStage(root)
	stage:SetPos(S(24), stageY)
	stage:SetSize(W - S(48) - ficheW - S(16), H - stageY - S(24))

	fiche = vgui.Create("DPanel", root)
	fiche:SetPos(W - S(24) - ficheW, stageY)
	fiche:SetSize(ficheW, H - stageY - S(24))
	fiche._stats = {}
	fiche._wtype = nil

	refreshFiche = function()
		if not selected then
			fiche._stats, fiche._wtype = {}, nil
			return
		end
		if selected.type == "armor" then
			fiche._stats = {{label = "Points par achat", value = selected.armorAmount}}
			fiche._wtype = "Armure"
			return
		end
		fiche._stats, fiche._wtype = LDArmory.WeaponStats(selected.class)
	end

	local actions = vgui.Create("DPanel", fiche)
	actions:Dock(BOTTOM)
	actions:SetTall(S(160))
	actions:DockMargin(S(14), S(4), S(14), S(14))
	actions.Paint = function() end

	--- Bouton d'action fiche (achat / munitions / restitution).
	--- @param parent Panel
	--- @param label string
	--- @param tall number
	--- @param kind string "primary"|"secondary"|"ghost"
	--- @param click function
	--- @return Panel
	local function makeBtn(parent, label, tall, kind, click)
		local btn = vgui.Create("DButton", parent)
		btn:SetText("")
		btn:Dock(TOP)
		btn:SetTall(tall)
		btn:DockMargin(0, 0, 0, S(8))
		btn._label = label
		btn._enabled = true
		btn._kind = kind
		btn.Paint = function(self, bw, bh)
			local fill, border, textCol
			if not self._enabled then
				fill, border, textCol = P.frameDark, P.cardLine, P.dim
			elseif self._kind == "primary" then
				local hot = Color(math.min(255, accent.r + 24), math.min(255, accent.g + 24), math.min(255, accent.b + 24))
				fill = self:IsHovered() and hot or P.accent
				border, textCol = nil, P.text
			elseif self._kind == "secondary" then
				fill = self:IsHovered() and P.hover or P.matte
				border, textCol = P.accent, P.text
			else
				fill = self:IsHovered() and P.hover or P.frameDark
				border, textCol = P.cardLine, P.muted
			end
			if border then
				paintBevel(0, 0, bw, bh, S(8), fill, border)
			else
				surface.SetDrawColor(fill)
				surface.DrawRect(0, 0, bw, bh)
			end
			draw.SimpleText(self._label or "", "LDArmory.EtabliHead", bw * 0.5, bh * 0.5, textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		btn.DoClick = function(self)
			if not self._enabled or not selected then return end
			surface.PlaySound("ui/buttonclick.wav")
			click()
		end
		return btn
	end

	-- Ordre haut -> bas : ACHETER, MUNITIONS, RESTITUER
	local takeBtn = makeBtn(actions, "ACHETER", S(48), "primary", function()
		sendAction(ent, LDArmory.ACTION_TAKE, selected, gate)
	end)

	local ammoBtn = makeBtn(actions, "ACHETER MUNITIONS", S(44), "secondary", function()
		sendAction(ent, LDArmory.ACTION_AMMO, selected, gate)
	end)

	local returnBtn = makeBtn(actions, "RESTITUER", S(36), "ghost", function()
		sendAction(ent, LDArmory.ACTION_RETURN, selected, gate)
	end)

	--- Recalcule la hauteur du bloc actions selon les boutons visibles.
	local function layoutActions()
		local h = 0
		for _, btn in ipairs({takeBtn, ammoBtn, returnBtn}) do
			if IsValid(btn) and btn:IsVisible() then
				h = h + btn:GetTall() + S(8)
			end
		end
		actions:SetTall(max(S(56), h))
		actions:InvalidateLayout(true)
		fiche:InvalidateLayout(true)
	end

	local statsScroll = vgui.Create("DScrollPanel", fiche)
	statsScroll:Dock(FILL)
	statsScroll:DockMargin(S(14), S(188), S(10), S(4))
	local sbar = statsScroll:GetVBar()
	sbar:SetWide(S(4))
	sbar.Paint = function(_, w, h) surface.SetDrawColor(P.topDeep) surface.DrawRect(0, 0, w, h) end
	sbar.btnGrip.Paint = function(_, w, h) surface.SetDrawColor(P.muted) surface.DrawRect(0, 0, w, h) end
	sbar.btnUp.Paint, sbar.btnDown.Paint = function() end, function() end

	local statsInner = vgui.Create("DPanel", statsScroll)
	statsInner:Dock(TOP)
	statsInner:SetTall(S(400))
	statsInner.Paint = function(self, w)
		local rows = fiche._stats or {}
		local y = 0
		if #rows == 0 then
			draw.SimpleText("Stats indisponibles", "LDArmory.EtabliSmall", 0, 0, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			return
		end
		for _, stat in ipairs(rows) do
			draw.SimpleText(stat.label, "LDArmory.EtabliSmall", 0, y, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(tostring(stat.value), "LDArmory.EtabliSmall", w - S(8), y, P.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
			y = y + S(16)
			if stat.frac then
				surface.SetDrawColor(P.barBg)
				surface.DrawRect(0, y, w - S(8), S(2))
				surface.SetDrawColor(P.barFg)
				surface.DrawRect(0, y, floor((w - S(8)) * math.Clamp(stat.frac, 0, 1)), S(2))
			end
			y = y + S(14)
		end
		self:SetTall(max(S(40), y + S(8)))
	end

	fiche.Paint = function(_, w, h)
		surface.SetDrawColor(P.shadow) surface.DrawRect(S(4), S(4), w, h)
		surface.SetDrawColor(P.card) surface.DrawRect(0, 0, w, h)
		surface.SetDrawColor(P.cardLine) surface.DrawOutlinedRect(0, 0, w, h, 1)
		surface.SetDrawColor(P.accent) surface.DrawRect(0, 0, S(3), h)
		if not selected then
			draw.SimpleText("Selection requise", "LDArmory.EtabliBody", w * 0.5, S(80), P.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			return
		end
		local y = S(14)
		local over = "FICHE"
		if fiche._wtype then over = over .. "  ·  " .. string.upper(tostring(fiche._wtype)) end
		draw.SimpleText(over, "LDArmory.EtabliOver", S(16), y, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		y = y + S(18)
		draw.SimpleText(selected.name or "", "LDArmory.EtabliHead", S(16), y, P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		y = y + S(26)
		draw.SimpleText(root._forced and "GRATUIT" or priceText(selected.price), "LDArmory.EtabliPrice", S(16), y, P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		y = y + S(34)

		local status, col = "Disponible", P.ok
		if state == "issued" then status, col = "En votre possession", P.ok
		elseif state == "owned" then status, col = "Deja equipe", P.muted
		elseif state == "full" then status, col = "Armure au maximum", P.ok
		elseif state == "cooldown" then status, col = (root._forced and "Prochain vol dans " or "Disponible dans ") .. clock(remaining or 0), P.warn
		elseif state == "denied" then status, col = root._forced and "Vol deja effectue" or "Acces reserve", P.dim
		elseif not root._forced and not canAfford(selected.price or 0) then status, col = "Jetons insuffisants", P.err end
		surface.SetDrawColor(col)
		surface.DrawRect(S(16), y + S(4), S(6), S(6))
		draw.SimpleText(status, "LDArmory.EtabliSmall", S(28), y + S(1), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		y = y + S(22)

		surface.SetDrawColor(P.cardLine) surface.DrawRect(S(16), y, w - S(32), 1)
		y = y + S(10)
		local function meta(k, v)
			draw.SimpleText(k, "LDArmory.EtabliSmall", S(16), y, P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
			draw.SimpleText(tostring(v), "LDArmory.EtabliSmall", w - S(16), y, P.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
			y = y + S(18)
		end
		if (selected.ammo or 0) > 0 then meta("Munitions incluses", selected.ammo) end
		if (selected.ammo or 0) > 0 then meta("Recharge", priceText(selected.ammoPrice or 0)) end
		if (selected.cooldown or 0) > 0 then meta("Delai rachat", durationText(selected.cooldown)) end
		draw.SimpleText("STATISTIQUES", "LDArmory.EtabliOver", S(16), S(172), P.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	fiche.Think = function()
		if not selected or (fiche._next or 0) > CurTime() then return end
		fiche._next = CurTime() + 0.2
		state, remaining = LDArmory.ItemState(armory, selected)
		local item = selected
		local isArmor = item.type == "armor"
		local isForced = root._forced == true
		if state == "ready" then
			if isForced then
				takeBtn._label = "VOLER  GRATUIT"
				takeBtn._enabled = not gate._sending
			else
				local affordable = canAfford(item.price or 0)
				takeBtn._label = (item.price or 0) > 0 and ("ACHETER  " .. LDArmory.FormatMoney(item.price)) or "PRENDRE"
				takeBtn._enabled = affordable and not gate._sending
			end
		elseif state == "full" then
			takeBtn._label = "ARMURE AU MAXIMUM"
			takeBtn._enabled = false
		elseif state == "issued" or state == "owned" then
			takeBtn._label = "EN POSSESSION"
			takeBtn._enabled = false
		elseif state == "cooldown" then
			takeBtn._label = (isForced and "VOL  " or "DISPONIBLE  ") .. clock(remaining or 0)
			takeBtn._enabled = false
		else
			takeBtn._label = isForced and "VOL DEJA EFFECTUE" or "ACCES RESERVE"
			takeBtn._enabled = false
		end

		local hasAmmo = not isArmor and (not isForced) and (item.ammo or 0) > 0
		local hasWeapon = not isArmor and LocalPlayer():HasWeapon(item.class)
		local ammoPrice = item.ammoPrice or 0
		ammoBtn:SetVisible(hasAmmo)
		if hasAmmo then
			local priceBit = ammoPrice > 0 and ("  " .. LDArmory.FormatMoney(ammoPrice)) or "  GRATUIT"
			if state == "denied" then
				ammoBtn._label = "MUNITIONS INDISPONIBLES"
				ammoBtn._enabled = false
			elseif not hasWeapon then
				ammoBtn._label = "MUNITIONS +" .. tostring(item.ammo) .. priceBit
				ammoBtn._enabled = false
			elseif not canAfford(ammoPrice) then
				ammoBtn._label = "MUNITIONS  jetons insuffisants"
				ammoBtn._enabled = false
			else
				ammoBtn._label = "ACHETER MUNITIONS +" .. tostring(item.ammo) .. priceBit
				ammoBtn._enabled = not gate._sending
			end
		end

		local showReturn = not isArmor and (not isForced) and state == "issued"
		returnBtn:SetVisible(showReturn)
		returnBtn._enabled = showReturn and not gate._sending

		local sig = string.format("%s:%s:%s:%s", tostring(hasAmmo), tostring(showReturn), takeBtn._label, ammoBtn._label)
		if fiche._actSig ~= sig then
			fiche._actSig = sig
			layoutActions()
		end
	end

	root.OnKeyCodePressed = function(_, key)
		if key == KEY_ESCAPE then root:Remove() end
	end

	if #list == 0 and #allItems > 0 then
		-- Prefer first usable item across cats
		for _, c in ipairs(cats) do
			local cand = filterItems(allItems, c.id)
			if #cand > 0 then
				catId = c.id
				list = cand
				break
			end
		end
	end
	selected = nil
	for _, item in ipairs(list) do
		if forced or LDArmory.CanUse(LocalPlayer(), armory, item) then selected = item break end
	end
	selected = selected or list[1]

	strip:SetItems(list, selected)
	selectWeapon(selected)
	layoutActions()
	return root
end

