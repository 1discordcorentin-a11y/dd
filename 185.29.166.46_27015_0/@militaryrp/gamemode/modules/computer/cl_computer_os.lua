-- oink.industries
-- lua source: @militaryrp/gamemode/modules/computer/cl_computer_os.lua
local Computer = ParadoxMRP.Computer
local UI = Paradox.UI
local R = UI.Renderer
local RNDX = Paradox.RNDX
local Net = Computer.Net
local Request = Computer.Request
local Action = Computer.Action

Computer.ClientApps = Computer.ClientApps or {}
Computer.UI = Computer.UI or {}
Computer.ClientState = Computer.ClientState or {
session = nil,
cache = {},
screen = "desktop",
activeApp = nil,
focusedApp = nil,
minimized = false,
maximized = false,
windows = {},
windowOrder = {},
hubOpen = false,
notifOpen = false,
muted = false,
hubQuery = "",
lastRequestAt = {},
lastActionAt = 0,
lastOpenAt = 0,
}

local State = Computer.ClientState
State.windows = State.windows or {}
State.windowOrder = State.windowOrder or {}
State.lastRequestAt = State.lastRequestAt or {}

local UIKit = Computer.UI

local ESCAPE_HOOK = "ParadoxMRP:ComputerEscape"
local MOUSE_HOOK = "ParadoxMRP:ComputerFocus"
local REQUEST_QUEUE_TIMER = "ParadoxMRP:ComputerRequestQueue"
local REQUEST_MIN_INTERVAL = 0.22
local ESCAPE_SUPPRESS_SECONDS = 0.14
local DOUBLE_CLICK_DELAY = 0.32

local WALLPAPER_FR = Material("paradox_mrp/computer/wallpaper_fr.png", "smooth")
local WALLPAPER_RU = Material("paradox_mrp/computer/wallpaper_ru.png", "smooth")
local COL_WHITE = Color(255, 255, 255)
local COL_SHADOW = Color(8, 12, 18, 210)
local COL_WORLD_DIM = Color(6, 9, 13, 95)
local COL_MONITOR_SHADOW = Color(8, 12, 18, 126)
local COL_CHASSIS_FR = Color(23, 28, 33, 255)
local COL_CHASSIS_RU = Color(27, 32, 25, 255)
local COL_CHASSIS_BEVEL = Color(255, 255, 255, 28)
local COL_SCREEN_EDGE_FR = Color(16, 20, 25, 255)
local COL_SCREEN_EDGE_RU = Color(17, 21, 16, 255)
local COL_LED_ON = Color(87, 220, 171, 255)
local COL_LED_SLEEP = Color(255, 202, 100, 255)
local COL_WIN_CLOSE = Color(196, 56, 66, 255)
local COL_WIN_CLOSE_HOVER = Color(224, 32, 50, 255)
local COL_WIN_CLOSE_DOWN = Color(165, 38, 49, 255)
local COL_DESK_CLOSE_BG = Color(196, 56, 66, 36)
local COL_DESK_CLOSE_ICON = Color(224, 86, 96, 225)
local COL_TRANSPARENT = Color(0, 0, 0, 0)
local COL_CTA_SHADE = Color(0, 0, 0, 34)
local COL_CTA_DIVIDER = Color(0, 0, 0, 44)
local COL_TITLE_FR = Color(32, 42, 53, 255)
local COL_TITLE_RU = Color(34, 41, 32, 255)
local COL_TITLE_INACTIVE_FR = Color(22, 29, 36, 255)
local COL_TITLE_INACTIVE_RU = Color(24, 30, 23, 255)
local COL_GRIP_TICK = Color(255, 255, 255, 76)
local COL_GRIP_TICK_HOVER = Color(255, 255, 255, 165)
local LOGIN_BLUR_INTENSITY = 1.8
local COL_LOGIN_BTN_IDLE = Color(255, 255, 255, 68)
local COL_LOGIN_BTN_HOVER = Color(255, 255, 255, 96)
local COL_LOGIN_BTN_DOWN = Color(255, 255, 255, 116)
local COL_LOGIN_BTN_BORDER = Color(255, 255, 255, 110)
local COL_LOGIN_BTN_BORDER_HOVER = Color(255, 255, 255, 160)
local COL_LOGIN_ICON_HOVER = Color(255, 255, 255, 34)
local COL_LOGIN_POWER_HOVER = Color(196, 56, 66, 170)
local COL_LOGIN_SLEEP_IDLE = Color(242, 246, 249, 138)

local DESKTOP_APP_ORDER = {
"matricule",
"estafette",
"organigramme",
"cadence",
"plume",
"releve",
"mercure",
"vigie",
}

local WINDOW_SPECS = {
estafette = {w = 1220, h = 668, minW = 600, minH = 400},
cadence = {w = 1080, h = 640, minW = 560, minH = 390},
organigramme = {w = 1360, h = 720, minW = 820, minH = 460},
default = {w = 1120, h = 636, minW = 540, minH = 380},
}

local function noPaint()
end

local function upperText(str)
local mrpUI = ParadoxMRP.UI

if mrpUI and isfunction(mrpUI.Upper) then
return mrpUI.Upper(str)
end

return string.upper(tostring(str or ""))
end

local ICONS = {
bivouac = Material("paradox_mrp/computer/icons/bivouac.png", "smooth"),
matricule = Material("paradox_mrp/computer/icons/matricule.png", "smooth"),
estafette = Material("paradox_mrp/computer/icons/estafette.png", "smooth"),
vigie = Material("paradox_mrp/computer/icons/vigie.png", "smooth"),
plume = Material("paradox_mrp/computer/icons/plume.png", "smooth"),
releve = Material("paradox_mrp/computer/icons/releve.png", "smooth"),
boussole = Material("paradox_mrp/computer/icons/boussole.png", "smooth"),
chevrons = Material("paradox_mrp/computer/icons/chevrons.png", "smooth"),
ralliement = Material("paradox_mrp/computer/icons/ralliement.png", "smooth"),
balance = Material("paradox_mrp/computer/icons/balance.png", "smooth"),
bastion = Material("paradox_mrp/computer/icons/bastion.png", "smooth"),
sesame = Material("paradox_mrp/computer/icons/sesame.png", "smooth"),
mercure = Material("paradox_mrp/computer/icons/mercure.png", "smooth"),
tresor = Material("paradox_mrp/computer/icons/tresor.png", "smooth"),
relais = Material("paradox_mrp/computer/icons/relais.png", "smooth"),
soute = Material("paradox_mrp/computer/icons/soute.png", "smooth"),
pc = Material("paradox_mrp/computer/icons/pc.png", "smooth"),
trash = Material("paradox_mrp/computer/icons/trash.png", "smooth"),
organigramme = Material("paradox_mrp/computer/icons/organigramme.png", "smooth"),
}

local WALLPAPERS = {
fr = WALLPAPER_FR,
ru = WALLPAPER_RU,
}

local function withAlpha(col, alpha)
return Color(col.r, col.g, col.b, alpha)
end

local function shiftColor(col, delta, alpha)
return Color(
math.Clamp(col.r + delta, 0, 255),
math.Clamp(col.g + delta, 0, 255),
math.Clamp(col.b + delta, 0, 255),
alpha or col.a or 255
)
end

local paletteCache = {}

local function buildPalette(factionID)
local themeColors = UI.Theme.colors
local palettes = ParadoxMRP.Palettes
local paletteID = palettes and palettes.GetDefaultForFaction
and palettes.GetDefaultForFaction(factionID) or "blue"
local isGreen = paletteID == "green"
local base = palettes and palettes.GetFactionPreviewColors
and palettes.GetFactionPreviewColors(factionID) or themeColors
local accent = base.gold or themeColors.gold
local success = base.success or themeColors.success
local warning = base.warning or themeColors.warning
local danger = base.danger or themeColors.danger
local surfaceCol = base.surface or themeColors.surface
local bgCol = base.canvas or themeColors.canvas
local hoverCol = base.hover or themeColors.hover
local textCol = base.text or themeColors.text
local selectedCol = base.selected or themeColors.selected

return {
isGreen = isGreen,
accent = accent,
accentBot = base.goldBot or shiftColor(accent, -12),
accentHover = base.goldHover or shiftColor(accent, 24),
accentHoverBot = base.goldHoverBot or shiftColor(accent, 14),
accentDown = base.goldDown or shiftColor(accent, -18),
accentDownBot = base.goldDownBot or shiftColor(accent, -26),
accentText = base.onGold or bgCol,
accentDim = withAlpha(accent, 38),
accentLine = withAlpha(accent, 150),
chassis = isGreen and COL_CHASSIS_RU or COL_CHASSIS_FR,
chassisBevel = COL_CHASSIS_BEVEL,
chassisInnerEdge = isGreen and COL_SCREEN_EDGE_RU or COL_SCREEN_EDGE_FR,
bg = bgCol,
window = withAlpha(bgCol, 252),
hubBg = withAlpha(bgCol, 246),
hubScrim = withAlpha(bgCol, 140),
systemBar = withAlpha(bgCol, 246),
titleBar = isGreen and COL_TITLE_RU or COL_TITLE_FR,
titleBarInactive = isGreen and COL_TITLE_INACTIVE_RU or COL_TITLE_INACTIVE_FR,
surface = surfaceCol,
surfaceAlt = shiftColor(surfaceCol, 4),
rowAlt = shiftColor(bgCol, 5),
rowHover = withAlpha(selectedCol, 150),
raised = base.raised or shiftColor(surfaceCol, 10),
selected = selectedCol,
hover = hoverCol,
input = base.input or themeColors.input,
border = base.border or themeColors.border,
borderSoft = Color(255, 255, 255, 22),
taskbar = withAlpha(bgCol, 244),
glass = withAlpha(surfaceCol, 214),
glassHover = withAlpha(hoverCol, 228),
veil = withAlpha(bgCol, 176),
veilDark = withAlpha(bgCol, 214),
loginVeil = withAlpha(bgCol, 160),
text = textCol,
muted = base.muted or themeColors.muted,
subtle = base.disabled or themeColors.disabled,
success = success,
successBg = withAlpha(success, 34),
warning = warning,
warningBg = withAlpha(warning, 34),
danger = danger,
dangerBg = withAlpha(danger, 38),
secondaryBtn = shiftColor(textCol, -14),
secondaryBtnHover = textCol,
secondaryText = bgCol,
}
end

local function invalidatePaletteCache()
for k in pairs(paletteCache) do
paletteCache[k] = nil
end
end

hook.Add("Paradox.UIThemeChanged", "ParadoxMRP:ComputerPaletteSync", invalidatePaletteCache)
hook.Add("Paradox.UIPaletteChanged", "ParadoxMRP:ComputerPaletteSync", invalidatePaletteCache)

local compScale = 1

local function updateComputerScale()
local sw, sh = ScrW(), ScrH()
local fit = math.min(sw / 1920, sh / 1080)
local uiRatio = UI.Scale(1080) / 1080
compScale = math.Clamp(math.min(uiRatio, fit), 0.62, 1.35)
end

local function S(px)
return math.floor(px * compScale + 0.5)
end

updateComputerScale()

local FRENCH_DAYS = {
"dimanche", "lundi", "mardi", "mercredi", "jeudi", "vendredi", "samedi",
}

local FRENCH_MONTHS = {
"janvier", "février", "mars", "avril", "mai", "juin",
"juillet", "août", "septembre", "octobre", "novembre", "décembre",
}

local clockTimeStr = "00:00"
local clockDateStr = "01/01/2026"
local clockLongDateStr = "lundi 1 janvier"
local nextClockUpdate = 0
local clockOffset = 0

local function updateClockStrings()
local now = math.floor(os.time() + clockOffset)
local t = os.date("*t", now)
clockTimeStr = string.format("%02d:%02d", t.hour, t.min)
clockDateStr = string.format("%02d/%02d/%04d", t.day, t.month, t.year)
clockLongDateStr = string.format(
"%s %d %s",
FRENCH_DAYS[t.wday] or "jour",
t.day,
FRENCH_MONTHS[t.month] or ""
)
end

local function createComputerFonts()
surface.CreateFont("ParadoxMRP.Computer.Clock", {
font = "Manrope SemiBold",
size = math.Clamp(S(82), 38, 120),
weight = 600,
extended = true,
antialias = true,
})
surface.CreateFont("ParadoxMRP.Computer.LoginName", {
font = "Manrope SemiBold",
size = math.Clamp(S(56), 28, 86),
weight = 600,
extended = true,
antialias = true,
})
surface.CreateFont("ParadoxMRP.Computer.LoginSub", {
font = "Manrope",
size = math.Clamp(S(26), 16, 42),
weight = 400,
extended = true,
antialias = true,
})
end

createComputerFonts()

local rootPanel
local monitorFrame
local screenPanel
local desktopArea
local taskbarPanel
local hubPanel
local notifPanel
local dropdownPanel
local dropdownAnchor
local openWindowPanels = {}
local mailSearchListener
local preserveRebuildChecks = {}
local feedbackHandlers = {}
local toastData = nil

local escWasDown = false
local wasGameUIOpen = false
local escHandledFrame = -1
local escSuppressUntil = 0

UIKit.S = S

function UIKit.Palette()
local fac = State.session and State.session.faction or "neutral"
local cached = paletteCache[fac]

if not cached then
cached = buildPalette(fac)
paletteCache[fac] = cached
end

return cached
end

function UIKit.Icon(name)
return ICONS[name] or ICONS.pc
end

function UIKit.DrawAppIcon(name, x, y, size)
local mat = ICONS[name]

if mat and not mat:IsError() then
surface.SetMaterial(mat)
surface.SetDrawColor(COL_WHITE)
surface.DrawTexturedRect(x, y, size, size)

return
end

local P = UIKit.Palette()
local rad = math.max(3, math.floor(size * 0.16))
R.Rect(x, y, size, size, rad, P.selected)
R.Outline(x, y, size, size, rad, P.accent, 1)

if name == "cadence" then
local topH = math.max(4, math.floor(size * 0.24))
R.Rect(x + 1, y + 1, size - 2, topH, 2, P.accent)

local ringW = math.max(2, math.floor(size * 0.1))
local ringH = math.max(3, math.floor(size * 0.14))
surface.SetDrawColor(P.accentText)
surface.DrawRect(x + math.floor(size * 0.25), y + math.floor(topH * 0.25), ringW, ringH)
surface.DrawRect(x + math.floor(size * 0.65), y + math.floor(topH * 0.25), ringW, ringH)

local glyphSz = math.Clamp(math.floor(size * 0.5), 10, 40)
UI.Icon(
"calendar",
x + math.floor((size - glyphSz) * 0.5),
y + topH + math.floor((size - topH - glyphSz) * 0.5),
glyphSz,
P.text
)

return
end

local fallbackSz = math.Clamp(math.floor(size * 0.54), 10, 42)
UI.Icon(
"monitor",
x + math.floor((size - fallbackSz) * 0.5),
y + math.floor((size - fallbackSz) * 0.5),
fallbackSz,
P.text
)
end

function UIKit.Wallpaper()
local fac = State.session and State.session.faction or ""
local faction = ParadoxMRP.GetFaction and ParadoxMRP.GetFaction(fac)
local flagKey = faction and faction.flagKey or "fr"

return WALLPAPERS[flagKey] or WALLPAPER_FR
end

function UIKit.WrappedText(parent, text, fontName, color)
local lbl = vgui.Create("DLabel", parent)
lbl:Dock(TOP)
lbl:SetFont(UI.GetFont(fontName or "label14"))
lbl:SetTextColor(color or UIKit.Palette().text)
lbl:SetWrap(true)
lbl:SetAutoStretchVertical(true)
lbl:SetText(tostring(text or ""))

return lbl
end

function UIKit.DrawCover(mat, w, h)
if not mat or mat:IsError() then
return
end

local mw, mh = mat:Width(), mat:Height()

if mw <= 0 or mh <= 0 then
mw, mh = 1920, 1080
end

local scale = math.max(w / mw, h / mh)
local dw, dh = math.ceil(mw * scale), math.ceil(mh * scale)
local dx, dy = math.floor((w - dw) * 0.5), math.floor((h - dh) * 0.5)

surface.SetMaterial(mat)
surface.SetDrawColor(COL_WHITE)
surface.DrawTexturedRect(dx, dy, dw, dh)
end

function UIKit.Transparent(panel)
panel:SetPaintBackground(false)
panel.paradoxSurface = "none"
panel.Paint = noPaint

return panel
end

function UIKit.DrawCrest(regID, x, y, size)
local catalog = ParadoxMRP.UI and ParadoxMRP.UI.UnitCatalog
local crest = catalog and catalog.units and catalog.units[regID]

if crest and catalog.DrawCrest then
catalog.DrawCrest(crest, x, y, size / 208)

return
end

UI.Icon("shield", x, y, size, UIKit.Palette().accent)
end

function UIKit.PillColor(tone)
local P = UIKit.Palette()

if tone == "success" then
return P.successBg, P.success
end

if tone == "warning" then
return P.warningBg, P.warning
end

if tone == "danger" then
return P.dangerBg, P.danger
end

if tone == "accent" then
return P.accentDim, P.accent
end

return P.raised, P.muted
end

function UIKit.Button(parent, label, style, onClick, fixedWidth)
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn:SetCursor("hand")

local st = style or "ghost"
local rawLabel = tostring(label or "")
local hasArrow = false
local displayLabel = rawLabel

if st == "primary" then
local trimmed = string.gsub(rawLabel, "%s*\226\134\146%s*$", "")

if trimmed ~= rawLabel then
hasArrow = true
displayLabel = upperText(trimmed)
else
displayLabel = upperText(rawLabel)
end
end

local isPrimary = st == "primary"
local font = UI.GetFont(isPrimary and "action" or "label14")
local tall = hasArrow and S(44) or S(38)
btn:SetTall(tall)

if fixedWidth then
btn:SetWide(fixedWidth)
elseif hasArrow then
surface.SetFont(font)
local tw = surface.GetTextSize(displayLabel)
btn:SetWide(math.max(S(240), tw + tall + S(32)))
else
surface.SetFont(font)
local tw = surface.GetTextSize(displayLabel)
btn:SetWide(math.max(S(96), tw + S(32)))
end

btn.mrpLabel = displayLabel
btn.mrpStyle = st
btn.mrpHasArrow = hasArrow
btn.DoClick = function()
if isfunction(onClick) then
onClick(btn)
end
end

btn.Paint = function(self, w, h)
local P = UIKit.Palette()
local hovered = self:IsHovered()
local down = self:IsDown()
local mode = self.mrpStyle

if mode == "primary" then
local topCol = down and P.accentDown or (hovered and P.accentHover or P.accent)
local botCol = down and P.accentDownBot or (hovered and P.accentHoverBot or P.accentBot)
R.Gradient(0, 0, w, h, 2, topCol, botCol, true)

if self.mrpHasArrow then
local compW = h
R.Rect(w - compW, 0, compW, h, 0, COL_CTA_SHADE)
surface.SetDrawColor(COL_CTA_DIVIDER)
surface.DrawRect(w - compW, 0, 1, h)
local iconSz = S(18)
UI.Icon(
"forward",
w - compW + (compW - iconSz) * 0.5,
(h - iconSz) * 0.5,
iconSz,
P.accentText
)
draw.SimpleText(
self.mrpLabel,
font,
S(16),
h * 0.5,
P.accentText,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
else
draw.SimpleText(
self.mrpLabel,
font,
w * 0.5,
h * 0.5,
P.accentText,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end

return
end

local bg = hovered and P.hover or P.surface
local fg = P.text
local border = P.border

if mode == "secondary" then
bg = hovered and P.secondaryBtnHover or P.secondaryBtn
fg = P.secondaryText
border = COL_TRANSPARENT
elseif mode == "danger" then
bg = hovered and COL_WIN_CLOSE_HOVER or P.dangerBg
fg = hovered and COL_WHITE or P.danger
border = P.danger
elseif mode == "success" then
bg = hovered and P.success or P.successBg
fg = hovered and P.accentText or P.success
border = P.success
end

R.Rect(0, 0, w, h, 2, bg)

if border.a > 0 then
R.Outline(0, 0, w, h, 2, border, 1)
end

draw.SimpleText(self.mrpLabel, font, w * 0.5, h * 0.5, fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

return btn
end

function UIKit.Header(parent, title, subtitle, ctaText, onCta)
local bar = vgui.Create("DPanel", parent)
bar:Dock(TOP)
bar:SetTall(S(50))
bar:DockMargin(0, 0, 0, S(12))
bar:SetPaintBackground(false)
bar.paradoxSurface = "none"

local fontTitle = UI.GetFont("heading")
local fontSub = UI.GetFont("meta")
surface.SetFont(fontTitle)
local tw = surface.GetTextSize(title)

bar.Paint = function(_, _, h)
local P = UIKit.Palette()
draw.SimpleText(title, fontTitle, 0, h * 0.5, P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if isstring(subtitle) and subtitle ~= "" then
draw.SimpleText(
subtitle,
fontSub,
tw + S(16),
h * 0.5 + S(2),
P.muted,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end
end

if isstring(ctaText) and ctaText ~= "" then
local isArrowCta = string.find(ctaText, "\226\134\146", 1, true) ~= nil
local btn = UIKit.Button(bar, ctaText, isArrowCta and "primary" or "ghost", onCta)
btn:Dock(RIGHT)
local vPad = isArrowCta and S(3) or S(6)
btn:DockMargin(S(10), vPad, 0, vPad)
end

return bar
end

function UIKit.TabButton(parent, label, isActive, onClick, fixedWidth)
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn:SetTall(S(40))
btn:SetCursor("hand")

local font = UI.GetFont("label14")

if fixedWidth then
btn:SetWide(fixedWidth)
else
surface.SetFont(font)
local tw = surface.GetTextSize(label)
btn:SetWide(math.max(S(96), tw + S(36)))
end

btn.Paint = function(self, w, h)
local P = UIKit.Palette()
local hovered = self:IsHovered()

if isActive then
R.Rect(0, 0, w, h, 2, P.selected)
surface.SetDrawColor(P.accent)
surface.DrawRect(0, h - math.max(2, S(3)), w, math.max(2, S(3)))
elseif hovered then
R.Rect(0, 0, w, h, 2, P.surface)
end

local col = (isActive or hovered) and P.text or P.muted
draw.SimpleText(label, font, w * 0.5, h * 0.5, col, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

btn.DoClick = function()
if isfunction(onClick) then
onClick()
end
end

return btn
end

function UIKit.Tabs(parent, items, activeKey, onSelect)
local row = vgui.Create("DPanel", parent)
row:Dock(TOP)
row:SetTall(S(42))
row:DockMargin(0, 0, 0, S(12))
row:SetPaintBackground(false)
row.paradoxSurface = "none"
row.Paint = function(_, w, h)
local P = UIKit.Palette()
surface.SetDrawColor(P.borderSoft)
surface.DrawRect(0, h - 1, w, 1)
end

for _, item in ipairs(items) do
local isActive = item.key == activeKey
local btn = UIKit.TabButton(row, item.label, isActive, function()
if isfunction(onSelect) then
onSelect(item.key)
end
end)
btn:Dock(LEFT)
btn:DockMargin(0, 0, S(6), 1)
end

return row
end

function UIKit.SearchBox(parent, placeholder, initialText, onChange)
local wrap = vgui.Create("DPanel", parent)
wrap:SetTall(S(40))
wrap:SetPaintBackground(false)
wrap.paradoxSurface = "none"

local entry = vgui.Create("DTextEntry", wrap)
entry:Dock(FILL)
entry:DockMargin(S(34), S(4), S(10), S(4))
entry:SetPaintBackground(false)
entry:SetDrawBorder(false)
entry:SetDrawLanguageID(false)
entry:SetUpdateOnType(true)
entry:SetFont(UI.GetFont("body14"))
entry:SetPlaceholderText(placeholder or "Rechercher...")

local P0 = UIKit.Palette()
entry:SetTextColor(P0.text)
entry:SetCursorColor(P0.accent)
entry:SetHighlightColor(P0.selected)
entry:SetPlaceholderColor(P0.subtle)

if isstring(initialText) and initialText ~= "" then
entry:SetValue(initialText)
end

entry.OnValueChange = function(self, val)
if isfunction(onChange) then
onChange(val or self:GetValue())
end
end

wrap.Entry = entry
wrap.GetValue = function()
return entry:GetValue()
end

wrap.SetValue = function(_, v)
entry:SetText(v or "")
end

wrap.Paint = function(_, w, h)
local P = UIKit.Palette()
local focused = entry:HasFocus()
R.Rect(0, 0, w, h, 2, P.input)
R.Outline(0, 0, w, h, 2, focused and P.accent or P.border, 1)
local isz = S(16)
UI.Icon("search", S(11), (h - isz) * 0.5, isz, focused and P.accent or P.muted)
end

return wrap
end

function UIKit.Input(parent, placeholder, initialText, multiline, height)
local wrap = vgui.Create("DPanel", parent)
wrap:SetTall(height or (multiline and S(92) or S(38)))
wrap:SetPaintBackground(false)
wrap.paradoxSurface = "none"

local entry = vgui.Create("DTextEntry", wrap)
entry:Dock(FILL)
entry:DockMargin(S(10), S(5), S(10), S(5))
entry:SetPaintBackground(false)
entry:SetDrawBorder(false)
entry:SetDrawLanguageID(false)
entry:SetUpdateOnType(true)
entry:SetMultiline(multiline == true)
entry:SetFont(UI.GetFont("body14"))
entry:SetPlaceholderText(placeholder or "")

local P0 = UIKit.Palette()
entry:SetTextColor(P0.text)
entry:SetCursorColor(P0.accent)
entry:SetHighlightColor(P0.selected)
entry:SetPlaceholderColor(P0.subtle)

if isstring(initialText) and initialText ~= "" then
entry:SetValue(initialText)
end

wrap.Entry = entry
wrap.GetValue = function()
return entry:GetValue()
end

wrap.SetValue = function(_, v)
entry:SetText(v or "")
end

wrap.Paint = function(_, w, h)
local P = UIKit.Palette()
local focused = entry:HasFocus()
R.Rect(0, 0, w, h, 2, P.input)
R.Outline(0, 0, w, h, 2, focused and P.accent or P.border, 1)
end

return wrap
end

function UIKit.Combo(parent, options, selectedIndex, onSelect)
local combo = vgui.Create("DComboBox", parent)
combo:SetTall(S(40))
combo:SetFont(UI.GetFont("label14"))
combo:SetSortItems(false)
combo:SetTextColor(UIKit.Palette().text)

if combo.DropButton then
combo.DropButton:SetVisible(false)
end

for i, opt in ipairs(options or {}) do
if istable(opt) then
combo:AddChoice(opt.label, opt.value, i == (selectedIndex or 1))
else
combo:AddChoice(tostring(opt), opt, i == (selectedIndex or 1))
end
end

combo.OnSelect = function(_, index, label, value)
if isfunction(onSelect) then
onSelect(value, label, index)
end
end

local fontLabel = UI.GetFont("label14")

combo.Paint = function(self, w, h)
local P = UIKit.Palette()
local open = self:IsMenuOpen()
local borderCol = open and P.accent or P.border
R.Rect(0, 0, w, h, 2, P.input)
R.Rect(w - h, 1, h - 1, h - 2, 0, open and P.accent or P.surface)
surface.SetDrawColor(borderCol)
surface.DrawRect(w - h, 1, 1, h - 2)
R.Outline(0, 0, w, h, 2, borderCol, 1)
local iconSize = S(15)
UI.Icon(
open and "chevron_up" or "chevron_down",
w - (h + iconSize) * 0.5,
(h - iconSize) * 0.5,
iconSize,
open and P.accentText or P.text
)
draw.SimpleText(
self:GetText(),
fontLabel,
S(14),
h * 0.5,
P.text,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)

return true
end

return combo
end

function UIKit.Scroll(parent)
local scroll = vgui.Create("DScrollPanel", parent)
scroll:Dock(FILL)

local vbar = scroll:GetVBar()
vbar:SetWide(S(6))
vbar:SetHideButtons(true)
vbar.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 3, UIKit.Palette().input)
end

vbar.btnGrip.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 3, UIKit.Palette().border)
end

return scroll
end

function UIKit.Card(parent, title, value, sub, tone)
local card = vgui.Create("DPanel", parent)
card:SetTall(S(84))

local fontMeta = UI.GetFont("meta12")
local fontVal = UI.GetFont("heading")
local fontSub = UI.GetFont("body14")
local upTitle = upperText(title)

card.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 4, P.surface)
R.Outline(0, 0, w, h, 4, P.border, 1)

local accentCol = P.accent

if tone == "success" then
accentCol = P.success
elseif tone == "warning" then
accentCol = P.warning
elseif tone == "danger" then
accentCol = P.danger
end

surface.SetDrawColor(accentCol)
surface.DrawRect(0, 0, S(3), h)

draw.SimpleText(upTitle, fontMeta, S(14), S(12), P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(tostring(value), fontVal, S(14), S(30), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

if isstring(sub) and sub ~= "" then
draw.SimpleText(sub, fontSub, S(14), h - S(16), P.subtle, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

return card
end

function UIKit.TableHeader(parent, cols, onSort)
local hdr = vgui.Create(isfunction(onSort) and "DButton" or "DPanel", parent)
hdr:Dock(TOP)
hdr:SetTall(S(48))
hdr:DockMargin(0, 0, 0, 0)

if isfunction(onSort) then
hdr:SetText("")
hdr:SetCursor("hand")
end

local font = UI.GetFont("meta")
local prepared = {}
surface.SetFont(font)

for i, col in ipairs(cols) do
local up = upperText(col.label)
local tw = surface.GetTextSize(up)
prepared[i] = {
frac = col.frac,
label = up,
labelW = tw,
sort = col.sort,
raw = col,
}
end

hdr.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 0, P.surface)
surface.SetDrawColor(P.border)
surface.DrawRect(0, h - 1, w, 1)

local x = S(16)
local usable = w - S(48)
local chevSz = S(14)

for _, col in ipairs(prepared) do
local cw = math.floor(usable * col.frac)
draw.SimpleText(col.label, font, x, h * 0.5, P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if col.sort then
local iconName = col.sort == "asc" and "chevron_up" or "chevron_down"
UI.Icon(iconName, x + col.labelW + S(6), (h - chevSz) * 0.5, chevSz, P.text)
end

x = x + cw
end
end

if isfunction(onSort) then
hdr.DoClick = function(self)
local mx = self:CursorPos()
local x = S(16)
local usable = self:GetWide() - S(48)

for idx, col in ipairs(prepared) do
local cw = math.floor(usable * col.frac)

if mx >= x and mx <= x + cw then
onSort(idx, col.raw)

return
end

x = x + cw
end
end
end

return hdr
end

function UIKit.TableRow(parent, cols, alt, selected, onClick)
local row = vgui.Create("DButton", parent)
row:Dock(TOP)
row:SetTall(S(52))
row:DockMargin(0, 0, 0, 0)
row:SetText("")
row:SetCursor(isfunction(onClick) and "hand" or "arrow")

local fontBody = UI.GetFont("body14")
local fontBold = UI.GetFont("label14")
local fontMono = UI.GetFont("meta")
local fontPill = UI.GetFont("meta12")

local vals, pillWidths = {}, {}
surface.SetFont(fontPill)

for i, col in ipairs(cols) do
vals[i] = tostring(col.text or "")

if col.pill then
pillWidths[i] = surface.GetTextSize(vals[i])
end
end

row.DoClick = function()
if isfunction(onClick) then
onClick(row)
end
end

row.Paint = function(self, w, h)
local P = UIKit.Palette()
local hovered = self:IsHovered()
local bg = selected and P.selected or (hovered and P.rowHover or (alt and P.rowAlt or P.window))
R.Rect(0, 0, w, h, 0, bg)

if selected then
surface.SetDrawColor(P.accent)
surface.DrawRect(0, 0, S(3), h)
end

surface.SetDrawColor(P.borderSoft)
surface.DrawRect(0, h - 1, w, 1)

local x = S(16)
local usable = w - S(48)

for i, col in ipairs(cols) do
local cw = math.floor(usable * col.frac)
local val = vals[i]

if col.pill then
local pBg, pFg = UIKit.PillColor(col.tone)
local pw = math.min(cw - S(8), pillWidths[i] + S(20))
local ph = S(24)
R.Rect(x, (h - ph) * 0.5, pw, ph, 2, pBg)
draw.SimpleText(val, fontPill, x + pw * 0.5, h * 0.5, pFg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
else
local f = col.bold and fontBold or (col.mono and fontMono or fontBody)
local c = col.color or (col.accent and P.accent or (col.muted and P.muted or P.text))
draw.SimpleText(val, f, x, h * 0.5, c, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

x = x + cw
end

if isfunction(onClick) then
UI.Icon("chevron_right", w - S(24), (h - S(15)) * 0.5, S(15), hovered and P.text or P.muted)
end
end

return row
end

function UIKit.Empty(parent, text)
local pnl = vgui.Create("DPanel", parent)
pnl:Dock(TOP)
pnl:SetTall(S(100))
pnl:SetPaintBackground(false)
pnl.paradoxSurface = "none"

local font = UI.GetFont("body14")

pnl.Paint = function(_, w, h)
draw.SimpleText(text, font, w * 0.5, h * 0.5, UIKit.Palette().muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

return pnl
end

function UIKit.Footer(parent, leftText, page, totalPages, onPage)
local bar = vgui.Create("DPanel", parent)
bar:Dock(BOTTOM)
bar:SetTall(S(36))
bar:DockMargin(0, S(8), 0, 0)
bar:SetPaintBackground(false)
bar.paradoxSurface = "none"

local font = UI.GetFont("meta")
bar.mrpLeftText = tostring(leftText or "")
bar.mrpPage = math.max(1, tonumber(page) or 1)
bar.mrpTotalPages = math.max(1, tonumber(totalPages) or 1)
bar.mrpPageText = tostring(bar.mrpPage) .. " / " .. tostring(bar.mrpTotalPages)

bar.Paint = function(self, _, h)
local P = UIKit.Palette()
draw.SimpleText(self.mrpLeftText, font, 0, h * 0.5, P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local showPager = page ~= nil

if showPager then
local nextBtn = vgui.Create("DButton", bar)
nextBtn:Dock(RIGHT)
nextBtn:SetWide(S(28))
nextBtn:SetText("")
nextBtn:SetCursor("hand")

nextBtn.Paint = function(self, w, h)
local P = UIKit.Palette()
local enabled = bar.mrpPage < bar.mrpTotalPages

if enabled and self:IsHovered() then
R.Rect(0, S(4), w, h - S(8), 2, P.surface)
end

local isz = S(15)
local col = enabled and P.text or P.muted
UI.Icon("chevron_right", (w - isz) * 0.5, (h - isz) * 0.5, isz, col)
end

nextBtn.DoClick = function()
if isfunction(onPage) and bar.mrpPage < bar.mrpTotalPages then
onPage(bar.mrpPage + 1)
end
end

local pageLabel = vgui.Create("DPanel", bar)
pageLabel:Dock(RIGHT)
pageLabel:SetWide(S(64))
pageLabel:SetPaintBackground(false)
pageLabel.paradoxSurface = "none"
pageLabel.Paint = function(_, w, h)
local P = UIKit.Palette()
draw.SimpleText(bar.mrpPageText, font, w * 0.5, h * 0.5, P.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local prevBtn = vgui.Create("DButton", bar)
prevBtn:Dock(RIGHT)
prevBtn:SetWide(S(28))
prevBtn:SetText("")
prevBtn:SetCursor("hand")

prevBtn.Paint = function(self, w, h)
if bar.mrpPage <= 1 then
return
end

local P = UIKit.Palette()

if self:IsHovered() then
R.Rect(0, S(4), w, h - S(8), 2, P.surface)
end

local isz = S(15)
UI.Icon("chevron_left", (w - isz) * 0.5, (h - isz) * 0.5, isz, P.text)
end

prevBtn.DoClick = function()
if isfunction(onPage) and bar.mrpPage > 1 then
onPage(bar.mrpPage - 1)
end
end
end

bar.SetInfo = function(self, newText, newPage, newTotal)
self.mrpLeftText = tostring(newText or "")

if newPage ~= nil then
self.mrpPage = math.max(1, tonumber(newPage) or 1)
end

if newTotal ~= nil then
self.mrpTotalPages = math.max(1, tonumber(newTotal) or 1)
end

self.mrpPageText = tostring(self.mrpPage) .. " / " .. tostring(self.mrpTotalPages)
end

return bar
end

function UIKit.InfoBar(parent, text)
return UIKit.Footer(parent, text)
end

function Computer.GetScreenPanel()
return screenPanel
end

function Computer.ClearDropdownOverlay()
if IsValid(dropdownPanel) then
dropdownPanel:Remove()
end

dropdownPanel = nil
dropdownAnchor = nil
end

function Computer.HasDropdownOverlay()
return IsValid(dropdownPanel)
end

function Computer.SetDropdownOverlay(panel, anchorPanel)
Computer.ClearDropdownOverlay()

if not IsValid(panel) then
return
end

dropdownPanel = panel
dropdownAnchor = anchorPanel

if IsValid(screenPanel) then
panel:SetParent(screenPanel)
panel:MoveToFront()
end
end

function Computer.SetMailSearchListener(fn)
mailSearchListener = isfunction(fn) and fn or nil
end

function Computer.SetPreserveRebuildCheck(appID, fn)
if not isstring(appID) then
return
end

preserveRebuildChecks[appID] = isfunction(fn) and fn or nil
end

function Computer.SetFeedbackHandler(actionType, fn)
if not isnumber(actionType) then
return
end

feedbackHandlers[actionType] = isfunction(fn) and fn or nil
end

local requestQueue = {}
local requestQueuedByType = {}
local lastGlobalRequestAt = 0
local scheduleNextQueuedRequest

local function clearRequestQueue()
timer.Remove(REQUEST_QUEUE_TIMER)

for i = #requestQueue, 1, -1 do
requestQueue[i] = nil
end

for k in pairs(requestQueuedByType) do
requestQueuedByType[k] = nil
end
end

local function sendRequestNow(reqType, filter)
local now = CurTime()
lastGlobalRequestAt = now
State.lastRequestAt[reqType] = now

net.Start(Net.REQUEST)
net.WriteUInt(reqType, 5)
local hasFilter = isstring(filter) and filter ~= ""
net.WriteBool(hasFilter)

if hasFilter then
net.WriteString(filter)
end

net.SendToServer()
end

local function flushRequestQueue()
if not IsValid(rootPanel) or not State.session then
clearRequestQueue()

return
end

if #requestQueue == 0 then
return
end

local now = CurTime()

if now - lastGlobalRequestAt < REQUEST_MIN_INTERVAL then
scheduleNextQueuedRequest()

return
end

local reqType = table.remove(requestQueue, 1)
local entry = requestQueuedByType[reqType]
requestQueuedByType[reqType] = nil

if entry then
sendRequestNow(entry.reqType, entry.filter)
end

if #requestQueue > 0 then
scheduleNextQueuedRequest()
end
end

scheduleNextQueuedRequest = function()
if #requestQueue == 0 then
timer.Remove(REQUEST_QUEUE_TIMER)

return
end

local wait = math.max(0.01, (lastGlobalRequestAt + REQUEST_MIN_INTERVAL) - CurTime())
timer.Create(REQUEST_QUEUE_TIMER, wait, 1, flushRequestQueue)
end

function Computer.RequestData(reqType, filter)
if not isnumber(reqType) or not State.session then
return false
end

local cleanFilter = isstring(filter) and filter ~= "" and filter or nil
local now = CurTime()

if #requestQueue == 0 and (now - lastGlobalRequestAt) >= REQUEST_MIN_INTERVAL then
sendRequestNow(reqType, cleanFilter)

return true
end

local existing = requestQueuedByType[reqType]

if existing then
existing.filter = cleanFilter
else
requestQueuedByType[reqType] = {reqType = reqType, filter = cleanFilter}
requestQueue[#requestQueue + 1] = reqType
end

scheduleNextQueuedRequest()

return true
end

function Computer.RequestMailSearch(query)
return Computer.RequestData(Request.MAIL_SEARCH, query)
end

function Computer.SendAction(actionType, writeFn)
local now = CurTime()

if now - State.lastActionAt < 0.48 then
return false
end

State.lastActionAt = now

net.Start(Net.ACTION)
net.WriteUInt(actionType, 5)

if isfunction(writeFn) then
writeFn()
end

net.SendToServer()

return true
end

function Computer.ShowToast(ok, message)
toastData = {
ok = ok == true,
message = tostring(message or ""),
untilTime = CurTime() + 4,
}
end

local rebuildScreen
local refreshTaskbar
local refreshHubOverlay
local refreshNotifDrawer
local ensureAppWindow
local rebuildAppBody

local function isPanelDescendant(panel, ancestor)
local cur = panel

while IsValid(cur) do
if cur == ancestor then
return true
end

cur = cur:GetParent()
end

return false
end

local function removeFromWindowOrder(appID)
for i = #State.windowOrder, 1, -1 do
if State.windowOrder[i] == appID then
table.remove(State.windowOrder, i)
end
end
end

local function syncActiveApp()
local topVisible

for i = #State.windowOrder, 1, -1 do
local id = State.windowOrder[i]
local ws = State.windows[id]

if ws and ws.open and not ws.minimized then
topVisible = id
break
end
end

State.focusedApp = topVisible
State.activeApp = topVisible
State.minimized = topVisible == nil and #State.windowOrder > 0
end

local function getDesktopBounds()
if IsValid(desktopArea) then
local dw, dh = desktopArea:GetWide(), desktopArea:GetTall()

if dw > 100 and dh > 100 then
return dw, dh
end
end

if IsValid(screenPanel) then
return math.max(320, screenPanel:GetWide()), math.max(240, screenPanel:GetTall() - S(92))
end

return math.max(640, math.floor(ScrW() * 0.8)), math.max(400, math.floor(ScrH() * 0.7))
end

local function getWindowSpec(appID)
return WINDOW_SPECS[appID] or WINDOW_SPECS.default
end

local function clampWindowState(appID, ws, dw, dh)
local spec = getWindowSpec(appID)
local minW = math.min(S(spec.minW), math.max(320, dw - S(16)))
local minH = math.min(S(spec.minH), math.max(240, dh - S(16)))

if ws.maximized then
ws.x = 0
ws.y = 0
ws.w = dw
ws.h = dh

return minW, minH
end

ws.w = math.Clamp(ws.w or math.min(S(spec.w), dw - S(24)), minW, dw)
ws.h = math.Clamp(ws.h or math.min(S(spec.h), dh - S(24)), minH, dh)
ws.x = math.Clamp(ws.x or math.floor((dw - ws.w) * 0.5), 0, math.max(0, dw - ws.w))
ws.y = math.Clamp(ws.y or math.floor((dh - ws.h) * 0.5), 0, math.max(0, dh - ws.h))

return minW, minH
end

local function ensureWindowState(appID)
local ws = State.windows[appID]
local dw, dh = getDesktopBounds()
local spec = getWindowSpec(appID)

if not ws then
local openCount = #State.windowOrder
local defaultW = math.min(S(spec.w), dw - S(28))
local defaultH = math.min(S(spec.h), dh - S(24))
local offset = (openCount % 5) * S(24)
local startX = math.floor((dw - defaultW) * 0.5) + offset
local startY = math.floor((dh - defaultH) * 0.5) + offset

ws = {
open = true,
minimized = false,
maximized = false,
x = startX,
y = startY,
w = defaultW,
h = defaultH,
restoreX = startX,
restoreY = startY,
restoreW = defaultW,
restoreH = defaultH,
}
State.windows[appID] = ws
end

clampWindowState(appID, ws, dw, dh)

return ws
end

local function updateWindowVisualFocus()
for appID, entry in pairs(openWindowPanels) do
if IsValid(entry.frame) then
entry.frame.mrpFocused = State.focusedApp == appID
end
end
end

function Computer.FocusApp(appID)
local ws = State.windows[appID]

if not ws or not ws.open then
return
end

ws.minimized = false
removeFromWindowOrder(appID)
State.windowOrder[#State.windowOrder + 1] = appID
syncActiveApp()

local entry = openWindowPanels[appID]

if entry and IsValid(entry.frame) then
entry.frame:SetVisible(true)
entry.frame:MoveToFront()
elseif IsValid(desktopArea) then
ensureAppWindow(appID)
end

if IsValid(hubPanel) then
hubPanel:MoveToFront()
end

if IsValid(notifPanel) then
notifPanel:MoveToFront()
end

if IsValid(dropdownPanel) then
dropdownPanel:MoveToFront()
end

updateWindowVisualFocus()

if isfunction(refreshTaskbar) then
refreshTaskbar()
end
end

function Computer.MinimizeApp(appID)
local ws = State.windows[appID]

if not ws or not ws.open then
return
end

ws.minimized = true

local entry = openWindowPanels[appID]

if entry and IsValid(entry.frame) then
entry.frame:SetVisible(false)
end

if IsValid(dropdownAnchor) and entry and IsValid(entry.frame)
and isPanelDescendant(dropdownAnchor, entry.frame) then
Computer.ClearDropdownOverlay()
end

syncActiveApp()
updateWindowVisualFocus()

if isfunction(refreshTaskbar) then
refreshTaskbar()
end
end

function Computer.CloseApp(appID)
local ws = State.windows[appID]

if ws then
ws.open = false
ws.minimized = false
end

removeFromWindowOrder(appID)

local entry = openWindowPanels[appID]

if entry and IsValid(entry.frame) then
if IsValid(dropdownAnchor) and isPanelDescendant(dropdownAnchor, entry.frame) then
Computer.ClearDropdownOverlay()
end

entry.frame:Remove()
end

openWindowPanels[appID] = nil
syncActiveApp()
updateWindowVisualFocus()

if isfunction(refreshTaskbar) then
refreshTaskbar()
end
end

function Computer.OpenApp(appID)
local session = State.session

if not session then
return
end

if not Computer.CanAccessApp(session.roles, appID) then
Computer.ShowToast(false, "Application réservée à un autre profil.")

return
end

local wasDesktop = State.screen == "desktop"
State.screen = "desktop"
State.hubOpen = false
State.notifOpen = false

local ws = ensureWindowState(appID)
ws.open = true
ws.minimized = false
removeFromWindowOrder(appID)
State.windowOrder[#State.windowOrder + 1] = appID
syncActiveApp()

local app = Computer.AppByID[appID]

if app and app.request then
Computer.RequestData(app.request)
end

if not wasDesktop or not IsValid(desktopArea) then
if isfunction(rebuildScreen) then
rebuildScreen()
end

return
end

if isfunction(refreshHubOverlay) then
refreshHubOverlay()
end

if isfunction(refreshNotifDrawer) then
refreshNotifDrawer()
end

ensureAppWindow(appID)
Computer.FocusApp(appID)
end

function Computer.RefreshApp(appID)
local app = appID and Computer.AppByID[appID]

if app and app.request then
State.lastRequestAt[app.request] = 0
Computer.RequestData(app.request)
end
end

function Computer.RefreshActiveApp()
Computer.RefreshApp(State.focusedApp or State.activeApp)
end

function Computer.RebuildView(appID)
if State.screen ~= "desktop" or not IsValid(desktopArea) then
if isfunction(rebuildScreen) then
rebuildScreen()
end

return
end

local targetID = isstring(appID) and appID or State.focusedApp

if targetID and openWindowPanels[targetID] and IsValid(openWindowPanels[targetID].body) then
rebuildAppBody(targetID)

return
end

if isfunction(rebuildScreen) then
rebuildScreen()
end
end

local function detachEscapeHook()
hook.Remove("PreRender", ESCAPE_HOOK)
escWasDown = false
wasGameUIOpen = false
escSuppressUntil = 0
end

local function detachMouseHook()
hook.Remove("VGUIMousePressed", MOUSE_HOOK)
end

function Computer.CloseOS(fromEscape)
clearRequestQueue()
Computer.ClearDropdownOverlay()
detachMouseHook()

if not fromEscape and RealTime() >= escSuppressUntil then
detachEscapeHook()
end

for id in pairs(openWindowPanels) do
openWindowPanels[id] = nil
end

desktopArea = nil
taskbarPanel = nil
hubPanel = nil
notifPanel = nil
monitorFrame = nil
screenPanel = nil

if IsValid(rootPanel) then
rootPanel:Remove()
end

rootPanel = nil
end

function Computer.ConsumeEscapePress()
escHandledFrame = FrameNumber()
escWasDown = true
wasGameUIOpen = false
escSuppressUntil = RealTime() + ESCAPE_SUPPRESS_SECONDS
gui.HideGameUI()
end

local function handleEscapePress()
if FrameNumber() == escHandledFrame then
return
end

Computer.ConsumeEscapePress()

if Computer.HasDropdownOverlay() then
Computer.ClearDropdownOverlay()

return
end

Computer.CloseOS(true)
end

local function attachEscapeHook()
escWasDown = input.IsKeyDown(KEY_ESCAPE)
wasGameUIOpen = gui.IsGameUIVisible()
escHandledFrame = -1
escSuppressUntil = 0

hook.Add("PreRender", ESCAPE_HOOK, function()
local now = RealTime()
local escDown = input.IsKeyDown(KEY_ESCAPE)
local gameUIOpen = gui.IsGameUIVisible()
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not wasGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

if not IsValid(rootPanel) then
if escRising or now >= escSuppressUntil then
detachEscapeHook()

return
end

if gameUIOpen then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if now < escSuppressUntil then
if gameUIOpen then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if escRising or uiRising then
handleEscapePress()
end
end)
end

local function attachMouseHook()
hook.Add("VGUIMousePressed", MOUSE_HOOK, function(pnl)
if not IsValid(rootPanel) or not IsValid(pnl) then
return
end

if IsValid(dropdownPanel) then
local insideDropdown = isPanelDescendant(pnl, dropdownPanel)
local insideAnchor = IsValid(dropdownAnchor) and isPanelDescendant(pnl, dropdownAnchor)

if not insideDropdown and not insideAnchor then
Computer.ClearDropdownOverlay()
end
end

for appID, entry in pairs(openWindowPanels) do
if IsValid(entry.frame) and entry.frame:IsVisible() and isPanelDescendant(pnl, entry.frame) then
if State.focusedApp ~= appID then
Computer.FocusApp(appID)
end

return
end
end
end)
end

local function buildSleepScreen(parent)
local layer = vgui.Create("DButton", parent)
layer:Dock(FILL)
layer:SetText("")
layer:SetCursor("hand")

local fontDate = UI.GetFont("title")
local fontPrompt = UI.GetFont("label14")
local fontMeta = UI.GetFont("meta12")

layer.DoClick = function()
State.screen = "login"
rebuildScreen()
end

layer.Paint = function(_, w, h)
local P = UIKit.Palette()
UIKit.DrawCover(UIKit.Wallpaper(), w, h)
R.Rect(0, 0, w, h, 0, P.veil)

draw.SimpleText(
clockTimeStr,
"ParadoxMRP.Computer.Clock",
w * 0.5,
h * 0.24,
P.text,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
draw.SimpleText(clockLongDateStr, fontDate, w * 0.5, h * 0.34, P.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

local pillW, pillH = math.min(S(360), w - S(48)), S(44)
local px, py = (w - pillW) * 0.5, h * 0.72
R.Rect(px, py, pillW, pillH, 6, P.glass)
R.Outline(px, py, pillW, pillH, 6, P.borderSoft, 1)
draw.SimpleText(
"Cliquez ou appuyez sur Espace pour vous identifier",
fontPrompt,
w * 0.5,
py + pillH * 0.5,
P.text,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)

local session = State.session
local unitText = session and (session.factionLabel .. " · " .. session.regimentShort) or "Intranet"
draw.SimpleText(unitText, fontMeta, S(32), h - S(28), P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(
"Intranet connecté",
fontMeta,
w - S(32),
h - S(28),
P.success,
TEXT_ALIGN_RIGHT,
TEXT_ALIGN_CENTER
)
end

local exitBtn = UIKit.Button(layer, "Quitter", "danger", function()
Computer.CloseOS()
end, S(92))

layer.PerformLayout = function(_, w)
exitBtn:SetPos(w - exitBtn:GetWide() - S(20), S(18))
end
end

local function createCircularPortrait(parent, modelPath, skin, size, useAccentRing)
local box = vgui.Create("DPanel", parent)
box:SetSize(size, size)
box:SetMouseInputEnabled(false)

box.Paint = function(self, w, h)
local P = UIKit.Palette()
R.BeginMask(self, w, h, w * 0.5)

if useAccentRing then
R.Rect(0, 0, w, h, 1, P.selected)
else
R.Rect(0, 0, w, h, 0, P.surface)
end
end

box.PaintOver = function(self, w, h)
R.EndMask(self)
local P = UIKit.Palette()
R.Outline(0, 0, w, h, w * 0.5, useAccentRing and P.accentLine or P.borderSoft, useAccentRing and 2 or 1)
end

local preview = ParadoxMRP.UI.ModelPreview(
box,
modelPath,
0,
0,
size,
size,
{head = true, skin = skin}
)

if IsValid(preview) then
preview:SetMouseInputEnabled(false)
local ply = LocalPlayer()
local ent = preview:GetEntity()

if IsValid(ply) and IsValid(ent) and ply:GetModel() == modelPath then
for _, bg in ipairs(ply:GetBodyGroups() or {}) do
ent:SetBodygroup(bg.id, ply:GetBodygroup(bg.id))
end
end
end

return box
end

local function getLoginStackTop(h)
return math.max(S(32), math.floor(h * 0.5 - S(240)))
end

local function drawLoginIcon(name, x, y, size, col)
local mrpUI = ParadoxMRP.UI
local iconFn = mrpUI and isfunction(mrpUI.BaseIcon) and mrpUI.BaseIcon or UI.Icon
iconFn(name, x, y, size, col)
end

local function createLoginActionIcon(parent, iconSource, tooltip, isPower, isSubtle, onClick)
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn:SetCursor("hand")
btn:SetTooltip(tooltip)

btn.Paint = function(self, w, h)
local P = UIKit.Palette()
local hovered = self:IsHovered()

if hovered then
R.Rect(0, 0, w, h, S(6), isPower and COL_LOGIN_POWER_HOVER or COL_LOGIN_ICON_HOVER)
end

local isz = S(isSubtle and 20 or 24)
local iconName = isfunction(iconSource) and iconSource() or iconSource
local col = (hovered or not isSubtle) and P.text or COL_LOGIN_SLEEP_IDLE

if isPower and hovered then
col = COL_WHITE
elseif not isPower and not isSubtle and iconName == "mute" then
col = P.muted
end

drawLoginIcon(iconName, (w - isz) * 0.5, (h - isz) * 0.5, isz, col)
end

btn.DoClick = onClick

return btn
end

local function buildLoginScreen(parent)
local session = State.session
local layer = vgui.Create("DPanel", parent)
layer:Dock(FILL)

local fontName = "ParadoxMRP.Computer.LoginName"
local fontSub = "ParadoxMRP.Computer.LoginSub"
local fontEmail = UI.GetFont("meta")
local fontBtn = UI.GetFont("title")
local fontCardTitle = UI.GetFont("label14")
local fontCardSub = UI.GetFont("meta12")
local identityLine = session.rankName .. " · " .. session.regimentShort .. " · " .. session.matricule
local emailLine = isstring(session.email) and session.email or ""
local facLine = session.factionLabel .. " · Intranet"

layer.Paint = function(_, w, h)
local P = UIKit.Palette()
UIKit.DrawCover(UIKit.Wallpaper(), w, h)

local blurActive = RNDX and UI.Options.blur

if blurActive then
RNDX.Rect(0, 0, w, h):Blur(LOGIN_BLUR_INTENSITY):Draw()
end

R.Rect(0, 0, w, h, 0, blurActive and P.loginVeil or P.veilDark)

local cx = w * 0.5
local stackTop = getLoginStackTop(h)
draw.SimpleText(
session.name,
fontName,
cx,
stackTop + S(214),
P.text,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
draw.SimpleText(
identityLine,
fontSub,
cx,
stackTop + S(262),
P.muted,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)

if emailLine ~= "" then
draw.SimpleText(
emailLine,
fontEmail,
cx,
stackTop + S(296),
P.accent,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
end

local cardW, cardH = S(320), S(70)
local cardRad = S(6)
local bx, by = S(34), h - cardH - S(34)
R.Rect(bx, by, cardW, cardH, cardRad, P.glass)
R.Outline(bx, by, cardW, cardH, cardRad, P.borderSoft, 1)
UIKit.DrawCrest(session.regimentID, bx + S(14), by + S(11), S(48))
draw.SimpleText(
"Common Computer",
fontCardTitle,
bx + S(74),
by + S(24),
P.text,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
draw.SimpleText(
facLine,
fontCardSub,
bx + S(74),
by + S(46),
P.muted,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end

local avatarSize = S(162)
local portrait = createCircularPortrait(layer, session.model, session.skin, avatarSize, true)

local openBtn = vgui.Create("DButton", layer)
openBtn:SetSize(S(268), S(48))
openBtn:SetText("")
openBtn:SetCursor("hand")

openBtn.Paint = function(self, w, h)
local hovered = self:IsHovered()
local down = self:IsDown()
local fill = down and COL_LOGIN_BTN_DOWN or (hovered and COL_LOGIN_BTN_HOVER or COL_LOGIN_BTN_IDLE)
local border = hovered and COL_LOGIN_BTN_BORDER_HOVER or COL_LOGIN_BTN_BORDER
local rad = S(6)
R.Rect(0, 0, w, h, rad, fill)
R.Outline(0, 0, w, h, rad, border, 1)
draw.SimpleText("Ouvrir la session", fontBtn, w * 0.5, h * 0.5, COL_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

openBtn.DoClick = function()
State.screen = "desktop"
Computer.RequestData(Request.ALERTS)
rebuildScreen()
end

local sleepBtn = createLoginActionIcon(layer, "clock", "Mettre en veille", false, true, function()
State.screen = "sleep"
rebuildScreen()
end)

local wifiBtn = createLoginActionIcon(layer, "wifi", "Intranet militaire connecté", false, false, function()
Computer.ShowToast(true, "Intranet militaire opérationnel.")
end)

local volBtn = createLoginActionIcon(layer, function()
return State.muted and "mute" or "volume"
end, "Audio du poste", false, false, function()
State.muted = not State.muted
end)

local powerBtn = createLoginActionIcon(layer, "power", "Fermer le poste (Échap)", true, false, function()
Computer.CloseOS()
end)

layer.PerformLayout = function(_, w, h)
local stackTop = getLoginStackTop(h)
portrait:SetPos(math.floor((w - avatarSize) * 0.5), stackTop)

local btnW = openBtn:GetWide()
openBtn:SetPos(math.floor((w - btnW) * 0.5), stackTop + S(334))

local cardH = S(70)
local by = h - cardH - S(34)
local iconBtnSize = S(40)
local iconY = by + math.floor((cardH - iconBtnSize) * 0.5)
local pitch = S(52)
local powerX = w - S(40) - iconBtnSize
local volX = powerX - pitch
local wifiX = volX - pitch
local sleepX = wifiX - pitch - S(4)

sleepBtn:SetSize(iconBtnSize, iconBtnSize)
sleepBtn:SetPos(sleepX, iconY)
wifiBtn:SetSize(iconBtnSize, iconBtnSize)
wifiBtn:SetPos(wifiX, iconY)
volBtn:SetSize(iconBtnSize, iconBtnSize)
volBtn:SetPos(volX, iconY)
powerBtn:SetSize(iconBtnSize, iconBtnSize)
powerBtn:SetPos(powerX, iconY)
end
end

local function buildHubOverlay(parent)
local session = State.session
local wrap = vgui.Create("DPanel", parent)
wrap:Dock(FILL)
wrap:DockPadding(S(28), S(20), S(28), S(20))

wrap.Paint = function(_, w, h)
R.Rect(0, 0, w, h, 0, UIKit.Palette().hubScrim)
end

local hub = vgui.Create("DPanel", wrap)
hub:Dock(FILL)
hub:DockPadding(S(28), S(22), S(28), S(18))

local fontMeta = UI.GetFont("meta")
local fontTitle = UI.GetFont("headline")
local facHeader = "MILITARYRP  /  " .. upperText(session.factionLabel)

hub.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.hubBg)
R.Outline(0, 0, w, h, 6, P.border, 1)
end

local top = vgui.Create("DPanel", hub)
top:Dock(TOP)
top:SetTall(S(66))
top:DockMargin(0, 0, 0, S(14))
top:SetPaintBackground(false)
top.paradoxSurface = "none"
top.Paint = function(_, w, h)
local P = UIKit.Palette()
UIKit.DrawCrest(session.regimentID, 0, S(4), S(48))
draw.SimpleText(facHeader, fontMeta, S(60), S(6), P.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText("COMMON COMPUTER", fontTitle, S(60), S(22), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
surface.SetDrawColor(P.border)
surface.DrawRect(0, h - 1, w, 1)
end

local populateHubGrid
local search = UIKit.SearchBox(top, "Filtrer les applications...", State.hubQuery, function(val)
State.hubQuery = val

if isfunction(populateHubGrid) then
populateHubGrid()
end
end)
search:Dock(RIGHT)
search:SetWide(S(290))
search:DockMargin(0, S(12), 0, S(14))

local footer = vgui.Create("DPanel", hub)
footer:Dock(BOTTOM)
footer:SetTall(S(50))
footer:DockMargin(0, S(12), 0, 0)
footer:SetPaintBackground(false)
footer.paradoxSurface = "none"
footer.Paint = function(_, w)
surface.SetDrawColor(UIKit.Palette().border)
surface.DrawRect(0, 0, w, 1)
end

local backDesk = UIKit.Button(footer, "RETOUR AU BUREAU", "secondary", function()
State.hubOpen = false
refreshHubOverlay()
refreshTaskbar()
end, S(172))
backDesk:Dock(LEFT)
backDesk:DockMargin(0, S(10), S(10), S(2))

local lockBtn = UIKit.Button(footer, "VERROUILLER", "ghost", function()
State.hubOpen = false
State.screen = "login"
rebuildScreen()
end, S(132))
lockBtn:Dock(LEFT)
lockBtn:DockMargin(0, S(10), S(10), S(2))

local quitBtn = UIKit.Button(footer, "QUITTER LE POSTE", "danger", function()
Computer.CloseOS()
end, S(162))
quitBtn:Dock(RIGHT)
quitBtn:DockMargin(S(10), S(10), 0, S(2))

local scroll = UIKit.Scroll(hub)
local cardFont = UI.GetFont("label14")
local subFont = UI.GetFont("meta12")

populateHubGrid = function()
scroll:Clear()

local needle = string.lower(string.Trim(State.hubQuery or ""))
local visibleApps = {}

for _, app in ipairs(Computer.Apps) do
if Computer.CanAccessApp(session.roles, app.id) then
local match = needle == ""
or string.find(string.lower(app.name), needle, 1, true)
or string.find(string.lower(app.subtitle), needle, 1, true)

if match then
visibleApps[#visibleApps + 1] = app
end
end
end

local cols = 4
local idx = 1

while idx <= #visibleApps do
local row = UIKit.Transparent(vgui.Create("DPanel", scroll))
row:Dock(TOP)
row:SetTall(S(72))
row:DockMargin(0, 0, 0, S(10))

local rowApps = {}

for c = 1, cols do
rowApps[c] = visibleApps[idx]
idx = idx + 1
end

row.PerformLayout = function(self, w, h)
local gap = S(10)
local cw = math.floor((w - gap * (cols - 1)) / cols)

for i, child in ipairs(self:GetChildren()) do
child:SetPos((i - 1) * (cw + gap), 0)
child:SetSize(cw, h)
end
end

for _, app in ipairs(rowApps) do
local card = vgui.Create("DButton", row)
card:SetText("")
card:SetCursor("hand")

card.Paint = function(self, w, h)
local P = UIKit.Palette()
local hovered = self:IsHovered()
R.Rect(0, 0, w, h, 4, hovered and P.hover or P.surface)
R.Outline(0, 0, w, h, 4, hovered and P.accent or P.border, 1)

local isz = S(34)
UIKit.DrawAppIcon(app.icon, S(14), (h - isz) * 0.5, isz)

local tx = S(60)
draw.SimpleText(app.name, cardFont, tx, h * 0.5 - S(9), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(
app.subtitle,
subFont,
tx,
h * 0.5 + S(10),
P.muted,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
UI.Icon("chevron_right", w - S(22), (h - S(14)) * 0.5, S(14), hovered and P.accent or P.muted)
end

card.DoClick = function()
Computer.OpenApp(app.id)
end
end
end
end

populateHubGrid()

return wrap
end

local function buildNotifDrawer(parent)
local drawer = vgui.Create("DPanel", parent)
drawer:DockPadding(S(14), S(12), S(14), S(12))

drawer.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 6, P.window)
R.Outline(0, 0, w, h, 6, P.border, 1)
end

local function positionDrawer()
if not IsValid(parent) or not IsValid(drawer) then
return
end

local pw, ph = parent:GetWide(), parent:GetTall()

if pw <= 100 or ph <= 100 then
pw, ph = getDesktopBounds()
end

local dw = math.min(S(350), pw - S(24))
local margin = S(12)
drawer:SetPos(pw - dw - margin, margin)
drawer:SetSize(dw, math.max(S(200), ph - margin * 2))
end

positionDrawer()
drawer.Think = function()
if IsValid(parent) then
local pw = parent:GetWide()
local dw = drawer:GetWide()
local targetX = pw - dw - S(12)

if drawer:GetX() ~= targetX then
positionDrawer()
end
end
end

UIKit.Header(drawer, "VIGIE", "Notifications", "Ouvrir", function()
Computer.OpenApp("vigie")
end)

local scroll = UIKit.Scroll(drawer)
local alertData = State.cache[Request.ALERTS]
local alerts = alertData and alertData.alerts or {}

if #alerts == 0 then
UIKit.Empty(scroll, "Aucune notification récente.")

return drawer
end

local fontTitle = UI.GetFont("label14")
local fontBody = UI.GetFont("meta12")

for i = 1, math.min(#alerts, 12) do
local item = alerts[i]
local card = vgui.Create("DButton", scroll)
card:Dock(TOP)
card:SetTall(S(60))
card:DockMargin(0, 0, 0, S(6))
card:SetText("")
card:SetCursor("hand")

card.Paint = function(self, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 4, self:IsHovered() and P.hover or P.surface)
R.Outline(0, 0, w, h, 4, P.border, 1)

local barCol = P.accent

if item.urgency == "urgent" then
barCol = P.danger
elseif item.urgency == "important" then
barCol = P.warning
end

surface.SetDrawColor(barCol)
surface.DrawRect(0, 0, S(3), h)

draw.SimpleText(item.title, fontTitle, S(12), S(11), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(item.detail, fontBody, S(12), S(34), P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

card.DoClick = function()
if item.kind == "mail" then
Computer.OpenApp("estafette")
elseif item.kind == "appointment" then
Computer.OpenApp("cadence")
elseif item.kind == "leave" then
Computer.OpenApp("releve")
else
Computer.OpenApp("vigie")
end
end
end

return drawer
end

refreshHubOverlay = function()
if IsValid(hubPanel) then
hubPanel:Remove()
hubPanel = nil
end

if State.hubOpen and IsValid(desktopArea) then
hubPanel = buildHubOverlay(desktopArea)
hubPanel:MoveToFront()
end
end

refreshNotifDrawer = function()
if IsValid(notifPanel) then
notifPanel:Remove()
notifPanel = nil
end

if State.notifOpen and IsValid(desktopArea) then
notifPanel = buildNotifDrawer(desktopArea)
notifPanel:MoveToFront()
end
end

local function applyWindowGeometry(appID, entry)
local ws = State.windows[appID]

if not ws or not entry or not IsValid(entry.frame) then
return
end

local dw, dh = getDesktopBounds()
clampWindowState(appID, ws, dw, dh)
entry.frame:SetPos(ws.x, ws.y)
entry.frame:SetSize(ws.w, ws.h)

if entry.grips then
for _, grip in ipairs(entry.grips) do
if IsValid(grip) then
grip:SetVisible(not ws.maximized)
end
end
end
end

local function toggleWindowMaximize(appID)
local ws = State.windows[appID]
local entry = openWindowPanels[appID]

if not ws or not entry or not IsValid(entry.frame) then
return
end

if ws.maximized then
ws.maximized = false
ws.x = ws.restoreX or ws.x
ws.y = ws.restoreY or ws.y
ws.w = ws.restoreW or ws.w
ws.h = ws.restoreH or ws.h
else
ws.restoreX = ws.x
ws.restoreY = ws.y
ws.restoreW = ws.w
ws.restoreH = ws.h
ws.maximized = true
end

applyWindowGeometry(appID, entry)
Computer.FocusApp(appID)
end

local RESIZE_DIRS = {
{key = "nw", cursor = "sizenwse", left = true, top = true},
{key = "n", cursor = "sizens", top = true},
{key = "ne", cursor = "sizenesw", right = true, top = true},
{key = "e", cursor = "sizewe", right = true},
{key = "se", cursor = "sizenwse", right = true, bottom = true},
{key = "s", cursor = "sizens", bottom = true},
{key = "sw", cursor = "sizenesw", left = true, bottom = true},
{key = "w", cursor = "sizewe", left = true},
}

local function attachResizeGrips(win, appID, titleH, ctrlButtonsW)
local grips = {}

for _, dir in ipairs(RESIZE_DIRS) do
local grip = vgui.Create("DPanel", win)
grip:SetCursor(dir.cursor)
grip:SetPaintBackground(false)
grip.paradoxSurface = "none"
grip.mrpDir = dir

if dir.key == "se" then
grip.Paint = function(self, w, h)
local col = self:IsHovered() and COL_GRIP_TICK_HOVER or COL_GRIP_TICK
surface.SetDrawColor(col)
surface.DrawLine(w - 11, h - 2, w - 2, h - 11)
surface.DrawLine(w - 7, h - 2, w - 2, h - 7)
surface.DrawLine(w - 3, h - 2, w - 2, h - 3)
end
else
grip.Paint = noPaint
end

local resizing = false
local startMX, startMY = 0, 0
local startX, startY, startW, startH = 0, 0, 0, 0

grip.OnMousePressed = function(self, code)
if code ~= MOUSE_LEFT then
return
end

local ws = State.windows[appID]

if not ws or ws.maximized or not IsValid(desktopArea) then
return
end

Computer.FocusApp(appID)
Computer.ClearDropdownOverlay()
resizing = true
startMX, startMY = desktopArea:ScreenToLocal(gui.MouseX(), gui.MouseY())
startX, startY, startW, startH = ws.x, ws.y, ws.w, ws.h
self:MouseCapture(true)
end

local function updateResize()
if not resizing or not IsValid(desktopArea) or not IsValid(win) then
return
end

if not input.IsMouseDown(MOUSE_LEFT) then
resizing = false
grip:MouseCapture(false)

return
end

local ws = State.windows[appID]

if not ws then
return
end

local dw, dh = getDesktopBounds()
local spec = getWindowSpec(appID)
local minW = math.min(S(spec.minW), math.max(320, dw - S(16)))
local minH = math.min(S(spec.minH), math.max(240, dh - S(16)))
local mx, my = desktopArea:ScreenToLocal(gui.MouseX(), gui.MouseY())
local dx = mx - startMX
local dy = my - startMY
local nx, ny, nw, nh = startX, startY, startW, startH

if dir.left then
local maxShift = startW - minW
local shift = math.Clamp(dx, -startX, maxShift)
nx = startX + shift
nw = startW - shift
elseif dir.right then
nw = math.Clamp(startW + dx, minW, dw - startX)
end

if dir.top then
local maxShift = startH - minH
local shift = math.Clamp(dy, -startY, maxShift)
ny = startY + shift
nh = startH - shift
elseif dir.bottom then
nh = math.Clamp(startH + dy, minH, dh - startY)
end

ws.x, ws.y, ws.w, ws.h = nx, ny, nw, nh
ws.restoreX, ws.restoreY, ws.restoreW, ws.restoreH = nx, ny, nw, nh
win:SetPos(nx, ny)
win:SetSize(nw, nh)
end

grip.OnCursorMoved = updateResize
grip.Think = function(self)
if resizing then
updateResize()
end
end

grip.OnMouseReleased = function(self, code)
if code == MOUSE_LEFT and resizing then
resizing = false
self:MouseCapture(false)
end
end

grips[#grips + 1] = grip
end

local function layoutGrips(w, h)
local edge = math.max(6, S(7))
local corner = math.max(12, S(14))
local safeTopRight = ctrlButtonsW + 2

for _, grip in ipairs(grips) do
local k = grip.mrpDir.key

if k == "nw" then
grip:SetPos(0, 0)
grip:SetSize(corner, corner)
elseif k == "n" then
grip:SetPos(corner, 0)
grip:SetSize(math.max(0, w - corner - safeTopRight), edge)
elseif k == "ne" then
grip:SetPos(w - 5, 0)
grip:SetSize(5, 5)
elseif k == "e" then
grip:SetPos(w - edge, titleH)
grip:SetSize(edge, math.max(0, h - titleH - corner))
elseif k == "se" then
grip:SetPos(w - corner, h - corner)
grip:SetSize(corner, corner)
elseif k == "s" then
grip:SetPos(corner, h - edge)
grip:SetSize(math.max(0, w - corner * 2), edge)
elseif k == "sw" then
grip:SetPos(0, h - corner)
grip:SetSize(corner, corner)
elseif k == "w" then
grip:SetPos(0, corner)
grip:SetSize(edge, math.max(0, h - corner * 2))
end

grip:MoveToFront()
end
end

return grips, layoutGrips
end

rebuildAppBody = function(appID)
local entry = openWindowPanels[appID]
local app = Computer.AppByID[appID]

if not entry or not IsValid(entry.body) or not app then
return
end

if IsValid(dropdownAnchor) and isPanelDescendant(dropdownAnchor, entry.body) then
Computer.ClearDropdownOverlay()
end

entry.body:Clear()

local builder = Computer.ClientApps[app.id]

if isfunction(builder) then
local data = app.request and State.cache[app.request] or nil
builder(entry.body, data, UIKit)
else
UIKit.Empty(entry.body, "Module en cours de chargement...")
end
end

ensureAppWindow = function(appID)
local app = Computer.AppByID[appID]

if not app or not IsValid(desktopArea) then
return
end

local existing = openWindowPanels[appID]

if existing and IsValid(existing.frame) then
applyWindowGeometry(appID, existing)
existing.frame:SetVisible(not State.windows[appID].minimized)

return existing
end

local ws = ensureWindowState(appID)
local win = vgui.Create("DPanel", desktopArea)
win.mrpAppID = appID
win.mrpFocused = State.focusedApp == appID
win:SetPos(ws.x, ws.y)
win:SetSize(ws.w, ws.h)
win:SetVisible(not ws.minimized)

win.Paint = function(self, w, h)
local P = UIKit.Palette()
local rad = ws.maximized and 0 or 6
R.Rect(0, 0, w, h, rad, P.window)
R.Outline(0, 0, w, h, rad, self.mrpFocused and P.accent or P.border, 1)
end

local titleH = math.max(32, S(44))
local titleBar = vgui.Create("DPanel", win)
titleBar:Dock(TOP)
titleBar:SetTall(titleH)
titleBar:SetCursor("sizeall")

local fontApp = UI.GetFont("label14")
local fontSub = UI.GetFont("meta12")
local subLine = isstring(app.subtitle) and app.subtitle ~= "" and ("· " .. app.subtitle) or nil
surface.SetFont(fontApp)
local nameW = surface.GetTextSize(app.name)

titleBar.Paint = function(_, w, h)
local P = UIKit.Palette()
local focused = win.mrpFocused == true
local barCol = focused and P.titleBar or P.titleBarInactive
R.Rect(1, 1, w - 2, h - 1, ws.maximized and 0 or 6, barCol)
surface.SetDrawColor(barCol)
surface.DrawRect(1, h - S(8), w - 2, S(7))

if focused then
surface.SetDrawColor(P.accent)
surface.DrawRect(1, 1, w - 2, 2)
end

surface.SetDrawColor(P.border)
surface.DrawRect(1, h - 1, w - 2, 1)

local isz = math.max(16, S(22))
UIKit.DrawAppIcon(app.icon, S(14), (h - isz) * 0.5, isz)

local tx = S(14) + isz + S(10)
local nameCol = focused and P.text or P.muted
draw.SimpleText(app.name, fontApp, tx, h * 0.5, nameCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if subLine and w > S(460) then
draw.SimpleText(
subLine,
fontSub,
tx + nameW + S(8),
h * 0.5,
P.subtle,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end
end

local closeW = math.max(36, S(48))
local ctrlW = math.max(32, S(40))
local ctrlButtonsW = closeW + ctrlW * 2

local closeBtn = vgui.Create("DButton", titleBar)
closeBtn:Dock(RIGHT)
closeBtn:SetWide(closeW)
closeBtn:DockMargin(0, 1, 1, 1)
closeBtn:SetText("")
closeBtn:SetCursor("hand")
closeBtn:SetTooltip("Fermer " .. app.name)
closeBtn.Paint = function(self, w, h)
local fill = self:IsDown() and COL_WIN_CLOSE_DOWN
or (self:IsHovered() and COL_WIN_CLOSE_HOVER or COL_WIN_CLOSE)
R.Rect(0, 0, w, h, 0, fill)
local isz = math.max(12, S(15))
UI.Icon("close", (w - isz) * 0.5, (h - isz) * 0.5, isz, COL_WHITE)
end
closeBtn.DoClick = function()
Computer.CloseApp(appID)
end

local maxBtn = vgui.Create("DButton", titleBar)
maxBtn:Dock(RIGHT)
maxBtn:SetWide(ctrlW)
maxBtn:DockMargin(0, 1, 0, 1)
maxBtn:SetText("")
maxBtn:SetCursor("hand")
maxBtn:SetTooltip("Agrandir / Restaurer")
maxBtn.Paint = function(self, w, h)
local P = UIKit.Palette()

if self:IsHovered() then
R.Rect(0, 0, w, h, 0, P.hover)
end

local isz = math.max(12, S(15))
UI.Icon("maximize", (w - isz) * 0.5, (h - isz) * 0.5, isz, P.text)
end
maxBtn.DoClick = function()
toggleWindowMaximize(appID)
end

local minBtn = vgui.Create("DButton", titleBar)
minBtn:Dock(RIGHT)
minBtn:SetWide(ctrlW)
minBtn:DockMargin(0, 1, 0, 1)
minBtn:SetText("")
minBtn:SetCursor("hand")
minBtn:SetTooltip("Réduire")
minBtn.Paint = function(self, w, h)
local P = UIKit.Palette()

if self:IsHovered() then
R.Rect(0, 0, w, h, 0, P.hover)
end

local isz = math.max(12, S(15))
UI.Icon("minimize", (w - isz) * 0.5, (h - isz) * 0.5, isz, P.text)
end
minBtn.DoClick = function()
Computer.MinimizeApp(appID)
end

local dragging = false
local dragOffX, dragOffY = 0, 0
local lastTitleClick = 0

titleBar.OnMousePressed = function(self, code)
if code ~= MOUSE_LEFT then
return
end

Computer.FocusApp(appID)
Computer.ClearDropdownOverlay()

local now = SysTime()

if now - lastTitleClick <= DOUBLE_CLICK_DELAY then
lastTitleClick = 0
toggleWindowMaximize(appID)

return
end

lastTitleClick = now

if not IsValid(desktopArea) then
return
end

local mx, my = desktopArea:ScreenToLocal(gui.MouseX(), gui.MouseY())

if ws.maximized then
local dw, dh = getDesktopBounds()
local frac = math.Clamp(mx / math.max(1, dw), 0.1, 0.9)
ws.maximized = false
ws.w = ws.restoreW or math.min(S(getWindowSpec(appID).w), dw - S(24))
ws.h = ws.restoreH or math.min(S(getWindowSpec(appID).h), dh - S(24))
ws.x = math.Clamp(math.floor(mx - ws.w * frac), 0, math.max(0, dw - ws.w))
ws.y = 0
applyWindowGeometry(appID, openWindowPanels[appID])
end

dragging = true
dragOffX = mx - ws.x
dragOffY = my - ws.y
self:MouseCapture(true)
end

local function updateDrag()
if not dragging or not IsValid(desktopArea) or not IsValid(win) then
return
end

if not input.IsMouseDown(MOUSE_LEFT) then
dragging = false
titleBar:MouseCapture(false)

return
end

local dw, dh = getDesktopBounds()
local mx, my = desktopArea:ScreenToLocal(gui.MouseX(), gui.MouseY())
ws.x = math.Clamp(mx - dragOffX, 0, math.max(0, dw - ws.w))
ws.y = math.Clamp(my - dragOffY, 0, math.max(0, dh - ws.h))
ws.restoreX = ws.x
ws.restoreY = ws.y
win:SetPos(ws.x, ws.y)
end

titleBar.OnCursorMoved = updateDrag
titleBar.Think = function()
if dragging then
updateDrag()
end
end

titleBar.OnMouseReleased = function(self, code)
if code == MOUSE_LEFT and dragging then
dragging = false
self:MouseCapture(false)
end
end

local body = UIKit.Transparent(vgui.Create("DPanel", win))
body:Dock(FILL)
body:DockPadding(S(24), S(16), S(24), S(14))

local grips, layoutGrips = attachResizeGrips(win, appID, titleH, ctrlButtonsW)
win.PerformLayout = function(_, w, h)
layoutGrips(w, h)
end

local entry = {
frame = win,
titleBar = titleBar,
body = body,
grips = grips,
}
openWindowPanels[appID] = entry
applyWindowGeometry(appID, entry)
rebuildAppBody(appID)

return entry
end

local function buildSystemBar(parent)
local session = State.session
local bar = vgui.Create("DPanel", parent)
bar:Dock(TOP)
bar:SetTall(math.max(28, S(38)))

local fontBrand = UI.GetFont("label14")
local fontMeta = UI.GetFont("meta12")
local stationStr = session and session.stationLabel or "Intranet"
local idParts = {stationStr}

if session and isstring(session.matricule) and session.matricule ~= "" then
idParts[#idParts + 1] = session.matricule
end

if session and isstring(session.email) and session.email ~= "" then
idParts[#idParts + 1] = session.email
end

local metaLine = table.concat(idParts, "  ·  ")
surface.SetFont(fontBrand)
local bw = surface.GetTextSize("Common Computer")

bar.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 0, P.systemBar)
surface.SetDrawColor(P.borderSoft)
surface.DrawRect(0, h - 1, w, 1)

local isz = math.max(14, S(18))
UI.Icon("monitor", S(12), (h - isz) * 0.5, isz, P.accent)

local bx = S(12) + isz + S(10)
draw.SimpleText("Common Computer", fontBrand, bx, h * 0.5, P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(metaLine, fontMeta, bx + bw + S(16), h * 0.5, P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local closeBtn = vgui.Create("DButton", bar)
closeBtn:Dock(RIGHT)
closeBtn:SetWide(math.max(34, S(42)))
closeBtn:SetText("")
closeBtn:SetCursor("hand")
closeBtn:SetTooltip("Fermer le poste (Échap)")
closeBtn.Paint = function(self, w, h)
local hovered = self:IsHovered()
local down = self:IsDown()

if down then
R.Rect(0, 0, w, h - 1, 0, COL_WIN_CLOSE_DOWN)
elseif hovered then
R.Rect(0, 0, w, h - 1, 0, COL_WIN_CLOSE_HOVER)
else
R.Rect(S(4), S(4), w - S(8), h - S(9), 3, COL_DESK_CLOSE_BG)
end

local isz = math.max(12, S(15))
UI.Icon("close", (w - isz) * 0.5, (h - isz) * 0.5, isz, (hovered or down) and COL_WHITE or COL_DESK_CLOSE_ICON)
end
closeBtn.DoClick = function()
Computer.CloseOS()
end

local escTag = vgui.Create("DPanel", bar)
escTag:Dock(RIGHT)
escTag:SetWide(S(56))
escTag:SetPaintBackground(false)
escTag.paradoxSurface = "none"
escTag.Paint = function(_, w, h)
local P = UIKit.Palette()
local bh = math.max(18, S(22))
local by = math.floor((h - bh) * 0.5)
R.Rect(S(4), by, w - S(8), bh, 3, P.surface)
R.Outline(S(4), by, w - S(8), bh, 3, P.borderSoft, 1)
draw.SimpleText("Échap", fontMeta, w * 0.5, h * 0.5, P.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local lockBtn = vgui.Create("DButton", bar)
lockBtn:Dock(RIGHT)
lockBtn:SetWide(math.max(30, S(36)))
lockBtn:SetText("")
lockBtn:SetCursor("hand")
lockBtn:SetTooltip("Verrouiller la session")
lockBtn.Paint = function(self, w, h)
local P = UIKit.Palette()

if self:IsHovered() then
R.Rect(S(2), S(4), w - S(4), h - S(8), 3, P.hover)
end

local isz = math.max(13, S(15))
UI.Icon("lock", (w - isz) * 0.5, (h - isz) * 0.5, isz, self:IsHovered() and P.text or P.muted)
end
lockBtn.DoClick = function()
State.screen = "login"
rebuildScreen()
end

return bar
end

local function buildDesktopIcons(parent)
local session = State.session
local shortcuts = {
{
label = "Ce PC",
icon = "pc",
onOpen = function()
State.hubOpen = true
State.notifOpen = false
refreshHubOverlay()
refreshNotifDrawer()
refreshTaskbar()
end,
},
}

for _, appID in ipairs(DESKTOP_APP_ORDER) do
local app = Computer.AppByID[appID]

if app and Computer.CanAccessApp(session.roles, app.id) then
shortcuts[#shortcuts + 1] = {
label = app.name,
icon = app.icon,
onOpen = function()
Computer.OpenApp(app.id)
end,
}
end
end

local fontLabel = UI.GetFont("meta12")
local buttons = {}

for _, sc in ipairs(shortcuts) do
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn:SetCursor("hand")

btn.Paint = function(self, w, h)
local P = UIKit.Palette()

if self:IsHovered() then
R.Rect(0, 0, w, h, 6, P.glass)
R.Outline(0, 0, w, h, 6, P.borderSoft, 1)
end

local isz = math.max(28, math.min(S(44), h - S(34)))
UIKit.DrawAppIcon(sc.icon, math.floor((w - isz) * 0.5), S(8), isz)

local labelY = h - S(15)
draw.SimpleText(
sc.label,
fontLabel,
w * 0.5 + 1,
labelY + 1,
COL_SHADOW,
TEXT_ALIGN_CENTER,
TEXT_ALIGN_CENTER
)
draw.SimpleText(sc.label, fontLabel, w * 0.5, labelY, P.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

btn.DoClick = sc.onOpen
buttons[#buttons + 1] = btn
end

local function layoutIcons(_, dh)
local startX = S(14)
local startY = S(14)
local tileW = math.max(82, S(108))
local tileH = math.max(66, S(86))
local gapX = S(10)
local gapY = S(8)
local usableH = math.max(tileH, dh - startY * 2)
local perCol = math.max(1, math.floor((usableH + gapY) / (tileH + gapY)))

for i, btn in ipairs(buttons) do
local col = math.floor((i - 1) / perCol)
local row = (i - 1) % perCol
btn:SetSize(tileW, tileH)
btn:SetPos(startX + col * (tileW + gapX), startY + row * (tileH + gapY))
end
end

return layoutIcons
end

local function buildTaskbarContents(bar)
bar:Clear()

local session = State.session
local fontClock = UI.GetFont("meta12")
local fontUnit = UI.GetFont("label14")
local fontSearch = UI.GetFont("body14")

local unitBtn = vgui.Create("DButton", bar)
unitBtn:Dock(LEFT)
unitBtn:SetWide(S(168))
unitBtn:DockMargin(S(8), S(6), 0, S(6))
unitBtn:SetText("")
unitBtn:SetCursor("hand")

unitBtn.Paint = function(self, w, h)
local P = UIKit.Palette()

if self:IsHovered() or State.hubOpen then
R.Rect(0, 0, w, h, 4, P.hover)
end

local csz = math.max(22, S(30))
UIKit.DrawCrest(session.regimentID, S(6), (h - csz) * 0.5, csz)
local tx = S(6) + csz + S(8)
draw.SimpleText("Intranet", fontUnit, tx, h * 0.5 - S(7), P.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(
session.regimentShort,
fontClock,
tx,
h * 0.5 + S(8),
P.muted,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end

unitBtn.DoClick = function()
State.hubOpen = not State.hubOpen
State.notifOpen = false
refreshHubOverlay()
refreshNotifDrawer()
refreshTaskbar()
end

local notifBtn = vgui.Create("DButton", bar)
notifBtn:Dock(RIGHT)
notifBtn:SetWide(S(38))
notifBtn:DockMargin(S(2), S(8), S(10), S(8))
notifBtn:SetText("")
notifBtn:SetCursor("hand")
notifBtn:SetTooltip("Notifications")

notifBtn.Paint = function(self, w, h)
local P = UIKit.Palette()

if self:IsHovered() or State.notifOpen then
R.Rect(0, 0, w, h, 4, P.hover)
end

local isz = S(17)
UI.Icon("bell", (w - isz) * 0.5, (h - isz) * 0.5, isz, P.text)

local badgeCount = (session.unreadMail or 0)
+ (session.unreadSharedMail or 0)
+ (session.pendingAppointments or 0)

if badgeCount > 0 then
R.Rect(w * 0.5 + S(3), S(6), S(7), S(7), 4, P.danger)
end
end

notifBtn.DoClick = function()
State.notifOpen = not State.notifOpen
State.hubOpen = false

if State.notifOpen then
Computer.RequestData(Request.ALERTS)
end

refreshHubOverlay()
refreshNotifDrawer()
refreshTaskbar()
end

local clockBox = vgui.Create("DPanel", bar)
clockBox:Dock(RIGHT)
clockBox:SetWide(S(86))
clockBox:DockMargin(S(4), S(6), S(4), S(6))
clockBox:SetPaintBackground(false)
clockBox.paradoxSurface = "none"
clockBox.Paint = function(_, w, h)
local P = UIKit.Palette()
local rx = w - S(4)
draw.SimpleText(clockTimeStr, fontClock, rx, h * 0.5 - S(7), P.text, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
draw.SimpleText(clockDateStr, fontClock, rx, h * 0.5 + S(8), P.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local volBtn = vgui.Create("DButton", bar)
volBtn:Dock(RIGHT)
volBtn:SetWide(S(32))
volBtn:DockMargin(S(2), S(10), S(2), S(10))
volBtn:SetText("")
volBtn:SetCursor("hand")
volBtn:SetTooltip("Audio du poste")
volBtn.Paint = function(self, w, h)
local P = UIKit.Palette()

if self:IsHovered() then
R.Rect(0, 0, w, h, 4, P.hover)
end

local isz = S(16)
UI.Icon(State.muted and "mute" or "volume", (w - isz) * 0.5, (h - isz) * 0.5, isz, P.text)
end

volBtn.DoClick = function()
State.muted = not State.muted
end

local netBtn = vgui.Create("DButton", bar)
netBtn:Dock(RIGHT)
netBtn:SetWide(S(32))
netBtn:DockMargin(S(2), S(10), S(2), S(10))
netBtn:SetText("")
netBtn:SetCursor("hand")
netBtn:SetTooltip("Intranet militaire connecté")
netBtn.Paint = function(self, w, h)
local P = UIKit.Palette()

if self:IsHovered() then
R.Rect(0, 0, w, h, 4, P.hover)
end

local isz = S(16)
UI.Icon("wifi", (w - isz) * 0.5, (h - isz) * 0.5, isz, P.text)
end

netBtn.DoClick = function()
Computer.ShowToast(true, "Intranet militaire opérationnel.")
end

local center = UIKit.Transparent(vgui.Create("DPanel", bar))
center:Dock(FILL)

local pinnedItems = {
{
isHub = true,
icon = "pc",
tooltip = "Ce PC · Applications",
},
}
local seen = {}

for _, app in ipairs(Computer.Apps) do
if app.pinned and Computer.CanAccessApp(session.roles, app.id) then
pinnedItems[#pinnedItems + 1] = app
seen[app.id] = true
end
end

for _, openID in ipairs(State.windowOrder) do
local ws = State.windows[openID]

if ws and ws.open and not seen[openID] and Computer.AppByID[openID] then
pinnedItems[#pinnedItems + 1] = Computer.AppByID[openID]
seen[openID] = true
end
end

local startW = S(40)
local searchW = S(190)
local itemW = S(42)
local gap = S(6)
local totalW = startW + gap + searchW + #pinnedItems * (itemW + gap)

local strip = UIKit.Transparent(vgui.Create("DPanel", center))
strip:SetSize(totalW, S(42))

center.PerformLayout = function(self, w, h)
local barW = IsValid(bar) and bar:GetWide() or w
local cx = self:GetPos()
local minX = S(6)
local maxX = math.max(minX, w - totalW - minX)
local tx = math.Clamp(math.floor((barW - totalW) * 0.5) - cx, minX, maxX)
strip:SetPos(tx, math.floor((h - strip:GetTall()) * 0.5))
end

local startBtn = vgui.Create("DButton", strip)
startBtn:Dock(LEFT)
startBtn:SetWide(startW)
startBtn:DockMargin(0, 0, gap, 0)
startBtn:SetText("")
startBtn:SetCursor("hand")
startBtn:SetTooltip("Menu Intranet")

startBtn.Paint = function(self, w, h)
local P = UIKit.Palette()

if self:IsHovered() or State.hubOpen then
R.Rect(0, 0, w, h, 4, P.hover)
end

local sq = math.max(6, S(8))
local sp = 2
local ox = math.floor((w - (sq * 2 + sp)) * 0.5)
local oy = math.floor((h - (sq * 2 + sp)) * 0.5)
surface.SetDrawColor(P.accent)
surface.DrawRect(ox, oy, sq, sq)
surface.DrawRect(ox + sq + sp, oy, sq, sq)
surface.DrawRect(ox, oy + sq + sp, sq, sq)
surface.DrawRect(ox + sq + sp, oy + sq + sp, sq, sq)
end

startBtn.DoClick = function()
State.hubOpen = not State.hubOpen
State.notifOpen = false
refreshHubOverlay()
refreshNotifDrawer()
refreshTaskbar()
end

local searchBtn = vgui.Create("DButton", strip)
searchBtn:Dock(LEFT)
searchBtn:SetWide(searchW)
searchBtn:DockMargin(0, S(4), gap, S(4))
searchBtn:SetText("")
searchBtn:SetCursor("hand")

searchBtn.Paint = function(self, w, h)
local P = UIKit.Palette()
local rad = math.floor(h * 0.5)
R.Rect(0, 0, w, h, rad, self:IsHovered() and P.hover or P.raised)
R.Outline(0, 0, w, h, rad, P.border, 1)
local isz = S(15)
UI.Icon("search", S(12), (h - isz) * 0.5, isz, P.muted)
draw.SimpleText("Applications...", fontSearch, S(34), h * 0.5, P.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

searchBtn.DoClick = function()
State.hubOpen = true
State.notifOpen = false
refreshHubOverlay()
refreshNotifDrawer()
refreshTaskbar()
end

for idx, item in ipairs(pinnedItems) do
local b = vgui.Create("DButton", strip)
b:Dock(LEFT)
b:SetWide(itemW)
b:DockMargin(0, 0, idx < #pinnedItems and gap or 0, 0)
b:SetText("")
b:SetCursor("hand")
b:SetTooltip(item.tooltip or (item.name .. " · " .. item.subtitle))

b.Paint = function(self, w, h)
local P = UIKit.Palette()
local ws = not item.isHub and State.windows[item.id] or nil
local isOpen = ws ~= nil and ws.open == true
local isFocused = not item.isHub and State.focusedApp == item.id and isOpen and not ws.minimized

if isFocused then
R.Rect(0, 0, w, h, 4, P.selected)
elseif item.isHub and State.hubOpen then
R.Rect(0, 0, w, h, 4, P.hover)
elseif isOpen then
R.Rect(0, 0, w, h, 4, self:IsHovered() and P.hover or P.surface)
elseif self:IsHovered() then
R.Rect(0, 0, w, h, 4, P.surface)
end

local isz = math.max(18, S(26))
UIKit.DrawAppIcon(item.icon, math.floor((w - isz) * 0.5), math.floor((h - isz) * 0.5) - 1, isz)

if not item.isHub and item.id == "estafette" then
local mailUnread = (session.unreadMail or 0) + (session.unreadSharedMail or 0)

if mailUnread > 0 then
R.Rect(w - S(11), S(4), S(7), S(7), 4, P.danger)
end
elseif not item.isHub and item.id == "cadence" and (session.pendingAppointments or 0) > 0 then
R.Rect(w - S(11), S(4), S(7), S(7), 4, P.warning)
end

if isOpen then
local barW = isFocused and S(22) or (ws.minimized and S(8) or S(14))
local barCol = isFocused and P.accent or P.muted
R.Rect((w - barW) * 0.5, h - S(4), barW, S(3), 2, barCol)
end
end

b.DoClick = function()
if item.isHub then
State.hubOpen = not State.hubOpen
State.notifOpen = false
refreshHubOverlay()
refreshNotifDrawer()
refreshTaskbar()

return
end

local ws = State.windows[item.id]

if ws and ws.open then
if State.focusedApp == item.id and not ws.minimized then
Computer.MinimizeApp(item.id)
else
Computer.FocusApp(item.id)
end
else
Computer.OpenApp(item.id)
end
end
end
end

refreshTaskbar = function()
if IsValid(taskbarPanel) and State.session then
buildTaskbarContents(taskbarPanel)
end
end

local function buildDesktop(parent)
for id in pairs(openWindowPanels) do
openWindowPanels[id] = nil
end

hubPanel = nil
notifPanel = nil

buildSystemBar(parent)

local bar = vgui.Create("DPanel", parent)
bar:Dock(BOTTOM)
bar:SetTall(math.max(40, S(54)))
bar.Paint = function(_, w, h)
local P = UIKit.Palette()
R.Rect(0, 0, w, h, 0, P.taskbar)
surface.SetDrawColor(P.borderSoft)
surface.DrawRect(0, 0, w, 1)
end
taskbarPanel = bar
buildTaskbarContents(bar)

local desk = vgui.Create("DPanel", parent)
desk:Dock(FILL)
desktopArea = desk

local fontMark = UI.GetFont("meta12")
local stationMark = "Common Computer · " .. (State.session and State.session.stationLabel or "Intranet")

desk.Paint = function(_, w, h)
local P = UIKit.Palette()
UIKit.DrawCover(UIKit.Wallpaper(), w, h)
draw.SimpleText(
stationMark,
fontMark,
w - S(16),
h - S(14),
P.muted,
TEXT_ALIGN_RIGHT,
TEXT_ALIGN_CENTER
)
end

local layoutIcons = buildDesktopIcons(desk)
desk.PerformLayout = function(_, w, h)
layoutIcons(w, h)

for appID, entry in pairs(openWindowPanels) do
if IsValid(entry.frame) then
applyWindowGeometry(appID, entry)
end
end
end

for _, appID in ipairs(State.windowOrder) do
local ws = State.windows[appID]

if ws and ws.open then
ensureAppWindow(appID)
end
end

updateWindowVisualFocus()
refreshHubOverlay()
refreshNotifDrawer()
end

rebuildScreen = function()
if not IsValid(screenPanel) or not State.session then
return
end

Computer.ClearDropdownOverlay()
screenPanel:Clear()
desktopArea = nil
taskbarPanel = nil
hubPanel = nil
notifPanel = nil

for id in pairs(openWindowPanels) do
openWindowPanels[id] = nil
end

if State.screen == "sleep" then
buildSleepScreen(screenPanel)
elseif State.screen == "login" then
buildLoginScreen(screenPanel)
else
buildDesktop(screenPanel)
end
end

local function computeMonitorRect(sw, sh)
local targetW = math.min(math.floor(sw * 0.82), math.floor(sh * 0.82 * 1.9))
local targetH = math.floor(sh * 0.82)
local cw = math.Clamp(targetW, math.min(sw - 16, 860), sw - 20)
local ch = math.Clamp(targetH, math.min(sh - 16, 520), sh - 20)
local cx = math.floor((sw - cw) * 0.5)
local cy = math.floor((sh - ch) * 0.5)
local bezelLR = math.max(10, S(16))
local bezelTop = math.max(8, S(11))
local bezelBot = math.max(16, S(24))

return cx, cy, cw, ch, bezelLR, bezelTop, bezelBot
end

local function layoutMonitorHierarchy()
if not IsValid(rootPanel) or not IsValid(monitorFrame) or not IsValid(screenPanel) then
return
end

local sw, sh = ScrW(), ScrH()
rootPanel:SetSize(sw, sh)

local cx, cy, cw, ch, bezelLR, bezelTop, bezelBot = computeMonitorRect(sw, sh)
monitorFrame:SetPos(cx, cy)
monitorFrame:SetSize(cw, ch)
screenPanel:SetPos(bezelLR, bezelTop)
screenPanel:SetSize(cw - bezelLR * 2, ch - bezelTop - bezelBot)
rootPanel.mrpMonitorRect = {x = cx, y = cy, w = cw, h = ch}
end

local function openRootOverlay()
updateComputerScale()

if IsValid(rootPanel) then
layoutMonitorHierarchy()
rebuildScreen()

return
end

local frame = vgui.Create("EditablePanel")
frame:SetName("ParadoxMRPComputerOS")
frame:SetPos(0, 0)
frame:SetSize(ScrW(), ScrH())
frame:MakePopup()
frame:SetKeyboardInputEnabled(true)
frame:SetMouseInputEnabled(true)
rootPanel = frame

frame.Paint = function(self, w, h)
R.Rect(0, 0, w, h, 0, COL_WORLD_DIM)

local mr = self.mrpMonitorRect

if mr then
R.Rect(mr.x + S(2), mr.y + S(8), mr.w, mr.h, S(14), COL_MONITOR_SHADOW)
end
end

local monitor = vgui.Create("DPanel", frame)
monitorFrame = monitor
local hwFont = UI.GetFont("meta12")

monitor.Paint = function(_, w, h)
local P = UIKit.Palette()
local rad = S(12)
R.Rect(0, 0, w, h, rad, P.chassis)
R.Outline(0, 0, w, h, rad, P.chassisBevel, 1)

if IsValid(screenPanel) then
local sx, sy = screenPanel:GetPos()
local sw, sh = screenPanel:GetSize()
R.Rect(sx - 2, sy - 2, sw + 4, sh + 4, 4, P.chassisInnerEdge)
end

local session = State.session
local badgeText = session and session.stationLabel or "POSTE TACTIQUE"
local bezelBot = math.max(16, S(24))
local botMidY = h - bezelBot * 0.5
draw.SimpleText(badgeText, hwFont, S(20), botMidY, P.subtle, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local ledSz = math.max(5, S(6))
local ledCol = State.screen == "sleep" and COL_LED_SLEEP or COL_LED_ON
R.Rect(w - S(22) - ledSz, math.floor(botMidY - ledSz * 0.5), ledSz, ledSz, math.floor(ledSz * 0.5), ledCol)
end

local screen = UIKit.Transparent(vgui.Create("DPanel", monitor))
screenPanel = screen

local toastFont = UI.GetFont("label14")

screen.PaintOver = function(_, w)
if not toastData or CurTime() > toastData.untilTime then
return
end

local P = UIKit.Palette()
local tw = math.min(S(360), w - S(32))
local th = S(42)
local tx = w - tw - S(16)
local ty = S(48)
local edge = toastData.ok and P.success or P.danger
R.Rect(tx, ty, tw, th, 4, P.window)
R.Outline(tx, ty, tw, th, 4, edge, 1)
surface.SetDrawColor(edge)
surface.DrawRect(tx, ty, S(4), th)
draw.SimpleText(
toastData.message,
toastFont,
tx + S(14),
ty + th * 0.5,
P.text,
TEXT_ALIGN_LEFT,
TEXT_ALIGN_CENTER
)
end

frame.Think = function(self)
local now = CurTime()

if now >= nextClockUpdate then
nextClockUpdate = now + 1
updateClockStrings()
end

local sw, sh = ScrW(), ScrH()

if self:GetWide() ~= sw or self:GetTall() ~= sh then
updateComputerScale()
createComputerFonts()
layoutMonitorHierarchy()
end
end

frame.OnKeyCodePressed = function(_, key)
if key == KEY_ESCAPE then
handleEscapePress()

return
end

if (key == KEY_SPACE or key == KEY_ENTER) and State.screen == "sleep" then
State.screen = "login"
rebuildScreen()
end
end

layoutMonitorHierarchy()
attachEscapeHook()
attachMouseHook()
updateClockStrings()
rebuildScreen()
end

local function readCompressedPayload()
local len = net.ReadUInt(16)

if len <= 0 then
return nil
end

local raw = util.Decompress(net.ReadData(len))

if not isstring(raw) then
return nil
end

return util.JSONToTable(raw)
end

local function updateMailBadges(payload)
if not State.session or not istable(payload.mails) then
return
end

local unread = 0
local unreadShared = 0

for _, m in ipairs(payload.mails) do
if not m.isSent then
if m.isShared then
if (m.claimedByCharID or 0) == 0 then
unreadShared = unreadShared + 1
end
elseif m.recipientCharID == State.session.charID and not m.isRead then
unread = unread + 1
end
end
end

State.session.unreadMail = unread
State.session.unreadSharedMail = unreadShared
end

local function updateAppointmentBadges(payload)
if not State.session or not istable(payload.appointments) then
return
end

local pending = 0

for _, a in ipairs(payload.appointments) do
if a.canAccept or a.canAcceptCounter then
pending = pending + 1
end
end

State.session.pendingAppointments = pending
end

net.Receive(Net.OPEN, function()
local payload = readCompressedPayload()

if not istable(payload) then
return
end

if isnumber(payload.serverNow) and payload.serverNow > 0 then
clockOffset = payload.serverNow - os.time()
end

State.session = payload
State.cache = {}
State.screen = "desktop"
State.windows = {}
State.windowOrder = {}
State.focusedApp = nil
State.activeApp = nil
State.minimized = false
State.maximized = false
State.hubOpen = false
State.notifOpen = false
State.hubQuery = ""
clearRequestQueue()

openRootOverlay()
Computer.RequestData(Request.ALERTS)
end)

net.Receive(Net.DATA, function()
local reqType = net.ReadUInt(5)
local payload = readCompressedPayload()

if not istable(payload) then
return
end

State.cache[reqType] = payload

if reqType == Request.MAIL_SEARCH then
if isfunction(mailSearchListener) then
mailSearchListener(payload)
end

return
end

if reqType == Request.MAIL_LIST then
updateMailBadges(payload)
elseif reqType == Request.APPOINTMENTS then
updateAppointmentBadges(payload)
end

if not IsValid(rootPanel) or State.screen ~= "desktop" then
return
end

if reqType == Request.ALERTS then
if State.notifOpen then
refreshNotifDrawer()
end

if openWindowPanels.vigie and IsValid(openWindowPanels.vigie.body) then
rebuildAppBody("vigie")
end

refreshTaskbar()

return
end

local targetAppID = Computer.AppByRequest[reqType]

if targetAppID and openWindowPanels[targetAppID] and IsValid(openWindowPanels[targetAppID].body) then
local preserveFn = preserveRebuildChecks[targetAppID]

if not isfunction(preserveFn) or not preserveFn() then
rebuildAppBody(targetAppID)
end
end

refreshTaskbar()
end)

local function queueRefreshList(reqList)
for _, reqType in ipairs(reqList) do
Computer.RequestData(reqType)
end
end

net.Receive(Net.FEEDBACK, function()
local ok = net.ReadBool()
local actionType = net.ReadUInt(5)
local message = net.ReadString()

Computer.ShowToast(ok, message)

local handler = feedbackHandlers[actionType]

if isfunction(handler) then
handler(ok, message)
end

if actionType == Action.RESPOND_APPOINTMENT then
local reqs = {}

if openWindowPanels.cadence then
reqs[#reqs + 1] = Request.APPOINTMENTS
end

if openWindowPanels.estafette then
reqs[#reqs + 1] = Request.MAIL_LIST
end

if #reqs == 0 then
reqs[#reqs + 1] = Request.APPOINTMENTS
end

queueRefreshList(reqs)

return
end

if actionType == Action.CLAIM_SHARED_MAIL then
queueRefreshList({Request.MAIL_LIST})

return
end

if ok and actionType == Action.SEND_MAIL then
local reqs = {Request.MAIL_LIST}

if openWindowPanels.cadence then
reqs[#reqs + 1] = Request.APPOINTMENTS
end

queueRefreshList(reqs)

return
end

if ok then
Computer.RefreshActiveApp()
end
end)

concommand.Add("mrp_computer_open", function()
local now = CurTime()

if now - State.lastOpenAt < 0.6 then
return
end

State.lastOpenAt = now
net.Start(Net.OPEN)
net.SendToServer()
end)

hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:ComputerScale", function()
updateComputerScale()
createComputerFonts()

if IsValid(rootPanel) then
layoutMonitorHierarchy()
rebuildScreen()
end
end)

hook.Add("OnScreenSizeChanged", "ParadoxMRP:ComputerResize", function()
updateComputerScale()
createComputerFonts()

if IsValid(rootPanel) then
layoutMonitorHierarchy()
rebuildScreen()
end
end)

local function resetClientSession()
Computer.CloseOS()
State.session = nil
State.cache = {}
State.screen = "desktop"
State.windows = {}
State.windowOrder = {}
State.focusedApp = nil
State.activeApp = nil
State.minimized = false
State.maximized = false
State.hubOpen = false
State.notifOpen = false
State.hubQuery = ""
toastData = nil
end

hook.Add("Paradox_ReceiveVar", "ParadoxMRP:ComputerCharChanged", function(name, value, ent, oldValue)
if ent ~= LocalPlayer() or name ~= "Player:charID" then
return
end

if istable(oldValue) and istable(value) and oldValue[1] == value[1] then
return
end

resetClientSession()
end)

