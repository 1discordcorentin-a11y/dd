-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/client/cl_settings.lua
-- LD Chat · client prefs + superadmin settings
LD_Chat = LD_Chat or {}

local UI = _G.LDUI
local NET = LD_Chat.NET
local S = function(v) return UI.S(v) end
local C

LD_Chat.ClientPrefs = LD_Chat.ClientPrefs or {
	ShellW = nil, ShellH = nil, PosX = nil, PosY = nil,
	ShowTimestamps = true, FadeTime = nil,
}

local PREF_FILE = "ld_chat_client.json"
local SETTINGS_FRAME
local COLOR_POP

local function loadPrefs()
	if not file.Exists(PREF_FILE, "DATA") then return end
	local ok, data = pcall(util.JSONToTable, file.Read(PREF_FILE, "DATA") or "")
	if ok and istable(data) then
		for k, v in pairs(data) do LD_Chat.ClientPrefs[k] = v end
	end
end

function LD_Chat.SaveClientPrefs()
	file.Write(PREF_FILE, util.TableToJSON(LD_Chat.ClientPrefs, true))
end

loadPrefs()

-- One-shot: forget drifted positions so chat re-anchors bottom-left
if LD_Chat.ClientPrefs.PosLayout ~= 2 then
	LD_Chat.ClientPrefs.PosX = nil
	LD_Chat.ClientPrefs.PosY = nil
	LD_Chat.ClientPrefs.PosLayout = 2
	LD_Chat.SaveClientPrefs()
end

net.Receive(NET.CFG_SYNC, function()
	LD_Chat.ServerCfg = LD_Chat.ReadServerCfg()
	if LD_Chat.ClientPrefs.ShowTimestamps ~= nil then
		LD_Chat.ServerCfg.ShowTimestamps = LD_Chat.ClientPrefs.ShowTimestamps
	end
	if LD_Chat.ClientPrefs.FadeTime then
		LD_Chat.ServerCfg.FadeTime = LD_Chat.ClientPrefs.FadeTime
	end
	hook.Run("LD_Chat_ConfigSynced")
end)

net.Receive(NET.TAG_SYNC, function()
	LD_Chat.ReadTags()
	hook.Run("LD_Chat_TagsSynced")
end)

local function section(parent, text)
	local lbl = vgui.Create("DPanel", parent)
	lbl:Dock(TOP)
	lbl:DockMargin(0, S(10), 0, S(6))
	lbl:SetTall(S(20))
	lbl.Paint = function()
		draw.SimpleText(text, "LD.Overline", 0, 0, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end

local function closeColorPop()
	if IsValid(COLOR_POP) then COLOR_POP:Remove() end
	COLOR_POP = nil
end

local function openTagColorEditor(ug, data, onDone)
	closeColorPop()
	local fr = vgui.Create("DFrame")
	COLOR_POP = fr
	fr:SetTitle("Couleur tag — " .. ug)
	fr:SetSize(S(280), S(220))
	fr:Center()
	fr:MakePopup()
	fr:SetDeleteOnClose(true)

	local mixer = vgui.Create("DColorMixer", fr)
	mixer:Dock(FILL)
	mixer:DockMargin(S(8), S(8), S(8), S(40))
	mixer:SetPalette(true)
	mixer:SetAlphaBar(false)
	mixer:SetWangs(true)
	mixer:SetColor(Color(data.r or 194, data.g or 59, data.b or 59))

	local ok = vgui.Create("DButton", fr)
	ok:Dock(BOTTOM)
	ok:SetTall(S(28))
	ok:DockMargin(S(8), 0, S(8), S(8))
	ok:SetText("Appliquer")
	ok.DoClick = function()
		local col = mixer:GetColor()
		if onDone then onDone(col.r, col.g, col.b) end
		fr:Close()
	end
end

function LD_Chat.OpenSettings()
	if not UI then return end
	if not LD_Chat.CanManage(LocalPlayer()) then
		if UI.Toast then UI.Toast("Reserve au staff config chat", "warn", 2) end
		return
	end

	C = UI.C
	if IsValid(SETTINGS_FRAME) then
		SETTINGS_FRAME:Close()
		return
	end

	local fr = UI.Frame({
		title = "COMMS",
		overline = "CLEARANCE // CHAT",
		dept = "admin",
		wFrac = 0.42,
		hFrac = 0.62,
		minW = 480, minH = 420, maxW = 720, maxH = 820,
		footerH = 0,
		onClose = function() SETTINGS_FRAME = nil closeColorPop() end,
		onRemove = function() SETTINGS_FRAME = nil closeColorPop() end,
	})
	SETTINGS_FRAME = fr

	local scroll = vgui.Create("DScrollPanel", fr._content)
	scroll:Dock(FILL)
	scroll:DockMargin(S(16), S(8), S(16), S(16))
	UI.StyleScroll(scroll)

	section(scroll, "PREFERENCES CLIENT")

	local ts = UI.Toggle(scroll, "Horodatage", LD_Chat.ClientPrefs.ShowTimestamps ~= false, function(_, on)
		LD_Chat.ClientPrefs.ShowTimestamps = on
		if LD_Chat.ServerCfg then LD_Chat.ServerCfg.ShowTimestamps = on end
		LD_Chat.SaveClientPrefs()
	end)
	ts:Dock(TOP)
	ts:SetTall(S(32))
	ts:DockMargin(0, 0, 0, S(4))

	local fadeLabel = vgui.Create("DPanel", scroll)
	fadeLabel:Dock(TOP)
	fadeLabel:SetTall(S(18))
	fadeLabel.Paint = function()
		local v = LD_Chat.ClientPrefs.FadeTime or (LD_Chat.ServerCfg and LD_Chat.ServerCfg.FadeTime) or 12
		draw.SimpleText("Fade historique: " .. tostring(v) .. "s", "LD.Caption", 0, S(2), C.muted)
	end

	local slider = vgui.Create("DNumSlider", scroll)
	slider:Dock(TOP)
	slider:SetTall(S(32))
	slider:SetText("")
	slider:SetMin(4)
	slider:SetMax(60)
	slider:SetDecimals(0)
	slider:SetValue(LD_Chat.ClientPrefs.FadeTime or (LD_Chat.ServerCfg and LD_Chat.ServerCfg.FadeTime) or 12)
	slider.OnValueChanged = function(_, val)
		val = math.floor(val)
		LD_Chat.ClientPrefs.FadeTime = val
		if LD_Chat.ServerCfg then LD_Chat.ServerCfg.FadeTime = val end
		LD_Chat.SaveClientPrefs()
	end

	local resetPos = UI.Button(scroll, "RESET POSITION CHAT", "secondary", function()
		LD_Chat.ClientPrefs.PosX, LD_Chat.ClientPrefs.PosY = nil, nil
		LD_Chat.ClientPrefs.ShellW, LD_Chat.ClientPrefs.ShellH = nil, nil
		LD_Chat.SaveClientPrefs()
		if UI.Toast then UI.Toast("Position reinitialisee", "ok", 2) end
	end)
	resetPos:Dock(TOP)
	resetPos:SetTall(S(32))
	resetPos:DockMargin(0, S(6), 0, S(6))

	section(scroll, "ADMIN SERVEUR")

	local function adminBool(key, label)
		local cur = LD_Chat.ServerCfg and LD_Chat.ServerCfg[key]
		if cur == nil then cur = LD_Chat.Config[key] end
		local t = UI.Toggle(scroll, label, cur ~= false, function(_, on)
			net.Start(NET.CFG_SET)
			net.WriteString(key)
			net.WriteString("bool")
			net.WriteBool(on)
			net.SendToServer()
		end)
		t:Dock(TOP)
		t:SetTall(S(32))
		t:DockMargin(0, 0, 0, S(3))
	end

	adminBool("EnableEmojis", "Autoriser les emojis")
	adminBool("EnableReply", "Autoriser les reponses")
	adminBool("EnablePM", "Autoriser les groupes")

	do
		local curMax = LD_Chat.GetMaxMessageLength and LD_Chat.GetMaxMessageLength() or 160
		local row = vgui.Create("DPanel", scroll)
		row:Dock(TOP)
		row:SetTall(S(36))
		row:DockMargin(0, 0, 0, S(3))
		row.Paint = function(_, w, h)
			draw.RoundedBox(S(4), 0, 0, w, h, C.inset)
			draw.SimpleText("Limite caracteres", "LD.Body", S(10), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		local entry = vgui.Create("DTextEntry", row)
		entry:Dock(RIGHT)
		entry:SetWide(S(72))
		entry:DockMargin(S(6), S(6), S(8), S(6))
		entry:SetNumeric(true)
		entry:SetValue(tostring(curMax))
		entry:SetFont("LD.Body")
		entry.OnEnter = function(self)
			local n = math.Clamp(tonumber(self:GetValue()) or 160, 32, 300)
			self:SetText(tostring(n))
			net.Start(NET.CFG_SET)
			net.WriteString("MaxMessageLength")
			net.WriteString("uint")
			net.WriteUInt(n, 16)
			net.SendToServer()
			if UI.Toast then UI.Toast("Limite: " .. n .. " car.", "ok", 2) end
		end
	end

	section(scroll, "TAGS USERGROUP (texte + couleur)")

	local tagList = vgui.Create("DPanel", scroll)
	tagList:Dock(TOP)
	tagList:SetTall(S(180))
	tagList.Paint = function(_, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
	end

	local tagScroll = vgui.Create("DScrollPanel", tagList)
	tagScroll:Dock(FILL)
	tagScroll:DockMargin(S(4), S(4), S(4), S(4))
	UI.StyleScroll(tagScroll)

	local function sendTag(ug, tag, r, g, b, icon)
		net.Start(NET.TAG_SET)
		net.WriteString("set")
		net.WriteString(ug)
		net.WriteString(tag or "")
		net.WriteUInt(math.Clamp(tonumber(r) or 194, 0, 255), 8)
		net.WriteUInt(math.Clamp(tonumber(g) or 59, 0, 255), 8)
		net.WriteUInt(math.Clamp(tonumber(b) or 59, 0, 255), 8)
		net.WriteString(icon or "")
		net.SendToServer()
	end

	local function rebuildTags()
		tagScroll:Clear()
		for ug, data in SortedPairs(LD_Chat.Tags or {}) do
			local row = vgui.Create("DButton", tagScroll)
			row:Dock(TOP)
			row:SetTall(S(40))
			row:DockMargin(0, 0, 0, S(2))
			row:SetText("")
			row.Paint = function(self, w, h)
				if self:IsHovered() then
					surface.SetDrawColor(255, 248, 240, 8)
					surface.DrawRect(0, 0, w, h)
				end
				surface.SetDrawColor(data.r or 194, data.g or 59, data.b or 59, 255)
				surface.DrawRect(S(6), S(10), S(18), S(18))
				draw.SimpleText(ug, "LD.Body", S(32), h * 0.35, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				local tc = LD_Chat.TagColor(ug)
				draw.SimpleText("[" .. (data.tag or "") .. "]", "LD.Caption", S(32), h * 0.7, tc, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				return true
			end
			row.DoClick = function()
				local menu = DermaMenu()
				menu:AddOption("Modifier texte", function()
					Derma_StringRequest("Tag", "Texte pour " .. ug, data.tag or "", function(val)
						sendTag(ug, val, data.r, data.g, data.b, data.icon)
					end)
				end)
				menu:AddOption("Modifier couleur", function()
					openTagColorEditor(ug, data, function(r, g, b)
						sendTag(ug, data.tag, r, g, b, data.icon)
					end)
				end)
				menu:AddOption("Supprimer", function()
					net.Start(NET.TAG_SET)
					net.WriteString("remove")
					net.WriteString(ug)
					net.SendToServer()
				end)
				menu:Open()
			end
		end
	end
	rebuildTags()
	hook.Add("LD_Chat_TagsSynced", "LD_Chat_SettingsTags", function()
		if IsValid(tagScroll) then rebuildTags() end
	end)

	local addTag = UI.Button(scroll, "AJOUTER TAG", "primary", function()
		Derma_StringRequest("Usergroup", "Nom du usergroup", "", function(ug)
			if not ug or ug == "" then return end
			Derma_StringRequest("Tag", "Texte affiche", string.upper(ug), function(tag)
				openTagColorEditor(ug, { r = 194, g = 59, b = 59 }, function(r, g, b)
					sendTag(ug, tag, r, g, b, "")
				end)
			end)
		end)
	end)
	addTag:Dock(TOP)
	addTag:SetTall(S(32))
	addTag:DockMargin(0, S(8), 0, S(6))

	section(scroll, "TITRE JOUEUR")

	local titleBtn = UI.Button(scroll, "DEFINIR TITRE JOUEUR", "secondary", function()
		local menu = DermaMenu()
		for _, ply in ipairs(player.GetHumans()) do
			menu:AddOption(ply:Nick(), function()
				Derma_StringRequest("Titre", "Titre pour " .. ply:Nick(), ply:GetNW2String("ld_chat_title", ""), function(val)
					net.Start(NET.TITLE_SET)
					net.WriteEntity(ply)
					net.WriteString(val or "")
					net.SendToServer()
				end)
			end)
		end
		menu:Open()
	end)
	titleBtn:Dock(TOP)
	titleBtn:SetTall(S(32))
	titleBtn:DockMargin(0, 0, 0, S(8))
end

concommand.Add("ld_chat_settings", function()
	LD_Chat.OpenSettings()
end)

