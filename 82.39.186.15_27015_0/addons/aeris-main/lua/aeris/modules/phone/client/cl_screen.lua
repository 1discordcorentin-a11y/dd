-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_screen.lua
local Phone = Aeris.Phone
local CFG = Phone.Config
local POSE = Phone.POSE

Phone.Screen = Phone.Screen or {}
Phone.Apps = Phone.Apps or {}

local Screen = Phone.Screen

Screen.W, Screen.H = 400, 815
Screen.Top, Screen.Bottom = 38, 28

local BASE_HEIGHT = 1080
local SUPERSAMPLE = 1.86
local PAPER_BRIGHTNESS = 0.79
local GAMMA = 2.2
local SLIDE_TIME = 0.22
local DRAG_START = 6
local WHEEL_STEP = 70
local SCROLL_SPEED = 14
local BANNER_TIME = 4
local IDLE_REFRESH = 1

Screen.tStack = Screen.tStack or {{app = "home"}}
Screen.tInput = Screen.tInput or {x = -1, y = -1, down = false, wheel = 0, events = {}}
Screen.tAnims = Screen.tAnims or {}
Screen.tScrolls = Screen.tScrolls or {}

local tInput = Screen.tInput

function Phone:RegisterApp(sId, tApp)
	self.Apps[sId] = tApp
end

local function RefreshTarget()
	local iScreenW, iScreenH = ScrW(), ScrH()
	if Screen.iForWidth == iScreenW and Screen.iForHeight == iScreenH then return end

	Screen.iForWidth, Screen.iForHeight = iScreenW, iScreenH
	Screen.flScale = iScreenH / BASE_HEIGHT * SUPERSAMPLE

	local iW, iH = math.Round(Screen.W * Screen.flScale), math.Round(Screen.H * Screen.flScale)
	local sName = "aeris_phone_screen_" .. iW .. "x" .. iH
	Screen.rtTarget = GetRenderTargetEx(sName, iW, iH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 0, 0,
		IMAGE_FORMAT_BGRA8888)
	Screen.mTarget = CreateMaterial(sName .. "_model", "UnlitGeneric", {
		["$basetexture"] = Screen.rtTarget:GetName(),
		["$model"] = "1",
	})
	Screen.tFonts = {}
	Screen.tWrapped = {}
end

function Screen:GetMaterialName()
	RefreshTarget()

	return "!" .. self.mTarget:GetName()
end

function Screen:MatchExposure()
	local sApp = Phone:IsCallScreenOpen() and "call" or self:GetPage().app
	local flBrightness = render.GetHDREnabled() and (Phone.Apps[sApp].Brightness or PAPER_BRIGHTNESS) or 1
	local flLight = flBrightness / render.GetToneMappingScaleLinear().x ^ (1 / GAMMA)
	self.mTarget:SetVector("$color2", Vector(flLight, flLight, flLight))
end

function Screen:GetPage()
	return self.tStack[#self.tStack]
end

function Screen:Open(sApp, tPage)
	tPage = tPage or {}
	tPage.app = sApp
	self:Blur()
	self.tStack[#self.tStack + 1] = tPage
	self.flSlide, self.bSlideBack = 0, false
	self.tPrevious = self.tStack[#self.tStack - 1]
end

function Screen:Replace(sApp, tPage)
	tPage = tPage or {}
	tPage.app = sApp
	self:Blur()
	self.tStack[#self.tStack] = tPage
end

function Screen:Close()
	if #self.tStack <= 1 then return false end

	self:Blur()
	self.tPrevious = table.remove(self.tStack)
	self.flSlide, self.bSlideBack = 0, true

	return true
end

function Screen:GoHome()
	if #self.tStack <= 1 then return end

	self:Blur()
	self.tPrevious = self:GetPage()
	self.tStack = {{app = "home"}}
	self.flSlide, self.bSlideBack = 0, true
end

function Screen:Back()
	local tPage = self:GetPage()
	if Phone:IsCallScreenOpen() then return Phone:Lower() end

	local tApp = Phone.Apps[tPage.app]
	if tApp.OnBack and tApp.OnBack(tPage) then return end
	if not self:Close() then Phone:Lower() end
end

function Screen:IsThreadOpen(sNumber)
	local tPage = self:GetPage()

	return tPage.app == "thread" and tPage.number == sNumber
end

function Screen:ShowBanner(tMessage)
	self.tBanner = {message = tMessage, expires = CurTime() + BANNER_TIME}
end

function Screen:GetBanner()
	local tBanner = self.tBanner
	if tBanner and tBanner.expires > CurTime() then return tBanner end
end

function Screen:Anim(sId, flTarget, flSpeed)
	local flValue = self.tAnims[sId] or flTarget
	flValue = Lerp(math.min(FrameTime() * (flSpeed or 14), 1), flValue, flTarget)
	self.tAnims[sId] = flValue

	return flValue
end

function Screen:IsHovered(x, y, w, h)
	if self.bPassive then return false end

	local D = Phone.Draw
	x, y = x + D.ox, y + D.oy
	if tInput.x < x or tInput.y < y or tInput.x >= x + w or tInput.y >= y + h then return false end

	local tClip = D.tClips[#D.tClips]
	if not tClip then return true end

	return tInput.x >= tClip.x and tInput.y >= tClip.y and tInput.x < tClip.x + tClip.w
		and tInput.y < tClip.y + tClip.h
end

function Screen:Button(sId, x, y, w, h)
	local bHovered = self:IsHovered(x, y, w, h)
	if bHovered then self.sNextHover = sId end

	if bHovered and tInput.pressed then self.sHot = sId end

	local bHeld = self.sHot == sId and tInput.down and bHovered
	local bClicked = bHovered and tInput.released and self.sHot == sId
	if bClicked then Phone:PlaySound("Key", 0.25) end

	return bClicked, bHovered and self.sHover == sId, bHeld
end

local function DragScroll(tScroll, bHovered)
	if tInput.pressed and bHovered then
		tScroll.dragY, tScroll.dragFrom, tScroll.dragging = tInput.y, tScroll.target, false
	end

	if not tInput.down then
		tScroll.dragY = nil
		return
	end

	if not tScroll.dragY then return end

	local flMoved = tInput.y - tScroll.dragY
	if not tScroll.dragging and math.abs(flMoved) > DRAG_START then
		tScroll.dragging = true
		Screen.sHot = nil
	end

	if tScroll.dragging then tScroll.target = tScroll.dragFrom - flMoved end
end

function Screen:Scroll(sId, x, y, w, h, flContent, bFromBottom)
	local flMax = math.max(flContent - h, 0)
	local tScroll = self.tScrolls[sId]
	if not tScroll then
		local flStart = bFromBottom and flMax or 0
		tScroll = {target = flStart, offset = flStart, max = flMax}
		self.tScrolls[sId] = tScroll
	end

	if bFromBottom and flMax ~= tScroll.max and tScroll.target >= tScroll.max - 1 then tScroll.target = flMax end

	tScroll.max = flMax
	local bHovered = self:IsHovered(x, y, w, h)
	DragScroll(tScroll, bHovered)
	if bHovered and tInput.wheel ~= 0 then tScroll.target = tScroll.target - tInput.wheel * WHEEL_STEP end

	tScroll.target = math.Clamp(tScroll.target, 0, flMax)
	tScroll.offset = Lerp(math.min(FrameTime() * SCROLL_SPEED, 1), tScroll.offset, tScroll.target)
	if math.abs(tScroll.offset - tScroll.target) < 0.5 then tScroll.offset = tScroll.target end

	return math.Round(tScroll.offset)
end

function Screen:ResetScroll(sId)
	self.tScrolls[sId] = nil
end

function Screen:PushInput(sKind)
	local x, y = Phone.View:ToScreen(gui.MousePos())
	tInput.events[#tInput.events + 1] = {kind = sKind, x = x, y = y}
end

local function ReadEvents()
	tInput.pressed, tInput.released = false, false

	local tEvent = table.remove(tInput.events, 1)
	if not tEvent then return end

	tInput.x, tInput.y = tEvent.x, tEvent.y
	tInput.pressed, tInput.released = tEvent.kind == "press", tEvent.kind == "release"
	tInput.down = tInput.pressed
end

local function EndEvents()
	if tInput.released then Screen.sHot = nil end

	tInput.wheel = 0
	Screen.sHover = Screen.sNextHover
	Screen.sNextHover = nil
end

local function DrawPage(tPage, flOffset, bPassive)
	local D = Phone.Draw
	D.ox, D.oy = flOffset, 0
	Screen.bPassive = bPassive
	Phone.Apps[tPage.app].Draw(tPage)
	D.ox, D.oy = 0, 0
	Screen.bPassive = false
end

local function DrawPages()
	local tPage = Screen:GetPage()
	local flSlide = Screen.flSlide or 1
	if flSlide >= 1 then return DrawPage(tPage, 0, Phone:IsOverlayHovered()) end

	Screen.flSlide = math.min(flSlide + FrameTime() / SLIDE_TIME, 1)
	local flEase = math.ease.OutCubic(Screen.flSlide)
	local iWidth = Screen.W

	if Screen.bSlideBack then
		DrawPage(tPage, -iWidth * 0.3 * (1 - flEase), true)
		DrawPage(Screen.tPrevious, iWidth * flEase, true)
	else
		DrawPage(Screen.tPrevious, -iWidth * 0.3 * flEase, true)
		DrawPage(tPage, iWidth * (1 - flEase), true)
	end
end

local function Render()
	local D = Phone.Draw
	ReadEvents()

	render.PushRenderTarget(Screen.rtTarget)
	cam.Start2D()
	render.Clear(0, 0, 0, 255)

	local bOk, sError = pcall(function()
		if Phone:IsCallScreenOpen() then
			DrawPage({app = "call"}, 0, false)
		else
			DrawPages()
		end

		Phone:DrawOverlay()
	end)

	D.tClips = {}
	render.SetScissorRect(0, 0, 0, 0, false)
	cam.End2D()
	render.PopRenderTarget()
	EndEvents()

	if not bOk then ErrorNoHaltWithStack(sError) end
end

hook.Add("PreRender", "aeris/phone/draw-screen", function()
	if not Phone.State or not Phone:IsHolding() then return end
	if not Phone:IsUsing() and (Screen.flNextIdle or 0) > RealTime() then return end

	Screen.flNextIdle = RealTime() + IDLE_REFRESH
	RefreshTarget()
	Render()
end)

local PANEL = {}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)
	self:SetPaintedManually(false)

	self.vEntry = vgui.Create("DTextEntry", self)
	self.vEntry:SetPos(-1000, -1000)
	self.vEntry:SetSize(400, 30)
	self.vEntry:SetUpdateOnType(true)
	self.vEntry.OnValueChange = function(_, sValue)
		Screen:OnFieldChanged(sValue)
	end
	self.vEntry.OnEnter = function()
		Screen.bSubmitted = true
	end
	self.vEntry.OnLoseFocus = function(vEntry)
		hook.Run("OnTextEntryLoseFocus", vEntry)
		if IsValid(self) and not self.bFocusing then Screen:Blur() end
	end
end

function PANEL:Paint()
end

function PANEL:Think()
	tInput.x, tInput.y = Phone.View:ToScreen(gui.MousePos())
	self:SetCursor(Screen.sHover and "hand" or "arrow")
end

function PANEL:OnMousePressed(iButton)
	if iButton == MOUSE_LEFT then
		self:MouseCapture(true)
		if tInput.x < 0 or tInput.x > Screen.W or tInput.y < 0 or tInput.y > Screen.H then Screen:Blur() end

		Screen:PushInput("press")
	elseif iButton == MOUSE_RIGHT then
		Screen:Back()
	end
end

function PANEL:OnMouseReleased(iButton)
	if iButton ~= MOUSE_LEFT then return end

	self:MouseCapture(false)
	Screen:PushInput("release")
end

function PANEL:OnMouseWheeled(iDelta)
	tInput.wheel = tInput.wheel + iDelta
end

vgui.Register("Aeris.Phone:Input", PANEL, "EditablePanel")

function Screen:Focus(sId, sValue, iMaxLength)
	local vPanel = self.vPanel
	if not IsValid(vPanel) then return end

	self.sField, self.iFieldMax = sId, iMaxLength
	self.bSubmitted = false
	vPanel.bFocusing = true
	vPanel:SetKeyboardInputEnabled(true)
	vPanel.vEntry:SetText(sValue)
	vPanel.vEntry:SetCaretPos(utf8.len(sValue) or 0)
	vPanel.vEntry:RequestFocus()
	vPanel.bFocusing = false
end

function Screen:Blur()
	self.sField = nil
	self.bSubmitted = false
	if IsValid(self.vPanel) then self.vPanel:SetKeyboardInputEnabled(false) end
end

function Screen:OnFieldChanged(sValue)
	if not self.sField then return end

	if (utf8.len(sValue) or 0) > self.iFieldMax then
		sValue = utf8.sub(sValue, 1, self.iFieldMax)
		self.vPanel.vEntry:SetText(sValue)
		self.vPanel.vEntry:SetCaretPos(self.iFieldMax)
	end

	self.sFieldValue = sValue
end

local function ShowInput(bVisible)
	if bVisible and not IsValid(Screen.vPanel) then
		Screen.vPanel = vgui.Create("Aeris.Phone:Input")
	elseif not bVisible and IsValid(Screen.vPanel) then
		Screen:Blur()
		Screen.vPanel:Remove()
		tInput.x, tInput.y, tInput.down, tInput.events = -1, -1, false, {}
	end
end

hook.Add("Aeris:Phone:PoseChanged", "aeris/phone/toggle-input", function(iPose)
	ShowInput(iPose == POSE.USE)
end)

hook.Add("OnScreenSizeChanged", "aeris/phone/rebuild-input", function()
	if not IsValid(Screen.vPanel) then return end

	ShowInput(false)
	ShowInput(true)
end)

hook.Add("Aeris:Phone:Loaded", "aeris/phone/reset-screen", function()
	Screen:Blur()
	Screen.tStack, Screen.tScrolls, Screen.flSlide = {{app = "home"}}, {}, 1
end)

hook.Add("PlayerBindPress", "aeris/phone/hand-controls", function(_, sBind, bPressed)
	if not bPressed or not Phone:IsHolding() or Phone.iPose ~= POSE.LOWERED then return end

	if sBind == "+attack" then
		Phone:Raise()
		return true
	end

	if sBind == "+attack2" then return true end
end)

local fnOpenEscape = Aeris.Escape.OpenMenu

function Aeris.Escape:OpenMenu(...)
	if Phone:IsUsing() then return Screen:Back() end

	return fnOpenEscape(self, ...)
end

