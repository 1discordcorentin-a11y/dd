-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_confirm.lua
local UI = Paradox.UI
local WIDTH, HEIGHT, MAX_HEIGHT = 464, 232, 440

local function cancelFocused(window)
if window.paradoxClosing then return end

local focus = vgui.GetKeyboardFocus()

while IsValid(focus) do
if focus == window then
window:Close()

return false
end

focus = focus:GetParent()
end
end

local function dangerOutline(_, w, h)
UI.Renderer.Outline(0, 0, w, h, 0, UI.Theme.colors.danger, 1)
end

function UI.Confirm(title, message, actionLabel, onConfirm, danger)
local scale = UI.Scale
local window = UI.Window(title, scale(WIDTH), scale(HEIGHT))

if danger then window.PaintOver = dangerOutline end

local actions = vgui.Create("Panel", window.Body)
actions:Dock(BOTTOM)
local cancel = UI.Button(actions, "Cancel", "secondary", function() window:Close() end)
local accept = UI.Button(actions, actionLabel, danger and "danger" or "primary", function()
if not IsValid(window) or window.paradoxClosing or window:IsMarkedForDeletion() then return end

window:Close()
onConfirm()
end)

function actions:PerformLayout(w, h)
local gap = scale(12)
local left = math.floor((w - gap) / 2)
UI.Place(cancel, 0, 0, left, h)
UI.Place(accept, left + gap, 0, w - left - gap, h)
end

local scroll = UI.Scroll(window.Body)
scroll.paradoxCanvasPadding = 0
local body = UI.Create("DLabel", scroll:GetCanvas())
body:SetText(message)
body:SetWrap(true)
body:SetContentAlignment(7)
body:SetTextColor(UI.Theme.colors.muted)

local function resize()
local margin, padding = scale(16), scale(24)
local width = math.min(scale(WIDTH), ScrW() - 2 * margin)
local textWidth = width - 2 * padding
local fixed = scale(64) + 2 * padding + margin + scale(48)
actions:DockMargin(0, margin, 0, 0)
actions:SetTall(scale(48))
body:SetFont(UI.GetFont("body"))
body:SetWide(textWidth)
body:SizeToContentsY()
local height = math.max(scale(HEIGHT), fixed + body:GetTall())
height = math.min(height, scale(MAX_HEIGHT), ScrH() - 2 * margin)

if body:GetTall() > height - fixed then
body:SetWide(textWidth - scale(24))
body:SizeToContentsY()
end

window:SetSize(width, height)
window:Center()
scroll:InvalidateLayout(true)
end

function window:OnRemove()
hook.Remove("OnPauseMenuShow", self)
hook.Remove("OnScreenSizeChanged", self)
hook.Remove("Paradox.UIScaleChanged", self)
end

hook.Add("OnPauseMenuShow", window, cancelFocused)
hook.Add("OnScreenSizeChanged", window, resize)
hook.Add("Paradox.UIScaleChanged", window, resize)
resize()
window:DoModal()
window:RequestFocus()

return window
end

