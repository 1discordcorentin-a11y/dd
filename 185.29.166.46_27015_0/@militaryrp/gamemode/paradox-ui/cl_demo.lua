-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_demo.lua
local UI = Paradox.UI
local scale = UI.Scale
local demo
local DEFAULT_MESSAGE = "This is a local preview."
local DEFAULT_DURATION = 4
local illustrations = {info = "contact", success = "sector", warning = "access", danger = "payment"}
local MARGIN, GAP = 16, 12
local MIN_CELL_WIDTH, CELL_HEIGHT = 248, 56
local WIDTH, HEIGHT = 960, 692
local NATIVE_WIDTH, NATIVE_HEIGHT = 352, 156

local function fitWindow(frame, width, height)
local margin = scale(MARGIN) * 2
frame:SetSize(math.min(scale(width), ScrW() - margin), math.min(scale(height), ScrH() - margin))
frame:Center()
end

local function compareNative()
local frame = vgui.Create("DFrame")
frame:SetTitle("Native Derma")
frame:SetScreenLock(true)
fitWindow(frame, NATIVE_WIDTH, NATIVE_HEIGHT)

local button = vgui.Create("DButton", frame)
button:Dock(FILL)
button:SetText("Close native frame")
button.DoClick = function() frame:Close() end
frame:MakePopup()

return frame
end

local function heading(parent, text)
local label = UI.Create("DLabel", parent)
label:SetText(text)
label:SetFont(UI.GetFont("action"))

return label
end

local function toggle(button)
button:SetToggle(not button:GetToggle())
end

local function layoutGrid(controls, width, y, rowHeight, maxColumns)
local gap, height = scale(GAP), scale(rowHeight or CELL_HEIGHT)
local available = math.floor((width + gap) / (scale(MIN_CELL_WIDTH) + gap))
local columns = math.Clamp(available, 1, maxColumns or 3)
local cell = math.floor((width - gap * (columns - 1)) / columns)

for i, panel in ipairs(controls) do
local x = (i - 1) % columns * (cell + gap)
local row = math.floor((i - 1) / columns)
UI.Place(panel, x, y + row * (height + gap), cell, height)
end

return y + math.ceil(#controls / columns) * (height + gap)
end

local function openDemo()
if IsValid(demo) then
demo:MakePopup()

return
end

local window = UI.Window("Paradox UI", scale(WIDTH), scale(HEIGHT), true)
demo = window
local scroll = UI.Scroll(window.Body)
local content = vgui.Create("Panel", scroll:GetCanvas())
content:Dock(TOP)

local formTitle = heading(content, "NOTIFICATION")
local field = UI.TextEntry(content)
local entry = field.Entry
entry:SetPlaceholderText("Message")
local kind = UI.Create("DComboBox", content)
kind:SetSortItems(false)
kind:AddChoice("Information", "info")
kind:AddChoice("Success", "success")
kind:AddChoice("Warning", "warning")
kind:AddChoice("Error", "danger")

local enabled = UI.CheckBox(content, "Enable buttons", true)
local duration = UI.Slider(content, "Duration (seconds)", 1, 10, DEFAULT_DURATION, 0)

local function reset()
entry:SetText(DEFAULT_MESSAGE)
kind:ChooseOptionID(1)
duration:SetValue(DEFAULT_DURATION)
end

reset()
local toast, native, confirm

local function dismiss()
if IsValid(toast) then toast:Remove() end
end

local function preview()
if not enabled:GetChecked() then return end

dismiss()
local title, category = kind:GetSelected()
local message = entry:GetText()

if message == "" then message = DEFAULT_MESSAGE end

toast = UI.Toast(category, title, message, duration:GetValue(), illustrations[category])
end

entry.OnEnter = preview
local buttonTitle = heading(content, "BUTTONS")
local buttons = {}

local function add(variant, label, action)
local button = UI.Button(content, label, variant, action)
buttons[#buttons + 1] = button

return button
end

add("primary", "PREVIEW", preview)
add("secondary", "RESET FIELDS", reset)
add("ghost", "DISMISS", dismiss)
add("danger", "CLEAR TEXT", function()
if IsValid(confirm) then return end

confirm = UI.Confirm("Clear text", "Clear the current message?", "CLEAR", function()
if IsValid(entry) then entry:SetText("") end
end, true)
end)
add("join", "JOIN", toggle)
local hold = UI.HoldButton(content, "HOLD", 1.2, preview)
buttons[#buttons + 1] = hold
hold.paradoxDetail = "1.2 s"
local radio = add("radio", "CHANNEL", toggle)
radio.paradoxDetail = "01"
local shortcut = add("shortcut", "PREVIEW", preview)
shortcut.paradoxKey = "Enter"
local mission = add("mission", "MISSION", toggle)
mission.paradoxKey = "M"
add("split", "TYPE", function() kind:OpenMenu() end)
add("link", "NATIVE FRAME", function()
if IsValid(native) then
native:MakePopup()
else
native = compareNative()
end
end)

local pair = vgui.Create("Panel", content)
buttons[#buttons + 1] = pair
local icon = UI.Button(pair, "", "icon", reset)
icon.paradoxIcon = "refresh"
icon:SetTooltip("Reset fields")
local ptt = UI.Button(pair, "", "ptt", toggle)
ptt.paradoxIcon = "microphone"
ptt:SetTooltip("Toggle preview only")

function pair:PerformLayout(_, height)
UI.Place(icon, 0, 0, height, height)
UI.Place(ptt, height + scale(GAP), 0, height, height)
end

function enabled:OnChange(value)
for _, button in ipairs(buttons) do
if button ~= pair then button:SetEnabled(value) end
end

icon:SetEnabled(value)
ptt:SetEnabled(value)
end

local fields = {field, kind, enabled}
local choicesTitle = heading(content, "OPTIONS")
local choices = {
UI.Choice(content, "List", false, "list"),
UI.Choice(content, "Tile", true, "tile"),
UI.Choice(content, "Switch", true, "switch"),
UI.Choice(content, "Selector", false, "selector")
}
choices[1].paradoxIcon = "headphones"
choices[2].paradoxIcon = "pin"
local badge = UI.Badge(content, "LOCAL", "rank")
local progress = UI.Progress(content, duration:GetValue() / 10, "capture")

function duration:OnValueChanged(value)
progress:SetFraction(value / 10)
end

function content:PerformLayout(width)
UI.Place(formTitle, 0, 0, width, scale(32))
local y = layoutGrid(fields, width, scale(44))
UI.Place(duration, 0, y, width, scale(88))
UI.Place(progress, 0, y + scale(96), width, scale(8))
y = y + scale(120)
UI.Place(buttonTitle, 0, y, width, scale(32))
y = layoutGrid(buttons, width, y + scale(44))
UI.Place(choicesTitle, 0, y, width, scale(32))
badge:SetPos(width - badge:GetWide(), y + scale(2))
y = layoutGrid(choices, width, y + scale(44), 112, 2)
self:SetTall(y + scale(20))
end

local function resize()
fitWindow(window, WIDTH, HEIGHT)
content:InvalidateLayout(true)
scroll:InvalidateLayout(true)

if IsValid(native) then fitWindow(native, NATIVE_WIDTH, NATIVE_HEIGHT) end
end

function window:OnRemove()
hook.Remove("OnScreenSizeChanged", self)
hook.Remove("Paradox.UIScaleChanged", self)
dismiss()

if IsValid(kind) then kind:CloseMenu() end

if IsValid(native) then native:Close() end

if IsValid(confirm) then confirm:Close() end

demo = nil
end

hook.Add("OnScreenSizeChanged", window, resize)
hook.Add("Paradox.UIScaleChanged", window, resize)
resize()
end

concommand.Add("paradox_ui_demo", openDemo)

concommand.Add("paradox_ui_palette", function(_, _, args)
if not UI.SetPalette(args[1]) then
print("paradox_ui_palette [blue|green|firstlight]", UI.GetActivePalette())
end
end)

