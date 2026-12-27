-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_skin.lua
function Paradox.UI.InstallSkin(UI, prefix)
local R, T = UI.Renderer, UI.Theme
local C = T.colors
local isTactical = UI.IsTactical or function() return false end
local rootGlass = {radius = T.radius.window, color = C.window, root = true}
local sliderRailTop = Color(C.inputTop.r, C.inputTop.g, C.inputTop.b, 237)
local sliderRailBot = Color(C.raised.r, C.raised.g, C.raised.b, 237)
local sliderStart = Color(math.floor(C.goldDown.r * 0.78), math.floor(C.goldDown.g * 0.78), math.floor(C.goldDown.b * 0.78), 255)
local sliderHalo = Color(C.gold.r, C.gold.g, C.gold.b, 48)
local knobTop = Color(226, 232, 241, 255)
local knobBot = Color(187, 199, 214, 255)
local hoverAccentBorder = Color(C.gold.r, C.gold.g, C.gold.b, 130)
local dangerBorder = Color(C.danger.r, C.danger.g, C.danger.b, 138)
local primaryStroke = Color(C.goldHover.r, C.goldHover.g, C.goldHover.b, 166)
local scrollRail = Color(C.inputTop.r, C.inputTop.g, C.inputTop.b, 92)
local scrollGrip = Color(C.text.r, C.text.g, C.text.b, 76)
local scrollGripHover = Color(C.gold.r, C.gold.g, C.gold.b, 210)
local fieldBorder = Color(C.border.r, C.border.g, C.border.b, math.max(C.border.a, 78))

local function syncDerivedColors()
local isCarbon = UI.IsCarbon and UI.IsCarbon()
rootGlass.radius = UI.Scale(T.radius.window)
sliderRailTop.r, sliderRailTop.g, sliderRailTop.b, sliderRailTop.a = C.inputTop.r, C.inputTop.g, C.inputTop.b, isCarbon and 237 or 160
sliderRailBot.r, sliderRailBot.g, sliderRailBot.b, sliderRailBot.a = C.raised.r, C.raised.g, C.raised.b, isCarbon and 237 or 160
sliderStart.r = math.floor(C.goldDown.r * 0.78)
sliderStart.g = math.floor(C.goldDown.g * 0.78)
sliderStart.b = math.floor(C.goldDown.b * 0.78)
sliderStart.a = 255
sliderHalo.r, sliderHalo.g, sliderHalo.b, sliderHalo.a = C.gold.r, C.gold.g, C.gold.b, 48
hoverAccentBorder.r, hoverAccentBorder.g, hoverAccentBorder.b, hoverAccentBorder.a = C.gold.r, C.gold.g, C.gold.b, 130
dangerBorder.r, dangerBorder.g, dangerBorder.b, dangerBorder.a = C.danger.r, C.danger.g, C.danger.b, 138
primaryStroke.r, primaryStroke.g, primaryStroke.b, primaryStroke.a = C.goldHover.r, C.goldHover.g, C.goldHover.b, 166
scrollRail.r, scrollRail.g, scrollRail.b, scrollRail.a = C.inputTop.r, C.inputTop.g, C.inputTop.b, 92
scrollGrip.r, scrollGrip.g, scrollGrip.b, scrollGrip.a = C.text.r, C.text.g, C.text.b, 76
scrollGripHover.r, scrollGripHover.g, scrollGripHover.b, scrollGripHover.a = C.gold.r, C.gold.g, C.gold.b, 210
fieldBorder.r, fieldBorder.g, fieldBorder.b, fieldBorder.a = C.border.r, C.border.g, C.border.b, isCarbon and math.max(C.border.a, 78) or C.border.a
end
syncDerivedColors()

if hook and isfunction(hook.Add) then
hook.Add(prefix .. ".UIThemeChanged", prefix .. ".UI.Skin.Theme", syncDerivedColors)
hook.Add(prefix .. ".UIPaletteChanged", prefix .. ".UI.Skin.Palette", syncDerivedColors)
end

local SKIN = {
PrintName = prefix,
Author = prefix,
DermaVersion = 1,
fontFrame = UI.GetFont("caption16"),
fontTab = UI.GetFont("label14"),
fontCategoryHeader = UI.GetFont("label14"),
bg_color = C.surface,
bg_color_sleep = C.surface,
bg_color_dark = C.input,
bg_color_bright = C.raised,
frame_border = C.border,
control_color = C.glass,
control_color_highlight = C.hover,
control_color_active = C.selected,
control_color_bright = C.gold,
control_color_dark = C.input,
bg_alt1 = C.transparent,
bg_alt2 = C.transparent,
listview_hover = C.hover,
listview_selected = C.selected,
text_bright = C.white,
text_normal = C.text,
text_dark = C.text,
text_highlight = C.gold,
combobox_selected = C.selected,
panel_transback = C.card,
tooltip = C.window,
colPropertySheet = C.card,
colTab = C.selected,
colTabInactive = C.transparent,
colTabShadow = C.transparent,
colTabText = C.text,
colTabTextInactive = C.text,
colCollapsibleCategory = C.card,
colCategoryText = C.text,
colCategoryTextInactive = C.muted,
colNumberWangBG = C.input,
colTextEntryBG = C.input,
colTextEntryBorder = C.border,
colTextEntryText = C.text,
colTextEntryTextHighlight = C.selected,
colTextEntryTextCursor = C.gold,
colTextEntryTextPlaceholder = C.muted,
colNumSliderNotch = C.line,
colMenuBG = C.window,
colMenuBorder = C.border,
}

SKIN.Colours = {
Window = {TitleActive = C.text, TitleInactive = C.muted},
Button = {Normal = C.text, Hover = C.white, Down = C.text, Disabled = C.disabled},
Tab = {
Active = {Normal = C.text, Hover = C.white, Down = C.text, Disabled = C.disabled},
Inactive = {Normal = C.muted, Hover = C.text, Down = C.text, Disabled = C.disabled},
},
Label = {Default = C.text, Bright = C.white, Dark = C.text, Highlight = C.gold},
Tree = {Lines = C.grid, Normal = C.text, Hover = C.white, Selected = C.gold},
Properties = {
Line_Normal = C.transparent, Line_Selected = C.selected, Line_Hover = C.hover,
Title = C.text, Column_Normal = C.transparent, Column_Selected = C.selected,
Column_Hover = C.hover, Column_Disabled = C.input, Border = C.grid,
Label_Normal = C.text, Label_Selected = C.gold, Label_Hover = C.white, Label_Disabled = C.disabled,
},
TooltipText = C.text,
}
local categoryLine = {
Text = C.text, Text_Hover = C.white, Text_Selected = C.gold, Text_Disabled = C.disabled,
Button = C.transparent, Button_Hover = C.hover, Button_Selected = C.selected, Button_Disabled = C.input,
}
SKIN.Colours.Category = {Header = C.text, Header_Closed = C.muted, Line = categoryLine, LineAlt = categoryLine}

local function Surface(w, h, radius, color, border)
R.Rect(0, 0, w, h, UI.Scale(radius), color)
if border then R.Outline(0, 0, w, h, UI.Scale(radius), border, 1) end
end

local function CarbonBox(panel, w, h, radius, topCol, botCol, borderCol, topSpec)
local rad = UI.Scale(radius)

if R.CarbonGradient then
local spec = (UI.IsCarbon and UI.IsCarbon()) and topSpec or nil
R.CarbonGradient(0, 0, w, h, rad, topCol, botCol, borderCol, spec, panel)

return
end

R.Rect(0, 0, w, h, rad, topCol)
if borderCol then R.Outline(0, 0, w, h, rad, borderCol, 1) end
end

local function Icon(panel, name, w, h, color)
local size = math.min(UI.Scale(20), math.max(8, math.min(w, h) - UI.Scale(8)))
UI.Icon(name, (w - size) * 0.5, (h - size) * 0.5, size, color or (panel:IsEnabled() and C.text or C.disabled))
end

local function Control(panel, w, h)
local state = UI.State(panel)

if state == "disabled" then
CarbonBox(panel, w, h, T.radius.control, C.disabledTop, C.disabledBot, C.border)

return state
end

if state == "selected" then
CarbonBox(panel, w, h, T.radius.control, C.selectedTop, C.selectedBot, C.gold, C.topSpecular)

return state
end

if state == "pressed" then
CarbonBox(panel, w, h, T.radius.control, C.controlPressedTop, C.controlPressedBot, C.border)

return state
end

if state == "hover" then
CarbonBox(
panel, w, h, T.radius.control, C.controlHoverTop, C.controlHoverBot, hoverAccentBorder, C.topSpecular
)

return state
end

CarbonBox(
panel, w, h, T.radius.control, C.controlTop, C.controlBot,
state == "focus" and C.gold or C.border, C.topSpecular
)

return state
end

local function RecessedField(panel, w, h, target)
local paintPanel = target or panel
local state = UI.State(panel)

if isTactical() then
local invalid = panel.paradoxError and state ~= "disabled"
local fill = invalid and C.errorTint or state == "focus" and C.selected or C.input
local edge = state == "focus" and C.focus or state == "hover" and C.muted or C.border
Surface(w, h, T.radius.control, fill, invalid and C.danger or edge)

return state
end

if state == "disabled" then
CarbonBox(paintPanel, w, h, T.radius.control, C.disabledTop, C.disabledBot, C.border)

return state
end

if state == "focus" then
CarbonBox(paintPanel, w, h, T.radius.control, C.surfaceTop, C.surfaceBot, C.gold, C.topSpecular)

return state
end

CarbonBox(
paintPanel, w, h, T.radius.control, C.inputTop, C.inputBot,
state == "hover" and hoverAccentBorder or fieldBorder
)

return state
end

local function SheetTab(panel, w, h, active)
local state = UI.State(panel)

if isTactical() then
if state == "disabled" then return C.disabled end

local focused = panel:HasFocus()
local radius = UI.Scale(T.radius.control)

if active or focused then
R.Rect(0, 0, w, h, radius, C.selected)
elseif state == "hover" or state == "pressed" then
R.Rect(0, 0, w, h, radius, state == "hover" and C.hover or C.pressed)
end

if active then
local mark = UI.Scale(3)

if panel.paradoxColumnTab then
R.Rect(0, 0, mark, h, 0, C.gold)
else
R.Rect(0, h - mark, w, mark, 0, C.gold)
end
end

if focused then R.Gradient(0, 0, w, h, radius, C.transparent, C.goldLight, nil, panel) end

return active and C.gold or C.text
end

if state == "disabled" then
CarbonBox(panel, w, h, T.radius.control, C.disabledTop, C.disabledBot, C.border)

return
end

if active then
CarbonBox(panel, w, h, T.radius.control, C.selectedTop, C.selectedBot, C.gold, C.topSpecular)

return
end

if state == "pressed" then
CarbonBox(panel, w, h, T.radius.control, C.controlPressedTop, C.controlPressedBot, C.border)

return
end

if state == "hover" then
CarbonBox(
panel, w, h, T.radius.control, C.controlHoverTop, C.controlHoverBot, hoverAccentBorder, C.topSpecular
)

return
end

CarbonBox(
panel, w, h, T.radius.control, C.controlTop, C.controlBot,
state == "focus" and C.gold or C.border, C.topSpecular
)
end

function SKIN:PaintPanel(panel, w, h)
if panel.paradoxSurface == "none" then return end

if panel.paradoxRoot then
rootGlass.radius = UI.Scale(T.radius.window)
R.Glass(panel, w, h, rootGlass)

return
end

if not panel.m_bBackground then return end

if panel.m_bgColor then
Surface(w, h, T.radius.card, panel.m_bgColor, C.border)

return
end

if panel.paradoxSurface == "solid" then
CarbonBox(panel, w, h, T.radius.card, C.surface, C.canvas, C.border)

return
end

CarbonBox(panel, w, h, T.radius.card, C.surfaceTop, C.surfaceBot, C.border, C.topSpecular)
end

function SKIN:PaintFrame(panel, w, h)
if panel.paradoxRoot or not panel.paradoxClass then
rootGlass.radius = UI.Scale(T.radius.window)
R.Glass(panel, w, h, rootGlass)

return
end

CarbonBox(panel, w, h, T.radius.window, C.surfaceTop, C.surfaceBot, C.border, C.topSpecular)
end

function SKIN:PaintShadow() end

local function PaintTableHeader(panel, w, h, state, duration)
if not panel.paradoxTableHeader then
if R.CarbonGradient then
R.CarbonGradient(0, 0, w, h, 0, C.controlTop, C.controlBot, nil, nil, panel)
else
R.Rect(0, 0, w, h, 0, C.surface)
end
end

local overlay = (state == "hover" or state == "pressed") and C.hover or C.transparent
R.Rect(0, 0, w, h, 0, UI.TransitionColor(panel, "buttonOverlay", overlay, duration))
surface.SetDrawColor(C.grid)
local column = panel:GetParent()
local columns = column:GetParent().Columns
if columns[#columns] ~= column then surface.DrawRect(w - 1, 0, 1, h) end
surface.DrawRect(0, h - 1, w, 1)
end

function SKIN:PaintButton(panel, w, h)
local state = UI.State(panel)
local text = state == "disabled" and C.disabled or C.text
local duration = state == "pressed" and 0.08 or 0.14
local parent = panel:GetParent()
if IsValid(parent) and parent.ClassName == "DMenuBar" then
local menu = panel.paradoxMenu or parent.Menus[panel:GetText()]
local opened = panel:IsEnabled() and IsValid(menu) and menu:IsVisible()
local inset = UI.Scale(panel.paradoxMenuBarButton and 0 or 2)
local radius = UI.Scale(panel.paradoxMenuBarButton and 8 or 6)
local rw, rh = w - inset * 2, h - inset * 2
if isTactical() and (opened or state == "focus") then
Surface(w, h, T.radius.control, C.selected)
text = opened and C.gold or C.focus
elseif isTactical() and (state == "hover" or state == "pressed") then
Surface(w, h, T.radius.control, C.hover)
elseif opened then
if R.CarbonGradient then
local spec = (UI.IsCarbon and UI.IsCarbon()) and C.topSpecular or nil
R.CarbonGradient(inset, inset, rw, rh, radius, C.selectedTop, C.selectedBot, C.gold, spec, panel)
else
R.Rect(inset, inset, rw, rh, radius, C.selectedTop)
R.Outline(inset, inset, rw, rh, radius, C.gold, 1)
end

text = C.gold
elseif state == "hover" or state == "pressed" then
if R.CarbonGradient then
R.CarbonGradient(
inset, inset, rw, rh, radius, C.controlHoverTop, C.controlHoverBot, C.border, nil, panel
)
else
R.Rect(inset, inset, rw, rh, radius, C.hover)
end
elseif state == "focus" then
R.Outline(inset, inset, rw, rh, radius, C.gold, 1)
end
elseif panel.paradoxColumnTab then
local active = panel:IsSelected()
local owner = panel.paradoxColumnOwner
if IsValid(owner) then active = owner:GetActiveButton() == panel end
text = SheetTab(panel, w, h, active) or text
elseif panel.paradoxTableHeader or (IsValid(parent)
and (parent.ClassName == "DListView_Column" or parent.ClassName == "DListView_ColumnPlain")) then
if isTactical() then
local highlighted = state == "hover" or state == "pressed" or state == "focus"
R.Rect(0, 0, w, h, 0, highlighted and C.hover or C.canvas)
text = state == "disabled" and C.disabled or highlighted and C.text or C.muted
else
PaintTableHeader(panel, w, h, state, duration)
end
elseif isTactical() and (panel.m_bBackground or panel.paradoxVariant) then
text = UI.PaintButtonFace(panel, w, h, state)
elseif panel.m_bBackground then
if panel.paradoxVariant == "primary" then
if state == "disabled" then
CarbonBox(panel, w, h, T.radius.control, C.disabledTop, C.disabledBot, C.border)
text = C.disabled
elseif state == "pressed" then
CarbonBox(panel, w, h, T.radius.control, C.goldDown, C.goldDownBot, primaryStroke)
text = C.onGold
elseif state == "hover" then
CarbonBox(panel, w, h, T.radius.control, C.goldHover, C.goldHoverBot, primaryStroke, C.topSpecular)
text = C.onGold
else
CarbonBox(
panel, w, h, T.radius.control, C.gold, C.goldBot,
state == "focus" and C.white or primaryStroke, C.topSpecular
)
text = C.onGold
end
elseif panel.paradoxVariant == "danger" then
if state == "disabled" then
CarbonBox(panel, w, h, T.radius.control, C.disabledTop, C.disabledBot, C.border)
text = C.disabled
else
CarbonBox(
panel, w, h, T.radius.control, C.dangerTop, C.dangerBot,
state == "focus" and C.gold or dangerBorder, C.topSpecular
)

if state == "hover" or state == "pressed" then
R.Rect(0, 0, w, h, UI.Scale(T.radius.control), C.hover)
end

text = C.danger
end
else
Control(panel, w, h)
end
elseif panel.paradoxIcon then
local overlay = (state == "hover" or state == "pressed") and C.hover or C.transparent
R.Rect(0, 0, w, h, UI.Scale(T.radius.control), UI.TransitionColor(panel, "buttonOverlay", overlay, duration))
end
panel:SetTextStyleColor(text)
panel:UpdateFGColor()
if panel.paradoxIcon then
Icon(panel, panel.paradoxIcon, w, h, isTactical() and text or nil)
end
end

function SKIN:PaintTextEntry(panel, w, h)
if panel.m_bBackground then RecessedField(panel, w, h) end
local text = panel:IsEnabled() and panel:GetTextColor() or C.disabled

if isTactical() and panel.paradoxError and panel:IsEnabled() then text = C.danger end
local placeholder = panel:GetPlaceholderText()
if placeholder and placeholder ~= "" and panel:GetText() == "" then
if string.sub(placeholder, 1, 1) == "#" then placeholder = language.GetPhrase(string.sub(placeholder, 2)) end
local multiline = panel:IsMultiline()
draw.SimpleText(placeholder, panel:GetFont(), panel.paradoxTextInset or 3, multiline and 1 or h * 0.5,
panel:GetPlaceholderColor(), TEXT_ALIGN_LEFT, multiline and TEXT_ALIGN_TOP or TEXT_ALIGN_CENTER)
end
panel:DrawTextEntryText(text, panel:GetHighlightColor(), panel:GetCursorColor())
end

function SKIN:PaintTextEntryFrame(panel, w, h)
RecessedField(panel.Entry, w, h, panel)
end

function SKIN:PaintCheckBox(panel, w, h)
local size = math.min(w, h, UI.Scale(20))
local x, y = (w - size) * 0.5, (h - size) * 0.5
local rad = UI.Scale(T.radius.checkbox)
local checked, enabled = panel:GetChecked(), panel:IsEnabled()

if isTactical() then
local focused = enabled and panel:HasFocus()
local edge = not enabled and C.border or panel.Hovered and C.gold or C.muted

if focused then R.Outline(x, y, size, size, rad, C.focus, 1) end

local side = math.max(1, size - (focused and UI.Scale(4) or 0))
x, y = (w - side) * 0.5, (h - side) * 0.5

if checked then
local glyph = math.min(side, UI.Scale(14))
R.Rect(x, y, side, side, rad, enabled and C.gold or C.disabled)
UI.Icon("check", (w - glyph) * 0.5, (h - glyph) * 0.5, glyph, C.onGold)
else
R.Rect(x, y, side, side, rad, C.input)
R.Outline(x, y, side, side, rad, edge, 1)
end

return
end
if not enabled then
if R.CarbonGradient then
R.CarbonGradient(x, y, size, size, rad, C.disabledTop, C.disabledBot, C.border, nil, panel)
else
R.Rect(x, y, size, size, rad, C.disabledTop)
R.Outline(x, y, size, size, rad, C.border, 1)
end
elseif checked then
if R.CarbonGradient then
R.CarbonGradient(x, y, size, size, rad, C.gold, C.goldBot, primaryStroke, C.topSpecular, panel)
else
R.Rect(x, y, size, size, rad, C.gold)
R.Outline(x, y, size, size, rad, primaryStroke, 1)
end

local glyph = math.min(size, UI.Scale(16))
UI.Icon("check", x + (size - glyph) * 0.5, y + (size - glyph) * 0.5, glyph, C.onGold)
else
if R.CarbonGradient then
R.CarbonGradient(
x, y, size, size, rad, C.inputTop, C.inputBot,
panel.Hovered and hoverAccentBorder or C.border, nil, panel
)
else
R.Rect(x, y, size, size, rad, C.inputTop)
R.Outline(x, y, size, size, rad, C.border, 1)
end
end
if panel:HasFocus() then R.Outline(x, y, size, size, rad, C.gold, 2) end
end

function SKIN:PaintRadioButton(panel, w, h)
local size = math.min(w, h)
local x, y = (w - size) * 0.5, (h - size) * 0.5
R.Rect(x, y, size, size, size * 0.5, C.input)
R.Outline(x, y, size, size, size * 0.5, panel:IsEnabled() and C.border or C.disabled, 1)
if panel:GetChecked() then
R.Rect(x + size * 0.25, y + size * 0.25, size * 0.5, size * 0.5, size * 0.25, C.gold)
end
end

function SKIN:PaintExpandButton(panel, w, h)
local opened, closed = "minus", "plus"
if panel.paradoxTreeExpander then opened, closed = "chevron_down", "chevron_right" end
Icon(panel, panel:GetExpanded() and opened or closed, w, h)
end

function SKIN:PaintMenu(panel, w, h)
if isTactical() then return Surface(w, h, T.radius.card, C.popup, C.border) end
if prefix == "Paradox" and panel.paradoxComboMenu then
return Surface(w, h, T.radius.card, C.popup, C.line)
end
if panel.paradoxMenuBarMenu or not panel.paradoxClass then
rootGlass.radius = UI.Scale(T.radius.card)
R.Glass(panel, w, h, rootGlass)
R.Outline(0, 0, w, h, rootGlass.radius, C.border, 1)
return
end
CarbonBox(panel, w, h, T.radius.card, C.surfaceTop, C.surfaceBot, C.border, C.topSpecular)
end

function SKIN:PaintMenuSpacer(panel, w, h)
surface.SetDrawColor(C.grid)
surface.DrawRect(0, math.floor(h * 0.5), w, 1)
end

function SKIN:PaintMenuOption(panel, w, h)
if isTactical() then
local selected = panel:GetChecked() or panel.m_bSelected
local enabled = panel:IsEnabled()
local highlight = panel.Hovered or panel.Highlight or panel:HasFocus()

if enabled and (selected or highlight) then
Surface(w, h, T.radius.control, selected and C.selected or C.hover)
end

panel:SetTextStyleColor(not enabled and C.disabled or selected and C.gold or C.text)
panel:UpdateFGColor()
elseif panel:IsEnabled() and (panel.Hovered or panel.Highlight) then
CarbonBox(panel, w, h, T.radius.control, C.selectedTop, C.selectedBot, C.gold, C.topSpecular)
end
if panel:GetChecked() then
local size = math.min(UI.Scale(16), h)
UI.Icon("check", UI.Scale(6), (h - size) * 0.5, size, panel:IsEnabled() and C.gold or C.disabled)
end
end

function SKIN:PaintMenuRightArrow(panel, w, h) Icon(panel, "chevron_right", w, h) end
function SKIN:PaintWindowCloseButton(panel, w, h)
if panel.m_bBackground then Control(panel, w, h) end
Icon(panel, "close", w, h)
end
function SKIN:PaintWindowMinimizeButton(panel, w, h) Icon(panel, "minimize", w, h) end
function SKIN:PaintWindowMaximizeButton(panel, w, h) Icon(panel, "maximize", w, h) end
function SKIN:PaintButtonDown(panel, w, h) Icon(panel, "chevron_down", w, h) end
function SKIN:PaintButtonUp(panel, w, h) Icon(panel, "chevron_up", w, h) end
function SKIN:PaintButtonLeft(panel, w, h) Icon(panel, "chevron_left", w, h) end
function SKIN:PaintButtonRight(panel, w, h) Icon(panel, "chevron_right", w, h) end
SKIN.PaintNumberUp = SKIN.PaintButtonUp
SKIN.PaintNumberDown = SKIN.PaintButtonDown
function SKIN:PaintComboDownArrow(panel, w, h)
local combo = panel.ComboBox or panel
local open = IsValid(combo) and combo.IsMenuOpen and combo:IsMenuOpen()
local color = isTactical() and open and combo:IsEnabled() and C.onGold or nil
Icon(combo, open and "chevron_up" or "chevron_down", w, h, color)
end

function SKIN:PaintComboBox(panel, w, h)
if isTactical() then
local enabled = panel:IsEnabled()
local open = enabled and panel:IsMenuOpen()
local hover = enabled and panel.Hovered
local focused = enabled and panel:HasFocus()
local button = panel.DropButton
local width = math.Clamp((w - button:GetX()) * 2 - button:GetWide(), 0, w)
local fill = not enabled and C.input or open and C.selected or hover and C.hover or C.raised
local edge = open and C.gold or focused and C.focus or nil
Surface(w, h, T.radius.control, fill, edge)
R.Rect(w - width, 0, width, h, UI.Scale(T.radius.control), open and C.gold or C.hover)
R.Rect(0, 0, UI.Scale(open and 4 or 2), h, 0, edge or C.border)
panel:SetTextStyleColor(enabled and C.text or C.disabled)
panel:UpdateFGColor()

return
end
local hasChoice = panel.GetSelectedID and panel:GetSelectedID() ~= nil
if not hasChoice and panel.GetValue then
local val = panel:GetValue()
hasChoice = isstring(val) and val ~= ""
end
if hasChoice or (panel.IsMenuOpen and panel:IsMenuOpen()) then
Control(panel, w, h)
else
RecessedField(panel, w, h)
end
end

function SKIN:PaintVScrollBar(panel, w, h)
local width = math.min(UI.Scale(3), w)
R.Rect((w - width) * 0.5, 0, width, h, width * 0.5, scrollRail)
end

function SKIN:PaintHScrollBar(panel, w, h)
local height = math.min(UI.Scale(3), h)
R.Rect(0, (h - height) * 0.5, w, height, height * 0.5, scrollRail)
end

function SKIN:PaintScrollBarGrip(panel, w, h)
local fill = (panel.Depressed or panel.Hovered) and scrollGripHover or scrollGrip
local bar = panel:GetParent()
local vertical = h >= w


if IsValid(bar) and (bar.btnUp or bar.btnLeft) then vertical = bar.btnUp ~= nil end

if vertical then
local width = math.min(UI.Scale(4), w)
R.Rect((w - width) * 0.5, 2, width, math.max(0, h - 4), width * 0.5, fill)
else
local height = math.min(UI.Scale(4), h)
R.Rect(2, (h - height) * 0.5, math.max(0, w - 4), height, height * 0.5, fill)
end
end

function SKIN:PaintPropertySheet(panel, w, h)
if isTactical() then return Surface(w, h, T.radius.card, C.input) end

CarbonBox(panel, w, h, T.radius.card, C.surfaceTop, C.surfaceBot, C.border, C.topSpecular)

if not panel.paradoxClass then return end

local padding = UI.Scale(12)
local width = math.max(0, w - padding * 2)
local rad = UI.Scale(T.radius.card)

if R.CarbonGradient then
R.CarbonGradient(
padding, padding, width, UI.Scale(48), rad, C.controlTop, C.controlBot, C.divider, nil, panel
)
R.CarbonGradient(
padding, UI.Scale(72), width, math.max(0, h - UI.Scale(84)), rad, C.inputTop, C.inputBot,
C.divider, nil, panel
)
else
R.Rect(padding, padding, width, UI.Scale(48), rad, C.input)
R.Rect(padding, UI.Scale(72), width, math.max(0, h - UI.Scale(84)), rad, C.input)
end
end

function SKIN:PaintTab(panel, w, h)
local text = SheetTab(panel, w, h, panel:IsActive())

if text then
panel:SetTextStyleColor(text)
panel:UpdateFGColor()
end
end
SKIN.PaintActiveTab = SKIN.PaintTab

function SKIN:PaintColumnSheet(panel, w, h)
if isTactical() then return Surface(w, h, T.radius.card, C.input) end

CarbonBox(panel, w, h, T.radius.card, C.surfaceTop, C.surfaceBot, C.border, C.topSpecular)
local padding, nav = UI.Scale(12), UI.Scale(160)
local rad = UI.Scale(T.radius.card)

if R.CarbonGradient then
R.CarbonGradient(
padding, padding, nav, math.max(0, h - padding * 2), rad, C.inputTop, C.inputBot, C.divider, nil, panel
)
R.CarbonGradient(
UI.Scale(184), padding, math.max(0, w - UI.Scale(196)), math.max(0, h - padding * 2),
rad, C.inputTop, C.inputBot, C.divider, nil, panel
)
else
R.Rect(padding, padding, nav, math.max(0, h - padding * 2), rad, C.input)
R.Rect(
UI.Scale(184), padding, math.max(0, w - UI.Scale(196)), math.max(0, h - padding * 2),
rad, C.input
)
end
end

local function BubblePath(panel, w, h)
local tail = UI.Scale(8)
local body = math.max(0, h - tail)
local radius = math.min(UI.Scale(T.radius.card), w * 0.5, body * 0.5)
local half = math.min(tail, math.max(0, (w - radius * 2) * 0.5))
local center = math.Clamp(isnumber(panel.Center) and panel.Center or w * 0.5, radius + half, w - radius - half)
local path = panel.paradoxBubblePath
if path and path.w == w and path.h == h and path.center == center and path.radius == radius then return path end

path = {w = w, h = h, center = center, radius = radius, body = body, points = {}}
local points = path.points
local function point(x, y) points[#points + 1] = {x = x, y = y} end
local function corner(x, y, first)
for step = 0, 8 do
local angle = math.rad(first + step * 90 / 8)
point(x + math.cos(angle) * radius, y + math.sin(angle) * radius)
end
end
corner(w - radius, radius, 270)
corner(w - radius, body - radius, 0)
point(center + half, body)
point(center, h)
point(center - half, body)
corner(radius, body - radius, 90)
corner(radius, radius, 180)
path.tail = {{x = center - half, y = body}, {x = center + half, y = body}, {x = center, y = h}}
panel.paradoxBubblePath = path
return path
end

function SKIN:PaintBubbleContainer(panel, w, h)
if w <= 0 or h <= UI.Scale(8) then return end
local path = BubblePath(panel, w, h)
local fill = panel:GetBackgroundColor()
R.Rect(0, 0, w, path.body, path.radius, fill)
draw.NoTexture()
surface.SetDrawColor(fill)
surface.DrawPoly(path.tail)
surface.SetDrawColor(C.border)

for index, from in ipairs(path.points) do
local to = path.points[index % #path.points + 1]
surface.DrawLine(from.x, from.y, to.x, to.y)
end
end

local function SelectorSelected(panel)
local owner = panel.paradoxSelectorOwner
return panel.m_bSelected or panel:IsSelected() or panel:GetToggle()
or (IsValid(owner) and (owner.SelectedIcon == panel or owner.SelectedMaterial == panel))
end

function SKIN:PaintSelectorTile(panel, w, h)
local selected, state = SelectorSelected(panel), UI.State(panel)

if state == "disabled" then
CarbonBox(panel, w, h, T.radius.card, C.disabledTop, C.disabledBot)
elseif selected then
CarbonBox(panel, w, h, T.radius.card, C.selectedTop, C.selectedBot, nil, C.topSpecular)
elseif state == "hover" then
CarbonBox(panel, w, h, T.radius.card, C.controlHoverTop, C.controlHoverBot, nil, C.topSpecular)
elseif state == "pressed" then
CarbonBox(panel, w, h, T.radius.card, C.controlPressedTop, C.controlPressedBot)
else
CarbonBox(panel, w, h, T.radius.card, C.controlTop, C.controlBot, nil, C.topSpecular)
end
end

function SKIN:PaintSelectorOverlay(panel, w, h)
local selected, state = SelectorSelected(panel), UI.State(panel)
local border = (selected or state == "focus") and C.gold or (state == "hover" and hoverAccentBorder or C.border)
if state == "disabled" then border = C.disabled end
R.Outline(0, 0, w, h, UI.Scale(T.radius.card), border, 1)
if selected then
local badge = UI.Scale(18)
local bx, by = w - badge - UI.Scale(6), UI.Scale(6)
R.Rect(bx, by, badge, badge, badge * 0.5, C.gold)
local glyph = UI.Scale(11)
UI.Icon("check", bx + (badge - glyph) * 0.5, by + (badge - glyph) * 0.5, glyph, C.onGold)
end
end

function SKIN:PaintTree(panel, w, h)
if panel.m_bBackground then
if panel.paradoxFileTree then
CarbonBox(panel, w, h, T.radius.card, C.inputTop, C.inputBot, C.tableBorder)
else
CarbonBox(panel, w, h, T.radius.card, C.surfaceTop, C.surfaceBot, C.tableBorder)
end
end
end

function SKIN:PaintTreeNode(panel, w, h)
if not panel.m_bDrawLines then return end
local center = math.floor(panel:GetLineHeight() * 0.5)
local indent = UI.Scale(10)
if not panel.paradoxClass and IsValid(panel.Expander) then
local x, y = panel.Expander:GetPos()
local width, height = panel.Expander:GetSize()
indent, center = math.floor(x + width * 0.5), math.floor(y + height * 0.5)
end
surface.SetDrawColor(C.grid)
surface.DrawRect(indent, 0, 1, panel.m_bLastChild and center or h)
surface.DrawRect(indent, center, UI.Scale(8), 1)
end

function SKIN:PaintTreeNodeButton(panel, w, h)
local text = self.Colours.Tree.Normal

if panel.m_bSelected or panel:IsSelected() then
CarbonBox(panel, w, h, T.radius.control, C.selectedTop, C.selectedBot, nil, C.topSpecular)
text = self.Colours.Tree.Selected
elseif panel.Hovered then
CarbonBox(panel, w, h, T.radius.control, C.controlHoverTop, C.controlHoverBot)
text = self.Colours.Tree.Hover
end

panel:SetTextStyleColor(text)
panel:UpdateFGColor()
end

function SKIN:PaintSelection(panel, w, h)
CarbonBox(panel, w, h, T.radius.control, C.selectedTop, C.selectedBot, C.gold)
end

function SKIN:PaintSlider(panel, w, h)
local tactical = isTactical()
local inset = UI.Scale(8)
if tactical or not panel.paradoxClass then
inset = panel:GetTrapInside() and panel.Knob:GetWide() * 0.5 or 0
end
local height = tactical and math.min(h, UI.Scale(4)) or UI.Scale(8)
local width, y = math.max(0, w - inset * 2), (h - height) * 0.5
local value = math.Clamp(panel:GetSlideX(), 0, 1)
if tactical then
R.Rect(inset, y, width, height, 0, C.border)
if value > 0 then R.Rect(inset, y, width * value, height, 0, panel:IsEnabled() and C.gold or C.disabled) end

return
end

if R.CarbonGradient then
R.CarbonGradient(inset, y, width, height, height * 0.5, sliderRailTop, sliderRailBot, C.divider, nil, panel)
else
R.Rect(inset, y, width, height, height * 0.5, sliderRailTop)
end

if width * value > 0 then
if panel:IsEnabled() then
R.Gradient(inset, y, width * value, height, height * 0.5, sliderStart, C.goldHover, nil, panel)
else
R.Rect(inset, y, width * value, height, height * 0.5, C.disabled)
end
end
end

function SKIN:PaintNumSlider(panel, w, h)
self:PaintSlider(panel, w, h)
end

function SKIN:PaintSliderKnob(panel, w, h)
local active = panel.Depressed or panel:HasFocus()

if isTactical() then
active = active or panel.Hovered or panel:GetParent().Dragging
local diameter = math.min(w, h, UI.Scale(active and 16 or 12))
local radius = diameter * 0.5
local center = math.max(1, radius - UI.Scale(3))
local color = not panel:IsEnabled() and C.disabled or active and C.focus or C.gold
R.Rect(w * 0.5 - radius, h * 0.5 - radius, diameter, diameter, radius, color)
R.Rect(w * 0.5 - center, h * 0.5 - center, center * 2, center * 2, center, C.canvas)

return
end
local size = UI.Scale(active and 18 or 16)
if active then
local halo = UI.Scale(32)
R.Rect((w - halo) * 0.5, (h - halo) * 0.5, halo, halo, halo * 0.5, sliderHalo)
end
local x, y = (w - size) * 0.5, (h - size) * 0.5
if panel:IsEnabled() then
if R.CarbonGradient then
R.CarbonGradient(x, y, size, size, size * 0.5, knobTop, knobBot, C.border, nil, panel)
else
R.Rect(x, y, size, size, size * 0.5, knobTop)
R.Outline(x, y, size, size, size * 0.5, C.border, 1)
end
else
R.Rect(x, y, size, size, size * 0.5, C.disabled)
end
end

function SKIN:PaintProgress(panel, w, h)
local frac = math.Clamp(panel:GetFraction(), 0, 1)
local rad = math.min(UI.Scale(T.radius.control), h * 0.5)
R.Rect(0, 0, w, h, rad, C.input)
local fill = C[panel.paradoxFill] or (frac >= 1 and C.success or C.gold)
if w * frac > 0 then
R.Rect(0, 0, w * frac, h, rad, fill)
end
end

function SKIN:PaintCollapsibleCategory(panel, w, h)
local flat = panel.paradoxSurface == "none"
local height = panel:GetHeaderHeight()

if not flat then
CarbonBox(panel, w, h, T.radius.card, C.surfaceTop, C.surfaceBot, C.border, C.topSpecular)

if R.CarbonGradient then
R.CarbonGradient(0, 0, w, height, UI.Scale(T.radius.card), C.controlTop, C.controlBot, nil, nil, panel)
surface.SetDrawColor(C.divider)
surface.DrawRect(0, height - 1, w, 1)
end
end

local size = math.min(UI.Scale(16), height)
UI.Icon(panel:GetExpanded() and "chevron_down" or "chevron_right", w - size - UI.Scale(flat and 8 or 12),
(height - size) * 0.5, size, flat and C.text or C.muted)
end

function SKIN:PaintCategoryList(panel, w, h)
if panel.paradoxSurface ~= "none" then
CarbonBox(panel, w, h, T.radius.window, C.surfaceTop, C.surfaceBot, C.border, C.topSpecular)
end
end

function SKIN:PaintCategoryButton(panel, w, h)
local state = UI.State(panel)
local radius = panel.paradoxCategoryRadius or T.radius.card

if panel.paradoxCategoryRadius and state == "pressed" and (panel.m_bSelected or panel:IsSelected()) then
state = "selected"
end

if state == "selected" then
CarbonBox(panel, w, h, radius, C.selectedTop, C.selectedBot, nil, C.topSpecular)
elseif state == "hover" or state == "pressed" then
CarbonBox(panel, w, h, radius, C.controlHoverTop, C.controlHoverBot)
end
end

function SKIN:PaintPanelList(panel, w, h)
if isTactical() then self:PaintPanel(panel, w, h) end
end

function SKIN:PaintListViewHeaderLabel(panel, w, h)
if isTactical() then R.Rect(0, 0, w, h, 0, C.canvas) end
end

function SKIN:PaintListView(panel, w, h)
if isTactical() and panel.m_bBackground then
R.Rect(0, 0, w, h, UI.Scale(T.radius.card), panel.paradoxFileList and C.input or C.surface)

return
end

if panel.m_bBackground then
if panel.paradoxFileList then
CarbonBox(panel, w, h, T.radius.card, C.inputTop, C.inputBot)
else
CarbonBox(panel, w, h, T.radius.card, C.surfaceTop, C.surfaceBot)
end
end
end

function SKIN:PaintFileBrowser(panel, w, h)
CarbonBox(panel, w, h, T.radius.card, C.surfaceTop, C.surfaceBot, C.border, C.topSpecular)
end
function SKIN:PaintProperties(panel, w, h)
CarbonBox(panel, w, h, T.radius.card, C.surfaceTop, C.surfaceBot)
end
function SKIN:PaintTableOutline(panel, w, h)
R.Outline(0, 0, w, h, UI.Scale(T.radius.card), C.tableBorder, 1)
end

function SKIN:PaintListViewLine(panel, w, h)
local alt = panel.GetAltLine and panel:GetAltLine()

if alt then
R.Rect(0, 0, w, h, 0, C.rowAlt)
end

local rarity = panel.paradoxRarity

if rarity then
local wash = panel.paradoxRarityWash

if not wash then
wash = {left = Color(rarity.r, rarity.g, rarity.b, 24), right = Color(rarity.r, rarity.g, rarity.b, 0)}
panel.paradoxRarityWash = wash
end

wash.left.r, wash.left.g, wash.left.b = rarity.r, rarity.g, rarity.b
wash.right.r, wash.right.g, wash.right.b = rarity.r, rarity.g, rarity.b
R.Gradient(0, 0, w, h, 0, wash.left, wash.right, nil, panel)
end

if isTactical() then
if panel:IsLineSelected() then
R.Rect(0, 0, w, h, 0, C.selected)
R.Outline(0, 0, w, h, 0, hoverAccentBorder, 1)
elseif panel.Hovered then
R.Rect(0, 0, w, h, 0, C.hover)
end

return
end

if panel:IsLineSelected() then
if R.CarbonGradient then
R.CarbonGradient(0, 0, w, h, 0, C.selectedTop, C.selectedBot, nil, nil, panel)
else
R.Rect(0, 0, w, h, 0, C.rowSelected)
end

local dot = UI.Scale(4)
R.Rect(UI.Scale(7), (h - dot) * 0.5, dot, dot, dot * 0.5, C.gold)
elseif panel.Hovered then
if R.CarbonGradient then
R.CarbonGradient(0, 0, w, h, 0, C.rowHoverTop, C.rowHoverBot, nil, nil, panel)
else
R.Rect(0, 0, w, h, 0, C.hover)
end
end

surface.SetDrawColor(C.grid)
surface.DrawRect(0, h - 1, w, 1)
for index = 1, #panel.Columns - 1 do
local column = panel.Columns[index]
local x = math.floor(column:GetX() + column:GetWide() - 1)
if x >= 0 and x < w - 1 then surface.DrawRect(x, 0, 1, h) end
end
end

function SKIN:PaintListBox(panel, w, h)
CarbonBox(panel, w, h, T.radius.card, C.surfaceTop, C.surfaceBot, C.tableBorder)
end
function SKIN:PaintTooltip(panel, w, h)
local font = UI.GetFont("body14")

if panel.paradoxClass and panel:GetFont() ~= font then
panel:SetFont(font)
panel:InvalidateLayout(true)
panel:PositionTooltip()
w, h = panel:GetSize()
end

CarbonBox(panel, w, h, T.radius.control, C.surfaceTop, C.surfaceBot, C.border, C.topSpecular)
end
function SKIN:PaintMenuBar(panel, w, h)
if panel.paradoxFullWidthBar then
if (UI.IsCarbon and UI.IsCarbon()) and R.CarbonGradient then
R.CarbonGradient(0, 0, w, h, 0, C.surfaceTop, C.surfaceBot, nil, nil, panel)
else
R.Rect(0, 0, w, h, 0, C.window)
end

surface.SetDrawColor(C.border)
surface.DrawRect(0, h - 1, w, 1)

return
end

CarbonBox(panel, w, h, T.radius.card, C.controlTop, C.controlBot, C.border, C.topSpecular)
end

derma.DefineSkin(prefix, prefix .. " UI", SKIN)
end

Paradox.UI.InstallSkin(Paradox.UI, "Paradox")

