-- oink.industries
-- lua source: addons/ld_3descape/lua/ld_3descape/client/cl_menu.lua
-- LD 3D Escape · client 3D2D · LDUI tokens · .cursor/DESIGN.md
LD_3DEscape = LD_3DEscape or {}

local UI = _G.LDUI
local CFG = LD_3DEscape.Config
local MENU
local SCRATCH = Color(255, 255, 255, 255)
local HOOK_TAG = "LD_3DEscape"
local TOGGLE_COOLDOWN = 0.3
local lastToggleAt = -999
local lastToggleFrame = -1
local hooksBound = false
local building = false

local function C()
	return UI and UI.C
end

local function ensureFonts()
	if UI and UI.CreateFonts then
		UI.CreateFonts()
	end
end

--------------------------------------------------------------------
-- Panel base
--------------------------------------------------------------------
local Panel = {}

function Panel:Inherit()
	return setmetatable({}, { __index = self })
end

function Panel:New()
	local obj = {
		x = 0, y = 0, w = 0, h = 0,
		Hovered = false,
		_hov = 0,
	}
	setmetatable(obj, { __index = self })
	obj:Init()
	return obj
end

function Panel:Init() end
function Panel:Think() end
function Panel:Render(_x, _y, _w, _h) end
function Panel:OnHover() end
function Panel:OnUnhover() end
function Panel:Clicked() end

function Panel:GetPos() return self.x, self.y end
function Panel:SetPos(x, y) self.x, self.y = x, y end
function Panel:GetSize() return self.w, self.h end
function Panel:SetSize(w, h) self.w, self.h = w, h end
function Panel:GetWidth() return self.w end
function Panel:SetWidth(w) self.w = w end
function Panel:GetHeight() return self.h end
function Panel:SetHeight(h) self.h = h end

-- Flat fill + border only (no gradient / sheen)
local function paintFlat(x, y, w, h, fill, border)
	local tokens = C()
	if not tokens then return end
	surface.SetDrawColor(fill or tokens.card)
	surface.DrawRect(x, y, w, h)
	if border ~= false then
		surface.SetDrawColor(tokens.border)
		surface.DrawOutlinedRect(x, y, w, h, 1)
	end
end

-- Opposite bevels (top-left + bottom-right) — same language as HUD / keycards
-- padY >= bevel so the red hairline clears the TL cut (width stays tight)
local SHELL_PAD_X = 12
local SHELL_PAD_Y = 22
local SHELL_BEVEL = 18

local BEVEL_POLY = {
	{ x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 },
	{ x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 },
}

local function setBevelPoly(x, y, w, h, cut)
	cut = math.max(1, math.min(math.floor(cut), math.floor(math.min(w, h) * 0.45)))
	BEVEL_POLY[1].x, BEVEL_POLY[1].y = x + cut, y
	BEVEL_POLY[2].x, BEVEL_POLY[2].y = x + w, y
	BEVEL_POLY[3].x, BEVEL_POLY[3].y = x + w, y + h - cut
	BEVEL_POLY[4].x, BEVEL_POLY[4].y = x + w - cut, y + h
	BEVEL_POLY[5].x, BEVEL_POLY[5].y = x, y + h
	BEVEL_POLY[6].x, BEVEL_POLY[6].y = x, y + cut
	return cut
end

local function paintBevel(x, y, w, h, cut, fill, border)
	local tokens = C()
	if not tokens then return end
	cut = setBevelPoly(x, y, w, h, cut)
	surface.SetDrawColor(fill or tokens.card)
	draw.NoTexture()
	surface.DrawPoly(BEVEL_POLY)
	if border ~= false then
		surface.SetDrawColor(tokens.border)
		for i = 1, 6 do
			local a = BEVEL_POLY[i]
			local b = BEVEL_POLY[i % 6 + 1]
			surface.DrawLine(a.x, a.y, b.x, b.y)
		end
	end
	return cut
end

--------------------------------------------------------------------
-- Header
--------------------------------------------------------------------
local Header = Panel:Inherit()

function Header:New()
	local obj = Panel.New(self)
	obj.Title = CFG.Header.Title or "LOCKDOWN"
	obj.Subtitle = CFG.Header.Subtitle or ""
	return obj
end

function Header:Render(x, y, w, h)
	local col = C()
	if not col then return end

	paintFlat(x, y, w, h, col.surface, false)

	-- accent top — only inset if top pad is too short for the TL bevel
	local hairL = SHELL_PAD_Y >= SHELL_BEVEL and 0 or math.max(0, SHELL_BEVEL - SHELL_PAD_X)
	surface.SetDrawColor(col.red)
	surface.DrawRect(x + hairL, y, w - hairL, 3)

	-- bottom rule
	surface.SetDrawColor(col.border)
	surface.DrawRect(x, y + h - 1, w, 1)

	local hasSub = self.Subtitle and self.Subtitle ~= ""
	local titleY = hasSub and (y + h * 0.34) or (y + h * 0.5)

	draw.SimpleText(self.Title, "LD.Headline", x + w * 0.5, titleY, col.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if hasSub then
		draw.SimpleText(self.Subtitle, "LD.Caption", x + w * 0.5, y + h * 0.72, col.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

--------------------------------------------------------------------
-- Category (label only — no box)
--------------------------------------------------------------------
local Category = Panel:Inherit()

function Category:New()
	local obj = Panel.New(self)
	obj.Text = ""
	return obj
end

function Category:Render(x, y, w, h)
	local col = C()
	if not col then return end

	draw.SimpleText(self.Text, "LD.Overline", x + 4, y + h * 0.55, col.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	-- thin guide line to the right of label
	surface.SetFont("LD.Overline")
	local tw = surface.GetTextSize(self.Text)
	local lineX = x + 4 + tw + 10
	if lineX < x + w - 8 then
		surface.SetDrawColor(col.border)
		surface.DrawRect(lineX, y + h * 0.55, x + w - 8 - lineX, 1)
	end
end

--------------------------------------------------------------------
-- Button
--------------------------------------------------------------------
local Button = Panel:Inherit()

function Button:New()
	local obj = Panel.New(self)
	obj.Text = ""
	obj.Kind = "default" -- default | danger | ghost
	return obj
end

function Button:Think()
	self._hov = Lerp(FrameTime() * 14, self._hov or 0, self.Hovered and 1 or 0)
end

function Button:OnHover()
	surface.PlaySound("garrysmod/ui_hover.wav")
end

function Button:Clicked()
	surface.PlaySound("garrysmod/ui_click.wav")
end

function Button:Render(x, y, w, h)
	local col = C()
	if not col then return end
	local hov = self._hov or 0

	local fill = col.void
	if self.Kind == "ghost" then
		fill = col.inset
	end

	-- solid button, no sheen
	surface.SetDrawColor(fill)
	surface.DrawRect(x, y, w, h)

	-- hover wash
	if hov > 0.01 then
		surface.SetDrawColor(255, 248, 240, math.floor(10 * hov))
		surface.DrawRect(x, y, w, h)
	end

	-- border
	local br = hov > 0.25 and col.borderHover or col.border
	surface.SetDrawColor(br.r, br.g, br.b, br.a)
	surface.DrawOutlinedRect(x, y, w, h, 1)

	-- left accent (full height, cleaner)
	local accent = col.red
	if self.Kind == "danger" then
		accent = col.err
	elseif self.Kind == "ghost" then
		accent = col.dim
	end
	surface.SetDrawColor(accent.r, accent.g, accent.b, math.floor(Lerp(hov, 110, 230)))
	surface.DrawRect(x, y, 3, h)

	local textCol = col.text
	if self.Kind == "danger" then
		SCRATCH.r = Lerp(hov, col.text.r, col.err.r)
		SCRATCH.g = Lerp(hov, col.text.g, col.err.g)
		SCRATCH.b = Lerp(hov, col.text.b, col.err.b)
		SCRATCH.a = 255
		textCol = SCRATCH
	elseif self.Kind == "ghost" then
		textCol = col.muted
	end

	draw.SimpleText(self.Text, "LD.Subhead", x + 16, y + h * 0.5, textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	-- subtle chevron on hover
	if hov > 0.05 then
		SCRATCH.r, SCRATCH.g, SCRATCH.b = col.dim.r, col.dim.g, col.dim.b
		SCRATCH.a = math.floor(180 * hov)
		draw.SimpleText("›", "LD.Subhead", x + w - 16, y + h * 0.5, SCRATCH, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end
end

--------------------------------------------------------------------
-- Menu shell
--------------------------------------------------------------------
local Menu = {}

function Menu:New()
	local obj = {
		Panels = {},
		Pos = vector_origin,
		Ang = angle_zero,
		Scale = CFG.Scale or 0.14,
		Width = 0,
		Height = 0,
		Padding = 5,
		CursorX = nil,
		CursorY = nil,
		CameraLerp = 0,
		Opened = false,
		ForceMainMenu = false,
		NextClose = 0,
	}
	setmetatable(obj, { __index = self })
	return obj
end

function Menu:IsOpen()
	return self.Opened == true
end

function Menu:SetOpen(o)
	local want = o and true or false
	if self.Opened == want then return end
	self.Opened = want
	gui.EnableScreenClicker(want)
	if CFG.DeathrunWorkaround and HUD then
		HUD:SetVisible(not want)
	end
end

function Menu:Open()
	ensureFonts()
	self:SetOpen(true)
end

function Menu:Close()
	self:SetOpen(false)
end

function Menu:Toggle()
	if self:IsOpen() then
		self:Close()
	else
		self:Open()
	end
end

function Menu:GetPos() return self.Pos end
function Menu:SetPos(v) self.Pos = v end
function Menu:GetAngles() return self.Ang end
function Menu:SetAngles(a) self.Ang = a end
function Menu:GetScale() return self.Scale end
function Menu:SetScale(s) self.Scale = s end
function Menu:GetSize() return self.Width, self.Height end
function Menu:SetSize(w, h) self.Width, self.Height = w, h end
function Menu:GetPadding() return self.Padding end
function Menu:SetPadding(p) self.Padding = p end

function Menu:UpdateCursor(pos)
	self.CursorX = nil
	self.CursorY = nil

	local intersect = util.IntersectRayWithPlane(
		pos,
		gui.ScreenToVector(gui.MousePos()),
		self:GetPos(),
		self:GetAngles():Forward()
	)
	if not intersect then return end

	local localPos = intersect - self:GetPos()
	localPos:Rotate(-self:GetAngles())
	localPos = localPos / self:GetScale()

	self.CursorX = math.floor(localPos.y)
	self.CursorY = math.floor(-localPos.z)
end

function Menu:GetCursor()
	if self.CursorX and self.CursorY then
		return self.CursorX, self.CursorY
	end
end

function Menu:GetPanelUnderCursor()
	local cx, cy = self:GetCursor()
	if not cx then return end

	for _, v in ipairs(self.Panels) do
		local x, y = v:GetPos()
		local w, h = v:GetSize()
		if cx >= x and cy >= y and x + w >= cx and y + h >= cy then
			return v
		end
	end
end

function Menu:IsPanelHovered(p)
	local cx, cy = self:GetCursor()
	if not cx then return false end
	local x, y = p:GetPos()
	local w, h = p:GetSize()
	return cx >= x and cy >= y and x + w >= cx and y + h >= cy
end

function Menu:IsLookedAt()
	local x, y = self:GetCursor()
	if not x then return false end
	local w, h = self:GetSize()
	return x >= 0 and w >= x and y >= 0 and h >= y
end

function Menu:Layout()
	local y = 0
	local w = self:GetSize()
	for _, v in ipairs(self.Panels) do
		local _, ph = v:GetSize()
		v:SetPos(0, y)
		v:SetSize(w, ph)
		y = y + ph + self:GetPadding()
	end
end

function Menu:Autosize()
	local maxX, maxY = 0, 0
	for _, v in ipairs(self.Panels) do
		local x, y = v:GetPos()
		local w, h = v:GetSize()
		if x + w > maxX then maxX = x + w end
		if y + h > maxY then maxY = y + h end
	end
	self:SetSize(maxX, maxY)
	return maxX, maxY
end

function Menu:AddPanel(p)
	table.insert(self.Panels, p)
	self:Layout()
end

function Menu:Render(_depth, skybox)
	if skybox then return end
	if self.CameraLerp <= 0.1 then return end
	if not UI then return end

	local pos, ang, s = self:GetPos(), self:GetAngles(), self:GetScale()
	local angRotated = ang * 1
	angRotated:RotateAroundAxis(ang:Up(), 90)
	angRotated:RotateAroundAxis(ang:Right(), 270)

	cam.IgnoreZ(true)
	cam.Start3D2D(pos, angRotated, s)

	local mw, mh = self:GetSize()
	local padX, padY, bevel = SHELL_PAD_X, SHELL_PAD_Y, SHELL_BEVEL
	local col = C()

	-- outer shell (biseaux HG + BD) — taller top/bottom only
	paintBevel(-padX, -padY, mw + padX * 2, mh + padY * 2, bevel, col.surface, true)

	-- inner inset well behind buttons
	paintBevel(-4, -4, mw + 8, mh + 8, math.max(10, bevel - 4), col.inset, false)

	for _, v in ipairs(self.Panels) do
		local x, y = v:GetPos()
		local w, h = v:GetSize()
		v:Render(x, y, w, h)
	end

	cam.End3D2D()
	cam.IgnoreZ(false)
end

function Menu:Think()
	self.CameraLerp = Lerp(FrameTime() * 5, self.CameraLerp, self:IsOpen() and 1 or 0)
	if not self:IsOpen() then return end

	local pl = LocalPlayer()
	if not IsValid(pl) then return end

	if pl:GetObserverMode() == OBS_MODE_IN_EYE or pl:GetObserverMode() == OBS_MODE_CHASE then
		local tgt = pl:GetObserverTarget()
		if IsValid(tgt) then pl = tgt end
	end

	local _, h = self:GetSize()
	local lift = Vector(0, 0, h / 2 * self:GetScale())
	local ang = Angle(0, pl:EyeAngles().y, 0)

	self:SetPos(pl:GetPos() + Vector(0, 0, 35) + lift + ang:Right() * (CFG.OffsetRight or -42))
	self:SetAngles(ang + Angle(0, CFG.OffsetYaw or -28, 0))

	for _, v in ipairs(self.Panels) do
		v:Think()
		if self:IsPanelHovered(v) and not v.Hovered then
			v.Hovered = true
			v:OnHover()
		elseif not self:IsPanelHovered(v) and v.Hovered then
			v.Hovered = false
			v:OnUnhover()
		end
	end
end

-- Indique si la transition de caméra est active (Menu -> boolean).
function Menu:IsCameraActive()
	return self.CameraLerp > 0.0001
end

-- Compose la caméra du menu avec la vue de jeu (Player, Vector, Angle, number, CamData ou nil -> CamData ou nil).
function Menu:CalcView(_pl, pos, ang, fov, gameplayView)
	if not self:IsCameraActive() then return end

	local basePos = gameplayView and gameplayView.origin or pos
	local baseAng = gameplayView and gameplayView.angles or ang
	local baseFov = gameplayView and gameplayView.fov or fov

	local menuPos = self:GetPos()
	local menuAng = self:GetAngles()
	local _, h = self:GetSize()
	local center = menuPos - Vector(0, 0, h / 2 * self:GetScale())

	local idealPos = center + menuAng:Forward() * (CFG.CameraDistance or 105) + Vector(0, 0, CFG.CameraHeight or 12)
	local idealAng = (center - idealPos):Angle()

	local lerpPos = LerpVector(self.CameraLerp, basePos, idealPos)
	local lerpAng = LerpAngle(self.CameraLerp, baseAng, idealAng)

	local tr = util.TraceLine({
		start = menuPos - lerpAng:Forward() * 5,
		endpos = lerpPos,
		filter = LocalPlayer(),
	})
	if tr.Hit then
		lerpPos = tr.HitPos + tr.HitNormal * 5
	end

	return {
		origin = lerpPos,
		angles = lerpAng,
		fov = Lerp(self.CameraLerp, baseFov, fov),
		drawviewer = self.CameraLerp > 0.25 or (gameplayView and gameplayView.drawviewer),
	}
end

function Menu:ShouldDrawLocalPlayer()
	if self.CameraLerp > 0.25 then return true end
end

function Menu:HideCrosshair(el)
	if self:IsOpen() and el == "CHudCrosshair" then return false end
end

function Menu:PreventScreenClicks()
	if self:IsOpen() and self:IsLookedAt() then return true end
end

function Menu:MousePressed()
	if not self:IsOpen() or not self:IsLookedAt() then return end
	local p = self:GetPanelUnderCursor()
	if not p then return end
	p:Clicked()
end

function Menu:PreRender()
	if gui.IsConsoleVisible() then
		self.ForceMainMenu = true
	end
	if self.ForceMainMenu and self.NextClose < CurTime() and not gui.IsGameUIVisible() then
		self.ForceMainMenu = false
	end

	-- Legacy swallow if Game UI still appears (OnPauseMenuShow is the Esc path)
	if gui.IsGameUIVisible() and not self.ForceMainMenu then
		gui.HideGameUI()
	end
end

function Menu:DropInput(cmd)
	if not self:IsOpen() then return end
	cmd:ClearMovement()
	cmd:ClearButtons()
end

--------------------------------------------------------------------
-- Hooks (string IDs only — never object hooks = no ghost duplicates)
--------------------------------------------------------------------
local function unbindHooks()
	hook.Remove("PostDrawTranslucentRenderables", HOOK_TAG)
	hook.Remove("RenderScene", HOOK_TAG)
	hook.Remove("Think", HOOK_TAG)
	hook.Remove("GUIMousePressed", HOOK_TAG)
	hook.Remove("PreventScreenClicks", HOOK_TAG)
	hook.Remove("ShouldDrawLocalPlayer", HOOK_TAG)
	hook.Remove("CalcView", HOOK_TAG)
	hook.Remove("PreRender", HOOK_TAG)
	hook.Remove("HUDShouldDraw", HOOK_TAG)
	hook.Remove("CreateMove", HOOK_TAG)
	-- OnPauseMenuShow is owned by the file boot, not bindHooks
	hooksBound = false
end

local function bindHooks()
	unbindHooks()

	hook.Add("PostDrawTranslucentRenderables", HOOK_TAG, function(depth, skybox)
		if MENU then MENU:Render(depth, skybox) end
	end)
	hook.Add("RenderScene", HOOK_TAG, function(pos, ang, fov)
		if MENU then MENU:UpdateCursor(pos, ang, fov) end
	end)
	hook.Add("Think", HOOK_TAG, function()
		if MENU then MENU:Think() end
	end)
	hook.Add("GUIMousePressed", HOOK_TAG, function(mc)
		if MENU then MENU:MousePressed(mc) end
	end)
	hook.Add("PreventScreenClicks", HOOK_TAG, function()
		if MENU then return MENU:PreventScreenClicks() end
	end)
	hook.Add("ShouldDrawLocalPlayer", HOOK_TAG, function(pl)
		if MENU then return MENU:ShouldDrawLocalPlayer(pl) end
	end)
	if POST_HOOK_RETURN then
		-- SAM fournit la vue réellement choisie, y compris celle de Simple Third Person.
		hook.Add("CalcView", HOOK_TAG, function(result, pl, pos, ang, fov)
			if MENU then return MENU:CalcView(pl, pos, ang, fov, result[2]) end
		end, POST_HOOK_RETURN)
	else
		hook.Add("CalcView", HOOK_TAG, function(pl, pos, ang, fov)
			if MENU then return MENU:CalcView(pl, pos, ang, fov) end
		end, HOOK_HIGH)
	end
	hook.Add("PreRender", HOOK_TAG, function()
		if MENU then MENU:PreRender() end
	end)
	hook.Add("HUDShouldDraw", HOOK_TAG, function(el)
		if MENU then return MENU:HideCrosshair(el) end
	end)
	hook.Add("CreateMove", HOOK_TAG, function(cmd)
		if MENU then MENU:DropInput(cmd) end
	end)

	hooksBound = true
end

--------------------------------------------------------------------
-- Build + toggle failsafes
--------------------------------------------------------------------
-- Exécute une action configurée (menu : Menu, kind et arg : string ou nil, label : string), sans retour.
local function runAction(menu, kind, arg, label)
	if kind == "None" or kind == nil then
		surface.PlaySound("buttons/button10.wav")
		return
	end
	if kind == "URL" then
		if not arg or arg == "" then return end
		gui.OpenURL(arg)
	elseif kind == "Command" then
		if not arg or arg == "" then return end
		RunConsoleCommand(unpack(string.Explode(" ", arg)))
	elseif kind == "Lua" then
		if not arg or arg == "" then return end
		RunString(arg)
	elseif kind == "Hub" then
		if not arg or arg == "" or not LD_Hub or not LD_Hub.Open then return end
		menu:Close()
		LD_Hub.Open(arg)
	elseif kind == "Chat" then
		if not arg or arg == "" then return end
		chat.AddText(arg)
	elseif kind == "Popup" then
		if not arg or arg == "" or IsValid(menu.Popup) then return end
		menu:Close()
		local popup = UI.Frame({
			title = label,
			overline = "",
			wFrac = 0.42, minW = 460, maxW = 560,
			hFrac = 0.21, minH = 220, maxH = 240,
			footerH = 0,
			bevel = true,
		})
		menu.Popup = popup

		local body = vgui.Create("DLabel", popup._content)
		body:Dock(FILL)
		body:SetFont("LD.Body")
		body:SetTextColor(C().text)
		body:SetWrap(true)
		body:SetContentAlignment(7)
		body:SetText(arg)
	end
end

local function destroyMenu()
	if MENU and MENU:IsOpen() then
		MENU:Close()
	end
	-- purge previous instance from prior lua_refresh / rebuild
	local prev = LD_3DEscape.Menu
	if prev and IsValid(prev.Popup) then prev.Popup:Remove() end
	if prev and prev ~= MENU and prev.Close then
		pcall(function() prev:Close() end)
	end
	MENU = nil
	LD_3DEscape.Menu = nil
end

local function rebuild()
	if building then return MENU ~= nil end
	building = true

	UI = _G.LDUI
	if not UI then
		building = false
		return false
	end

	ensureFonts()
	destroyMenu()
	bindHooks()

	local m = Menu:New()
	m:SetAngles(Angle(0, 90, 0))
	m:SetScale(CFG.Scale or 0.14)
	m:SetSize(440, 800)

	local header = Header:New()
	header:SetHeight(74)
	m:AddPanel(header)

	for _, entry in ipairs(CFG.Entries or {}) do
		if entry[1] == "Category" then
			local cat = Category:New()
			cat:SetHeight(26)
			cat.Text = entry[2]
			m:AddPanel(cat)
		elseif entry[1] == "Button" then
			local btn = Button:New()
			btn:SetHeight(44)
			btn.Text = entry[2]
			local kind, arg = entry[3], entry[4]
			function btn:Clicked()
				surface.PlaySound("garrysmod/ui_click.wav")
				runAction(m, kind, arg, self.Text)
			end
			m:AddPanel(btn)
		end
	end

	local sys = Category:New()
	sys:SetHeight(26)
	sys.Text = "SYSTÈME"
	m:AddPanel(sys)

	local disconnect = Button:New()
	disconnect:SetHeight(44)
	disconnect.Text = "Se déconnecter"
	disconnect.Kind = "danger"
	function disconnect:Clicked()
		surface.PlaySound("garrysmod/ui_click.wav")
		RunConsoleCommand("disconnect")
	end
	m:AddPanel(disconnect)

	local showMenu = Button:New()
	showMenu:SetHeight(44)
	showMenu.Text = "Menu Garry's Mod"
	function showMenu:Clicked()
		surface.PlaySound("garrysmod/ui_click.wav")
		if not MENU then return end
		MENU.ForceMainMenu = true
		MENU.NextClose = CurTime() + 1
		MENU:Close()
		gui.ActivateGameUI()
	end
	m:AddPanel(showMenu)

	local close = Button:New()
	close:SetHeight(44)
	close.Text = "Fermer"
	close.Kind = "ghost"
	function close:Clicked()
		surface.PlaySound("garrysmod/ui_click.wav")
		if MENU then MENU:Close() end
	end
	m:AddPanel(close)

	m:Autosize()
	MENU = m
	LD_3DEscape.Menu = m
	building = false
	return true
end

local function ensureMenu(retries)
	retries = retries or 0
	if MENU then
		if not hooksBound then bindHooks() end
		return true
	end
	if rebuild() then return true end
	if retries < 20 then
		timer.Create(HOOK_TAG .. ".WaitLDUI", 0.5, 1, function()
			ensureMenu(retries + 1)
		end)
	else
		ErrorNoHalt("[ld_3descape] LDUI missing - enable addon ld_ui.\n")
	end
	return false
end

-- Single Esc entrypoint: same-frame + cooldown guard
local function requestToggle(_source)
	if not ensureMenu() then return false end
	if not MENU or MENU.ForceMainMenu then return false end
	if IsValid(MENU.Popup) then
		MENU.Popup:Close()
		return false
	end

	local frame = FrameNumber()
	local now = CurTime()
	if frame == lastToggleFrame then return MENU:IsOpen() end
	if (now - lastToggleAt) < TOGGLE_COOLDOWN then return MENU:IsOpen() end

	lastToggleFrame = frame
	lastToggleAt = now
	MENU:Toggle()
	return MENU:IsOpen()
end

LD_3DEscape.RequestToggle = requestToggle

-- Close the previous instance and remove its named hooks on reload.
destroyMenu()
unbindHooks()

hook.Add("OnPauseMenuShow", HOOK_TAG, function()
	requestToggle("pause")
	return false -- always suppress default pause (Shift+Esc bypasses this hook)
end)

hook.Add("InitPostEntity", HOOK_TAG .. ".Build", function()
	timer.Create(HOOK_TAG .. ".Boot", 0.1, 1, function()
		ensureMenu()
	end)
end)

-- Hot-reload only (same timer id as InitPostEntity = no double boot)
if IsValid(LocalPlayer()) then
	timer.Create(HOOK_TAG .. ".Boot", 0.1, 1, function()
		ensureMenu()
	end)
end

concommand.Add("ld_3descape_toggle", function()
	requestToggle("cmd")
end)

concommand.Add("ld_3descape_close", function()
	if MENU then MENU:Close() end
end)

print("[ld_3descape] ready (Esc / ld_3descape_toggle)")

