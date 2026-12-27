-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_choices.lua
local UI = Paradox.UI
local R, S, C = UI.Renderer, UI.Scale, UI.Theme.colors

local sizes = {
list = {504, 72},
tile = {244, 112},
switch = {260, 32},
selector = {504, 72}
}

local function layoutChoice(self, w, h)

local size = sizes[self.paradoxVariant]

if w == self.defaultWidth then w = S(size[1]) end

if h == self.defaultHeight then h = S(size[2]) end

self.defaultWidth, self.defaultHeight = S(size[1]), S(size[2])

if w ~= self:GetWide() or h ~= self:GetTall() then self:SetSize(w, h) end

local variant = self.paradoxVariant
local tile = variant == "tile" and h >= S(84)
local pad = math.min(S(variant == "tile" and 16 or 20), math.floor(h / 4), math.floor(w / 8))
local side = math.min(S(28), h - pad, w - pad * 2)
local left = pad
self.iconSize = side
self.iconY = tile and pad or math.floor((h - side) / 2)
self.iconX = pad

if variant == "switch" then
self.markX, self.markW = 0, math.min(w, S(52))
left = self.markW + S(12)
UI.Place(self.Label, left, 0, math.max(0, w - left), h)

return
end

if variant == "selector" then
side = math.min(S(204), math.floor(w * 0.46))
elseif self.paradoxIcon and not tile then
left = left + side + S(12)
end

self.markX, self.markW = w - pad - side, side

if tile then
local height = math.min(S(32), h - pad * 2 - side)
UI.Place(self.Label, left, h - pad - height, w - pad * 2, height)
else
UI.Place(self.Label, left, 0, math.max(0, self.markX - left - S(8)), h)
end
end

local function paintSwitch(x, y, w, h, on, accent, ink)
local gap = S(4)
local width, height = math.floor(w / 2) - gap, h - gap * 2
local thumb = x + (on and w - gap - width or gap)
local cx, cy = x + w * (on and 0.25 or 0.75), y + h / 2
local stroke = S(2)
R.Rect(x, y, w, h, 0, on and accent or C.input)

if not on then
R.Outline(x, y, w, h, 0, ink, stroke)
R.Outline(cx - S(5), cy - S(5), S(10), S(10), S(5), ink, stroke)
else
R.Rect(cx - stroke / 2, cy - S(5), stroke, S(10), 0, C.onGold)
end

R.Rect(thumb, y + gap, width, height, 0, on and C.input or ink)
local middle = thumb + width / 2
local grip = on and accent or C.input
R.Rect(middle - stroke, cy - S(3), 1, S(6), 0, grip)
R.Rect(middle + stroke, cy - S(3), 1, S(6), 0, grip)
end

local function paintSelector(x, y, w, h, on, accent, ink, text)
local half, pad = w / 2, S(3)
R.Rect(x, y, w, h, 0, C.input)
R.Rect(x + (on and half or 0) + pad, y + pad, half - pad * 2, h - pad * 2, 0, on and accent or C.line)

if half < S(32) then return end

local font = UI.GetFont("section")
local cy = y + h / 2
draw.SimpleText("OFF", font, x + half / 2, cy, on and ink or text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText("ON", font, x + half * 1.5, cy, on and C.onGold or ink, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function paintChoice(self, w, h)
local variant, on = self.paradoxVariant, self:GetChecked()
local state = UI.State(self)
local disabled, focus = state == "disabled", state == "focus"
local hot = state == "hover" or state == "pressed"
local accent = disabled and C.disabled or focus and C.focus or C.gold
local ink = disabled and C.disabled or hot and C.text or C.muted
local highlighted = (variant == "list" or variant == "tile") and on and not focus
local text = disabled and C.disabled or highlighted and C.gold or C.text
local x, width = self.markX, self.markW

if self.Label:GetTextColor() ~= text then self.Label:SetTextColor(text) end

if variant == "switch" then
local height = math.min(h, S(24))
paintSwitch(x, (h - height) / 2, width, height, on, accent, focus and C.focus or ink)

return
end

if focus then
R.Gradient(0, 0, w, h, 0, C.selected, C.raised)
R.Gradient(0, 0, w, h, 0, C.transparent, C.goldLight)
else
local fill = disabled and C.input or hot and C.hover or on and C.selected or C.surface
local edge = disabled and C.border or on and C.gold or hot and C.muted or C.border
R.Rect(0, 0, w, h, 0, fill)
R.Outline(0, 0, w, h, 0, edge)
end

if variant == "selector" then
local height = math.min(h, S(40))
paintSelector(x, (h - height) / 2, width, height, on, accent, ink, text)

return
end

if self.paradoxIcon then
UI.Icon(self.paradoxIcon, self.iconX, self.iconY, self.iconSize, disabled and C.disabled or C.text)
end

if not on then
R.Outline(x, self.iconY, width, width, 0, focus and C.focus or ink, S(2))

return
end

local glyph = math.min(S(20), width)
local inset = (width - glyph) / 2
R.Rect(x, self.iconY, width, width, 0, accent)
UI.Icon("check", x + inset, self.iconY + inset, glyph, C.onGold)

if variant == "tile" and not focus then R.Rect(0, h - S(3), w, S(3), 0, accent) end
end

local function selectPosition(self)
local x = self:CursorPos()

if x >= self.markX and x < self.markX + self.markW then
local on = x >= self.markX + self.markW / 2

if self:GetChecked() == on then return end
end

self:Toggle()
end

local function setLabel(self, text)
self.Label:SetText(text)
end

local function getLabel(self)
return self.Label:GetText()
end

local function choiceKey(self, key)
if self:IsEnabled() and (key == KEY_SPACE or key == KEY_ENTER) then self:Toggle() end
end

function UI.Choice(parent, label, checked, variant, onChange)
local size = sizes[variant]

if not size then error("Unknown Paradox choice: " .. tostring(variant), 2) end


local choice = UI.Style(vgui.Create("DCheckBox", parent), "ParadoxChoice")
choice.paradoxVariant = variant
choice.Label = UI.Create("DLabel", choice)
choice.Label:SetMouseInputEnabled(false)
choice.Label:SetFont(UI.GetFont(variant == "tile" and "action" or "body"))
choice.SetText, choice.GetText = setLabel, getLabel
choice:SetText(label)
choice:SetChecked(checked)
choice:SetDoubleClickingEnabled(false)
choice.PerformLayout = layoutChoice
choice.Paint = paintChoice
choice.OnKeyCodePressed = choiceKey
choice.defaultWidth, choice.defaultHeight = S(size[1]), S(size[2])
choice:SetSize(choice.defaultWidth, choice.defaultHeight)

if variant == "selector" then choice.DoClick = selectPosition end

if onChange then choice.OnChange = onChange end

choice:InvalidateLayout(true)

return choice
end

