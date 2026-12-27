-- oink.industries
-- lua source: @aphone/_libs/panels/cl_applist.lua
local PANEL = {}

local frosted = aphone.GUI.Frosted
local scale = aphone.GUI.ScaledSize
local badgeColor = Color(255, 48, 56)
local appLabelColor = Color(242, 246, 249)
local appLabelShadow = Color(0, 0, 0, 175)
local stencilColor = Color(1, 1, 1, 1)
local animCirclePoly = {}
local animLastCx, animLastCy, animLastRadius = -1, -1, -1


local GRID_ORDER = {
["Appels"] = 1,
["Calls"] = 1,
["Contacts"] = 2,
["Galerie"] = 3,
["Gallery"] = 3,
["GPS"] = 4,
["Calcul"] = 5,
["Calculette"] = 5,
["Calculator"] = 5,
["Météo"] = 6,
["Weather"] = 6,
["Cadence"] = 7,
["Vigie"] = 8,
["Estafette"] = 9,
["Matricule"] = 10,
["Clairon"] = 11,
["Relève"] = 12
}

local HIDDEN_APPS = {
["Notes"] = true,
["Horloge"] = true,
["Clock"] = true
}

local DOCK_ORDER = {
["Caméra"] = 1,
["Camera"] = 1,
["Messages"] = 2,
["SMS"] = 2,
["Réglages"] = 3,
["Options"] = 3,
["Radio"] = 4
}

local function getAppOrder(app, isDock)
if isDock then
return app.DockOrder or DOCK_ORDER[app.name] or 50
end

return app.Order or GRID_ORDER[app.name] or 50
end

local function createDockPanel(parent, margin, dockTall, dockBottom, dockWidth)
local dock = vgui.Create("DPanel", parent)
dock:Dock(BOTTOM)
dock:SetTall(dockTall)
dock:SetPaintBackground(false)

if dockWidth then
local sidePad = math.max(margin, math.floor((parent:GetWide() - dockWidth) / 2))
dock:DockMargin(sidePad, math.floor(scale(4)), sidePad, dockBottom)
else
dock:DockMargin(margin, math.floor(scale(6)), margin, dockBottom)
end

return dock
end

local function launchApp(launcher, app, isLandscape)
if app.Complete_Detour then
app:Open()
return
end

if IsValid(aphone.App_Panel) then return end

local posX, posY = launcher:GetSize()

local animPanel = vgui.Create("DPanel", launcher:GetParent())
animPanel:SetSize(posX, posY)
animPanel:Dock(FILL)
animPanel:SetZPos(1)
animPanel:MoveToFront()

local appContainer = vgui.Create("DPanel", animPanel)
appContainer:SetSize(posX, posY)
appContainer:Dock(FILL)

animPanel.frac = 0
local anim = animPanel:NewAnimation(0.28, 0, 0.5)

function anim:Think(_, fracAnim)
animPanel.frac = fracAnim
end

function animPanel:PaintOver()
render.SetStencilEnable(false)
end

function animPanel:OnRemove()
if aphone.Running_App and aphone.Running_App.OnClose then
aphone.Running_App:OnClose()
end

aphone.Running_App = nil
aphone.Force_AllowHorizontal = false
end

local homeBtn = vgui.Create("DButton", appContainer)
homeBtn:Dock(BOTTOM)
homeBtn:SetText("")
homeBtn:SetTall(scale(isLandscape and 18 or 28))
homeBtn:DockMargin(posX * 0.2, 0, posX * 0.2, 0)
homeBtn.Paint = frosted.HomeIndicator
homeBtn:aphone_RemoveCursor()

function homeBtn:DoClick()
if animPanel.phone_gettingremoved then return end

animPanel.frac = 0
local animBack = animPanel:NewAnimation(0.28, 0, 0.5)

function animBack:Think(_, fracAnim)
animPanel.frac = fracAnim
end

if aphone.HorizontalApp and not aphone.Horizontal then
aphone.RequestAnim(1)
end

animPanel.phone_gettingremoved = true
end

function animPanel:Paint(w, h)
render.ClearStencil()
render.SetStencilWriteMask(0xFF)
render.SetStencilTestMask(0xFF)
render.SetStencilFailOperation(STENCIL_ZERO)
render.SetStencilZFailOperation(STENCIL_ZERO)
render.SetStencilEnable(true)
render.SetStencilReferenceValue(1)
render.SetStencilCompareFunction(STENCIL_ALWAYS)
render.SetStencilPassOperation(STENCIL_REPLACE)

draw.NoTexture()
surface.SetDrawColor(stencilColor)

if self.phone_gettingremoved and self.frac == 1 then
self:Remove()
aphone.App_Panel = nil
render.SetStencilCompareFunction(STENCIL_NEVER)
elseif self.frac < 1 then
local finalFrac = self.phone_gettingremoved and 1 - self.frac or self.frac
local cx = w * 0.5
local cy = h * 0.5
local r = math.max(0, (w + h) * 0.5 * finalFrac)

if not animCirclePoly[1] or math.abs(cx - animLastCx) >= 1
or math.abs(cy - animLastCy) >= 1 or math.abs(r - animLastRadius) >= 1 then
animLastCx, animLastCy, animLastRadius = cx, cy, r
aphone.GUI.GenerateCircle(cx, cy, r, animCirclePoly)
end

surface.DrawPoly(animCirclePoly)
render.SetStencilCompareFunction(STENCIL_EQUAL)
else
surface.DrawRect(0, 0, w, h)
render.SetStencilCompareFunction(STENCIL_EQUAL)
end

if input.IsMouseDown(MOUSE_MIDDLE) and IsValid(homeBtn) then
local hovered = vgui.GetHoveredPanel()

if IsValid(hovered) and not hovered.aphone_dontmiddlemouse then
homeBtn:DoClick()
end
end
end

aphone.App_Panel = animPanel
aphone.Running_App = app
aphone.HorizontalApp = isLandscape

if isLandscape and app.Open2D then
app:Open2D(appContainer, posX, posY)
else
app:Open(appContainer, posX, posY)
end
end

function PANEL:Init()
frosted.SyncFactionTheme()

if ParadoxMRP and ParadoxMRP.APhone and ParadoxMRP.APhone.RefreshBadges then
ParadoxMRP.APhone.RefreshBadges()
end

self:SetSize(self:GetParent():GetSize())
self:Phone_DrawTop(self:GetSize())

local parentW, parentH = self:GetSize()
local isLandscape = parentW > parentH
local isFlat = not isLandscape and aphone.GUI.IsFlatMode()
local appFont = aphone:GetFont("Roboto18_500")

local columns = isLandscape and 8 or 4
local margin = math.floor(scale(isLandscape and 66 or (isFlat and 14 or 24)))
local gap = math.floor(scale(isLandscape and 14 or (isFlat and 6 or 8)))
local innerWidth = parentW - margin * 2
local cell = math.floor((innerWidth - gap * (columns - 1) - 4) / columns)

local dockIconCap = isLandscape and 64 or (isFlat and 50 or 74)
local dockTall = math.floor(scale(isLandscape and 74 or (isFlat and 58 or 84)))
local dockBottom = math.floor(scale(isLandscape and 16 or (isFlat and 16 or 28)))
local dockWidth = isLandscape and math.floor(scale(320)) or nil
local dock = createDockPanel(self, margin, dockTall, dockBottom, dockWidth)

local scroll = vgui.Create("DScrollPanel", self)
scroll:Dock(FILL)
scroll:DockMargin(margin, math.floor(scale(isLandscape and 46 or (isFlat and 38 or 58))), margin, 0)
scroll:aphone_PaintScroll()

local grid = vgui.Create("DIconLayout", scroll)
grid:Dock(FILL)
grid:SetSpaceX(gap)
grid:SetSpaceY(math.floor(scale(isLandscape and 16 or (isFlat and 10 or 16))))

local dockApps = {}
local gridApps = {}

for _, app in pairs(aphone.RegisteredApps) do
if not HIDDEN_APPS[app.name] and (not app.ShowCondition or app.ShowCondition(LocalPlayer())) then
if app.Default and not app.bigshow then
dockApps[#dockApps + 1] = app
else
gridApps[#gridApps + 1] = app
end
end
end

table.sort(dockApps, function(a, b)
local ordA, ordB = getAppOrder(a, true), getAppOrder(b, true)

if ordA ~= ordB then return ordA < ordB end

return string.lower(a.name) < string.lower(b.name)
end)

table.sort(gridApps, function(a, b)
if (not a.bigshow) ~= (not b.bigshow) then return not a.bigshow end

local ordA, ordB = getAppOrder(a, false), getAppOrder(b, false)

if ordA ~= ordB then return ordA < ordB end

return string.lower(a.name) < string.lower(b.name)
end)

local launcher = self
local dockCount = math.min(#dockApps, 4)

local function buildAppButton(app, parent, pinned, dockIndex)
local dockInnerW = dockWidth or innerWidth
local dockCell = pinned and (isLandscape and math.floor((dockInnerW - gap * 3 - 4) / 4) or cell) or cell
local size = pinned and dockCell or (app.bigshow and cell * 2 + gap or cell)
local baseIconCap = pinned and dockIconCap or (isLandscape and 62 or (isFlat and 50 or 74))
local iconSize = app.bigshow and size - scale(12) or math.min(size, math.floor(scale(baseIconCap)))
local topPad = pinned and 0 or math.floor(scale(isFlat and 4 or 6))
local buttonHeight = pinned and dockTall or (topPad + iconSize + math.floor(scale(isFlat and 18 or 22)))

local label

if not pinned then
label = frosted.FitText(app.name, appFont, size + scale(6))
end

local btn = vgui.Create("DButton", parent)
btn:SetSize(size, buttonHeight)
btn:SetText("")
btn:SetTooltip(false)
btn:SetMouseInputEnabled(true)

if pinned then
local rowW = dockCell * dockCount + gap * math.max(0, dockCount - 1)
local startX = math.floor((dockInnerW - rowW) / 2)
btn:SetPos(startX + (dockCell + gap) * dockIndex, 0)
end

local hover = 0

function btn:Paint(w, h)
hover = math.Approach(hover, self:IsHovered() and 1 or 0, RealFrameTime() * 9)
local side = iconSize * (1 - 0.06 * hover)
local x = (w - side) / 2
local y = pinned and ((h - side) / 2) or (topPad + (iconSize - side) / 2)

surface.SetDrawColor(color_white)
surface.SetMaterial(app.icon)
surface.DrawTexturedRect(x, y, side, side)

if label then
draw.SimpleTextOutlined(label, appFont, w / 2, h, appLabelColor,
TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 1, appLabelShadow)
end

if app.NotifyCount and app:NotifyCount() ~= 0 then
local dot = math.max(10, math.floor(scale(isFlat and 11 or 15)))
local dotX = math.min(w - dot, x + side - dot * 0.65)
local dotY = math.max(0, y - dot * 0.30)
draw.RoundedBox(math.floor(dot / 2), dotX, dotY, dot, dot, badgeColor)
end
end

function btn:DoClick()
launchApp(launcher, app, isLandscape)
end
end

for i = 1, dockCount do
buildAppButton(dockApps[i], dock, true, i - 1)
end

for i = 5, #dockApps do
gridApps[#gridApps + 1] = dockApps[i]
end

for i = 1, #gridApps do
buildAppButton(gridApps[i], grid, false)
end

dock:SetVisible(dockCount > 0)
self:GetParent():aphone_RemoveCursor()
end

vgui.Register("aphone_AppList", PANEL, "Panel")

