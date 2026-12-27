-- oink.industries
-- lua source: @paradox/gamemode/librairies/paragon/client/cl_controls.lua
local UI = Paradox.UI
local S = UI.Scale


local GRAPHITE_G = {
window = {24, 26, 29, 240},
sidebar = {16, 17, 19, 255},
content = {26, 28, 31, 255},
tableBg = {22, 24, 27, 255},
tableHeader = {34, 37, 41, 255},
panel = {33, 36, 40, 255},
panelRaised = {41, 44, 48, 255},
panelSubtle = {30, 33, 37, 255},
input = {20, 22, 24, 245},
accent = {209, 210, 208, 255},
accentHover = {230, 231, 229, 255},
onAccent = {16, 17, 19, 255},
selectedBg = {46, 50, 56, 235},
selectedBorder = {122, 126, 132, 165},
hoverBg = {255, 255, 255, 12},
pressedBg = {0, 0, 0, 56},
border = {235, 240, 255, 22},
divider = {255, 255, 255, 16},
pillBg = {38, 41, 46, 255},
dim = {118, 122, 128, 255},
dangerHover = {82, 50, 52, 240},
scrollTrack = {18, 20, 22, 180},
scrollGrip = {74, 79, 88, 220},
scrollHover = {110, 116, 126, 240},
scrollPressed = {146, 152, 162, 255},
toggleTrackOff = {18, 20, 22, 255},
toggleTrackOn = {104, 108, 114, 255},
toggleThumbOff = {186, 189, 194, 255},
toggleThumbOn = {241, 240, 234, 255},
}

local G = {}
for key, tuple in pairs(GRAPHITE_G) do
G[key] = Color(tuple[1], tuple[2], tuple[3], tuple[4])
end

G.text = Color(241, 240, 234, 255)
G.muted = Color(166, 169, 174, 255)
G.disabled = Color(104, 109, 112, 255)
G.transparent = Color(0, 0, 0, 0)
G.tones = {
neutral = {bg = Color(45, 49, 55, 220), fg = Color(188, 191, 196, 255), border = Color(255, 255, 255, 28)},
info = {bg = Color(42, 52, 62, 220), fg = Color(155, 181, 204, 255), border = Color(155, 181, 204, 62)},
warning = {bg = Color(64, 54, 34, 220), fg = Color(231, 197, 114, 255), border = Color(231, 197, 114, 64)},
danger = {bg = Color(63, 41, 42, 230), fg = Color(237, 143, 131, 255), border = Color(237, 143, 131, 68)},
success = {bg = Color(36, 52, 42, 220), fg = Color(165, 197, 172, 255), border = Color(165, 197, 172, 64)},
}

local manropeCellScale = 2732 / 2000
local PARAGON_HEADING_STYLES = {
display = {"Manrope SemiBold", 72, 600, manropeCellScale},
heading = {"Manrope SemiBold", 32, 600, manropeCellScale},
title = {"Manrope SemiBold", 20, 600, manropeCellScale},
}
local paragonFonts = {}

local function createParagonFonts()
if not surface or not isfunction(surface.CreateFont) then return end

for role, style in pairs(PARAGON_HEADING_STYLES) do
local name = "Paragon.Graphite." .. role
paragonFonts[role] = name
surface.CreateFont(name, {
font = style[1],
size = S(style[2] * style[4]),
weight = style[3],
extended = true,
antialias = true,
})
end
end

createParagonFonts()

if hook and isfunction(hook.Add) then
hook.Add("Paradox.UIScaleChanged", "Paragon.Controls.Fonts", createParagonFonts)
end

local function Font(role)
local key = role or "body14"

if paragonFonts[key] then return paragonFonts[key] end

if UI.GetFont then return UI.GetFont(key) end

return "DermaDefault"
end

local function Label(parent, value, font)
local panel = UI.Create("DLabel", parent)
panel:SetFont(Font(font or "body14"))
panel:SetText(value or "")
panel:SetTextColor(G.text)
panel:SetWrap(true)

return panel
end

local function EmptyPane(parent)
local pane = vgui.Create("EditablePanel", parent)
pane:Dock(FILL)

return pane
end

local function Surface(parent, radius, fillColor)
local panel = vgui.Create("DPanel", parent)
local rad = radius or 10
local bg = fillColor or G.panel
panel.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(rad), bg)
UI.Renderer.Outline(0, 0, w, h, S(rad), G.border)
end

return panel
end

local function Divider(parent)
local line = vgui.Create("DPanel", parent)
line:Dock(TOP)
line:SetTall(1)
line.Paint = function(_, w, h)
surface.SetDrawColor(G.divider)
surface.DrawRect(0, 0, w, h)
end

return line
end

local function AdminButton(parent, title)
local button = UI.Create("DButton", parent)
button:SetFont(UI.GetFont("label14"))
button:SetText(title or "")
button:SetTall(S(36))
button.Paint = function(self, w, h)
local state = UI.State(self)
local variant = self.paradoxVariant
local bg, fg, outline = G.panelRaised, G.text, G.border

if variant == "primary" then
bg = state == "hover" and G.accentHover or (state == "pressed" and G.muted or G.accent)
fg = G.onAccent
outline = nil
elseif variant == "danger" then
local t = G.tones.danger
bg = state == "hover" and G.dangerHover or t.bg
fg = t.fg
outline = t.border
elseif variant == "ghost" then
bg = state == "hover" and G.hoverBg or G.transparent
fg = G.text
outline = nil
else
if state == "hover" then bg = G.selectedBg end

if state == "pressed" then bg = G.pressedBg end
end

if state == "disabled" then
bg = G.input
fg = G.disabled
outline = G.divider
end

UI.Renderer.Rect(0, 0, w, h, S(8), bg)

if outline then UI.Renderer.Outline(0, 0, w, h, S(8), outline) end

if state == "focus" then UI.Renderer.Outline(0, 0, w, h, S(8), G.accent) end

self:SetTextColor(fg)
end

return button
end

local function MenuIconButton(parent, name, icon, callback)
local button = UI.Create("DButton", parent)
button:SetText("")
button:SetTooltip(name)
button.DoClick = callback
button.Paint = function(self, w, h)
local state = UI.State(self)
local fill = self.m_bSelected and G.selectedBg
or (state == "pressed" and G.pressedBg or state == "hover" and G.hoverBg or G.panel)
UI.Renderer.Rect(0, 0, w, h, S(8), fill)
UI.Renderer.Outline(0, 0, w, h, S(8), self.m_bSelected and G.selectedBorder or G.border)
end
button.PaintOver = function(self, w, h)
local color = self.m_bSelected and G.text or G.muted
local size = math.max(1, math.min(S(15), h - S(10)))
UI.Icon(icon, math.floor((w - size) / 2), math.floor((h - size) / 2), size, color)
end

return button
end

local function ChromePanel(parent, radius)
return Surface(parent, radius or 10, G.panel)
end

local function Badge(parent, text, tone)
local pill = vgui.Create("DPanel", parent)
local style = G.tones[tone or "neutral"] or G.tones.neutral
pill.paradoxBadgeText = text or ""
pill.paradoxBadgeStyle = style
pill:SetTall(S(24))

local function fitWidth()
if surface and surface.SetFont and surface.GetTextSize then
surface.SetFont(UI.GetFont("metaStrong12"))
local tw = surface.GetTextSize(pill.paradoxBadgeText)
pill:SetWide(math.max(S(52), math.ceil(tw) + S(22)))
else
pill:SetWide(S(88))
end
end

fitWidth()

pill.SetBadge = function(self, newText, newTone)
self.paradoxBadgeText = newText or ""
self.paradoxBadgeStyle = G.tones[newTone or "neutral"] or G.tones.neutral
fitWidth()
end
pill.Paint = function(self, w, h)
local st = self.paradoxBadgeStyle
UI.Renderer.Rect(0, 0, w, h, S(6), st.bg)
draw.SimpleText(
self.paradoxBadgeText,
UI.GetFont("metaStrong12"),
w / 2,
h / 2,
st.fg,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end

return pill
end

local function Toggle(parent, labelText, initialValue, onChange, subtitleText, enabled)
local hasSub = isstring(subtitleText) and subtitleText ~= ""
local row = vgui.Create("DPanel", parent)
row:Dock(TOP)
row:SetTall(S(hasSub and 54 or 40))
row:SetPaintBackground(false)

local value = initialValue == true
local isEnabled = enabled ~= false

local btn = vgui.Create("DButton", row)
btn:Dock(RIGHT)
btn:SetWide(S(42))
local vPad = S(hasSub and 16 or 9)
btn:DockMargin(S(10), vPad, 0, vPad)
btn:SetText("")
btn:SetEnabled(isEnabled)
btn.Paint = function(_, w, h)
local rad = math.floor(h / 2)
UI.Renderer.Rect(0, 0, w, h, rad, value and G.toggleTrackOn or G.toggleTrackOff)
UI.Renderer.Outline(0, 0, w, h, rad, G.border)
local thumb = math.max(4, h - S(6))
local tx = value and (w - thumb - S(3)) or S(3)
UI.Renderer.Rect(
tx,
S(3),
thumb,
thumb,
math.floor(thumb / 2),
isEnabled and (value and G.toggleThumbOn or G.toggleThumbOff) or G.disabled
)
end
btn.DoClick = function()
if not isEnabled then return end

value = not value

if isfunction(onChange) then onChange(value) end
end

if hasSub then
local textBox = vgui.Create("DPanel", row)
textBox:Dock(FILL)
textBox:SetPaintBackground(false)
textBox:SetMouseInputEnabled(false)
textBox:DockPadding(0, S(6), 0, S(6))
local lbl = Label(textBox, labelText, "body14")
lbl:SetWrap(false)
lbl:SetTall(S(20))
lbl:Dock(TOP)
lbl:SetTextColor(isEnabled and G.text or G.disabled)
local sub = Label(textBox, subtitleText, "meta12")
sub:SetWrap(false)
sub:SetTall(S(18))
sub:Dock(TOP)
sub:SetTextColor(G.muted)
else
local lbl = Label(row, labelText, "body14")
lbl:SetWrap(false)
lbl:Dock(FILL)
lbl:SetContentAlignment(4)
lbl:SetTextColor(isEnabled and G.text or G.disabled)
end

row.GetValue = function() return value end
row.SetValue = function(_, v) value = v == true end
row.SetEnabled = function(_, e)
isEnabled = e ~= false
btn:SetEnabled(isEnabled)
end

return row
end

local function Segmented(parent, options, activeValue, onChange)
local bar = vgui.Create("DPanel", parent)
bar:SetTall(S(36))
bar:DockPadding(S(3), S(3), S(3), S(3))
bar.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(8), G.input)
UI.Renderer.Outline(0, 0, w, h, S(8), G.border)
end

local current = activeValue
local buttons = {}
for index, opt in ipairs(options) do
local b = vgui.Create("DButton", bar)
b:SetText("")
b.optValue = opt.value
b.optLabel = opt.label
b.Paint = function(self, w, h)
local selected = current == self.optValue
local state = UI.State(self)

if selected then
UI.Renderer.Rect(0, 0, w, h, S(6), G.selectedBg)
UI.Renderer.Outline(0, 0, w, h, S(6), G.selectedBorder)
elseif state == "hover" then
UI.Renderer.Rect(0, 0, w, h, S(6), G.hoverBg)
end

draw.SimpleText(
self.optLabel,
UI.GetFont("metaStrong12"),
w / 2,
h / 2,
selected and G.text or G.muted,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end
b.DoClick = function()
if current == opt.value then return end

current = opt.value

if isfunction(onChange) then onChange(current) end
end
buttons[index] = b
end

bar.PerformLayout = function(_, w, h)
local pad, gap = S(3), S(2)
local innerW = math.max(1, w - 2 * pad - gap * (#buttons - 1))
local slotW = math.floor(innerW / math.max(1, #buttons))
local x = pad
for i, b in ipairs(buttons) do
local bw = (i == #buttons) and (w - pad - x) or slotW
b:SetPos(x, pad)
b:SetSize(math.max(1, bw), math.max(1, h - 2 * pad))
x = x + bw + gap
end
end

bar.SetValue = function(_, v) current = v end
bar.GetValue = function() return current end
bar.Buttons = buttons

return bar
end

local function KPICard(parent, titleText, valueText, subtitleText, tone)
local card = Surface(parent, 10, G.panel)
card:DockPadding(S(16), S(12), S(16), S(12))

local tLbl = Label(card, titleText, "meta12")
tLbl:SetTextColor(G.muted)
tLbl:SetWrap(false)
tLbl:SetTall(S(18))
tLbl:Dock(TOP)

local vLbl = Label(card, valueText, "heading")
local vCol = (tone and G.tones[tone]) and G.tones[tone].fg or G.text
vLbl:SetTextColor(vCol)
vLbl:SetWrap(false)
vLbl:SetTall(S(34))
vLbl:Dock(TOP)
vLbl:DockMargin(0, S(2), 0, S(2))

local sLbl = Label(card, subtitleText or "", "meta12")
sLbl:SetTextColor(G.muted)
sLbl:SetWrap(false)
sLbl:SetTall(S(18))
sLbl:Dock(TOP)

card.SetKPI = function(_, v, sub, newTone)
vLbl:SetText(v or "")

if newTone and G.tones[newTone] then
vLbl:SetTextColor(G.tones[newTone].fg)
else
vLbl:SetTextColor(G.text)
end

if sub ~= nil then sLbl:SetText(sub) end
end

return card
end

local function EmptyState(parent, titleText, subtitleText, actionLabel, onAction)
local box = Surface(parent, 10, G.panel)
box:Dock(FILL)

local title = Label(box, titleText or "", "title")
title:SetWrap(false)
title:SetContentAlignment(5)

local sub = Label(box, subtitleText or "", "meta12")
sub:SetTextColor(G.muted)
sub:SetWrap(false)
sub:SetContentAlignment(5)

local btn
if isstring(actionLabel) and actionLabel ~= "" and isfunction(onAction) then
btn = AdminButton(box, actionLabel)
btn:SetSize(S(156), S(34))
btn.DoClick = onAction
end

box.PaintOver = function(_, w, h)
local iconSize = S(24)
UI.Icon("search", math.floor((w - iconSize) / 2), math.floor(h / 2 - S(52)), iconSize, G.muted)
end
box.PerformLayout = function(_, w, h)
local cy = math.floor(h / 2)
title:SetPos(S(16), cy - S(18))
title:SetSize(math.max(1, w - S(32)), S(26))
sub:SetPos(S(16), cy + S(10))
sub:SetSize(math.max(1, w - S(32)), S(20))

if IsValid(btn) then
btn:SetPos(math.floor((w - btn:GetWide()) / 2), cy + S(40))
end
end

return box
end

local function StyleScrollBar(scrollPanel)
if not IsValid(scrollPanel) then return scrollPanel end

local vbar = scrollPanel.GetVBar and scrollPanel:GetVBar() or scrollPanel.VBar
if not IsValid(vbar) then return scrollPanel end

if vbar.SetHideButtons then vbar:SetHideButtons(true) end

if vbar.SetWide then vbar:SetWide(S(10)) end

if vbar.DockMargin then vbar:DockMargin(S(2), S(6), S(2), S(6)) end

vbar.Paint = function(_, w, h)
local tw = math.min(S(4), w)
UI.Renderer.Rect(math.floor((w - tw) / 2), 0, tw, h, math.floor(tw / 2), G.scrollTrack)
end

if IsValid(vbar.btnUp) then vbar.btnUp.Paint = function() end end

if IsValid(vbar.btnDown) then vbar.btnDown.Paint = function() end end

if IsValid(vbar.btnGrip) then
vbar.btnGrip.Paint = function(self, w, h)
local tw = math.min(S(4), w)
local fill = self.Depressed and G.scrollPressed or (self.Hovered and G.scrollHover or G.scrollGrip)
UI.Renderer.Rect(math.floor((w - tw) / 2), 0, tw, h, math.floor(tw / 2), fill)
end
end

return scrollPanel
end

local function Scroll(parent)
local panel = UI.Scroll(parent)
StyleScrollBar(panel)

return panel
end

local function ComboBox(parent)
local combo = UI.Create("DComboBox", parent)
combo:SetFont(UI.GetFont("body14"))
combo:SetTall(S(38))
combo:SetSortItems(false)
combo.Paint = function(self, w, h)
local st = UI.State(self)
local bg = st == "disabled" and G.input or (st == "hover" and G.panelRaised or G.input)
local outline = st == "focus" and G.accent or (st == "disabled" and G.divider or G.border)
UI.Renderer.Rect(0, 0, w, h, S(8), bg)
UI.Renderer.Outline(0, 0, w, h, S(8), outline)
self:SetTextColor(st == "disabled" and G.disabled or G.text)
end

if IsValid(combo.DropButton) then
combo.DropButton.Paint = function(_, w, h)
local sz = S(14)
local col = combo:IsEnabled() and G.muted or G.disabled
UI.Icon("chevron_down", math.floor((w - sz) / 2), math.floor((h - sz) / 2), sz, col)
end
end

local prevOpened = combo.OnMenuOpened
combo.OnMenuOpened = function(self, menu)
if prevOpened then prevOpened(self, menu) end

if not IsValid(menu) then return end

menu.Paint = function(m, w, h)
UI.Renderer.Rect(0, 0, w, h, S(8), G.panel)
UI.Renderer.Outline(0, 0, w, h, S(8), G.border)

if UI.Renderer.BeginMask then UI.Renderer.BeginMask(m, w, h, S(8)) end
end
menu.PaintOver = function(m)
if UI.Renderer.EndMask then UI.Renderer.EndMask(m) end
end
StyleScrollBar(menu)
local canvas = menu.GetCanvas and menu:GetCanvas()
if IsValid(canvas) then
for _, opt in ipairs(canvas:GetChildren()) do
opt:SetFont(UI.GetFont("body14"))
opt.Paint = function(item, w, h)
if item:IsEnabled() and (item.Hovered or item.Highlight) then
UI.Renderer.Rect(0, 0, w, h, S(6), G.selectedBg)
end

item:SetTextColor(item:IsEnabled() and G.text or G.disabled)
end
end
end
end

return combo
end

local function Column(parent)
local panel = vgui.Create("DPanel", parent)
panel.Paint = function(_, w, h)
UI.Renderer.Rect(0, 0, w, h, S(10), G.panel)
UI.Renderer.Outline(0, 0, w, h, S(10), G.border)
end
UI.Style(panel, "DPanel")
panel:DockPadding(S(16), S(16), S(16), S(16))

return panel
end

local function Entry(parent, placeholder, search)
local panel = UI.TextEntry(parent)
panel:SetTall(S(search and 36 or 38))
panel:Dock(TOP)
panel:DockMargin(0, 0, 0, S(8))
panel.Entry:SetPlaceholderText(placeholder)
panel.Entry:SetUpdateOnType(true)
panel.Paint = function(_, w, h)
local focused = panel.Entry:HasFocus()
UI.Renderer.Rect(0, 0, w, h, S(8), G.input)
UI.Renderer.Outline(0, 0, w, h, S(8), focused and G.accent or G.border)

if search then
UI.Icon("search", S(11), math.floor((h - S(15)) / 2), S(15), focused and G.text or G.muted)
end
end

if search then
local baseLayout = panel.PerformLayout
panel.PerformLayout = function(self, w, h)
baseLayout(self, w, h)
self.Entry:SetPos(S(32), 0)
self.Entry:SetWide(math.max(1, w - S(42)))
end
end

return panel.Entry
end

local function ListRow(parent, title, icon, selected)
local button = UI.Create("DButton", parent)
button:Dock(TOP)
button:DockMargin(0, 0, 0, S(3))
button:SetTall(S(38))
button:SetFont(UI.GetFont("body14"))
button:SetText(title)
button:SetTextInset(S(icon and 36 or 12), 0)
button:SetContentAlignment(4)
button.m_bSelected = selected
button.Paint = function(self, w, h)
local st = UI.State(self)
local isDanger = self.paradoxVariant == "danger"

if self.m_bSelected then
UI.Renderer.Rect(0, 0, w, h, S(8), G.selectedBg)
UI.Renderer.Outline(0, 0, w, h, S(8), G.selectedBorder)
elseif st == "pressed" then
UI.Renderer.Rect(0, 0, w, h, S(8), G.pressedBg)
elseif st == "hover" then
UI.Renderer.Rect(0, 0, w, h, S(8), isDanger and G.tones.danger.bg or G.hoverBg)
elseif isDanger then
UI.Renderer.Rect(0, 0, w, h, S(8), G.tones.danger.bg)
end

self:SetTextColor(isDanger and G.tones.danger.fg or (self.m_bSelected and G.text or G.muted))
end

if icon then
button.PaintOver = function(self, _, h)
local size = S(16)
local isDanger = self.paradoxVariant == "danger"
local color = isDanger and G.tones.danger.fg or (self.m_bSelected and G.text or G.muted)
UI.Icon(icon, S(11), math.floor((h - size) / 2), size, color)
end
end

return button
end

local function AdminColumns(parent, width, ratio)
local pane = vgui.Create("EditablePanel", parent)
pane:Dock(FILL)
pane.List = vgui.Create("EditablePanel", pane)
pane.Details = Column(pane)
pane.PerformLayout = function(self, w, h)
local gap = S(18)
local left = math.min(S(width), math.floor(w * (ratio or 0.32)))
UI.Place(self.List, 0, 0, left, h)
UI.Place(self.Details, left + gap, 0, w - left - gap, h)
end

return pane
end


local function TemplateMasterDetail(parent, leftMin, leftRatio)
return AdminColumns(parent, leftMin or 296, leftRatio or 0.30)
end

local function TemplateTableDrawer(parent, drawerWidth)
local host = vgui.Create("EditablePanel", parent)
host:Dock(FILL)
local drawer = Surface(host, 10, G.panel)
drawer:Dock(RIGHT)
drawer:SetWide(S(drawerWidth or 316))
drawer:DockMargin(S(16), 0, 0, 0)
drawer:DockPadding(S(20), S(18), S(20), S(16))

local main = Surface(host, 10, G.tableBg)
main:Dock(FILL)
main:DockPadding(0, 0, 0, 0)

host.Main = main
host.Drawer = drawer

return host
end

local function TemplateKPIInspector(parent, kpiCount)
local host = vgui.Create("EditablePanel", parent)
host:Dock(FILL)

local kpiRow = vgui.Create("EditablePanel", host)
kpiRow:Dock(TOP)
kpiRow:SetTall(S(96))
kpiRow:DockMargin(0, 0, 0, S(16))

local split = vgui.Create("EditablePanel", host)
split:Dock(FILL)

local left = Surface(split, 10, G.panel)
left:Dock(LEFT)
left:SetWide(S(294))
left:DockMargin(0, 0, S(16), 0)
left:DockPadding(S(16), S(16), S(16), S(14))

local right = Surface(split, 10, G.panel)
right:Dock(FILL)
right:DockPadding(S(20), S(18), S(20), S(16))

kpiRow.PerformLayout = function(self, w, h)
local children = self:GetChildren()
local n = math.max(1, kpiCount or #children)
local gap = S(14)
local cw = math.floor((w - gap * (n - 1)) / n)
local x = 0
for i, child in ipairs(children) do
local thisW = (i == #children) and (w - x) or cw
child:SetPos(x, 0)
child:SetSize(math.max(1, thisW), h)
x = x + thisW + gap
end
end

host.KPIRow = kpiRow
host.Left = left
host.Right = right

return host
end


local function TemplateForm(parent, maxWidth)
local scroll = Scroll(parent)
scroll.paradoxCanvasPadding = 0
local canvas = scroll:GetCanvas()
local form = vgui.Create("EditablePanel", canvas)
form:Dock(TOP)
form:SetTall(S(520))
local cap = maxWidth or 620
local baseCanvasLayout = canvas.PerformLayout
canvas.PerformLayout = function(self, w, h)
if baseCanvasLayout then baseCanvasLayout(self, w, h) end

form:SetWide(math.min(w, S(cap)))
end

return scroll, form
end

return {
Palette = G,
Font = Font,
IconButton = MenuIconButton,
Chrome = ChromePanel,
Surface = Surface,
Divider = Divider,
Badge = Badge,
Toggle = Toggle,
Segmented = Segmented,
KPICard = KPICard,
EmptyState = EmptyState,
TemplateMasterDetail = TemplateMasterDetail,
TemplateTableDrawer = TemplateTableDrawer,
TemplateKPIInspector = TemplateKPIInspector,
TemplateForm = TemplateForm,
StyleScrollBar = StyleScrollBar,
ComboBox = ComboBox,
Label = Label,
Column = Column,
Entry = Entry,
Scroll = Scroll,
ListRow = ListRow,
EmptyList = function(...) return UI.EmptyNotice(...) end,
Place = function(...) return UI.Place(...) end,
EmptyPane = EmptyPane,
AdminColumns = AdminColumns,
AdminButton = AdminButton,
}

