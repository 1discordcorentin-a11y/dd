-- oink.industries
-- lua source: @aphone/_libs/panels/cl_mainpanel.lua
local PANEL = {}

local frosted = aphone.GUI.Frosted
local scale = aphone.GUI.ScaledSize
local stencilClr = Color(1, 1, 1, 1)
local clockTint = Color(230, 245, 255, 216)
local clockShadow = Color(9, 17, 34, 177)
local clockRim = Color(255, 255, 255, 64)
local pulseOutline = Color(255, 255, 255, 40)
local startupBgTex = surface.GetTextureID("akulla/aphone/background_startup")

local function showLauncher(parent)
for _, child in ipairs(parent:GetChildren()) do
if child:GetName() == "aphone_AppList" then
child:Remove()
end
end

local launcher = vgui.Create("aphone_AppList", parent)
launcher:Dock(FILL)
launcher:SetZPos(-1)
launcher:MoveToBack()

return launcher
end

local function showLockScreen(self)
local lock = vgui.Create("DPanel", self)
lock:SetSize(self:GetSize())
lock:SetZPos(2)
lock:SetMouseInputEnabled(true)

local lockWidth, lockHeight = lock:GetSize()
lock:Phone_DrawTop(lockWidth, lockHeight, false, true)

local dateFont = aphone:GetFont("Small")
local subFont = aphone:GetFont("Roboto18_500")
local clockFont = aphone:GetFont("FrostLockTime")
local minute, timeText, dateText, sessionLabel
local sessionLabelFit

local function refreshSessionFit(w)
if not sessionLabel or w <= 0 then
sessionLabelFit = nil
return
end

local cardW = math.min(w - scale(32), scale(316))
sessionLabelFit = frosted.FitText(sessionLabel, subFont, cardW - scale(24))
end

function lock:PerformLayout(w)
refreshSessionFit(w)
end

function lock:Think()
local now = os.time()

if math.floor(now / 60) == minute then return end

minute = math.floor(now / 60)
timeText = os.date("%H:%M", now)
dateText = frosted.Date(now)

if ParadoxMRP and ParadoxMRP.APhone and ParadoxMRP.APhone.GetIdentitySnapshot then
local snap = ParadoxMRP.APhone.GetIdentitySnapshot()
sessionLabel = snap.rankShort .. " · " .. snap.name .. " · " .. snap.regimentShort
else
sessionLabel = "Session personnelle"
end

refreshSessionFit(self:GetWide())
end

lock:Think()

function lock:Paint(w, h)
frosted.Wallpaper(w, h)
frosted.LockBackdrop(w, h)

local x, y = w / 2, h * 0.235
local reduced = frosted.ReduceTransparency()
local edge = math.max(1, math.floor(scale(1.5)))

draw.SimpleTextOutlined(dateText or "", dateFont, x, h * 0.148, frosted.Text,
TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, clockShadow)
draw.SimpleTextOutlined(timeText or "", clockFont, x, y + edge, reduced and frosted.Text or clockTint,
TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, edge, clockShadow)

if not reduced then
draw.SimpleText(timeText or "", clockFont, x, y, clockRim, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

if sessionLabel and h >= scale(320) then
local cardW = math.min(w - scale(32), scale(316))
local cardH = scale(38)
local cardX = (w - cardW) / 2
local cardY = h - scale(104)
frosted.Glass(cardX, cardY, cardW, cardH, 14, frosted.Surface)
draw.SimpleText(sessionLabelFit or sessionLabel, subFont,
w / 2, cardY + cardH / 2, frosted.Text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end

local unlocked = false

local function unlock()
if unlocked then return end

unlocked = true
aphone.Clientside.SaveSetting("LockScreenUnlocked", true, true)
lock:SetMouseInputEnabled(false)
lock:MoveTo(0, -self:GetTall(), 0.32, 0, 0.5, function(_, panel)
if IsValid(panel) then panel:Remove() end
end)

showLauncher(self)
end

local unlockButton = vgui.Create("DButton", lock)
unlockButton:SetText("")
unlockButton:SetSize(scale(194, 48))
unlockButton:CenterHorizontal()
unlockButton:SetY(lockHeight - scale(56))
unlockButton.Paint = frosted.HomeIndicator
unlockButton.DoClick = unlock

local function beginSwipe(panel, button)
if button ~= MOUSE_LEFT or unlocked then return end

panel.swipeX, panel.swipeY = gui.MouseX(), gui.MouseY()
panel:MouseCapture(true)
end

local function endSwipe(panel, button)
if button ~= MOUSE_LEFT or not panel.swipeY then return end

local up = panel.swipeY - gui.MouseY()
local sideways = math.abs(panel.swipeX - gui.MouseX())
panel.swipeX, panel.swipeY = nil, nil
panel:MouseCapture(false)

if up >= scale(48) and sideways < up then
unlock()
elseif panel == unlockButton and math.abs(up) <= scale(8) and sideways <= scale(8) then
local cx, cy = panel:CursorPos()

if cx >= 0 and cx < panel:GetWide() and cy >= 0 and cy < panel:GetTall() then
unlock()
end
end
end

lock.OnMousePressed = beginSwipe
lock.OnMouseReleased = endSwipe
unlockButton.OnMousePressed = beginSwipe
unlockButton.OnMouseReleased = endSwipe
lock:aphone_RemoveCursor()
end

local function createAppHomeButton(parent, posX)
local bMenu = vgui.Create("DButton", parent)
bMenu:SetText("")
bMenu:Dock(BOTTOM)
bMenu:SetTall(scale(aphone.Horizontal and 18 or 28))
bMenu:DockMargin(posX * 0.2, 0, posX * 0.2, 0)
bMenu.Paint = frosted.HomeIndicator

function bMenu:Think()
if input.IsMouseDown(MOUSE_MIDDLE) and IsValid(aphone.App_Panel) then
local hovered = vgui.GetHoveredPanel()

if IsValid(hovered) and not hovered.aphone_dontmiddlemouse then
self:DoClick()
end
end
end

function bMenu:DoClick()
if not IsValid(aphone.App_Panel) or aphone.App_Panel.phone_gettingremoved then return end

if not aphone.Horizontal then
aphone.App_Panel.frac = 0
local anim = aphone.App_Panel:NewAnimation(0.28, 0, 0.5)

function anim:Think(_, fracAnim)
aphone.App_Panel.frac = fracAnim
end
end

if aphone.HorizontalApp then
aphone.RequestAnim(1)
end

aphone.App_Panel.phone_gettingremoved = true
end

bMenu:aphone_RemoveCursor()

return bMenu
end

function PANEL:ApplyOrientationState()
local baseW, baseH = aphone.GUI.GetPhoneDimensions()
self:SetSize(aphone.GUI.ScaledSize(baseW, baseH))

if IsValid(aphone.NotifPanel) then
aphone.NotifPanel:SetSize(self:GetSize())
end


if aphone.Clientside.GetSetting("LockScreenUnlocked", false) then
showLauncher(self)
end

if aphone.Force_AllowHorizontal and IsValid(aphone.App_Panel) then
aphone.App_Panel:SetSize(self:GetSize())
aphone.App_Panel:SetZPos(1)
aphone.App_Panel:MoveToFront()
elseif IsValid(aphone.App_Panel) and aphone.Running_App then
aphone.App_Panel:Clear()
aphone.App_Panel:SetSize(self:GetSize())
aphone.App_Panel:SetZPos(1)
aphone.App_Panel:MoveToFront()

local posX, posY = self:GetSize()
local p = vgui.Create("DPanel", aphone.App_Panel)
p:SetSize(posX, posY)

createAppHomeButton(p, posX)
aphone.HorizontalApp = aphone.Horizontal

if aphone.Horizontal and aphone.Running_App.Open2D then
aphone.Running_App:Open2D(p, posX, posY)
else
aphone.Running_App:Open(p, posX, posY)
end
else
aphone.HorizontalApp = aphone.Horizontal
end

if aphone.Call and aphone.Call.Infos then
if IsValid(aphone.Call.Panel) then
aphone.Call.Panel:Remove()
end

if self:GetWide() <= self:GetTall() then
local call = vgui.Create("aphone_Call", self)

if IsValid(call) and not call.aborted then
call:SetZPos(3)
call:MoveToFront()

if not aphone.Call.Infos.pending then
call:Accepted()
end
end
end
end
end

function PANEL:ApplyOrientation2D()
self:ApplyOrientationState()

local host = self:GetParent()

if IsValid(host) and host.SyncAPhoneFrameSize then
host:SyncAPhoneFrameSize()
end
end

function PANEL:Init()
frosted.SyncFactionTheme()

local cacheWhite180 = aphone:Color("Text_White180")
local font40 = aphone:GetFont("Roboto40")
local font60 = aphone:GetFont("Roboto60")
local fontSvg = aphone:GetFont("SVG_60")
local fontSvg2 = aphone:GetFont("SVG_90")

if not aphone:Is2D() then
self:SetPaintedManually(true)

hook.Add("HUDDrawTargetID", "APhone_HideDrawTarget", function()
return false
end)
end

if aphone.Call and aphone.Call.Infos and aphone.Horizontal then
aphone.Horizontal = false
end

local baseW, baseH = aphone.GUI.GetPhoneDimensions()
self:SetSize(aphone.GUI.ScaledSize(baseW, baseH))

local alreadyUnlocked = aphone.Clientside.GetSetting("LockScreenUnlocked", false)

if alreadyUnlocked then
showLauncher(self)
else
showLockScreen(self)
end

if aphone.Call and aphone.Call.Infos and not self.already_callpanel then
local call = vgui.Create("aphone_Call", self)

if IsValid(call) and not call.aborted then
self.already_callpanel = call
call:SetZPos(3)
call:MoveToFront()
end
elseif not alreadyUnlocked and not aphone.first_start then
local firstStart = vgui.Create("DPanel", self)
firstStart:SetSize(self:GetSize())
firstStart:SetZPos(3)

local startTime = CurTime()
local firstX, firstY = firstStart:GetSize()

local hello = vgui.Create("DLabel", firstStart)
hello:SetPos(0, firstY * 0.5)
hello:SetSize(firstX, firstY * 0.1)
hello:SetAlpha(0)
hello:SetFont(font60)
hello:SetText(aphone.L("Hello"))
hello:SetContentAlignment(5)
hello:AlphaTo(255, 0.8, 0.5)
hello:MoveTo(0, firstY * 0.45, 1, 0.5, 0.5)
hello:MoveTo(0, firstY * 0.40, 1, 2, 0.5)
hello:AlphaTo(0, 0.8, 2)
hello:SetTextColor(color_white)

local welcome = vgui.Create("DLabel", firstStart)
welcome:SetPos(0, firstY * 0.5)
welcome:SetSize(firstX, firstY * 0.1)
welcome:SetAlpha(0)
welcome:SetFont(font60)
welcome:SetTextColor(color_white)
welcome:SetText(aphone.L("WelcomeTo"))
welcome:SetContentAlignment(5)
welcome:AlphaTo(255, 0.8, 2.5)
welcome:MoveTo(0, firstY * 0.45, 1, 2.5, 0.5)
welcome:MoveTo(0, firstY * 0.40, 1, 4, 0.5)
welcome:AlphaTo(0, 0.8, 4, function(_, pnl)
if IsValid(pnl) then pnl:Remove() end
end)

local textAphone = vgui.Create("DLabel", firstStart)
textAphone:SetPos(0, firstY * 0.5)
textAphone:SetSize(firstX, firstY * 0.1)
textAphone:SetAlpha(0)
textAphone:SetFont(aphone:GetFont("StartScreen"))
textAphone:SetTextColor(color_white)
textAphone:SetText("APhone")
textAphone:SetContentAlignment(5)
textAphone:AlphaTo(255, 0.8, 4.5)
textAphone:MoveTo(0, firstY * 0.45, 1, 4.5, 0.5)

local clickMeRemove = vgui.Create("DButton", firstStart)
clickMeRemove:SetPos(0, firstY * 0.7)
clickMeRemove:SetSize(firstX, firstY * 0.1)
clickMeRemove:SetAlpha(0)
clickMeRemove:SetText("")
clickMeRemove:AlphaTo(255, 0.8, 6)

function clickMeRemove:Paint(w, h)
pulseOutline.a = math.floor(math.abs(math.sin(CurTime() * 1.5)) * 60)
draw.SimpleTextOutlined("w", fontSvg2, w / 2, h / 2, cacheWhite180, 1, 1, 1, pulseOutline)
end

function clickMeRemove:DoClick()
timer.Simple(0.5, function()
aphone.first_start = CurTime()
end)
self:SetMouseInputEnabled(false)

local unlockSmiley = vgui.Create("DLabel", firstStart)
unlockSmiley:SetPos(0, firstY * 0.58)
unlockSmiley:SetSize(firstX, firstY * 0.1)
unlockSmiley:SetFont(fontSvg)
unlockSmiley:SetText("z")
unlockSmiley:SetContentAlignment(5)
unlockSmiley:AlphaTo(0, 1, 0)
unlockSmiley:MoveTo(0, firstY * 0.55, 1, 0, 0.5)
unlockSmiley:SetTextColor(cacheWhite180)

if math.Rand(0, 1) < 0.05 then
unlockSmiley:SetText("(◠﹏◠)")
unlockSmiley:SetFont(font40)
end
end

local startCirclePoly = {}
local lastStartCx, lastStartCy, lastStartRadius = -1, -1, -1

function firstStart:Paint(w, h)
if aphone.first_start then
local elapsed = CurTime() - aphone.first_start

if elapsed >= 1 then
self:Remove()
end

render.ClearStencil()
render.SetStencilWriteMask(0xFF)
render.SetStencilTestMask(0xFF)
render.SetStencilFailOperation(STENCIL_ZERO)
render.SetStencilZFailOperation(STENCIL_ZERO)
render.SetStencilEnable(true)
render.SetStencilReferenceValue(1)
render.SetStencilCompareFunction(STENCIL_ALWAYS)
render.SetStencilPassOperation(STENCIL_REPLACE)

local cx = w * 0.5
local cy = h * 0.75
local radius = math.max(0, (w + h * 1.25) * 0.5 * (1 - elapsed))

if not startCirclePoly[1] or math.abs(cx - lastStartCx) >= 1
or math.abs(cy - lastStartCy) >= 1 or math.abs(radius - lastStartRadius) >= 1 then
lastStartCx, lastStartCy, lastStartRadius = cx, cy, radius
aphone.GUI.GenerateCircle(cx, cy, radius, startCirclePoly)
end

surface.DrawPoly(startCirclePoly)
surface.SetDrawColor(stencilClr)
render.SetStencilCompareFunction(STENCIL_EQUAL)
end

local secPast = CurTime() - startTime
surface.SetDrawColor(color_black)
surface.DrawRect(0, 0, w, h)

if secPast > 4.5 then
surface.SetTexture(startupBgTex)
surface.SetDrawColor(255, 255, 255, math.min(255, (secPast - 4.5) * 255))
surface.DrawTexturedRect(0, 0, w, h)
end
end

function firstStart:PaintOver()
render.SetStencilEnable(false)
end

firstStart:aphone_RemoveCursor()
end
end

function PANEL:Paint(w, h)
frosted.Wallpaper(w, h, false, false)
end

function PANEL:PaintOver(w, h)
if aphone.horizontal_ratio and aphone.horizontal_ratio ~= 0 and aphone.horizontal_ratio ~= 1 then
local alpha = math.abs(aphone.horizontal_ratio - 0.5) * 2

surface.SetDrawColor(255, 255, 255, (1 - alpha) * 255)
surface.DrawRect(0, 0, w, h)

if alpha < 0.15 and aphone.asking_changestate then
aphone.asking_changestate = false
self:ApplyOrientationState()
end
end
end

function PANEL:OnRemove()
aphone.RV = {}
hook.Remove("HUDDrawTargetID", "APhone_HideDrawTarget")
end

vgui.Register("aphone_Main", PANEL, "EditablePanel")

