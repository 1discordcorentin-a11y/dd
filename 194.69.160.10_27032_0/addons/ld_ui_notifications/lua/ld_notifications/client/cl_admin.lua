-- oink.industries
-- lua source: addons/ld_ui_notifications/lua/ld_notifications/client/cl_admin.lua
-- LD Notifications · panel admin · .cursor/DESIGN.md
local UI = _G.LDUI
if not UI then return end

LD_Notifications = LD_Notifications or {}

local S = UI.S
local C = UI.C
local FRAME
local ICON_POPUP

local function closeIconPopup()
	if IsValid(ICON_POPUP) then
		ICON_POPUP:Remove()
		ICON_POPUP = nil
	end
end

local function sendConfig()
	local cfg = LD_Notifications.SanitizeConfig(LD_Notifications.Config)
	LD_Notifications.Config = cfg
	if LD_Notifications.RebuildStyles then
		LD_Notifications.RebuildStyles()
	end

	net.Start("LD_Notif_SetConfig")
	LD_Notifications.WriteConfigNet(cfg)
	net.SendToServer()
end

local function copyTypes(types)
	local out = {}
	for key, tcfg in pairs(types or {}) do
		out[key] = table.Copy(tcfg)
	end
	return out
end

local function applyLocal(patch)
	local cur = LD_Notifications.Config or LD_Notifications.Defaults
	local cfg = {
		FixedMode = cur.FixedMode,
		FixedSeconds = cur.FixedSeconds,
		DurationScale = cur.DurationScale,
		DurationMin = cur.DurationMin,
		DurationMax = cur.DurationMax,
		Types = copyTypes(cur.Types),
	}

	for k, v in pairs(patch) do
		if k ~= "Types" then
			cfg[k] = v
		end
	end

	if patch.Types then
		for key, tcfg in pairs(patch.Types) do
			cfg.Types[key] = cfg.Types[key] or {}
			for tk, tv in pairs(tcfg) do
				cfg.Types[key][tk] = tv
			end
		end
	end

	LD_Notifications.ApplyConfig(cfg)
	sendConfig()
end

local function patchType(key, field, value)
	applyLocal({ Types = { [key] = { [field] = value } } })
end

local function sectionLabel(parent, text)
	local lbl = vgui.Create("DPanel", parent)
	lbl:Dock(TOP)
	lbl:DockMargin(0, S(8), 0, S(6))
	lbl:SetTall(S(22))
	lbl.Paint = function()
		draw.SimpleText(text, "LD.Overline", 0, S(4), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	return lbl
end

local function hintLine(parent, text)
	local row = vgui.Create("DPanel", parent)
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, S(10))
	row:SetTall(S(36))
	row.Paint = function(_, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		draw.SimpleText(text, "LD.Caption", S(12), h * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	return row
end

local function openIconPicker(anchor, typeKey, current)
	closeIconPopup()

	local pop = vgui.Create("DFrame")
	ICON_POPUP = pop
	pop:SetTitle("")
	pop:ShowCloseButton(false)
	pop:SetDraggable(false)
	pop:SetSize(S(360), S(280))
	pop:MakePopup()

	local ax, ay = anchor:LocalToScreen(0, anchor:GetTall() + S(4))
	pop:SetPos(math.Clamp(ax, S(8), ScrW() - pop:GetWide() - S(8)), math.Clamp(ay, S(8), ScrH() - pop:GetTall() - S(8)))

	pop.Paint = function(_, w, h)
		draw.RoundedBox(S(8), 0, 0, w, h, C.card)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		surface.SetDrawColor(C.red)
		surface.DrawRect(0, 0, w, S(2))
		draw.SimpleText("ICÔNE", "LD.Overline", S(12), S(10), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	local body = vgui.Create("DPanel", pop)
	body:Dock(FILL)
	body:DockMargin(S(8), S(28), S(8), S(8))
	body.Paint = function() end

	local gallery = UI.IconGallery(body, LD_Notifications.ICON_LIST, function(kind)
		patchType(typeKey, "icon", kind)
		closeIconPopup()
		if IsValid(FRAME) then
			UI.CloseFrame(FRAME)
			FRAME = nil
			timer.Simple(0, LD_Notifications.OpenAdmin)
		end
	end)
	gallery:Dock(FILL)

	pop.OnFocusChanged = function(_, gained)
		if not gained then
			timer.Simple(0, function()
				if IsValid(pop) and not pop:HasFocus() and not IsValid(vgui.GetKeyboardFocus()) then
					closeIconPopup()
				end
			end)
		end
	end
end

local function buildTypeRow(host, key)
	local meta = LD_Notifications.TYPE_META[key]
	local tcfg = LD_Notifications.GetTypeConfig(key)
	local rgb = tcfg.color or { 59, 111, 160 }
	local accent = Color(rgb[1], rgb[2], rgb[3])

	local row = vgui.Create("DPanel", host)
	row:Dock(TOP)
	row:DockMargin(0, 0, 0, S(8))
	row:SetTall(S(56))
	row.Paint = function(_, w, h)
		draw.RoundedBox(S(6), 0, 0, w, h, C.card)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		surface.SetDrawColor(accent)
		surface.DrawRect(0, 0, S(3), h)

		draw.SimpleText(meta.title, "LD.Overline", S(12), S(8), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText(tcfg.label or meta.defaultLabel, "LD.Body", S(12), S(26), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	-- Icon button
	local iconBtn = vgui.Create("DButton", row)
	iconBtn:SetText("")
	iconBtn:SetSize(S(40), S(40))
	iconBtn:SetTooltip("Changer l'icône")
	iconBtn.Paint = function(self, w, h)
		draw.RoundedBox(S(4), 0, 0, w, h, C.void)
		surface.SetDrawColor(accent.r, accent.g, accent.b, 60)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		if UI.PaintMenuIcon then
			UI.PaintMenuIcon(tcfg.icon or "list", w * 0.5, h * 0.5, accent)
		end
		return true
	end
	iconBtn.DoClick = function(self)
		openIconPicker(self, key, tcfg.icon)
	end

	-- Color cycle button
	local colBtn = vgui.Create("DButton", row)
	colBtn:SetText("")
	colBtn:SetSize(S(88), S(40))
	colBtn:SetTooltip("Couleur (preset)")
	local presetIdx = LD_Notifications.PresetIndexForRGB(rgb)
	colBtn.Paint = function(self, w, h)
		local p = LD_Notifications.COLOR_PRESETS[presetIdx]
		draw.RoundedBox(S(4), 0, 0, w, h, C.void)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		draw.RoundedBox(S(3), S(6), S(10), S(18), S(18), accent)
		draw.SimpleText(p and p.label or "COLOR", "LD.Caption", S(30), h * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return true
	end
	colBtn.DoClick = function()
		presetIdx = presetIdx % #LD_Notifications.COLOR_PRESETS + 1
		local p = LD_Notifications.COLOR_PRESETS[presetIdx]
		patchType(key, "color", { p.rgb[1], p.rgb[2], p.rgb[3] })
		if IsValid(FRAME) then
			UI.CloseFrame(FRAME)
			FRAME = nil
			timer.Simple(0, LD_Notifications.OpenAdmin)
		end
	end

	row.PerformLayout = function(self, w, h)
		iconBtn:SetPos(w - S(140), S(8))
		colBtn:SetPos(w - S(92), S(8))
	end

	return row
end

function LD_Notifications.OpenAdmin()
	local ply = LocalPlayer()
	if not LD_Notifications.CanEdit(ply) then
		notification.AddLegacy("Accès refusé — admin requis.", NOTIFY_ERROR, 3)
		return
	end

	closeIconPopup()

	if IsValid(FRAME) then
		UI.CloseFrame(FRAME)
		FRAME = nil
		return
	end

	local cfg = LD_Notifications.SanitizeConfig(LD_Notifications.Config)
	LD_Notifications.Config = cfg
	if LD_Notifications.RebuildStyles then
		LD_Notifications.RebuildStyles()
	end

	local fr = UI.Frame({
		title = "NOTIFICATIONS",
		overline = "CLEARANCE // ADMIN",
		dept = "admin",
		wFrac = 0.42,
		hFrac = 0.78,
		minW = 520,
		minH = 560,
		maxW = 720,
		maxH = 920,
		draggable = true,
		footerH = 52,
	})
	FRAME = fr
	fr.OnRemove = closeIconPopup

	local content = fr._content
	content:DockPadding(S(20), S(16), S(20), S(12))

	local scroll = vgui.Create("DScrollPanel", content)
	scroll:Dock(FILL)
	UI.StyleScroll(scroll)

	local host = vgui.Create("DPanel", scroll)
	host:Dock(TOP)
	host:SetTall(S(980))
	host.Paint = function() end

	hintLine(host, "Réglages serveur — appliqués à tous les clients.")

	--------------------------------------------------------------------
	sectionLabel(host, "DURÉE")

	local fixedToggle = UI.Toggle(host, "Durée fixe", cfg.FixedMode, function(on)
		applyLocal({ FixedMode = on })
		if IsValid(FRAME) then
			UI.CloseFrame(FRAME)
			FRAME = nil
			timer.Simple(0, LD_Notifications.OpenAdmin)
		end
	end)
	fixedToggle:Dock(TOP)
	fixedToggle:SetTall(S(32))
	fixedToggle:DockMargin(0, 0, 0, S(10))

	local fixedStep = UI.NumberStepper(host, "Secondes", cfg.FixedSeconds, 1, 20, function(v)
		applyLocal({ FixedSeconds = v, FixedMode = true })
	end)
	fixedStep:Dock(TOP)
	fixedStep:SetTall(S(36))
	fixedStep:DockMargin(0, 0, 0, S(8))
	fixedStep:SetVisible(cfg.FixedMode)

	--------------------------------------------------------------------
	sectionLabel(host, "MODE AVANCÉ")
	local advHint = hintLine(host, "Échelle × durée d’origine, puis clamp min/max.")
	advHint:SetVisible(not cfg.FixedMode)

	local scalePct = math.floor((cfg.DurationScale or 1) * 100 + 0.5)
	local scaleStep = UI.NumberStepper(host, "Échelle %", scalePct, 25, 200, function(v)
		applyLocal({ DurationScale = v / 100, FixedMode = false })
	end)
	scaleStep:Dock(TOP)
	scaleStep:SetTall(S(36))
	scaleStep:DockMargin(0, 0, 0, S(8))
	scaleStep:SetVisible(not cfg.FixedMode)

	local minStep = UI.NumberStepper(host, "Min (s)", math.floor(cfg.DurationMin + 0.5), 1, 20, function(v)
		applyLocal({ DurationMin = v, FixedMode = false })
	end)
	minStep:Dock(TOP)
	minStep:SetTall(S(36))
	minStep:DockMargin(0, 0, 0, S(8))
	minStep:SetVisible(not cfg.FixedMode)

	local maxStep = UI.NumberStepper(host, "Max (s)", math.floor(cfg.DurationMax + 0.5), 1, 20, function(v)
		applyLocal({ DurationMax = v, FixedMode = false })
	end)
	maxStep:Dock(TOP)
	maxStep:SetTall(S(36))
	maxStep:DockMargin(0, 0, 0, S(8))
	maxStep:SetVisible(not cfg.FixedMode)

	--------------------------------------------------------------------
	sectionLabel(host, "TYPES — ICÔNE & COULEUR")
	hintLine(host, "Clic icône = galerie · clic couleur = preset suivant.")

	for _, key in ipairs(LD_Notifications.TYPE_KEYS) do
		buildTypeRow(host, key)
	end

	--------------------------------------------------------------------
	sectionLabel(host, "ACTIONS")

	local actions = vgui.Create("DPanel", host)
	actions:Dock(TOP)
	actions:SetTall(S(40))
	actions:DockMargin(0, 0, 0, S(8))
	actions.Paint = function() end

	local testBtn = UI.Button(actions, "TESTER", "primary", function()
		if LD_Notifications.RunDemo then LD_Notifications.RunDemo() end
	end)
	testBtn:Dock(LEFT)
	testBtn:SetWide(S(120))

	local resetBtn = UI.Button(actions, "RESET", "secondary", function()
		UI.Confirm(fr, "Réinitialiser ?", "Durées + icônes + couleurs par défaut.", function()
			LD_Notifications.ApplyConfig(LD_Notifications.Defaults)
			sendConfig()
			if IsValid(FRAME) then
				UI.CloseFrame(FRAME)
				FRAME = nil
				timer.Simple(0, LD_Notifications.OpenAdmin)
			end
		end)
	end)
	resetBtn:Dock(LEFT)
	resetBtn:SetWide(S(120))
	resetBtn:DockMargin(S(8), 0, 0, 0)

	local preview = vgui.Create("DPanel", host)
	preview:Dock(TOP)
	preview:SetTall(S(72))
	preview:DockMargin(0, S(8), 0, 0)
	preview.Paint = function(_, w, h)
		local c = LD_Notifications.Config
		draw.RoundedBox(S(6), 0, 0, w, h, C.card)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, w, h, 1)
		surface.SetDrawColor(C.red)
		surface.DrawRect(0, 0, S(3), h)

		draw.SimpleText("APERÇU CONFIG", "LD.Overline", S(14), S(12), C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		local line
		if c.FixedMode then
			line = string.format("Durée fixe · %ss", tostring(c.FixedSeconds))
		else
			line = string.format("Échelle %d%% · clamp %s–%ss",
				math.floor((c.DurationScale or 1) * 100 + 0.5),
				tostring(c.DurationMin),
				tostring(c.DurationMax)
			)
		end
		draw.SimpleText(line, "LD.Body", S(14), S(34), C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end

	if IsValid(fr._footer) then
		UI.FooterBadge(fr._footer, "LD // NOTIFY")
	end
end

net.Receive("LD_Notif_Config", function()
	LD_Notifications.ApplyConfig(LD_Notifications.ReadConfigNet())
end)

concommand.Add("ld_notify_admin", function()
	LD_Notifications.OpenAdmin()
end)

