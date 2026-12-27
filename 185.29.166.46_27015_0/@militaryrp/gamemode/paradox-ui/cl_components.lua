-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_components.lua
local UI = Paradox.UI

function UI.Button(parent, label, variant, onClick)
local button = UI.Create("DButton", parent)
button.paradoxVariant = variant
button:SetText(label)
button:SetFont(UI.GetFont("action"))

if variant == "icon" or variant == "ptt" then button:SetWide(button:GetTall()) end

if onClick then button.DoClick = onClick end

return button
end

function UI.CheckBox(parent, label, checked, onChange)
local checkbox = UI.Create("DCheckBoxLabel", parent)
checkbox:SetText(label)
checkbox:SetChecked(checked)
checkbox:SetTall(UI.Scale(32))

if onChange then checkbox.OnChange = onChange end

return checkbox
end

function UI.Slider(parent, label, minimum, maximum, value, decimals, onChange)
local slider = UI.Create("DNumSlider", parent)
slider:SetText(label)
slider:SetMinMax(minimum, maximum)
slider:SetDecimals(decimals or 0)
slider:SetValue(value)

if onChange then slider.OnValueChanged = onChange end

return slider
end

local function cancelHold(button)
if button.paradoxCancelHold then button.paradoxCancelHold() end

button.paradoxCancelHold = nil
button.paradoxProgress = 0

if not button:IsEnabled() and button.Depressed then
button.Depressed = nil
button:MouseCapture(false)
end
end

local function updateHold(button, progress)
if not button:IsEnabled() or not button:IsDown() or not button:IsHovered()
or not input.IsMouseDown(MOUSE_LEFT) then
cancelHold(button)

return
end

button.paradoxProgress = progress
end

function UI.HoldButton(parent, label, seconds, onComplete)
local button = UI.Button(parent, label, "hold")
button:SetDoubleClickingEnabled(false)
local press, release, exit = button.OnMousePressed, button.OnMouseReleased, button.OnCursorExited

local function complete(self)
self.paradoxCancelHold = nil
onComplete(self)
end

function button:OnMousePressed(code)
if code ~= MOUSE_LEFT or not self:IsEnabled() then return end

press(self, code)

if self:IsDown() then
self.paradoxCancelHold = UI.Animate(self, "hold", math.max(seconds, 0.1), updateHold, complete)
end
end

function button:OnMouseReleased(code)
if code ~= MOUSE_LEFT then return end

cancelHold(self)
release(self, code)
end

function button:OnCursorExited()
cancelHold(self)
exit(self)
end

return button
end

local progressRoles = {
health = "success", armour = "armour", stamina = "warning", xp = "text", capture = "gold"
}

function UI.Progress(parent, fraction, role)
local progress = UI.Create("DProgress", parent)
progress.paradoxFill = progressRoles[role]
progress:SetFraction(math.Clamp(fraction, 0, 1))

return progress
end

local badgeRoles = {rank = "text", equipped = "success", locked = "muted", faction = "gold"}

local function paintBadge(self, w, h)
local colors, renderer = UI.Theme.colors, UI.Renderer
local badge = self.paradoxBadge
local active = badge == "faction" or badge == "equipped"
renderer.Rect(0, 0, w, h, 0, badge == "faction" and colors.selected or colors.raised)
renderer.Outline(0, 0, w, h, 0, active and colors[badgeRoles[badge]] or colors.border, 1)
end

function UI.Badge(parent, label, variant)
local badge = UI.Create("DLabel", parent)
badge.paradoxBadge = variant or "rank"
badge:SetText(label)
badge:SetFont(UI.GetFont("meta"))
badge:SetContentAlignment(5)
badge:SetTextColor(UI.Theme.colors[badgeRoles[variant] or "text"])
badge:SizeToContentsX(UI.Scale(20))
badge:SetTall(UI.Scale(28))
badge.Paint = paintBadge

return badge
end

