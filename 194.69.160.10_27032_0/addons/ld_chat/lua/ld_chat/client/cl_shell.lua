-- oink.industries
-- lua source: addons/ld_chat/lua/ld_chat/client/cl_shell.lua
-- LD Chat · HUD shell (dossier aesthetic) · LDUI · .cursor/DESIGN.md
LD_Chat = LD_Chat or {}

local UI = _G.LDUI
if not UI then return end

-- Restore shared/client dependencies when this file is auto-refreshed on its own.
if not isfunction(LD_Chat.GetDepartmentCategory) then
	include("ld_chat/shared/sh_config.lua")
end
if not isfunction(LD_Chat.PurgeDepartmentHistory) then
	include("ld_chat/client/cl_history.lua")
end
if not isfunction(LD_Chat.GetDepartmentCategory) or not isfunction(LD_Chat.PurgeDepartmentHistory) then
	hook.Remove("Think", "LD_Chat_DepartmentChanged")
	ErrorNoHalt("[ld_chat] Department chat dependencies missing. Reconnect to reload the addon.\n")
	return
end

local S = UI.S
local C = UI.C
local NET = LD_Chat.NET
local Mat = UI.Mat

local BOX, HIST
local OPEN = false
local ENTRY, SCROLL, REPLY_BAR, TYPING_LBL, MODE_BTN, TAB_HOST, WELL, GROUP_TOOLS
local POPUP

-- Chat stays hidden while cinematic mode is requested, including in the console (-> boolean).
local function cinematicHidden()
	local cinematic = _G.LD_Cinematic
	return cinematic and cinematic.IsHUDRequestedHidden and cinematic.IsHUDRequestedHidden() or false
end

local PC = {
	adminAccent = Color(180, 130, 220),
	iconIdle   = Color(255, 248, 240, 6),
	iconHover  = Color(255, 248, 240, 18),
	sendIdle   = Color(194, 59, 59, 215),
	sendHover  = Color(194, 59, 59, 245),
	plane      = Color(255, 248, 240, 240),
	modeBg     = Color(255, 248, 240, 8),
	folderIdle = Color(18, 18, 18, 230),
	folderAct  = Color(28, 28, 28, 245),
	folderHov  = Color(24, 24, 24, 240),
	tabLine    = Color(255, 248, 240, 18),
	wellFill   = Color(14, 14, 14, 210),
	createDash = Color(194, 59, 59, 120),
	unreadDot  = Color(194, 59, 59, 230),
	sep        = Color(255, 248, 240, 10),
}

--------------------------------------------------------------------
local function hudBottomInset()
	return S(LD_Chat.Config.HudBottomInset or 168)
end

local function shellSize()
	local prefs = LD_Chat.ClientPrefs or {}
	return S(prefs.ShellW or LD_Chat.Config.ShellW or 540), S(prefs.ShellH or LD_Chat.Config.ShellH or 360)
end

-- Closed HUD: narrower than the interactive shell so the readable strip stays compact
local function hudSize()
	local sw, sh = shellSize()
	local hw = math.min(sw, S(320))
	return hw, sh
end

local function defaultShellPos(w, h)
	local m = S(LD_Chat.Config.ShellMargin or 16)
	-- leave room for the red bevel grip on the left
	local left = m + S(14)
	local top = math.max(m, ScrH() - h - hudBottomInset() - m)
	return left, top
end

-- Closed HUD sits flush left (no shell bevel offset)
local function defaultHudPos(w, h)
	local m = S(6)
	local top = math.max(m, ScrH() - h - hudBottomInset() - m)
	return m, top
end

local function persistShellPos(px, py, fromX, fromY)
	-- ignore micro-moves / accidental capture
	if fromX and fromY then
		if math.abs(px - fromX) < 4 and math.abs(py - fromY) < 4 then
			return
		end
	end
	LD_Chat.ClientPrefs.PosX, LD_Chat.ClientPrefs.PosY = px, py
	LD_Chat.SaveClientPrefs()
end

-- Beveled silhouette (cut TL + BR). No light outlines, no sheen, no rect scrim in cuts.
local SHELL_POLY = {
	{ x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 },
	{ x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 },
}

local function paintShellBlurOnly(pnl)
	-- Same as LDUI.PaintBlur but without the rectangular scrim (avoids square in cut corners)
	local matBlur = (Mat and Mat.blur) or Material("pp/blurscreen")
	local x, y = pnl:LocalToScreen(0, 0)
	local sw, sh = ScrW(), ScrH()
	surface.SetMaterial(matBlur)
	surface.SetDrawColor(255, 255, 255, 255)
	matBlur:SetFloat("$blur", 1.15)
	matBlur:Recompute()
	render.UpdateScreenEffectTexture()
	surface.DrawTexturedRect(-x, -y, sw, sh)
end

local function paintShellChrome(self, pw, ph)
	paintShellBlurOnly(self)

	local bt = S(14)
	local bb = S(10)
	if bt * 2 >= pw or bb * 2 >= ph then
		bt = math.min(bt, math.floor(pw * 0.12))
		bb = math.min(bb, math.floor(ph * 0.08))
	end

	SHELL_POLY[1].x, SHELL_POLY[1].y = bt, 0
	SHELL_POLY[2].x, SHELL_POLY[2].y = pw, 0
	SHELL_POLY[3].x, SHELL_POLY[3].y = pw, ph - bb
	SHELL_POLY[4].x, SHELL_POLY[4].y = pw - bb, ph
	SHELL_POLY[5].x, SHELL_POLY[5].y = 0, ph
	SHELL_POLY[6].x, SHELL_POLY[6].y = 0, bt

	draw.NoTexture()
	surface.SetDrawColor(C.surface.r, C.surface.g, C.surface.b, C.surface.a or 205)
	surface.DrawPoly(SHELL_POLY)

	-- Soft dark edge only (no light contour / no reflet)
	surface.SetDrawColor(0, 0, 0, 100)
	surface.DrawLine(bt, 0, pw - 1, 0)
	surface.DrawLine(pw - 1, 0, pw - 1, ph - bb)
	surface.DrawLine(pw - 1, ph - bb, pw - bb, ph - 1)
	surface.DrawLine(pw - bb, ph - 1, 0, ph - 1)
	surface.DrawLine(0, ph - 1, 0, bt)
	surface.DrawLine(0, bt, bt, 0)

	-- Dept bar + red accent on the TL cut (defines the bevel without a grip)
	surface.SetDrawColor(C.red.r, C.red.g, C.red.b, 255)
	surface.DrawRect(bt, 0, pw - bt, S(3))
	local thick = math.max(2, S(2))
	for t = 0, thick - 1 do
		surface.DrawLine(t, bt, bt, t)
	end
end

local function shellPos(w, h)
	local prefs = LD_Chat.ClientPrefs or {}
	local x, y = prefs.PosX, prefs.PosY
	if not x or not y then
		x, y = defaultShellPos(w, h)
	else
		-- snap back if a bad save left the shell mid-screen
		local defX = defaultShellPos(w, h)
		if x > ScrW() * 0.28 then
			x, y = defaultShellPos(w, h)
			prefs.PosX, prefs.PosY = nil, nil
			if LD_Chat.SaveClientPrefs then LD_Chat.SaveClientPrefs() end
		elseif x < defX - S(40) then
			x = defX
		end
	end
	return math.Clamp(x, 0, ScrW() - S(80)), math.Clamp(y, 0, ScrH() - S(40))
end

function LD_Chat.IsOpen()
	return OPEN and IsValid(BOX)
end

function LD_Chat.GetBoxBounds()
	local pnl = IsValid(BOX) and BOX or HIST
	if IsValid(pnl) then
		local x, y = pnl:GetPos()
		return x, y, pnl:GetWide(), pnl:GetTall()
	end
	local w, h = shellSize()
	local x, y = shellPos(w, h)
	return x, y, w, h
end

local function focusEntry()
	if OPEN and IsValid(ENTRY) then
		ENTRY:SetEditable(true)
		ENTRY:RequestFocus()
	end
end

local function closePopup()
	if IsValid(POPUP) then POPUP:Remove() end
	POPUP = nil
end

local function modeSlotWide(label)
	surface.SetFont("LD.Caption")
	local tw = surface.GetTextSize(label or "Proximite")
	return math.Clamp(tw + S(22), S(48), S(100))
end

local function paintChevronDown(cx, cy, col)
	local hw, hh = S(3.5), S(2.5)
	local poly = {
		{ x = cx - hw, y = cy - hh * 0.35 },
		{ x = cx + hw, y = cy - hh * 0.35 },
		{ x = cx, y = cy + hh },
	}
	draw.NoTexture()
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	surface.DrawPoly(poly)
end

local function syncModeBtn()
	if not IsValid(MODE_BTN) then return end
	local ch = LD_Chat.ActiveChannel or "general"
	local show = (ch == "general" or ch == "global")
	MODE_BTN:SetVisible(show)
	if show then
		MODE_BTN._label = LD_Chat.ModeLabel(LD_Chat.SpeakMode or "hrp")
	end
	if IsValid(BOX) and IsValid(BOX._modeSlot) then
		BOX._modeSlot:SetWide(show and modeSlotWide(MODE_BTN._label) or 0)
		if IsValid(BOX._inputRow) then
			BOX._inputRow:InvalidateLayout(true)
		end
	end
end

local function syncGroupTools()
	if not IsValid(GROUP_TOOLS) then return end
	local rid = LD_Chat.ParseRoomId and LD_Chat.ParseRoomId(LD_Chat.ActiveChannel or "")
	local inGroup = rid ~= nil
	GROUP_TOOLS:SetVisible(inGroup)
	GROUP_TOOLS:SetTall(inGroup and S(28) or 0)
	if not inGroup then return end

	local room = LD_Chat.GetRoom and LD_Chat.GetRoom(rid)
	local isCreator = room and room.creator == LocalPlayer()
	if IsValid(GROUP_TOOLS._kick) then
		GROUP_TOOLS._kick:SetVisible(isCreator == true)
	end
	GROUP_TOOLS._roomId = rid
end

-- LDUI glass popover anchored above a panel
local function openPopover(anchor, title, buildFn, w, h)
	closePopup()
	w, h = S(w or 200), S(h or 180)
	local fr = vgui.Create("EditablePanel")
	POPUP = fr
	fr:SetSize(w, h)
	fr:MakePopup()
	fr:SetKeyboardInputEnabled(true)

	local ax, ay = 0, 0
	if IsValid(anchor) then
		ax, ay = anchor:LocalToScreen(0, 0)
		fr:SetPos(
			math.Clamp(ax, S(8), ScrW() - w - S(8)),
			math.Clamp(ay - h - S(6), S(8), ScrH() - h - S(8))
		)
	else
		fr:Center()
	end

	fr.Paint = function(self, pw, ph)
		UI.PaintBlur(self, 1)
		UI.PaintGlass(self, pw, ph, S(8))
		surface.SetDrawColor(C.red)
		surface.DrawRect(0, 0, pw, S(2))
	end

	local head = vgui.Create("DPanel", fr)
	head:Dock(TOP)
	head:SetTall(S(28))
	head:DockMargin(S(10), S(8), S(8), 0)
	head.Paint = function(_, pw, ph)
		draw.SimpleText(title or "", "LD.Overline", 0, ph * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local close = UI.CloseButton(head, closePopup)
	close:Dock(RIGHT)
	close:SetWide(S(22))
	close:DockMargin(0, S(2), 0, S(2))

	local body = vgui.Create("DPanel", fr)
	body:Dock(FILL)
	body:DockMargin(S(8), S(4), S(8), S(8))
	body.Paint = function() end

	if buildFn then buildFn(body, fr) end
	return fr
end

--------------------------------------------------------------------
-- Draw a dossier folder tab body (single TL bevel cut)
--------------------------------------------------------------------
local FOLDER_POLY = {
	{ x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 },
	{ x = 0, y = 0 }, { x = 0, y = 0 },
}

local function paintFolder(w, h, active, hover, accent)
	local bt = math.min(S(7), math.floor(h * 0.45))
	local fill = active and PC.folderAct or (hover and PC.folderHov or PC.folderIdle)

	FOLDER_POLY[1].x, FOLDER_POLY[1].y = bt, 0
	FOLDER_POLY[2].x, FOLDER_POLY[2].y = w, 0
	FOLDER_POLY[3].x, FOLDER_POLY[3].y = w, h
	FOLDER_POLY[4].x, FOLDER_POLY[4].y = 0, h
	FOLDER_POLY[5].x, FOLDER_POLY[5].y = 0, bt

	draw.NoTexture()
	surface.SetDrawColor(fill.r, fill.g, fill.b, fill.a or 230)
	surface.DrawPoly(FOLDER_POLY)

	-- soft dark contour (no light outline)
	surface.SetDrawColor(0, 0, 0, active and 110 or 80)
	surface.DrawLine(bt, 0, w - 1, 0)
	surface.DrawLine(w - 1, 0, w - 1, h - 1)
	surface.DrawLine(w - 1, h - 1, 0, h - 1)
	surface.DrawLine(0, h - 1, 0, bt)
	surface.DrawLine(0, bt, bt, 0)

	-- red accent on the unique bevel when active
	if active then
		local ac = accent or C.red
		surface.SetDrawColor(ac.r, ac.g, ac.b, 255)
		surface.DrawLine(0, bt, bt, 0)
		surface.DrawRect(bt, 0, w - bt, S(2))
		surface.SetDrawColor(PC.folderAct)
		surface.DrawRect(1, h - 1, w - 2, 2)
		surface.SetDrawColor(ac.r, ac.g, ac.b, 220)
		surface.DrawRect(S(6), h - S(2), w - S(12), S(2))
	end
end

local function paintFolderGlyph(x, y, active, accent)
	local aw = S(11)
	local ah = S(8)
	surface.SetDrawColor(active and (accent or C.red) or C.dim)
	-- tab ear
	surface.DrawRect(x, y, S(6), S(3))
	-- body
	surface.DrawOutlinedRect(x, y + S(2), aw, ah, 1)
	if active then
		surface.SetDrawColor((accent or C.red).r, (accent or C.red).g, (accent or C.red).b, 40)
		surface.DrawRect(x + 1, y + S(3), aw - 2, ah - 2)
	end
end

--------------------------------------------------------------------
local function iconBtn(parent, kind, onClick)
	local btn = vgui.Create("DButton", parent)
	btn:SetText("")
	btn:SetCursor("hand")
	btn._kind = kind
	btn._hover = 0
	btn.Think = function(self)
		self._hover = Lerp(FrameTime() * 14, self._hover, self:IsHovered() and 1 or 0)
	end
	btn.Paint = function(self, w, h)
		local hv = self._hover
		if self._kind == "send" then
			draw.RoundedBox(S(4), 0, 0, w, h, hv > 0.5 and PC.sendHover or PC.sendIdle)
			draw.SimpleText(">", "LD.Subhead", w * 0.5, h * 0.5, PC.plane, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		else
			draw.RoundedBox(S(4), 0, 0, w, h, hv > 0.5 and PC.iconHover or PC.iconIdle)
			surface.SetDrawColor(C.border)
			surface.DrawOutlinedRect(0, 0, w, h, 1)
			local cx, cy = w * 0.5, h * 0.5
			if self._kind == "close" then
				local p = S(8)
				surface.SetDrawColor(C.muted.r, C.muted.g, C.muted.b, math.floor(160 + hv * 80))
				surface.DrawLine(p, p, w - p, h - p)
				surface.DrawLine(w - p, p, p, h - p)
			elseif self._kind == "gear" then
				draw.SimpleText("CFG", "LD.Overline", cx, cy, hv > 0.5 and C.text or C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			elseif self._kind == "emoji" then
				draw.SimpleText(":)", "LD.Small", cx, cy, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
		return true
	end
	btn.DoClick = function()
		surface.PlaySound("ui/buttonclick.wav")
		if onClick then onClick() end
	end
	return btn
end

-- Folder tab (channels + groups)
local function folderTab(parent, opts)
	local btn = vgui.Create("DButton", parent)
	btn:SetText("")
	btn:SetCursor("hand")
	btn._label = opts.label or ""
	btn._active = opts.active and true or false
	btn._accent = opts.accent or C.red
	btn._dashed = opts.dashed and true or false
	btn._unread = opts.unread or 0
	btn._hover = 0
	btn._kind = opts.kind or "channel"

	btn.Think = function(self)
		self._hover = Lerp(FrameTime() * 14, self._hover, self:IsHovered() and 1 or 0)
	end

	btn.Paint = function(self, w, h)
		if self._dashed then
			-- ghost "create" folder with same single TL bevel
			local bt = math.min(S(7), math.floor(h * 0.45))
			local fill = self._hover > 0.5 and C.redSoft or C.void
			FOLDER_POLY[1].x, FOLDER_POLY[1].y = bt, 0
			FOLDER_POLY[2].x, FOLDER_POLY[2].y = w, 0
			FOLDER_POLY[3].x, FOLDER_POLY[3].y = w, h
			FOLDER_POLY[4].x, FOLDER_POLY[4].y = 0, h
			FOLDER_POLY[5].x, FOLDER_POLY[5].y = 0, bt
			draw.NoTexture()
			surface.SetDrawColor(fill.r, fill.g, fill.b, fill.a or 40)
			surface.DrawPoly(FOLDER_POLY)
			surface.SetDrawColor(PC.createDash)
			local step = S(4)
			for i = bt, w, step * 2 do surface.DrawRect(i, 0, step, 1) end
			for i = 0, w, step * 2 do surface.DrawRect(i, h - 1, step, 1) end
			for i = bt, h, step * 2 do surface.DrawRect(0, i, 1, step) end
			for i = 0, h, step * 2 do surface.DrawRect(w - 1, i, 1, step) end
			-- dashed bevel edge
			surface.DrawLine(0, bt, bt, 0)
		else
			paintFolder(w, h, self._active, self._hover > 0.4, self._accent)
		end

		local gx = S(8)
		paintFolderGlyph(gx, h * 0.5 - S(5), self._active or self._dashed, self._accent)

		local fg = self._active and C.text or C.muted
		if self._dashed then fg = C.red end
		local label = self._label
		if self._unread > 0 then
			label = label .. " · " .. self._unread
		end
		draw.SimpleText(label, "LD.Caption", gx + S(16), h * 0.5, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if self._unread > 0 and not self._active then
			surface.SetDrawColor(PC.unreadDot)
			surface.DrawRect(w - S(8), S(6), S(4), S(4))
		end
		return true
	end

	btn.DoClick = function()
		surface.PlaySound("ui/buttonclick.wav")
		if opts.onClick then opts.onClick() end
	end
	if opts.onRight then
		btn.DoRightClick = opts.onRight
	end

	surface.SetFont("LD.Caption")
	local tw = surface.GetTextSize(opts.label or "")
	if (opts.unread or 0) > 0 then
		tw = tw + surface.GetTextSize(" · " .. opts.unread)
	end
	btn:SetWide(math.max(S(72), tw + S(36)))
	return btn
end

--------------------------------------------------------------------
local function destroyInteractive()
	closePopup()
	if IsValid(BOX) then
		if IsValid(BOX._ldDragGrip) then BOX._ldDragGrip:Remove() end
		if IsValid(ENTRY) then ENTRY:KillFocus() end
		BOX:SetMouseInputEnabled(false)
		BOX:SetKeyboardInputEnabled(false)
		BOX:Remove()
	end
	BOX, ENTRY, SCROLL, REPLY_BAR, TYPING_LBL, MODE_BTN, TAB_HOST, WELL, GROUP_TOOLS = nil, nil, nil, nil, nil, nil, nil, nil, nil
	-- Do NOT clear OPEN here: buildInteractive() calls destroy first; CloseChat owns the flag.
	gui.EnableScreenClicker(false)
end

local function rebuildHistoryInto(scroll, channel, noFade, instantScroll)
	if IsValid(scroll) then
		LD_Chat.RebuildHistoryPanel(scroll, channel or LD_Chat.ActiveChannel or "general", {
			noFade = noFade and true or false,
			instantScroll = instantScroll and true or false,
		})
	end
end

local function ensureHistoryHUD()
	if IsValid(HIST) then return HIST end
	local w, h = hudSize()
	local x, y = defaultHudPos(w, h)
	local fr = vgui.Create("EditablePanel")
	HIST = fr
	fr:ParentToHUD()
	fr:SetSize(w, h)
	fr:SetPos(x, y)
	fr:SetMouseInputEnabled(false)
	fr:SetKeyboardInputEnabled(false)
	fr.Paint = function() end

	local typing = vgui.Create("DPanel", fr)
	fr._typing = typing
	typing:Dock(BOTTOM)
	typing:SetTall(0)
	typing._text = ""
	typing._pulse = 0
	typing.Paint = function(self, pw, ph)
		if self._text == "" or ph < 2 then return end
		local a = math.floor(160 + math.sin(self._pulse) * 40)
		draw.SimpleText(self._text, "LD.Caption", S(8), ph * 0.5, Color(C.muted.r, C.muted.g, C.muted.b, a), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local scroll = vgui.Create("DScrollPanel", fr)
	fr._scroll = scroll
	scroll:Dock(FILL)
	scroll:DockMargin(S(8), S(6), S(8), S(2))
	scroll:SetMouseInputEnabled(false)
	scroll:SetKeyboardInputEnabled(false)
	UI.StyleScroll(scroll)
	LD_Chat.KeepHistoryAtBottom(scroll)
	-- hide scrollbar chrome on HUD-only view
	local bar = scroll:GetVBar()
	if IsValid(bar) then
		bar:SetWide(0)
		bar:SetVisible(false)
	end

	fr.Think = function(self)
		if OPEN or cinematicHidden() then
			if self:IsVisible() then self:SetVisible(false) end
			return
		end
		if not self:IsVisible() then return end
		local label = ""
		if LD_Chat.GetTypingLabel then
			label = LD_Chat.GetTypingLabel("general") or ""
		end
		if IsValid(self._typing) then
			self._typing._text = label
			self._typing._pulse = (self._typing._pulse or 0) + FrameTime() * 4
			self._typing:SetTall(label ~= "" and S(16) or 0)
		end
	end
	fr.Paint = function()
		if OPEN then return end
	end

	rebuildHistoryInto(scroll, "general")
	return fr
end

local function hideHistoryHUD()
	if IsValid(HIST) then
		HIST:SetVisible(false)
		HIST:SetMouseInputEnabled(false)
		HIST:SetKeyboardInputEnabled(false)
	end
end

local function showHistoryHUD()
	-- Never show background HUD while the interactive shell is open
	if OPEN or cinematicHidden() then
		hideHistoryHUD()
		return
	end
	ensureHistoryHUD()
	if not IsValid(HIST) then return end
	local w, h = hudSize()
	HIST:SetSize(w, h)
	HIST:SetVisible(true)
	HIST:SetMouseInputEnabled(false)
	HIST:SetKeyboardInputEnabled(false)
	-- Always pin closed chat to the left edge (ignore shell drag pos)
	HIST:SetPos(defaultHudPos(w, h))
	rebuildHistoryInto(HIST._scroll, "general")
	timer.Simple(0, function()
		if not IsValid(HIST) or not IsValid(HIST._scroll) then return end
		if OPEN then
			hideHistoryHUD()
			return
		end
	end)
end

--------------------------------------------------------------------
local function selectChannel(ch)
	closePopup()
	LD_Chat.SetActiveChannel(ch)
	syncModeBtn()
	syncGroupTools()
	if IsValid(SCROLL) then rebuildHistoryInto(SCROLL, LD_Chat.ActiveChannel, true) end
	if IsValid(TAB_HOST) then LD_Chat._RebuildTabs() end
end

local function clearTabHost()
	if not IsValid(TAB_HOST) then return end
	if istable(TAB_HOST.Panels) then
		for _, pnl in ipairs(TAB_HOST.Panels) do
			if IsValid(pnl) then pnl:Remove() end
		end
		TAB_HOST.Panels = {}
	end
	TAB_HOST.OffsetX = 0
end

local function addTabPanel(pnl)
	pnl:SetTall(math.max(TAB_HOST:GetTall(), S(28)))
	TAB_HOST:AddPanel(pnl)
	return pnl
end

function LD_Chat._RebuildTabs()
	if not IsValid(TAB_HOST) then return end
	clearTabHost()

	local active = LD_Chat.ActiveChannel or "general"
	local entries = {
		{ label = "Général", channel = "general", accent = C.red },
	}

	local cat = LD_Chat.GetDepartmentCategory(LocalPlayer())
	if cat then
		entries[#entries + 1] = {
			label = UI.Truncate(cat, "LD.Caption", S(90)),
			channel = "dept",
			accent = C.dept and C.dept.secu or C.info,
		}
	end

	if LD_Chat.CanUseAdminChat(LocalPlayer()) then
		entries[#entries + 1] = { label = "Admin", channel = "admin", accent = PC.adminAccent }
	end

	local activePanel

	for _, e in ipairs(entries) do
		local isActive = (active == e.channel)
			or (e.channel == "general" and (active == "global" or active == ""))
		local tab = folderTab(TAB_HOST, {
			label = e.label,
			active = isActive,
			accent = e.accent,
			onClick = function() selectChannel(e.channel) end,
		})
		addTabPanel(tab)
		if isActive then activePanel = tab end
	end

	-- thin separator before group folders
	local sep = vgui.Create("DPanel", TAB_HOST)
	sep:SetWide(S(8))
	sep.Paint = function(_, w, hh)
		surface.SetDrawColor(PC.sep)
		surface.DrawRect(math.floor(w * 0.5), S(6), 1, hh - S(12))
	end
	addTabPanel(sep)

	for id, room in SortedPairs(LD_Chat.Rooms or {}) do
		local ch = LD_Chat.RoomChannel(id)
		local label = room.label or ("Groupe " .. id)
		label = UI.Truncate(label, "LD.Caption", S(100))
		local accent = (LD_Chat.GetRoomAccent and LD_Chat.GetRoomAccent(id)) or C.gold
		local tab = folderTab(TAB_HOST, {
			label = label,
			active = (active == ch),
			accent = accent,
			unread = room.unread or 0,
			kind = "group",
			onClick = function() selectChannel(ch) end,
		})
		addTabPanel(tab)
		if active == ch then activePanel = tab end
	end

	-- Create group folder (dashed)
	local create = folderTab(TAB_HOST, {
		label = "Creer groupe",
		dashed = true,
		accent = C.red,
		onClick = function() LD_Chat.CreatePM() end,
	})
	addTabPanel(create)

	TAB_HOST:InvalidateLayout(true)

	-- Keep the active folder in view when the rail overflows
	if IsValid(activePanel) and TAB_HOST.ScrollToChild then
		timer.Simple(0, function()
			if IsValid(TAB_HOST) and IsValid(activePanel) then
				TAB_HOST:ScrollToChild(activePanel)
			end
		end)
	elseif IsValid(activePanel) then
		timer.Simple(0, function()
			if not IsValid(TAB_HOST) or not IsValid(activePanel) then return end
			local ax = activePanel:GetPos()
			local aw = activePanel:GetWide()
			local vw = TAB_HOST:GetWide()
			local off = TAB_HOST.OffsetX or 0
			if ax < off then
				TAB_HOST.OffsetX = math.max(ax - S(8), 0)
			elseif ax + aw > off + vw then
				TAB_HOST.OffsetX = math.max(ax + aw - vw + S(8), 0)
			end
			TAB_HOST:InvalidateLayout(true)
		end)
	end
end

-- keep alias for rooms hook
function LD_Chat._RebuildGroups()
	LD_Chat._RebuildTabs()
end

local function updateReplyBar()
	if not IsValid(REPLY_BAR) then return end
	local msg = LD_Chat.ReplyTarget
	REPLY_BAR:SetVisible(msg ~= nil)
	if msg then
		REPLY_BAR._text = (msg.authorName or "?") .. ": " .. string.sub(msg.text or "", 1, 64)
	end
end

local function maxChars()
	return LD_Chat.GetMaxMessageLength and LD_Chat.GetMaxMessageLength() or 160
end

local FOOTER_BASE = 40
local INPUT_BTN_H = 28 -- match mode / send button height

local function inputMaxLines()
	local lp = LocalPlayer()
	if LD_Chat.CanBypassLineLimit and LD_Chat.CanBypassLineLimit(lp) then
		return 12 -- UI cap only; SA bypasses the spam line limit
	end
	return LD_Chat.GetMaxMessageLines and LD_Chat.GetMaxMessageLines() or 4
end

local function updateInputHeight()
	if not IsValid(BOX) or not IsValid(BOX._footer) or not IsValid(ENTRY) then return end
	local footer = BOX._footer
	local row = BOX._inputRow
	if not IsValid(row) then return end

	surface.SetFont("LD.Body")
	local lineH = select(2, surface.GetTextSize("Ay")) + 2
	local wrapW = math.max(40, ENTRY:GetWide() - S(4))
	if wrapW < 40 then wrapW = S(220) end

	local text = ENTRY:GetValue() or ""
	local bodyH = lineH
	if text ~= "" and LD_Chat.MeasureSegments then
		bodyH = LD_Chat.MeasureSegments({ { type = "text", text = text } }, wrapW, "LD.Body")
	end
	local lines = math.Clamp(math.ceil(bodyH / math.max(1, lineH)), 1, inputMaxLines())
	-- Single line stays flush with side buttons; grow only when multiline
	local inputH = (lines <= 1) and S(INPUT_BTN_H) or math.min(S(INPUT_BTN_H) + (lines - 1) * lineH, S(INPUT_BTN_H) + (inputMaxLines() - 1) * lineH)

	row:SetTall(inputH)

	local replyH = (IsValid(REPLY_BAR) and REPLY_BAR:IsVisible()) and REPLY_BAR:GetTall() or 0
	local typingH = IsValid(TYPING_LBL) and TYPING_LBL:GetTall() or 0
	local rowMargin = S(8) -- top+bottom dock margins of the input row
	footer:SetTall(math.max(S(FOOTER_BASE), replyH + typingH + inputH + rowMargin))
	footer:InvalidateLayout(true)
	if IsValid(BOX) then BOX:InvalidateLayout(true) end
end

local function updateCharCount()
	if not IsValid(TYPING_LBL) then return end
	local maxn = maxChars()
	local n = 0
	if IsValid(ENTRY) then
		n = #(ENTRY:GetValue() or "")
	end
	TYPING_LBL._charCount = n
	TYPING_LBL._charMax = maxn
	local typing = TYPING_LBL._text ~= ""
	local showCounter = n > 0 or typing
	TYPING_LBL:SetTall(showCounter and S(12) or 0)
	updateInputHeight()
end

local function updateTyping()
	if not IsValid(TYPING_LBL) then return end
	TYPING_LBL._text = LD_Chat.GetTypingLabel(LD_Chat.ActiveChannel or "general") or ""
	updateCharCount()
end

local function sendCurrent()
	if not IsValid(ENTRY) then return end
	local text = string.Trim(ENTRY:GetValue() or "")
	if text == "" then return end
	local maxn = maxChars()
	if #text > maxn then
		text = string.sub(text, 1, maxn)
		ENTRY:SetText(text)
		ENTRY:SetCaretPos(#text)
		if UI.Toast then UI.Toast("Message trop long (" .. maxn .. " car.)", "warn", 2) end
	end
	-- Never let engine FinishChat close us around a send
	LD_Chat._suppressFinish = true
	LD_Chat.SendChat(text, "chat")
	ENTRY:SetText("")
	ENTRY:SetCaretPos(0)
	updateCharCount()
	-- Hard refresh after send (hook alone was unreliable)
	if IsValid(SCROLL) and LD_Chat.RefreshOpenHistory then
		LD_Chat.RefreshOpenHistory(true)
	end
	timer.Simple(0, focusEntry)
	timer.Simple(0.25, function()
		LD_Chat._suppressFinish = false
	end)
end

local function openModeMenu()
	local cur = LD_Chat.SpeakMode or "hrp"
	local modes = LD_Chat.Config.Modes or {}
	local popH = math.min(40 + (#modes * 38) + 16, 280)
	openPopover(MODE_BTN, "MODE DE PAROLE", function(body)
		local scroll = vgui.Create("DScrollPanel", body)
		scroll:Dock(FILL)
		UI.StyleScroll(scroll)

		for _, m in ipairs(modes) do
			local selected = (m.id == cur)
			local row = UI.ListRow(scroll, m.label, selected and "Actif" or "", function()
				LD_Chat.SetSpeakMode(m.id)
				syncModeBtn()
				closePopup()
			end)
			row:Dock(TOP)
			row:SetTall(S(36))
			row:DockMargin(0, 0, 0, S(2))
			row._selected = selected
		end
	end, 200, popH)
end

local function openInvitePopover(roomId, anchor)
	openPopover(anchor or GROUP_TOOLS, "INVITER", function(body)
		local scroll = vgui.Create("DScrollPanel", body)
		scroll:Dock(FILL)
		UI.StyleScroll(scroll)

		local n = 0
		for _, ply in ipairs(player.GetHumans()) do
			if ply ~= LocalPlayer() then
				n = n + 1
				local row = UI.ListRow(scroll, ply:Nick(), "Inviter dans le groupe", function()
					LD_Chat.InviteToPM(roomId, ply)
					if UI.Toast then UI.Toast("Invitation envoyee", "ok", 2) end
					closePopup()
				end)
				row:Dock(TOP)
				row:SetTall(S(40))
				row:DockMargin(0, 0, 0, S(2))
			end
		end
		if n == 0 then
			local empty = vgui.Create("DPanel", scroll)
			empty:Dock(TOP)
			empty:SetTall(S(40))
			empty.Paint = function(_, w, h)
				draw.SimpleText("Aucun joueur disponible", "LD.Caption", w * 0.5, h * 0.5, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end, 240, 220)
end

local function openKickPopover(roomId, anchor)
	local room = LD_Chat.GetRoom(roomId)
	if not room then return end
	openPopover(anchor or GROUP_TOOLS, "EXPULSER", function(body)
		local scroll = vgui.Create("DScrollPanel", body)
		scroll:Dock(FILL)
		UI.StyleScroll(scroll)

		local n = 0
		for _, ply in ipairs(room.players or {}) do
			if IsValid(ply) and ply ~= LocalPlayer() then
				n = n + 1
				local row = UI.ListRow(scroll, ply:Nick(), "Retirer du groupe", function()
					LD_Chat.KickFromPM(roomId, ply)
					closePopup()
					syncGroupTools()
				end)
				row:Dock(TOP)
				row:SetTall(S(40))
				row:DockMargin(0, 0, 0, S(2))
			end
		end
		if n == 0 then
			local empty = vgui.Create("DPanel", scroll)
			empty:Dock(TOP)
			empty:SetTall(S(40))
			empty.Paint = function(_, w, h)
				draw.SimpleText("Personne a expulser", "LD.Caption", w * 0.5, h * 0.5, C.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end
	end, 240, 200)
end

local function openRenamePopover(roomId, anchor)
	local room = LD_Chat.GetRoom(roomId)
	local cur = room and room.label or ("Groupe #" .. tostring(roomId))
	openPopover(anchor or GROUP_TOOLS, "RENOMMER LE GROUPE", function(body)
		local wrap = UI.Input(body, "Nom du groupe…")
		wrap:Dock(TOP)
		wrap:SetTall(S(36))
		wrap:DockMargin(0, S(4), 0, S(8))
		if IsValid(wrap.Entry) then
			wrap.Entry:SetText(cur)
			wrap.Entry:SetCaretPos(#cur)
			timer.Simple(0, function()
				if IsValid(wrap.Entry) then wrap.Entry:RequestFocus() end
			end)
		end

		local apply = UI.Button(body, "VALIDER", "primary", function()
			local name = IsValid(wrap.Entry) and string.Trim(wrap.Entry:GetValue() or "") or ""
			if name == "" then
				if UI.Toast then UI.Toast("Nom invalide", "warn", 2) end
				return
			end
			LD_Chat.RenamePM(roomId, name)
			closePopup()
		end)
		apply:Dock(BOTTOM)
		apply:SetTall(S(34))

		if IsValid(wrap.Entry) then
			wrap.Entry.OnEnter = function()
				apply:DoClick()
			end
		end
	end, 260, 150)
end

local function openColorPopover(roomId, anchor)
	local cur = (LD_Chat.GetRoomAccent and LD_Chat.GetRoomAccent(roomId)) or C.gold
	openPopover(anchor or GROUP_TOOLS, "COULEUR DU GROUPE", function(body)
		local preview = vgui.Create("DPanel", body)
		preview:Dock(TOP)
		preview:SetTall(S(28))
		preview:DockMargin(0, S(2), 0, S(8))
		preview._col = Color(cur.r, cur.g, cur.b)
		preview.Paint = function(self, w, h)
			draw.RoundedBox(S(4), 0, 0, w, h, C.void)
			surface.SetDrawColor(self._col.r, self._col.g, self._col.b, 255)
			surface.DrawRect(S(4), S(4), S(20), h - S(8))
			draw.SimpleText(
				string.format("%d %d %d", self._col.r, self._col.g, self._col.b),
				"LD.Caption",
				S(32),
				h * 0.5,
				C.muted,
				TEXT_ALIGN_LEFT,
				TEXT_ALIGN_CENTER
			)
			surface.SetDrawColor(C.border)
			surface.DrawOutlinedRect(0, 0, w, h, 1)
		end

		local grid = vgui.Create("DIconLayout", body)
		grid:Dock(FILL)
		grid:SetSpaceX(S(4))
		grid:SetSpaceY(S(4))

		local function pick(col)
			preview._col = Color(col.r, col.g, col.b)
			if LD_Chat.SetPMColor then
				LD_Chat.SetPMColor(roomId, col.r, col.g, col.b)
			end
			if LD_Chat._RebuildTabs then LD_Chat._RebuildTabs() end
			closePopup()
		end

		for _, col in ipairs(LD_Chat.RoomPalette or {}) do
			local sw = vgui.Create("DButton", grid)
			sw:SetSize(S(28), S(28))
			sw:SetText("")
			sw._col = col
			sw.Paint = function(self, w, h)
				draw.RoundedBox(S(4), 0, 0, w, h, self._col)
				local sel = preview._col.r == self._col.r
					and preview._col.g == self._col.g
					and preview._col.b == self._col.b
				surface.SetDrawColor(sel and C.text or C.border)
				surface.DrawOutlinedRect(0, 0, w, h, sel and 2 or 1)
				return true
			end
			sw.DoClick = function(self)
				surface.PlaySound("ui/buttonclick.wav")
				pick(self._col)
			end
		end
	end, 240, 200)
end

-- Expose for cl_rooms auto-invite after create
function LD_Chat.OpenInvitePopover(roomId, anchor)
	openInvitePopover(roomId, anchor)
end

--------------------------------------------------------------------
local function buildInteractive()
	destroyInteractive()
	UI.CreateFonts()

	local w, h = shellSize()
	local x, y = shellPos(w, h)
	local fr = vgui.Create("EditablePanel")
	BOX = fr
	fr:SetSize(w, h)
	fr:SetPos(x, y)

	fr.Paint = paintShellChrome

	-- TITLE ROW — drag here (no external red grip)
	local titleRow = vgui.Create("DPanel", fr)
	titleRow:Dock(TOP)
	titleRow:SetTall(S(36))
	titleRow:DockMargin(S(16), S(12), S(12), 0)
	titleRow.Paint = function(_, pw, ph)
		draw.SimpleText("CLEARANCE // COMMS", "LD.Overline", S(4), ph * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
	titleRow:SetCursor("sizeall")
	titleRow:SetTooltip("Glisser pour deplacer")

	local actions = vgui.Create("DPanel", titleRow)
	actions:Dock(RIGHT)
	local showCfg = LD_Chat.CanManage(LocalPlayer())
	actions:SetWide(showCfg and S(64) or S(32))
	actions.Paint = function() end
	actions.OnMousePressed = function() end

	local btnGear
	if showCfg then
		btnGear = iconBtn(actions, "gear", function() LD_Chat.OpenSettings() end)
		btnGear:SetWide(S(28))
		btnGear:SetZPos(10)
	end

	-- Croix toujours a droite de CFG (layout manuel)
	local btnClose = UI.CloseButton(actions, function()
		LD_Chat.CloseChat()
	end)
	btnClose:SetWide(S(28))
	btnClose:SetZPos(11)

	actions.PerformLayout = function(self, w, h)
		local side = S(28)
		local y = math.floor((h - side) * 0.5)
		local x = w - side - S(2)
		btnClose:SetPos(x, y)
		btnClose:SetSize(side, side)
		if IsValid(btnGear) then
			x = x - side - S(4)
			btnGear:SetPos(x, y)
			btnGear:SetSize(side, side)
		end
	end

	-- FOLDER RAIL (channels + groups)
	local rail = vgui.Create("DPanel", fr)
	rail:Dock(TOP)
	rail:SetTall(S(30))
	rail:DockMargin(S(10), S(4), S(10), 0)
	rail.Paint = function(_, pw, ph)
		-- shelf line under tabs
		surface.SetDrawColor(PC.sep)
		surface.DrawRect(0, ph - 1, pw, 1)
	end

	TAB_HOST = vgui.Create("DHorizontalScroller", rail)
	TAB_HOST:Dock(FILL)
	TAB_HOST:SetOverlap(-S(3))
	TAB_HOST.Paint = function() end
	-- Visible scroll chevrons when the folder rail overflows
	local function paintRailArrow(self, w, h, dir)
		local disabled = self:GetDisabled()
		local hv = (not disabled and self:IsHovered()) and 1 or 0
		local y, bh = S(1), h - S(2)

		if disabled then
			draw.RoundedBox(S(3), 0, y, w, bh, C.void)
			surface.SetDrawColor(C.border.r, C.border.g, C.border.b, 40)
			surface.DrawOutlinedRect(0, y, w, bh, 1)
		else
			draw.RoundedBox(S(3), 0, y, w, bh, hv > 0 and PC.sendHover or PC.sendIdle)
			surface.SetDrawColor(hv > 0 and C.borderHover or C.border)
			surface.DrawOutlinedRect(0, y, w, bh, 1)
		end

		local cx, cy = w * 0.5, h * 0.5
		local hw, hh = S(4), S(5.5)
		local poly
		if dir < 0 then
			poly = {
				{ x = cx + hw * 0.45, y = cy - hh },
				{ x = cx + hw * 0.45, y = cy + hh },
				{ x = cx - hw, y = cy },
			}
		else
			poly = {
				{ x = cx - hw * 0.45, y = cy - hh },
				{ x = cx - hw * 0.45, y = cy + hh },
				{ x = cx + hw, y = cy },
			}
		end
		draw.NoTexture()
		if disabled then
			surface.SetDrawColor(C.dim.r, C.dim.g, C.dim.b, 70)
		else
			surface.SetDrawColor(PC.plane.r, PC.plane.g, PC.plane.b, 245)
		end
		surface.DrawPoly(poly)
		return true
	end
	if IsValid(TAB_HOST.btnLeft) then
		TAB_HOST.btnLeft:SetWide(S(18))
		TAB_HOST.btnLeft.Paint = function(self, w, h) return paintRailArrow(self, w, h, -1) end
	end
	if IsValid(TAB_HOST.btnRight) then
		TAB_HOST.btnRight:SetWide(S(18))
		TAB_HOST.btnRight.Paint = function(self, w, h) return paintRailArrow(self, w, h, 1) end
	end
	-- Mouse wheel over the rail scrolls folders
	rail.OnMouseWheeled = function(_, delta)
		if not IsValid(TAB_HOST) then return end
		TAB_HOST.OffsetX = math.max((TAB_HOST.OffsetX or 0) - delta * S(40), 0)
		TAB_HOST:InvalidateLayout(true)
		return true
	end

	-- GROUP TOOLBAR (leave / invite / kick) — only when inside a PM group
	GROUP_TOOLS = vgui.Create("DPanel", fr)
	GROUP_TOOLS:Dock(TOP)
	GROUP_TOOLS:SetTall(0)
	GROUP_TOOLS:SetVisible(false)
	GROUP_TOOLS:DockMargin(S(10), S(4), S(10), 0)
	GROUP_TOOLS.Paint = function(self, pw, ph)
		if ph < 2 then return end
		draw.RoundedBox(S(4), 0, 0, pw, ph, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, pw, ph, 1)
		local accent = C.gold
		if self._roomId and LD_Chat.GetRoomAccent then
			accent = LD_Chat.GetRoomAccent(self._roomId) or accent
		end
		surface.SetDrawColor(accent.r, accent.g, accent.b, 255)
		surface.DrawRect(S(8), S(8), S(10), ph - S(16))
		draw.SimpleText("GROUPE", "LD.Overline", S(26), ph * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end

	local leaveBtn = UI.CloseButton(GROUP_TOOLS, function()
		local rid = GROUP_TOOLS._roomId
		if not rid then return end
		LD_Chat.LeavePM(rid)
		closePopup()
	end)
	leaveBtn:Dock(RIGHT)
	leaveBtn:SetWide(S(22))
	leaveBtn:DockMargin(S(2), S(3), S(4), S(3))
	leaveBtn:SetTooltip("Quitter le groupe")
	GROUP_TOOLS._leave = leaveBtn

	local kickBtn = UI.GhostButton(GROUP_TOOLS, "EXPULSER", function()
		local rid = GROUP_TOOLS._roomId
		if rid then openKickPopover(rid, GROUP_TOOLS) end
	end)
	kickBtn:Dock(RIGHT)
	kickBtn:SetWide(S(78))
	kickBtn:DockMargin(S(2), S(3), 0, S(3))
	kickBtn:SetVisible(false)
	GROUP_TOOLS._kick = kickBtn

	local inviteBtn = UI.GhostButton(GROUP_TOOLS, "INVITER", function()
		local rid = GROUP_TOOLS._roomId
		if rid then openInvitePopover(rid, GROUP_TOOLS) end
	end)
	inviteBtn:Dock(RIGHT)
	inviteBtn:SetWide(S(72))
	inviteBtn:DockMargin(S(2), S(3), 0, S(3))
	GROUP_TOOLS._invite = inviteBtn

	local renameBtn = UI.GhostButton(GROUP_TOOLS, "RENOMMER", function()
		local rid = GROUP_TOOLS._roomId
		if rid then openRenamePopover(rid, GROUP_TOOLS) end
	end)
	renameBtn:Dock(RIGHT)
	renameBtn:SetWide(S(84))
	renameBtn:DockMargin(S(2), S(3), 0, S(3))
	GROUP_TOOLS._rename = renameBtn

	local colorBtn = UI.GhostButton(GROUP_TOOLS, "COULEUR", function()
		local rid = GROUP_TOOLS._roomId
		if rid then openColorPopover(rid, GROUP_TOOLS) end
	end)
	colorBtn:Dock(RIGHT)
	colorBtn:SetWide(S(78))
	colorBtn:DockMargin(S(2), S(3), 0, S(3))
	GROUP_TOOLS._color = colorBtn

	-- MESSAGE WELL
	WELL = vgui.Create("DPanel", fr)
	WELL:Dock(FILL)
	WELL:DockMargin(S(6), 0, S(6), S(4))
	WELL.Paint = function(self, pw, ph)
		draw.RoundedBoxEx(S(6), 0, 0, pw, ph, PC.wellFill, false, false, true, true)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, pw, ph, 1)
		-- hide top border under active tab feel
		surface.SetDrawColor(PC.wellFill)
		surface.DrawRect(1, 0, pw - 2, 1)
	end

	SCROLL = vgui.Create("DScrollPanel", WELL)
	SCROLL:Dock(FILL)
	SCROLL:DockMargin(S(4), S(4), S(4), S(4))
	SCROLL:SetKeyboardInputEnabled(false)
	UI.StyleScroll(SCROLL)
	LD_Chat.KeepHistoryAtBottom(SCROLL)

	-- FOOTER (grows upward when the input becomes multiline)
	local footer = vgui.Create("DPanel", fr)
	fr._footer = footer
	footer:Dock(BOTTOM)
	footer:SetTall(S(FOOTER_BASE))
	footer:DockMargin(S(8), 0, S(8), S(8))
	footer.Paint = function(_, pw, ph)
		draw.RoundedBox(S(6), 0, 0, pw, ph, C.inset)
		surface.SetDrawColor(C.border)
		surface.DrawOutlinedRect(0, 0, pw, ph, 1)
	end

	REPLY_BAR = vgui.Create("DButton", footer)
	REPLY_BAR:Dock(TOP)
	REPLY_BAR:SetTall(S(0))
	REPLY_BAR:SetText("")
	REPLY_BAR:SetVisible(false)
	REPLY_BAR._text = ""
	REPLY_BAR.Paint = function(self, pw, ph)
		if ph < 2 then return true end
		surface.SetDrawColor(C.red)
		surface.DrawRect(S(8), S(4), S(2), ph - S(6))
		draw.SimpleText(UI.Truncate(self._text or "", "LD.Caption", pw - S(36)), "LD.Caption", S(16), ph * 0.5, C.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText("x", "LD.Caption", pw - S(12), ph * 0.5, C.dim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return true
	end
	REPLY_BAR.DoClick = function() LD_Chat.ClearReply() end
	-- show/hide by tall
	local _oldUpdateReply = updateReplyBar
	updateReplyBar = function()
		if not IsValid(REPLY_BAR) then return end
		local msg = LD_Chat.ReplyTarget
		REPLY_BAR:SetVisible(msg ~= nil)
		REPLY_BAR:SetTall(msg and S(16) or 0)
		if msg then
			REPLY_BAR._text = (msg.authorName or "?") .. ": " .. string.sub(msg.text or "", 1, 64)
		end
		updateInputHeight()
	end

	TYPING_LBL = vgui.Create("DPanel", footer)
	TYPING_LBL:Dock(TOP)
	TYPING_LBL:SetTall(S(0))
	TYPING_LBL._text = ""
	TYPING_LBL._charCount = 0
	TYPING_LBL._charMax = 160
	TYPING_LBL.Paint = function(self, pw, ph)
		if ph < 2 then return end
		if self._text ~= "" then
			draw.SimpleText(self._text, "LD.Caption", S(10), ph * 0.5, C.dim, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		local n, maxn = self._charCount or 0, self._charMax or 160
		if n > 0 or self._text ~= "" then
			local col = n >= maxn and C.err or (n >= maxn * 0.85 and C.warn or C.dim)
			draw.SimpleText(n .. "/" .. maxn, "LD.Caption", pw - S(10), ph * 0.5, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	local row = vgui.Create("DPanel", footer)
	fr._inputRow = row
	row:Dock(TOP)
	row:SetTall(S(INPUT_BTN_H))
	row:DockMargin(S(6), S(4), S(6), S(4))
	row.Paint = function() end

	local modeSlot = vgui.Create("DPanel", row)
	fr._modeSlot = modeSlot
	modeSlot:SetWide(modeSlotWide("Proximite"))
	modeSlot.Paint = function() end

	MODE_BTN = vgui.Create("DButton", modeSlot)
	MODE_BTN:Dock(FILL)
	MODE_BTN:SetText("")
	MODE_BTN._label = "Proximite"
	MODE_BTN._hover = 0
	MODE_BTN.Think = function(self)
		self._hover = Lerp(FrameTime() * 14, self._hover, self:IsHovered() and 1 or 0)
	end
	MODE_BTN.Paint = function(self, pw, ph)
		draw.RoundedBox(S(4), 0, 0, pw, ph, PC.modeBg)
		surface.SetDrawColor(self._hover > 0.5 and C.borderHover or C.border)
		surface.DrawOutlinedRect(0, 0, pw, ph, 1)
		local chevronX = pw - S(9)
		draw.SimpleText(self._label, "LD.Caption", S(7), ph * 0.5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		paintChevronDown(chevronX, ph * 0.5 + S(0.5), self._hover > 0.5 and C.muted or C.dim)
		return true
	end
	MODE_BTN.DoClick = openModeMenu

	local send = iconBtn(row, "send", sendCurrent)
	send:SetWide(S(30))

	local inputWrap = vgui.Create("DPanel", row)
	inputWrap._focused = false
	inputWrap.Paint = function(self, pw, ph)
		draw.RoundedBox(S(4), 0, 0, pw, ph, C.void)
		surface.SetDrawColor(self._focused and C.redFocus or C.border)
		surface.DrawOutlinedRect(0, 0, pw, ph, 1)
	end

	local emoji = iconBtn(inputWrap, "emoji", function()
		LD_Chat.OpenPicker(inputWrap, "emoji")
	end)
	emoji:Dock(RIGHT)
	emoji:SetWide(S(26))
	emoji:DockMargin(0, S(1), S(2), S(1))

	ENTRY = vgui.Create("DTextEntry", inputWrap)
	ENTRY:Dock(FILL)
	ENTRY:DockMargin(S(8), S(2), S(2), S(2))
	ENTRY:SetFont("LD.Body")
	ENTRY:SetTextColor(C.text)
	ENTRY:SetCursorColor(C.red)
	ENTRY:SetHighlightColor(C.redSoft)
	ENTRY:SetPlaceholderText("Ecrire un message… (Shift+Entree = ligne)")
	ENTRY:SetPlaceholderColor(C.dim)
	ENTRY:SetDrawBackground(false)
	ENTRY:SetPaintBackground(false)
	ENTRY:SetDrawLanguageID(false)
	ENTRY:SetUpdateOnType(true)
	ENTRY:SetMultiline(true)
	ENTRY:SetEnterAllowed(false)
	if ENTRY.SetVerticalScrollbarEnabled then
		ENTRY:SetVerticalScrollbarEnabled(false)
	end
	if ENTRY.SetMaximumCharCount then
		ENTRY:SetMaximumCharCount(maxChars())
	end

	-- Buttons bottom-aligned; input fills row (same height when single-line).
	row.PerformLayout = function(self, w, h)
		local gap = S(4)
		local modeW = modeSlot:GetWide()
		local sendW = send:GetWide()
		local btnH = math.min(S(INPUT_BTN_H), h)
		local by = math.max(0, h - btnH)
		modeSlot:SetPos(0, by)
		modeSlot:SetSize(modeW, btnH)
		send:SetPos(w - sendW, by)
		send:SetSize(sendW, btnH)
		local ix = modeW + gap
		local iw = math.max(40, w - modeW - sendW - gap * 2)
		inputWrap:SetPos(ix, 0)
		inputWrap:SetSize(iw, h)
	end

	ENTRY.OnGetFocus = function() inputWrap._focused = true end
	ENTRY.OnLoseFocus = function() inputWrap._focused = false end
	ENTRY.OnValueChange = function(self, val)
		val = val or ""
		local maxn = maxChars()
		local changed = false
		if #val > maxn then
			val = string.sub(val, 1, maxn)
			changed = true
		end
		local maxLines = inputMaxLines()
		if LD_Chat.ClampMessageLines and LD_Chat.CountMessageLines
			and LD_Chat.CountMessageLines(val) > maxLines then
			val = LD_Chat.ClampMessageLines(val, maxLines)
			changed = true
		end
		if changed then
			self:SetText(val)
			self:SetCaretPos(#val)
		end
		LD_Chat.SetLocalTyping(val ~= "", LD_Chat.ActiveChannel or "general")
		updateCharCount()
		hook.Run("ChatTextChanged", val)
	end
	ENTRY.OnKeyCodeTyped = function(self, code)
		if code == KEY_ESCAPE then LD_Chat.CloseChat() return true end
		if code == KEY_ENTER or code == KEY_PAD_ENTER then
			if input.IsKeyDown(KEY_LSHIFT) or input.IsKeyDown(KEY_RSHIFT) then
				local cur = self:GetValue() or ""
				local pos = self:GetCaretPos() or #cur
				if pos < 0 then pos = 0 end
				if pos > #cur then pos = #cur end
				local maxn = maxChars()
				if #cur >= maxn then return true end
				local maxLines = inputMaxLines()
				if LD_Chat.CountMessageLines and LD_Chat.CountMessageLines(cur) >= maxLines then
					if UI.Toast then UI.Toast("Max " .. maxLines .. " lignes", "warn", 1.5) end
					return true
				end
				local next = string.sub(cur, 1, pos) .. "\n" .. string.sub(cur, pos + 1)
				if #next > maxn then next = string.sub(next, 1, maxn) end
				self:SetText(next)
				self:SetCaretPos(math.min(pos + 1, #next))
				updateCharCount()
				return true
			end
			sendCurrent()
			-- Enter ends chat input; allow CloseChat to notify FinishChat hooks.
			LD_Chat._suppressFinish = false
			LD_Chat.CloseChat()
			return true
		end
		-- History: Ctrl+Up/Down (Up/Down move caret in multiline)
		local ctrl = input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)
		if ctrl and code == KEY_UP then
			local t = LD_Chat.HistoryNavigate(-1)
			if t ~= nil then
				local maxn = maxChars()
				if #t > maxn then t = string.sub(t, 1, maxn) end
				self:SetText(t) self:SetCaretPos(#t)
				updateCharCount()
			end
			return true
		end
		if ctrl and code == KEY_DOWN then
			local t = LD_Chat.HistoryNavigate(1)
			if t ~= nil then
				local maxn = maxChars()
				if #t > maxn then t = string.sub(t, 1, maxn) end
				self:SetText(t) self:SetCaretPos(#t)
				updateCharCount()
			end
			return true
		end
		if code == KEY_TAB then
			local result = hook.Run("OnChatTab", self:GetValue() or "")
			if isstring(result) then
				local maxn = maxChars()
				if #result > maxn then result = string.sub(result, 1, maxn) end
				self:SetText(result) self:SetCaretPos(#result)
				updateCharCount()
			end
			return true
		end
		return DTextEntry.OnKeyCodeTyped(self, code)
	end

	timer.Simple(0, updateInputHeight)

	-- Drag via title — capture on titleRow (NOT the frame), ignore action buttons
	titleRow._dragging = false
	titleRow.OnMousePressed = function(self, mc)
		if mc ~= MOUSE_LEFT then return end
		local hov = vgui.GetHoveredPanel()
		if IsValid(hov) then
			local p = hov
			while IsValid(p) and p ~= self do
				if p == actions or p == btnClose then return end
				p = p:GetParent()
			end
		end
		self._dragging = true
		local mx, my = gui.MousePos()
		local px, py = fr:GetPos()
		self._startFX, self._startFY = px, py
		self._dx, self._dy = mx - px, my - py
		self:MouseCapture(true)
	end
	titleRow.OnMouseReleased = function(self, mc)
		if mc ~= MOUSE_LEFT or not self._dragging then return end
		self._dragging = false
		self:MouseCapture(false)
		local px, py = fr:GetPos()
		persistShellPos(px, py, self._startFX, self._startFY)
	end
	titleRow.Think = function(self)
		if not self._dragging then return end
		local mx, my = gui.MousePos()
		fr:SetPos(
			math.Clamp(mx - self._dx, 0, ScrW() - S(80)),
			math.Clamp(my - self._dy, 0, ScrH() - S(40))
		)
	end

	fr.Think = function()
		if OPEN then
			updateTyping()
			if IsValid(TYPING_LBL) then
				local has = TYPING_LBL._text ~= ""
				TYPING_LBL:SetTall(has and S(12) or 0)
			end
		end
	end

	LD_Chat._RebuildTabs()
	-- History rebuild is deferred to openChat after first layout (correct well width)
	syncModeBtn()
	syncGroupTools()
	updateReplyBar()
	return fr
end

-- Ctrl+C while chat open: copy selected message (skip if typing in composer)
hook.Add("OnKeyCodePressed", "LD_Chat_CopyKey", function(code)
	if not OPEN then return end
	if code ~= KEY_C then return end
	if not (input.IsKeyDown(KEY_LCONTROL) or input.IsKeyDown(KEY_RCONTROL)) then return end
	local focus = vgui.GetKeyboardFocus()
	if IsValid(focus) and focus == ENTRY then return end
	if LD_Chat.CopySelectedMessage then
		LD_Chat.CopySelectedMessage()
	end
end)

--------------------------------------------------------------------
function LD_Chat.CloseChat()
	if not OPEN and not IsValid(BOX) then
		showHistoryHUD()
		return
	end
	OPEN = false
	LD_Chat.SetLocalTyping(false, LD_Chat.ActiveChannel or "general")
	LD_Chat.ClosePicker()
	destroyInteractive()
	showHistoryHUD()
	if not LD_Chat._suppressFinish then
		LD_Chat._suppressFinish = true
		hook.Run("FinishChat")
		LD_Chat._suppressFinish = false
	end
	gui.HideGameUI()
end

local function openChat(teamSay)
	if cinematicHidden() then return end
	hideHistoryHUD()
	if teamSay then
		local cat = LD_Chat.GetDepartmentCategory(LocalPlayer())
		if cat then
			LD_Chat.SetActiveChannel("dept")
		else
			LD_Chat.SetActiveChannel("general")
			LD_Chat.SetSpeakMode("yell")
		end
	elseif not LD_Chat.ParseRoomId(LD_Chat.ActiveChannel or "") then
		if LD_Chat.ActiveChannel == "dept" and not LD_Chat.GetDepartmentCategory(LocalPlayer()) then
			LD_Chat.SetActiveChannel("general")
		elseif LD_Chat.ActiveChannel ~= "dept" and LD_Chat.ActiveChannel ~= "admin" then
			LD_Chat.SetActiveChannel("general")
		end
	end

	buildInteractive()
	OPEN = true
	if IsValid(BOX) then
		BOX:MakePopup()
		BOX:SetMouseInputEnabled(true)
		BOX:SetKeyboardInputEnabled(true)
		BOX:MoveToFront()
		syncModeBtn()
		if IsValid(ENTRY) and ENTRY.SetMaximumCharCount then
			ENTRY:SetMaximumCharCount(maxChars())
		end
		updateCharCount()
		-- Rebuild AFTER dock layout so wrap width = full well (not HUD ~320)
		BOX:InvalidateLayout(true)
		if IsValid(WELL) then WELL:InvalidateLayout(true) end
		if IsValid(SCROLL) then SCROLL:InvalidateLayout(true) end
		timer.Simple(0, function()
			if not IsValid(SCROLL) then return end
			rebuildHistoryInto(SCROLL, LD_Chat.ActiveChannel or "general", true, true)
			if IsValid(SCROLL) then SCROLL:InvalidateLayout(true) end
			focusEntry()
		end)
		timer.Simple(0.05, focusEntry)
	end
	if not LD_Chat._suppressStart then
		LD_Chat._suppressStart = true
		hook.Run("StartChat", teamSay and true or false)
		LD_Chat._suppressStart = false
	end
end

-- Close active input once and keep the passive feed hidden; restore on HUD re-enable.
-- A global Think also runs when the hidden panel's own Think is suspended (-> nil).
local cinematicWasHidden = false
hook.Add("Think", "LD_Chat_Cinematic", function()
	local hidden = cinematicHidden()
	if hidden then
		if OPEN or IsValid(BOX) then LD_Chat.CloseChat() end
		hideHistoryHUD()
	elseif cinematicWasHidden then
		showHistoryHUD()
	end
	cinematicWasHidden = hidden
end)

function LD_Chat.InsertText(text)
	if not text or text == "" then return end
	if not IsValid(ENTRY) then return end

	local cur = ENTRY:GetValue() or ""
	local pos = ENTRY:GetCaretPos() or #cur
	if pos < 0 then pos = 0 end
	if pos > #cur then pos = #cur end

	local maxn = maxChars()
	local room = maxn - #cur
	if room <= 0 then
		if UI.Toast then UI.Toast("Limite " .. maxn .. " car.", "warn", 1.5) end
		return
	end
	if #text > room then
		text = string.sub(text, 1, room)
	end

	local newText = string.sub(cur, 1, pos) .. text .. string.sub(cur, pos + 1)
	-- SetValue (not SetText) is reliable on DTextEntry
	if ENTRY.SetValue then
		ENTRY:SetValue(newText)
	else
		ENTRY:SetText(newText)
	end
	ENTRY:SetCaretPos(pos + #text)
	updateCharCount()

	if IsValid(BOX) then
		BOX:MakePopup()
		BOX:MoveToFront()
		BOX:SetMouseInputEnabled(true)
		BOX:SetKeyboardInputEnabled(true)
	end
	ENTRY:RequestFocus()
	LD_Chat.SetLocalTyping(true, LD_Chat.ActiveChannel or "general")
	hook.Run("ChatTextChanged", newText)
end

--------------------------------------------------------------------
local function normCh(ch)
	if LD_Chat.NormalizeChannel then return LD_Chat.NormalizeChannel(ch) end
	ch = tostring(ch or "general")
	if ch == "global" then return "general" end
	if ch == "team" then return "dept" end
	return ch
end

local function refreshOpenHistory(instant)
	if not IsValid(SCROLL) then return end
	local ch = normCh(LD_Chat.ActiveChannel or "general")
	rebuildHistoryInto(SCROLL, ch, true, instant ~= false)
	timer.Simple(0, function()
		if IsValid(SCROLL) and LD_Chat.ScrollToBottom then
			LD_Chat.ScrollToBottom(SCROLL, true)
		end
		focusEntry()
	end)
end
LD_Chat.RefreshOpenHistory = refreshOpenHistory

local function ingestMessage(msg)
	if not msg then return end
	msg.channel = normCh(msg.channel)
	LD_Chat.PushMessage(msg)
end

hook.Add("LD_Chat_Message", "LD_Chat_UIIngest", function(msg)
	if not msg then return end
	local ch = normCh(msg.channel)
	local active = normCh(LD_Chat.ActiveChannel)

	-- Source of truth = visible shell panels (not OPEN alone; destroy used to clear OPEN)
	if IsValid(BOX) and IsValid(SCROLL) then
		hideHistoryHUD()
		if ch ~= active and active ~= "general" then return end

		local id = tostring(msg.id or "")
		local isTmp = string.sub(id, 1, 4) == "tmp_"
		if isTmp and LD_Chat.AppendHistoryRow then
			-- Optimistic echo: append immediately
			LD_Chat.AppendHistoryRow(SCROLL, msg, { noFade = true, channel = active })
		else
			-- Server (or replace): rebuild so tmp echo is swapped cleanly
			refreshOpenHistory(true)
		end
		timer.Simple(0, focusEntry)
	elseif not IsValid(BOX) then
		showHistoryHUD()
	end
end)

--------------------------------------------------------------------
hook.Add("PlayerBindPress", "LD_Chat_Bind", function(_, bind, pressed)
	if not pressed then return end
	if bind == "messagemode" then openChat(false) return true end
	if bind == "messagemode2" then openChat(true) return true end
end)

hook.Add("HUDShouldDraw", "LD_Chat_HideDefault", function(name)
	if name == "CHudChat" or name == "DarkRP_ChatReceivers" then return false end
end)

hook.Add("StartChat", "LD_Chat_Start", function(team)
	if LD_Chat._suppressStart then return true end
	openChat(team)
	return true
end)

-- Lifecycle is owned by ld_chat (Escape / close btn). Ignore engine FinishChat
-- entirely — it was closing the shell on Enter before live messages could paint.
hook.Add("FinishChat", "LD_Chat_Finish", function()
	return
end)

net.Receive(NET.MSG, function() ingestMessage(LD_Chat.ReadMessage()) end)
net.Receive(NET.SYSTEM, function()
	local msg = LD_Chat.ReadMessage()
	msg.kind = "system"
	ingestMessage(msg)
end)

hook.Add("LD_Chat_ReplyChanged", "LD_Chat_ShellReply", function()
	updateReplyBar()
end)
hook.Add("LD_Chat_RoomsChanged", "LD_Chat_ShellRooms", function()
	if OPEN and IsValid(TAB_HOST) then LD_Chat._RebuildTabs() end
	if OPEN then syncGroupTools() end
end)
hook.Add("LD_Chat_ChannelChanged", "LD_Chat_ShellCh", function(ch)
	if OPEN and IsValid(SCROLL) then rebuildHistoryInto(SCROLL, ch, true)
	elseif IsValid(HIST) then rebuildHistoryInto(HIST._scroll, "general", false) end
	syncModeBtn()
	if OPEN then syncGroupTools() end
	if OPEN and IsValid(TAB_HOST) then LD_Chat._RebuildTabs() end
end)

-- Refresh the current department after the replicated team changes.
local lastDepartmentTeam
hook.Add("Think", "LD_Chat_DepartmentChanged", function()
	local ply = LocalPlayer()
	if not IsValid(ply) or ply:Team() == lastDepartmentTeam then return end
	local category = LD_Chat.GetDepartmentCategory(ply)
	LD_Chat.PurgeDepartmentHistory(category)
	lastDepartmentTeam = ply:Team()
	local reply = LD_Chat.ReplyTarget
	if reply and reply.channel == "dept" and reply.deptCategory ~= category then LD_Chat.ClearReply() end
	if LD_Chat.ActiveChannel == "dept" and not category then
		LD_Chat.SetActiveChannel("general")
	elseif OPEN then
		LD_Chat._RebuildTabs()
		refreshOpenHistory(true)
	elseif IsValid(HIST) then
		rebuildHistoryInto(HIST._scroll, "general", false)
	end
end)
hook.Add("LD_Chat_SpeakModeChanged", "LD_Chat_ShellMode", syncModeBtn)

hook.Add("LD_Chat_ConfigSynced", "LD_Chat_ShellMaxLen", function()
	if IsValid(ENTRY) and ENTRY.SetMaximumCharCount then
		ENTRY:SetMaximumCharCount(maxChars())
	end
	updateCharCount()
end)

local oldAddText = chat.AddText
function chat.AddText(...)
	local args = { ... }
	local parts = {}
	for _, v in ipairs(args) do
		if isstring(v) then parts[#parts + 1] = v
		elseif isentity(v) and IsValid(v) and v:IsPlayer() then parts[#parts + 1] = v:Nick() end
	end
	local text = table.concat(parts, "")
	if text ~= "" then
		local channel = LD_Chat.ActiveChannel or "general"
		local category = channel == "dept" and LD_Chat.GetDepartmentCategory(LocalPlayer()) or nil
		if channel == "dept" and not category then channel = "general" end
		ingestMessage({
			id = LD_Chat.NewMessageId(), channel = channel,
			authorEnt = NULL, authorName = "", authorSteam = "", usergroup = "", title = "",
			text = text, replyTo = "", replyPreview = "", stamp = os.time(),
			kind = "system", mode = "", deptCategory = category or "",
		})
	end
	if oldAddText then return oldAddText(...) end
end

function chat.GetChatBoxPos()
	local x, y = LD_Chat.GetBoxBounds()
	return x, y
end
function chat.GetChatBoxSize()
	local _, _, w, h = LD_Chat.GetBoxBounds()
	return w, h
end
function chat.Open(mode) openChat(mode == 1) end
function chat.Close() LD_Chat.CloseChat() end

-- Request the initial server state after the client receivers are registered.
function LD_Chat.OnClientReady()
	timer.Simple(1, function()
		net.Start(NET.READY)
		net.SendToServer()
		LD_Chat.ActiveChannel = "general"
		showHistoryHUD()
	end)
end

-- Import DarkRP output after it has selected the recipients.
-- @param text string Message body or complete action line
-- @param ply Player|nil Speaker, when supplied by DarkRP
-- @param prefix string|nil DarkRP speaker label
local function ingestNativeChat(text, ply, prefix)
	if not isstring(text) or text == "" then return end
	local name = IsValid(ply) and ply:Nick() or ""
	local authorName = prefix or name
	local mode = "local"
	if prefix and prefix ~= name then
		for phrase, speechMode in pairs(LD_Chat.NativeSpeechModes) do
			local label = GetGlobalString("ld_chat_phrase_" .. phrase, "")
			if label ~= "" and prefix == "(" .. label .. ") " .. name then
				mode = speechMode
				authorName = name
				break
			end
		end
	end

	ingestMessage({
		id = LD_Chat.NewMessageId(), channel = "general",
		authorEnt = ply or NULL, authorName = authorName, authorSteam = "",
		usergroup = IsValid(ply) and ply:GetUserGroup() or "",
		title = IsValid(ply) and ply:GetNW2String("ld_chat_title", "") or "",
		text = text, replyTo = "", replyPreview = "", stamp = os.time(),
		kind = ply and "chat" or "action", mode = mode, deptCategory = "",
	})
end

hook.Add("OnPlayerChat", "LD_Chat_OnPlayerChat", function(ply, text, _, _, prefix)
	ingestNativeChat(text, ply, prefix)
	return true
end)

-- /me and /roll arrive as DarkRP ChatText events with no separate message body.
hook.Add("ChatText", "LD_Chat_DarkRPOutput", function(_, _, text, kind)
	if kind ~= "darkrp" then return end
	ingestNativeChat(text)
	return true
end)

hook.Add("OnPauseMenuShow", "LD_Chat_EscClose", function()
	if OPEN then LD_Chat.CloseChat() return false end
end)

MsgN("[ld_chat] client shell loaded")

