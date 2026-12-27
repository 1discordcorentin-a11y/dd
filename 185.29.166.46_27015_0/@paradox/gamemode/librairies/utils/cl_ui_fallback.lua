-- oink.industries
-- lua source: @paradox/gamemode/librairies/utils/cl_ui_fallback.lua


Paradox.UI = Paradox.UI or {}
local UI = Paradox.UI

UI.Options = UI.Options or {
blur = false,
noise = false,
reducedMotion = true,
scale = 1,
}

local defaultColors = {
canvas = Color(24, 26, 29),
surface = Color(34, 37, 41),
raised = Color(46, 50, 56),
text = Color(240, 240, 240),
white = Color(255, 255, 255),
muted = Color(180, 184, 190),
line = Color(98, 105, 110),
gold = Color(222, 197, 139),
goldHover = Color(242, 219, 170),
goldDown = Color(222, 197, 139),
onGold = Color(16, 17, 19),
danger = Color(230, 110, 100),
dangerHover = Color(240, 130, 120),
success = Color(135, 200, 150),
info = Color(145, 185, 220),
warning = Color(235, 195, 110),
disabled = Color(120, 124, 130),
window = Color(32, 35, 40, 240),
popup = Color(34, 37, 41),
glass = Color(34, 37, 41, 220),
border = Color(255, 255, 255, 32),
input = Color(20, 22, 24, 230),
hover = Color(255, 255, 255, 16),
pressed = Color(0, 0, 0, 50),
selected = Color(80, 120, 170, 90),
rowSelected = Color(80, 120, 170, 110),
card = Color(38, 41, 46, 220),
rowSurface = Color(38, 41, 46, 220),
grid = Color(255, 255, 255, 28),
tableBorder = Color(255, 255, 255, 24),
divider = Color(255, 255, 255, 18),
blueLight = Color(145, 185, 220, 60),
goldLight = Color(222, 197, 139, 45),
transparent = Color(0, 0, 0, 0),
}

UI.Theme = UI.Theme or {
colors = defaultColors,
radius = {window = 0, card = 0, control = 0, checkbox = 0, media = 0},
fonts = {},
}
UI.Icons = UI.Icons or {}

local nativeFonts = {
display = "DermaLarge",
headline = "DermaLarge",
heading = "DermaLarge",
title = "DermaLarge",
title20 = "DermaLarge",
action = "DermaDefaultBold",
section = "DermaDefaultBold",
label14 = "DermaDefaultBold",
button = "DermaDefaultBold",
metaStrong12 = "DermaDefaultBold",
caption16 = "DermaDefaultBold",
}

local function drawable(w, h, color)
return w > 0 and h > 0 and color ~= nil and (color.a or 255) > 0
end

UI.Renderer = UI.Renderer or {
Rect = function(x, y, w, h, _, color)
if not drawable(w, h, color) then return end

surface.SetDrawColor(color)
surface.DrawRect(x, y, w, h)
end,
Outline = function(x, y, w, h, _, color, thickness)
if not drawable(w, h, color) then return end

surface.SetDrawColor(color)
surface.DrawOutlinedRect(x, y, w, h, thickness or 1)
end,
BeginMask = function() end,
EndMask = function() end,
}

function UI.Scale(value)
return math.floor(value * (UI.Options.scale or 1) + 0.5)
end

function UI.GetFont(role)
return nativeFonts[role] or "DermaDefault"
end

function UI.Create(className, parent)
return vgui.Create(className, parent)
end

function UI.Style(panel)
return panel
end

function UI.State(panel)
if not panel:IsEnabled() then return "disabled" end

if panel.Depressed or (panel.IsDown and panel:IsDown()) then return "pressed" end

if panel.m_bSelected or (panel.IsSelected and panel:IsSelected()) or (panel.GetToggle and panel:GetToggle()) then
return "selected"
end

if panel.HasFocus and panel:HasFocus() then return "focus" end

if panel.Hovered then return "hover" end

return "default"
end

function UI.Place(panel, x, y, w, h)
panel:SetPos(x, y)
panel:SetSize(math.max(1, w), math.max(1, h))
end

function UI.Icon()
return 0, 0
end

function UI.FadeTo(panel, alpha, _, done)
if not IsValid(panel) then return end

panel:SetAlpha(alpha)

if done then done(panel) end
end

function UI.Scroll(parent)
local panel = vgui.Create("DScrollPanel", parent)
panel:Dock(FILL)

return panel
end

function UI.TextEntry(parent, entry)
local frame = vgui.Create("EditablePanel", parent)
frame:SetTall(UI.Scale(32))
frame.Entry = entry or vgui.Create("DTextEntry", frame)

if frame.Entry:GetParent() ~= frame then frame.Entry:SetParent(frame) end

frame.Entry:Dock(NODOCK)
frame.Entry:SetPaintBackground(false)
frame.Entry:SetPaintBorderEnabled(false)
frame.Entry:SetDrawLanguageID(false)
frame.Entry:SetTextColor(UI.Theme.colors.text)
frame.Entry:SetCursorColor(UI.Theme.colors.text)
frame.OnMousePressed = function(self) self.Entry:RequestFocus() end
frame.PerformLayout = function(self, w, h)
self.Entry:SetPos(8, 0)
self.Entry:SetSize(math.max(w - 16, 1), h)
end

return frame
end

function UI.EmptyNotice(scrollPanel, text)
local label = vgui.Create("DLabel", scrollPanel:GetCanvas())
label:SetFont(UI.GetFont("body14"))
label:SetText(text)
label:SetWrap(true)
label:Dock(TOP)
label:DockMargin(8, 8, 8, 0)
label:SetTall(48)
label:SetTextColor(UI.Theme.colors.muted)

return label
end

function UI.EnableWindowDragging(panel, header)
header = header or panel.Header
local offsetX, offsetY
header:SetMouseInputEnabled(true)
header:SetCursor("sizeall")

if IsValid(panel.Title) then panel.Title:SetMouseInputEnabled(false) end

function panel:ConstrainToScreen()
local x, y = self:GetPos()
self:SetPos(
math.Clamp(x, 0, math.max(0, ScrW() - self:GetWide())),
math.Clamp(y, 0, math.max(0, ScrH() - self:GetTall()))
)
end

function header:OnMousePressed(button)
if button ~= MOUSE_LEFT then return end

local mouseX, mouseY = input.GetCursorPos()
local x, y = panel:GetPos()
offsetX, offsetY = mouseX - x, mouseY - y
self:MouseCapture(true)

return true
end

function header:OnCursorMoved()
if not offsetX then return end

local mouseX, mouseY = input.GetCursorPos()
panel:SetPos(mouseX - offsetX, mouseY - offsetY)
panel:ConstrainToScreen()
end

function header:OnMouseReleased(button)
if button ~= MOUSE_LEFT or not offsetX then return end

offsetX, offsetY = nil, nil
self:MouseCapture(false)
end
end

function UI.Window(title, width, height, draggable)
local panel = vgui.Create("EditablePanel")
panel:SetFocusTopLevel(true)
panel:SetSize(width, height)

panel.Surface = vgui.Create("DPanel", panel)
panel.Surface:SetZPos(-1)
panel.Surface:SetPos(0, 0)
panel.Surface:SetSize(width, height)
panel.Surface:SetMouseInputEnabled(false)
panel.Surface:SetKeyboardInputEnabled(false)
panel.Surface.Paint = function(self, w, h)
derma.SkinHook("Paint", "Frame", self, w, h)
end

panel.Header = vgui.Create("DPanel", panel)
panel.Header:SetPaintBackground(false)
panel.Header:Dock(TOP)
panel.Header:SetTall(28)

panel.Title = vgui.Create("DLabel", panel.Header)
panel.Title:SetText(title or "")
panel.Title:SetFont("DermaDefaultBold")
panel.Title:SetTextColor(color_white)

panel.CloseButton = vgui.Create("DButton", panel.Header)
panel.CloseButton:SetText("×")
panel.CloseButton.DoClick = function() panel:Close() end

panel.Body = vgui.Create("EditablePanel", panel)
panel.Body:SetFocusTopLevel(true)
panel.Body:Dock(FILL)
panel.Body:DockMargin(8, 6, 8, 8)

panel.Close = function(self)
if self.paradoxClosing then return end

self.paradoxClosing = true

if self.OnClose then self:OnClose() end

self:Remove()
end

panel.PerformLayout = function(self, w, h)
self.Surface:SetSize(w, h)
self.Title:SetPos(10, 4)
self.Title:SetSize(math.max(w - 44, 0), 20)
self.CloseButton:SetPos(w - 26, 3)
self.CloseButton:SetSize(22, 22)
end

panel:Center()
panel:MakePopup()

if draggable ~= false then UI.EnableWindowDragging(panel) end

return panel
end

