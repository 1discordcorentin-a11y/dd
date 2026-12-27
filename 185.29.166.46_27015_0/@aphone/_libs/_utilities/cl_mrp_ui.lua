-- oink.industries
-- lua source: @aphone/_libs/_utilities/cl_mrp_ui.lua


aphone.GUI = aphone.GUI or {}
aphone.GUI.MRP = aphone.GUI.MRP or {}

local MRPUI = aphone.GUI.MRP
local frosted = aphone.GUI.Frosted
local scale = aphone.GUI.ScaledSize
local activeStopTyping

local FALLBACK_THEME = {
key = "france",
bg = Color(16, 20, 25),
surface = Color(20, 29, 41, 218),
card = Color(26, 37, 51, 226),
cardHover = Color(36, 51, 69, 236),
highlight = Color(38, 66, 98, 234),
rim = Color(168, 212, 255, 52),
divider = Color(68, 92, 118, 120),
text = Color(242, 246, 249),
muted = Color(175, 191, 204),
accent = Color(85, 173, 255),
accentHover = Color(134, 201, 255),
accentSoft = Color(85, 173, 255, 44),
accentText = Color(16, 20, 25),
danger = Color(237, 86, 94),
dangerSoft = Color(237, 86, 94, 42),
success = Color(88, 204, 146),
successSoft = Color(88, 204, 146, 40),
warning = Color(238, 184, 92),
warningSoft = Color(238, 184, 92, 42),
inputBg = Color(17, 24, 33, 236),
scrim = Color(8, 13, 22, 168)
}

function MRPUI.Colors()
if ParadoxMRP and ParadoxMRP.APhone and ParadoxMRP.APhone.GetThemeColors then
return ParadoxMRP.APhone.GetThemeColors()
end

return FALLBACK_THEME
end

function MRPUI.Fonts()
return {
title = aphone:GetFont("MediumHeader_500"),
heading = aphone:GetFont("Small"),
bold = aphone:GetFont("Little2"),
body = aphone:GetFont("Little_NoWeight"),
small = aphone:GetFont("Roboto18_500"),
icon = aphone:GetFont("SVG_20")
}
end

function MRPUI.PaintBackdrop(main, w, h)
local colors = MRPUI.Colors()
surface.SetDrawColor(colors.bg)
surface.DrawRect(0, 0, w, h)

local blurred = frosted.BlurredWallpaper()

if blurred then
surface.SetMaterial(blurred)
surface.SetDrawColor(255, 255, 255, 92)
surface.DrawTexturedRectRotated(w / 2, h / 2, math.min(w, h), math.max(w, h), w > h and 90 or 0)
end

surface.SetDrawColor(colors.scrim)
surface.DrawRect(0, 0, w, h)
end

function MRPUI.SetupRoot(main, mainX, mainY)
local compact = aphone.GUI.IsFlatMode()
local pad = math.floor(scale(compact and 10 or 16))
local topOffset = math.floor(scale(compact and 34 or 42))

function main:Paint(w, h)
MRPUI.PaintBackdrop(self, w, h)
end

main:Phone_DrawTop(mainX, mainY, false)

local root = vgui.Create("DPanel", main)
root:Dock(FILL)
root:DockMargin(pad, topOffset, pad, math.floor(scale(6)))
root:SetPaintBackground(false)

return root, compact
end

function MRPUI.FormatTimestamp(ts)
local numeric = tonumber(ts) or 0

if numeric <= 0 then return "—" end

local bridge = ParadoxMRP and ParadoxMRP.APhone
local now = bridge and bridge.ServerNow and bridge.ServerNow() or os.time()
local diff = now - numeric

if diff >= 0 and diff < 60 then return "À l'instant" end

if diff >= 0 and diff < 3600 then
return math.floor(diff / 60) .. " min"
end

if diff >= 0 and diff < 86400 then
return os.date("%H:%M", numeric)
end

return os.date("%d/%m %H:%M", numeric)
end

function MRPUI.BeginRequest(state, contentPanel, onRender, expectedCount, onTimeout)
state.token = (state.token or 0) + 1
local token = state.token
local remaining = math.max(1, expectedCount or 1)
state.loading = true
onRender()

timer.Simple(3, function()
if token ~= state.token or not state.loading then return end

state.loading = false

if isfunction(onTimeout) then onTimeout() end

if IsValid(contentPanel) then onRender() end
end)

local function isCurrent()
return token == state.token
end

local function finish(skipRender)
if token ~= state.token then return end

remaining = remaining - 1

if remaining <= 0 then
state.loading = false

if not skipRender and IsValid(contentPanel) then onRender() end
end
end

return isCurrent, finish
end

function MRPUI.CreateWrappedCard(parent, text, opts)
opts = opts or {}
local fonts = MRPUI.Fonts()
local padH = math.floor(scale(opts.padH or 14))
local padV = math.floor(scale(opts.padV or 12))
local radius = opts.radius or 14
local minH = math.floor(scale(opts.minHeight or 72))
local bgKey = opts.surface or "surface"

local card = vgui.Create("DPanel", parent)
card:Dock(TOP)
card:DockMargin(0, 0, 0, math.floor(scale(opts.bottomMargin or 0)))
card:DockPadding(padH, padV, padH, padV)

function card:Paint(w, h)
local c = MRPUI.Colors()
frosted.Glass(0, 0, w, h, radius, c[bgKey] or c.surface)
end

local lbl = vgui.Create("DLabel", card)
lbl:Dock(TOP)
lbl:SetFont(opts.font or fonts.body)
lbl:SetTextColor(MRPUI.Colors().text)
lbl:SetWrap(true)
lbl:SetAutoStretchVertical(true)
lbl:SetText(text ~= "" and text or (opts.emptyText or ""))

function card:PerformLayout()
lbl:SizeToContentsY()
self:SetTall(math.max(minH, lbl:GetTall() + math.floor(scale(26))))
end

return card, lbl
end

function MRPUI.CreateHeader(parent, title, subtitle, opts)
opts = opts or {}
local fonts = MRPUI.Fonts()
local compact = opts.compact == true

local bar = vgui.Create("DPanel", parent)
bar:Dock(TOP)
bar:SetTall(math.floor(scale(subtitle and subtitle ~= "" and (compact and 44 or 52) or (compact and 36 or 44))))
bar:DockMargin(0, 0, 0, math.floor(scale(8)))
bar:SetPaintBackground(false)

local leftInset = 0

if isfunction(opts.onBack) then
local back = vgui.Create("DButton", bar)
back:Dock(LEFT)
back:SetWide(math.floor(scale(compact and 32 or 38)))
back:DockMargin(0, math.floor(scale(4)), math.floor(scale(8)), math.floor(scale(4)))
back:SetText("")
back:SetTooltip("Retour")

function back:Paint(w, h)
local c = MRPUI.Colors()
draw.RoundedBox(math.floor(scale(10)), 0, 0, w, h, self:IsHovered() and c.cardHover or c.card)
local cx, cy = w / 2, h / 2
local arm = scale(5)
surface.SetDrawColor(c.accent)
surface.DrawLine(cx + arm * 0.4, cy - arm, cx - arm * 0.6, cy)
surface.DrawLine(cx - arm * 0.6, cy, cx + arm * 0.4, cy + arm)
end

function back:DoClick()
opts.onBack()
end

leftInset = math.floor(scale(compact and 40 or 46))
end

if isfunction(opts.onAction) and isstring(opts.actionLabel) then
local actionBtn = MRPUI.CreateActionButton(bar, opts.actionLabel, "primary", opts.onAction)
actionBtn:Dock(RIGHT)
actionBtn:DockMargin(math.floor(scale(6)), math.floor(scale(5)), 0, math.floor(scale(5)))
surface.SetFont(fonts.small)
local labelW = surface.GetTextSize(opts.actionLabel)
actionBtn:SetWide(math.max(math.floor(scale(compact and 64 or 78)), labelW + math.floor(scale(22))))
end

if isfunction(opts.onRefresh) then
local refreshBtn = vgui.Create("DButton", bar)
refreshBtn:Dock(RIGHT)
refreshBtn:SetWide(math.floor(scale(compact and 32 or 36)))
refreshBtn:DockMargin(math.floor(scale(6)), math.floor(scale(5)), 0, math.floor(scale(5)))
refreshBtn:SetText("")
refreshBtn:SetTooltip("Actualiser")

function refreshBtn:Paint(w, h)
local c = MRPUI.Colors()
draw.RoundedBox(math.floor(scale(10)), 0, 0, w, h, self:IsHovered() and c.cardHover or c.card)
draw.SimpleText("j", fonts.icon, w / 2, h / 2, self:IsHovered() and c.accent or c.muted,
TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function refreshBtn:DoClick()
opts.onRefresh()
end
end

local titleCached, subtitleCached

function bar:PerformLayout(w)
local avail = math.max(scale(80), w - leftInset - scale(96))
titleCached = frosted.FitText(title, compact and fonts.heading or fonts.title, avail)

if subtitle and subtitle ~= "" then
subtitleCached = frosted.FitText(subtitle, fonts.small, avail)
end
end

function bar:Paint(w, h)
local c = MRPUI.Colors()
local titleFont = compact and fonts.heading or fonts.title

if subtitleCached then
draw.SimpleText(titleCached or title, titleFont, leftInset, h * 0.34, c.text,
TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(subtitleCached, fonts.small, leftInset, h * 0.78, c.muted,
TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
else
draw.SimpleText(titleCached or title, titleFont, leftInset, h * 0.5, c.text,
TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

surface.SetDrawColor(c.divider)
surface.DrawRect(0, h - 1, w, 1)
end

return bar
end

function MRPUI.CreateTabs(parent, items, activeKey, onChange)
local fonts = MRPUI.Fonts()
local bar = vgui.Create("DPanel", parent)
bar:Dock(TOP)
bar:SetTall(math.floor(scale(36)))
bar:DockMargin(0, 0, 0, math.floor(scale(8)))

function bar:Paint(w, h)
local c = MRPUI.Colors()
frosted.Glass(0, 0, w, h, 10, c.surface)
end

local buttons = {}

for i = 1, #items do
local item = items[i]
local btn = vgui.Create("DButton", bar)
btn:SetText("")
btn:SetTooltip(item.label)
buttons[i] = btn

function btn:Paint(w, h)
local c = MRPUI.Colors()
local selected = activeKey == item.key

if selected then
draw.RoundedBox(math.floor(scale(8)), scale(2), scale(2), w - scale(4), h - scale(4), c.highlight)
elseif self:IsHovered() then
draw.RoundedBox(math.floor(scale(8)), scale(2), scale(2), w - scale(4), h - scale(4), c.cardHover)
end

local textColor = selected and c.accent or (self:IsHovered() and c.text or c.muted)
draw.SimpleText(item.label, fonts.small, w / 2, h / 2, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function btn:DoClick()
if activeKey == item.key then return end

activeKey = item.key
onChange(item.key)
end
end

function bar:PerformLayout(w, h)
if #buttons == 0 then return end

local slotW = w / #buttons

for i = 1, #buttons do
buttons[i]:SetPos((i - 1) * slotW, 0)
buttons[i]:SetSize(slotW, h)
end
end

return bar
end

function MRPUI.CreateActionButton(parent, label, variant, onClick)
local fonts = MRPUI.Fonts()
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn:SetTooltip(label)
btn.DoClick = onClick

function btn:Paint(w, h)
local c = MRPUI.Colors()
local enabled = self:IsEnabled()
local hovered = enabled and self:IsHovered()
local bg = c.card
local fg = c.text

if not enabled then
bg = c.surface
fg = c.muted
elseif variant == "primary" then
bg = hovered and c.accentHover or c.accent
fg = c.accentText
elseif variant == "success" then
bg = hovered and c.success or c.successSoft
fg = hovered and c.accentText or c.success
elseif variant == "danger" then
bg = hovered and c.danger or c.dangerSoft
fg = hovered and color_white or c.danger
else
bg = hovered and c.cardHover or c.card
fg = hovered and c.accent or c.text
end

draw.RoundedBox(math.floor(scale(10)), 0, 0, w, h, bg)
draw.SimpleText(label, fonts.small, w / 2, h / 2, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

return btn
end

function MRPUI.CreateStatusBanner(parent)
local fonts = MRPUI.Fonts()
local banner = vgui.Create("DPanel", parent)
banner:Dock(TOP)
banner:SetTall(0)
banner:DockMargin(0, 0, 0, 0)
banner:SetVisible(false)

local message = ""
local fittedMessage = ""
local tone = "info"
local hideAt = 0

local function refreshBannerText(w)
if w <= 0 or message == "" then
fittedMessage = message
return
end

fittedMessage = frosted.FitText(message, fonts.small, math.max(scale(40), w - scale(18)))
end

function banner:PerformLayout(w)
refreshBannerText(w)
end

function banner:Show(text, kind, duration)
message = tostring(text or "")
tone = kind or "info"
hideAt = CurTime() + (duration or 3.5)
self:SetVisible(true)
self:SetTall(math.floor(scale(32)))
self:DockMargin(0, 0, 0, math.floor(scale(8)))
refreshBannerText(self:GetWide())
self:InvalidateLayout()
end

function banner:Think()
if not self:IsVisible() or CurTime() < hideAt then return end

self:SetVisible(false)
self:SetTall(0)
self:DockMargin(0, 0, 0, 0)
end

function banner:Paint(w, h)
local c = MRPUI.Colors()
local bg = c.accentSoft
local fg = c.accent

if tone == "error" then
bg = c.dangerSoft
fg = c.danger
elseif tone == "success" then
bg = c.successSoft
fg = c.success
elseif tone == "warning" then
bg = c.warningSoft
fg = c.warning
end

draw.RoundedBox(math.floor(scale(9)), 0, 0, w, h, bg)
draw.SimpleText(fittedMessage, fonts.small,
scale(10), h / 2, fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

return banner
end

function MRPUI.CreateEmptyState(parent, title, subtitle)
local fonts = MRPUI.Fonts()
local card = vgui.Create("DPanel", parent)
card:Dock(TOP)
card:SetTall(math.floor(scale(subtitle and 88 or 66)))
card:DockMargin(0, math.floor(scale(8)), 0, 0)

function card:Paint(w, h)
local c = MRPUI.Colors()
frosted.Glass(0, 0, w, h, 14, c.card)
draw.SimpleText(title, fonts.bold, w / 2, subtitle and h * 0.38 or h * 0.5, c.text,
TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

if subtitle then
draw.SimpleText(subtitle, fonts.small, w / 2, h * 0.68, c.muted,
TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end

return card
end

function MRPUI.DrawBadge(x, y, label, font, bgColor, textColor, alignRight)
surface.SetFont(font)
local textW, textH = surface.GetTextSize(label)
local padX = math.floor(scale(8))
local padY = math.floor(scale(2))
local boxW = textW + padX * 2
local boxH = textH + padY * 2
local drawX = alignRight and (x - boxW) or x
local drawY = y - boxH / 2

draw.RoundedBox(math.floor(boxH / 2), drawX, drawY, boxW, boxH, bgColor)
draw.SimpleText(label, font, drawX + boxW / 2, y, textColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

return boxW
end


function MRPUI.CreateInputField(parent, opts)
opts = opts or {}
local fonts = MRPUI.Fonts()
local maxLen = opts.maxLength or 120
local multiline = opts.multiline == true
local numeric = opts.numeric == true
local placeholder = opts.placeholder or ""
local initialValue = opts.value or ""

local container = vgui.Create("DPanel", parent)
container:Dock(TOP)
container:DockMargin(0, 0, 0, math.floor(scale(8)))
container:SetTall(math.floor(scale(multiline and 104 or 58)))
container:SetPaintBackground(false)

if opts.label and opts.label ~= "" then
local lbl = vgui.Create("DLabel", container)
lbl:Dock(TOP)
lbl:SetTall(math.floor(scale(18)))
lbl:DockMargin(math.floor(scale(2)), 0, 0, math.floor(scale(3)))
lbl:SetFont(fonts.small)
lbl:SetTextColor(MRPUI.Colors().muted)
lbl:SetText(opts.label)
end

local field = vgui.Create("DButton", container)
field:Dock(FILL)
field:SetText("")
field:SetCursor("beam")
field.value = initialValue

local keyboard
local activeCaret
local cachedDisplay = initialValue ~= "" and initialValue or placeholder
local cachedIsEmpty = initialValue == ""
local cachedWidth = 0
local padX = math.floor(scale(10))

local function refreshDisplay(w)
if w and w > 0 then
cachedWidth = w
end

local shown = field.value

if IsValid(keyboard) and activeCaret then
shown = utf8.sub(shown, 1, activeCaret) .. "|" .. utf8.sub(shown, activeCaret + 1)
end

cachedIsEmpty = shown == ""
local raw = cachedIsEmpty and placeholder or shown

if cachedWidth <= 0 then
cachedDisplay = raw
return
end

local maxW = math.max(scale(40), cachedWidth - padX * 2)

if multiline then
cachedDisplay = aphone.GUI.WrapText(raw, fonts.small, maxW)
else
cachedDisplay = frosted.FitText(raw, fonts.small, maxW)
end
end

local function stopTyping()
if activeStopTyping == stopTyping then
activeStopTyping = nil
end

local prevKeyboard = keyboard
keyboard = nil
activeCaret = nil

if IsValid(prevKeyboard) then prevKeyboard:Remove() end

if IsValid(field) then
refreshDisplay(field:GetWide())
end
end

function field:PerformLayout(w)
padX = math.floor(scale(10))
refreshDisplay(w)
end

function field:GetValue()
return self.value
end

function field:SetValue(nextVal)
self.value = tostring(nextVal or "")
refreshDisplay(self:GetWide())

if isfunction(opts.onChange) then
opts.onChange(self.value)
end
end

function field:OnRemove()
stopTyping()
end

function field:DoClick()
if IsValid(keyboard) then return end

if activeStopTyping then activeStopTyping() end

activeStopTyping = stopTyping

keyboard = vgui.Create("EditablePanel")
keyboard:SetSize(1, 1)
keyboard:SetAlpha(0)

function keyboard:OnRemove()
if activeStopTyping == stopTyping then
activeStopTyping = nil
end

if keyboard == self then
keyboard = nil
activeCaret = nil

if IsValid(field) then
refreshDisplay(field:GetWide())
end
end
end

local entry = vgui.Create("DTextEntry", keyboard)
entry:Dock(FILL)
entry:SetDrawLanguageID(false)
entry:SetMultiline(multiline)
entry:SetNumeric(numeric)
entry:SetText(self.value)
activeCaret = utf8.len(self.value) or #self.value
refreshDisplay(self:GetWide())

local focusGrace = 2

function entry:AllowInput(char)
if numeric and not string.match(char, "%d") then return true end

return #(self:GetText() or "") >= maxLen
end

function entry:OnChange()
local txt = self:GetText() or ""

if #txt > maxLen then
txt = string.sub(txt, 1, maxLen)
self:SetText(txt)
end

field.value = txt
activeCaret = self:GetCaretPos()
refreshDisplay(field:GetWide())

if isfunction(opts.onChange) then
opts.onChange(txt)
end
end

function entry:OnKeyCode(key)
if key == KEY_ESCAPE then
stopTyping()
elseif not multiline and (key == KEY_ENTER or key == KEY_PAD_ENTER) then
stopTyping()
end
end

function entry:OnLoseFocus()
stopTyping()
end

function entry:Think()
if not IsValid(field) or gui.IsGameUIVisible()
or (IsValid(aphone.MainDerma) and not aphone.MainDerma:IsMouseInputEnabled()) then
stopTyping()
return
end

if focusGrace > 0 then
focusGrace = focusGrace - 1
elseif not self:HasFocus() then
stopTyping()
return
end

local caret = self:GetCaretPos()

if caret ~= activeCaret then
activeCaret = caret
refreshDisplay(field:GetWide())
end
end

keyboard:MakePopup()
keyboard:SetMouseInputEnabled(false)
entry:SetMouseInputEnabled(false)
entry:RequestFocus()
entry:SetCaretPos(activeCaret)
end

function field:Paint(w, h)
local c = MRPUI.Colors()
local focused = IsValid(keyboard)
draw.RoundedBox(math.floor(scale(10)), 0, 0, w, h, focused and c.accent or c.rim)
draw.RoundedBox(math.floor(scale(9)), 1, 1, w - 2, h - 2, c.inputBg)

local txtColor = cachedIsEmpty and c.muted or c.text

if multiline then
draw.DrawText(cachedDisplay, fonts.small, padX, math.floor(scale(8)), txtColor, TEXT_ALIGN_LEFT)
else
draw.SimpleText(cachedDisplay, fonts.small, padX, h / 2, txtColor,
TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

return field, container
end

