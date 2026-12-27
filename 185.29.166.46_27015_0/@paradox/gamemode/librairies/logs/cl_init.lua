-- oink.industries
-- lua source: @paradox/gamemode/librairies/logs/cl_init.lua
local logs = Paradox.Logs

local MAX_SEARCH_TERMS = 8
local MAX_TERM_BYTES = 64
local MAX_PLAYERS = 63
local FETCH_DEBOUNCE_SEC = 0.35
local COPY_FLASH_SEC = 1.2
local ESCAPE_HOOK = "Paradox.Logs.WindowEscape"
local ESCAPE_SUPPRESS_SEC = 0.20

local SCALE_BARLOW = 1.349
local SCALE_MANROPE = 1.366
local SCALE_MONO = 1.565

local ELLIPSIS = "…"

logs._playerActions = logs._playerActions or {}

function logs.RegisterPlayerAction(def)
if not istable(def) or not isstring(def.id) or def.id == "" then return end

if not isstring(def.label) or def.label == "" or not isfunction(def.onClick) then return end

local entry = {
id = def.id,
label = def.label,
icon = isstring(def.icon) and def.icon ~= "" and def.icon or nil,
tooltip = isstring(def.tooltip) and def.tooltip ~= "" and def.tooltip or nil,
visible = isfunction(def.visible) and def.visible or nil,
onClick = def.onClick,
}

local list = logs._playerActions

for i = 1, #list do
if list[i].id == entry.id then
list[i] = entry

return
end
end

list[#list + 1] = entry
end

local state = {
modules = {},
players = {},
expanded = {},
search = "",
page = 0,
}

local activeView = nil
local standaloneWindow = nil
local sequence = 0
local fontRev = 0
local lastFontScale = nil
local escWasDown = false
local wasGameUIOpen = false
local escSuppressUntil = 0
local escHandledFrame = -1

local function getUI()
return Paradox and Paradox.UI or nil
end

local function nowSec()
if isfunction(SysTime) then return SysTime() end

if isfunction(CurTime) then return CurTime() end

return 0
end

local function currentFrame()
return isfunction(FrameNumber) and FrameNumber() or -1
end

local function makeColor(r, g, b, a)
if isfunction(Color) then return Color(r, g, b, a or 255) end

return {r = r, g = g, b = b, a = a or 255}
end

local SEMANTIC_MOD = makeColor(255, 202, 100, 255)
local SEMANTIC_COMBAT = makeColor(255, 118, 109, 255)
local SEMANTIC_MINT = makeColor(146, 228, 191, 255)
local SEMANTIC_BACKDROP = makeColor(0, 0, 0, 128)

local THEME = {
canvas = makeColor(16, 20, 25, 255),
surface = makeColor(23, 30, 37, 255),
raised = makeColor(32, 42, 52, 255),
input = makeColor(17, 24, 32, 255),
border = makeColor(48, 61, 72, 255),
divider = makeColor(38, 49, 59, 255),
hover = makeColor(36, 47, 58, 255),
selected = makeColor(25, 51, 74, 255),
accent = makeColor(85, 173, 255, 255),
accentHover = makeColor(134, 201, 255, 255),
accentPressed = makeColor(68, 149, 228, 255),
focus = makeColor(180, 221, 255, 255),
text = makeColor(242, 246, 249, 255),
muted = makeColor(175, 191, 204, 255),
disabled = makeColor(125, 141, 154, 255),
onAccent = makeColor(16, 20, 25, 255),
}

local function copyColor(dst, src, fallbackR, fallbackG, fallbackB, fallbackA)
if istable(src) then
dst.r = src.r or fallbackR
dst.g = src.g or fallbackG
dst.b = src.b or fallbackB
dst.a = src.a or fallbackA or 255

return
end

dst.r = fallbackR
dst.g = fallbackG
dst.b = fallbackB
dst.a = fallbackA or 255
end

local function syncTheme()
local ui = getUI()
local tc = ui and ui.Theme and ui.Theme.colors or nil
local pc = Paragon and Paragon.Controls and Paragon.Controls.Palette or nil

if tc then
copyColor(THEME.canvas, tc.canvas, 16, 20, 25, 255)
copyColor(THEME.surface, tc.surface or tc.card, 23, 30, 37, 255)
copyColor(THEME.raised, tc.raised, 32, 42, 52, 255)
copyColor(THEME.input, tc.input, 17, 24, 32, 255)
copyColor(THEME.border, tc.border, 48, 61, 72, 255)
copyColor(THEME.divider, tc.divider, 38, 49, 59, 255)
copyColor(THEME.hover, tc.hover or tc.raised, 36, 47, 58, 255)
copyColor(THEME.selected, tc.selected, 25, 51, 74, 255)
copyColor(THEME.accent, tc.gold, 85, 173, 255, 255)
copyColor(THEME.accentHover, tc.goldHover, 134, 201, 255, 255)
copyColor(THEME.accentPressed, tc.goldDown, 68, 149, 228, 255)
copyColor(THEME.focus, tc.focus, 180, 221, 255, 255)
copyColor(THEME.text, tc.text, 242, 246, 249, 255)
copyColor(THEME.muted, tc.muted, 175, 191, 204, 255)
copyColor(THEME.disabled, tc.disabled, 125, 141, 154, 255)
copyColor(THEME.onAccent, tc.onGold, 16, 20, 25, 255)

return
end

if pc then
copyColor(THEME.canvas, pc.tableBg or pc.sidebar, 16, 17, 19, 255)
copyColor(THEME.surface, pc.content or pc.panel, 26, 28, 31, 255)
copyColor(THEME.raised, pc.panelRaised or pc.panel, 41, 44, 48, 255)
copyColor(THEME.input, pc.input, 20, 22, 24, 255)
copyColor(THEME.border, pc.border, 58, 62, 68, 255)
copyColor(THEME.divider, pc.divider, 45, 49, 55, 255)
copyColor(THEME.hover, pc.panelRaised, 41, 44, 48, 255)
copyColor(THEME.selected, pc.selectedBg, 46, 50, 56, 255)
copyColor(THEME.accent, pc.accent, 209, 210, 208, 255)
copyColor(THEME.accentHover, pc.accentHover, 230, 231, 229, 255)
copyColor(THEME.accentPressed, pc.muted, 166, 169, 174, 255)
copyColor(THEME.focus, pc.accentHover, 230, 231, 229, 255)
copyColor(THEME.text, pc.text, 241, 240, 234, 255)
copyColor(THEME.muted, pc.muted, 166, 169, 174, 255)
copyColor(THEME.disabled, pc.disabled, 104, 109, 112, 255)
copyColor(THEME.onAccent, pc.onAccent, 16, 17, 19, 255)
end
end

syncTheme()

local function scale(value)
local ui = getUI()

if ui and isfunction(ui.Scale) then return ui.Scale(value) end

return math.floor(value + 0.5)
end

local FONT_FILES = {
["Barlow Condensed"] = "BarlowCondensed-Bold.ttf",
["Barlow Condensed SemiBold"] = "BarlowCondensed-SemiBold.ttf",
["Manrope"] = "Manrope-Regular.ttf",
["Manrope Medium"] = "Manrope-Medium.ttf",
["Manrope SemiBold"] = "Manrope-SemiBold.ttf",
["JetBrains Mono Medium"] = "JetBrainsMono-Medium.ttf",
}

local FONT_SPECS = {
title = {"Barlow Condensed", 28, 700, SCALE_BARLOW},
replayBig = {"Barlow Condensed SemiBold", 20, 600, SCALE_BARLOW},
button = {"Barlow Condensed SemiBold", 16, 600, SCALE_BARLOW},
badge = {"Barlow Condensed SemiBold", 15, 600, SCALE_BARLOW},
category = {"Manrope SemiBold", 14, 600, SCALE_MANROPE},
mod = {"Manrope Medium", 13, 500, SCALE_MANROPE},
body = {"Manrope", 14, 400, SCALE_MANROPE},
bodyBold = {"Manrope SemiBold", 14, 600, SCALE_MANROPE},
detailMsg = {"Manrope Medium", 15, 500, SCALE_MANROPE},
playerName = {"Manrope SemiBold", 16, 600, SCALE_MANROPE},
mono = {"JetBrains Mono Medium", 14, 500, SCALE_MONO},
monoSmall = {"JetBrains Mono Medium", 13, 500, SCALE_MONO},
monoTiny = {"JetBrains Mono Medium", 12, 500, SCALE_MONO},
}

local FONTS = {}

local function rebuildFonts()
fontRev = fontRev + 1
lastFontScale = scale(100)

for key, spec in pairs(FONT_SPECS) do
local name = "Paradox.Logs." .. key
FONTS[key] = name

if surface and isfunction(surface.CreateFont) then
local isWin = not (system and isfunction(system.IsWindows)) or system.IsWindows()
local family = isWin and spec[1] or (FONT_FILES[spec[1]] or spec[1])
surface.CreateFont(name, {
font = family,
size = math.max(11, scale(spec[2] * spec[4])),
weight = spec[3],
extended = true,
antialias = true,
})
end
end
end

local function ensureFontsCurrent()
if lastFontScale ~= scale(100) then rebuildFonts() end
end

rebuildFonts()

if hook and isfunction(hook.Add) then
hook.Add("Paradox.UIThemeChanged", "Paradox.Logs.Theme", syncTheme)
hook.Add("Paradox.UIPaletteChanged", "Paradox.Logs.Palette", syncTheme)
hook.Add("Paradox.UIScaleChanged", "Paradox.Logs.Fonts", rebuildFonts)
hook.Add("OnScreenSizeChanged", "Paradox.Logs.FontsResize", rebuildFonts)
end

local function drawRect(x, y, w, h, col)
if w <= 0 or h <= 0 or not col or (col.a or 255) <= 0 then return end

surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
surface.DrawRect(x, y, w, h)
end

local function drawOutline(x, y, w, h, col, thick)
if w <= 0 or h <= 0 or not col or (col.a or 255) <= 0 then return end

surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
surface.DrawOutlinedRect(x, y, w, h, thick or 1)
end

local function hasIcon(name)
local ui = getUI()

return isstring(name) and ui and isfunction(ui.Icon) and ui.Icons and ui.Icons[name] ~= nil
end

local function drawIcon(name, x, y, size, col)
local ui = getUI()

if ui and isfunction(ui.Icon) and ui.Icons and ui.Icons[name] then
ui.Icon(name, x, y, size, col)

return true
end

return false
end

local function resolveCategoryTone(category)
local low = string.lower(category or "")

if low:find("combat", 1, true) then return SEMANTIC_COMBAT end

if low:find("mod", 1, true) or low:find("paragon", 1, true) or low:find("sanction", 1, true) then
return SEMANTIC_MOD
end

if low:find("économ", 1, true) or low:find("econom", 1, true)
or low:find("invent", 1, true) or low:find("niveau", 1, true) or low:find("succ", 1, true) then
return SEMANTIC_MINT
end

if low:find("joueur", 1, true) then return THEME.accent end

return THEME.muted
end

local UPPER_ACCENTS = {
["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç", ["è"] = "È", ["é"] = "É",
["ê"] = "Ê", ["ë"] = "Ë", ["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö",
["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ", ["æ"] = "Æ",
}

local function toUpperUTF8(str)
if not isstring(str) or str == "" then return "" end

return (string.upper(str):gsub("[\195\197][\128-\191]", UPPER_ACCENTS))
end

local function utf8StepForward(str, pos)
local b = string.byte(str, pos)

if not b then return pos end

if b < 128 then return pos + 1 end

if b < 224 then return pos + 2 end

if b < 240 then return pos + 3 end

return pos + 4
end

local function fitText(str, font, maxW)
if not isstring(str) or str == "" then return "" end

if not (surface and isfunction(surface.SetFont) and isfunction(surface.GetTextSize)) then
return str
end

surface.SetFont(font)

if surface.GetTextSize(str) <= maxW then return str end

local bestEnd = 0
local pos = 1
local len = #str

while pos <= len do
local nextPos = utf8StepForward(str, pos)
local candidate = string.sub(str, 1, nextPos - 1) .. ELLIPSIS

if surface.GetTextSize(candidate) <= maxW then
bestEnd = nextPos - 1
pos = nextPos
else
break
end
end

if bestEnd == 0 then return ELLIPSIS end

local trimmed = string.gsub(string.sub(str, 1, bestEnd), "%s+$", "")

return trimmed .. ELLIPSIS
end

local function parseSearchTerms(raw)
local terms = {}

if not isstring(raw) or raw == "" then return terms, nil end

for part in raw:gmatch("[^,]+") do
local term = string.Trim(part)

if term ~= "" then
if #terms >= MAX_SEARCH_TERMS then
return nil, "8 termes maximum."
end

local idx = #terms + 1

if #term > MAX_TERM_BYTES then
return nil, string.format("Le terme %d dépasse %d octets.", idx, MAX_TERM_BYTES)
end

terms[idx] = term
end
end

return terms, nil
end

local function hasLogsAccess()
local lp = isfunction(LocalPlayer) and LocalPlayer() or nil

if not IsValid(lp) then return false end

if not (CAMI and isfunction(CAMI.PlayerHasAccess)) then return false end

return CAMI.PlayerHasAccess(lp, "paradox:logs") == true
end

local function countMap(tbl)
local n = 0

for _ in pairs(tbl) do n = n + 1 end

return n
end

local function hasActiveFilters()
return next(state.modules) ~= nil or next(state.players) ~= nil or string.Trim(state.search) ~= ""
end

local function buildMessageSegments(sentence, values, players)
local segments = {}
local plainParts = {}
local pos = 1
local len = #sentence
local paramIndex = 0
local valueIndex = 0

while pos <= len do
local sPos, ePos, kind = string.find(sentence, "{([SP])}", pos)

if not sPos then
local tail = string.sub(sentence, pos):gsub("%c", " ")

if tail ~= "" then
segments[#segments + 1] = {text = tail, isPlayer = false}
plainParts[#plainParts + 1] = tail
end

break
end

if sPos > pos then
local chunk = string.sub(sentence, pos, sPos - 1):gsub("%c", " ")
segments[#segments + 1] = {text = chunk, isPlayer = false}
plainParts[#plainParts + 1] = chunk
end

paramIndex = paramIndex + 1

if kind == "P" then
local info = players[paramIndex]
local name = info and isstring(info.name) and info.name ~= "" and info.name or "—"
name = name:gsub("%c", " ")
segments[#segments + 1] = {text = name, isPlayer = true}
plainParts[#plainParts + 1] = name
else
valueIndex = valueIndex + 1
local val = values[valueIndex]
local str = val ~= nil and tostring(val):gsub("%c", " ") or "—"
segments[#segments + 1] = {text = str, isPlayer = false}
plainParts[#plainParts + 1] = str
end

pos = ePos + 1
end

return segments, table.concat(plainParts)
end

local function collectUniquePlayers(players)
local list = {}
local seen = {}

for _, info in SortedPairs(players) do
local key = info.steamid ~= "" and info.steamid or (info.name .. "|" .. info.rank)

if not seen[key] then
seen[key] = true
list[#list + 1] = info
end
end

return list
end

local function readLog()
local date = net.ReadUInt(32)
local uid = net.ReadUInt(logs.IDBits)
local identifier = Paradox.UID:GetUniqueByID("Logs", uid)
local definition = identifier and logs.List[identifier] or nil
local replay = net.ReadBool() and net.ReadUInt(32) or false
local values, players = {}, {}

for i = 1, net.ReadUInt(5) do values[i] = net.ReadString() end

for _ = 1, net.ReadUInt(5) do
local idx = net.ReadUInt(7)
players[idx] = {
name = net.ReadString(),
rank = net.ReadString(),
steamid = net.ReadString(),
}
end

local category = definition and definition.category or "Système"
local moduleName = definition and definition.name or (identifier or "Inconnu")
local sentence = definition and definition.sentence or ""
local segments, plainText = buildMessageSegments(sentence, values, players)

return {
date = date,
dateShort = os.date("%d/%m %H:%M:%S", date),
dateFull = os.date("%d/%m/%Y %H:%M:%S", date),
category = category,
categoryUpper = toUpperUTF8(category),
moduleName = moduleName,
tone = resolveCategoryTone(category),
text = plainText,
segments = segments,
players = players,
playerList = collectUniquePlayers(players),
replay = replay,
}
end


local sendFetch
local requestPage
local triggerViewEscape

local function setCopyFlash(btn, defaultLabel)
btn._logsLabel = "✓ Copié"
btn._logsFlashed = true
timer.Simple(COPY_FLASH_SEC, function()
if not IsValid(btn) then return end

btn._logsLabel = defaultLabel
btn._logsFlashed = false
end)
end

local function paintFlatButton(self, w, h)
local enabled = self:IsEnabled()
local hovered = enabled and self:IsHovered()
local pressed = enabled and self:IsDown()
local primary = self._logsPrimary == true

local bg = THEME.raised
local border = THEME.border
local fg = THEME.text

if not enabled then
bg = THEME.surface
border = THEME.divider
fg = THEME.disabled
elseif primary then
bg = pressed and THEME.accentPressed or (hovered and THEME.accentHover or THEME.accent)
border = bg
fg = THEME.onAccent
elseif pressed then
bg = THEME.canvas
border = THEME.accent
elseif hovered then
bg = THEME.hover
border = THEME.accent
end

drawRect(0, 0, w, h, bg)
drawOutline(0, 0, w, h, border, self:HasFocus() and enabled and 2 or 1)

local label = self._logsLabel or ""
local font = self._logsFont or FONTS.button
local icon = self._logsIcon

if icon and label == "" then
local sz = scale(16)
local cx = math.floor((w - sz) * 0.5)
local cy = math.floor((h - sz) * 0.5)

if not drawIcon(icon, cx, cy, sz, fg) then
draw.SimpleText(self._logsFallbackGlyph or "•", font, w * 0.5, h * 0.5,
fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

return true
end

local showIcon = icon and hasIcon(icon)
local iconSz = showIcon and scale(15) or 0
local iconGap = showIcon and scale(6) or 0
local maxTextW = math.max(12, w - scale(12) - iconSz - iconGap)

if self._logsBtnW ~= maxTextW or self._logsBtnRev ~= fontRev or self._logsBtnSrc ~= label then
self._logsBtnW = maxTextW
self._logsBtnRev = fontRev
self._logsBtnSrc = label
self._logsBtnFit = fitText(label, font, maxTextW)

if surface and isfunction(surface.SetFont) and isfunction(surface.GetTextSize) then
surface.SetFont(font)
self._logsBtnTextW = surface.GetTextSize(self._logsBtnFit)
else
self._logsBtnTextW = 0
end
end

local fitted = self._logsBtnFit

if showIcon then
local totalW = iconSz + iconGap + (self._logsBtnTextW or 0)
local startX = math.max(scale(6), math.floor((w - totalW) * 0.5))
local iy = math.floor((h - iconSz) * 0.5)
drawIcon(icon, startX, iy, iconSz, fg)
draw.SimpleText(fitted, font, startX + iconSz + iconGap, math.floor(h * 0.5),
fg, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

return true
end

draw.SimpleText(fitted, font, math.floor(w * 0.5), math.floor(h * 0.5),
fg, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

return true
end

local function makeButton(parent, label, opts)
opts = opts or {}
local btn = vgui.Create("DButton", parent)
btn:SetText("")
btn._logsLabel = label or ""
btn._logsFont = opts.font or FONTS.button
btn._logsPrimary = opts.primary == true
btn._logsIcon = opts.icon
btn._logsFallbackGlyph = opts.fallbackGlyph
btn.Paint = paintFlatButton

if opts.tooltip then btn:SetTooltip(opts.tooltip) end

if opts.onClick then btn.DoClick = opts.onClick end

return btn
end

local function drawCheckbox(x, y, size, checkState)
local bg = checkState == 0 and THEME.input or THEME.selected
local border = checkState == 0 and THEME.border or THEME.accent
drawRect(x, y, size, size, bg)
drawOutline(x, y, size, size, border, 1)

if checkState == 2 then
local inset = math.max(3, math.floor(size * 0.25))
drawRect(x + inset, y + inset, size - inset * 2, size - inset * 2, THEME.accent)
elseif checkState == 1 then
local pad = math.max(3, math.floor(size * 0.2))
local barH = math.max(2, math.floor(size * 0.16))
drawRect(x + pad, y + math.floor((size - barH) * 0.5), size - pad * 2, barH, THEME.accent)
end
end

local function categoryCheckState(modules)
local total, selected = 0, 0

for _, mod in pairs(modules) do
total = total + 1

if state.modules[mod.uid] then selected = selected + 1 end
end

if selected == 0 then return 0 end

if selected == total then return 2 end

return 1
end

local function paintAllRow(self, w, h)
local active = next(state.modules) == nil
local hovered = self:IsHovered()

if active then
drawRect(0, 0, w, h, THEME.selected)
drawRect(0, 0, scale(3), h, THEME.accent)
elseif hovered then
drawRect(0, 0, w, h, THEME.hover)
end

local box = scale(16)
drawCheckbox(scale(10), math.floor((h - box) * 0.5), box, active and 2 or 0)
draw.SimpleText("Tous les événements", FONTS.category, scale(34), math.floor(h * 0.5),
active and THEME.text or THEME.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

return true
end

local function paintCategoryRow(self, w, h)
local hovered = self:IsHovered()
local cState = categoryCheckState(self._logsModules)

if hovered then drawRect(0, 0, w, h, THEME.hover) end

local chevSz = scale(14)
local chevIcon = self._logsExpanded and "chevron_down" or "chevron_right"

if not drawIcon(chevIcon, scale(6), math.floor((h - chevSz) * 0.5), chevSz, THEME.muted) then
draw.SimpleText(self._logsExpanded and "▾" or "▸", FONTS.monoSmall, scale(12), math.floor(h * 0.5),
THEME.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local box = scale(16)
local boxX = self._logsCompact and scale(24) or scale(28)
drawCheckbox(boxX, math.floor((h - box) * 0.5), box, cState)

local labelX = boxX + box + scale(8)
local maxW = math.max(24, w - labelX - scale(6))

if self._logsCachedW ~= maxW or self._logsCachedRev ~= fontRev then
self._logsCachedW = maxW
self._logsCachedRev = fontRev
self._logsFitted = fitText(self._logsLabel, FONTS.category, maxW)
end

draw.SimpleText(self._logsFitted, FONTS.category, labelX, math.floor(h * 0.5),
cState > 0 and THEME.text or THEME.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

return true
end

local function paintModuleRow(self, w, h)
local checked = state.modules[self._logsUID] == true
local hovered = self:IsHovered()

if checked then
drawRect(0, 0, w, h, THEME.selected)
elseif hovered then
drawRect(0, 0, w, h, THEME.hover)
end

local box = scale(16)
local boxX = self._logsCompact and scale(24) or scale(36)
drawCheckbox(boxX, math.floor((h - box) * 0.5), box, checked and 2 or 0)

local labelX = boxX + box + scale(8)
local maxW = math.max(24, w - labelX - scale(6))

if self._logsCachedW ~= maxW or self._logsCachedRev ~= fontRev then
self._logsCachedW = maxW
self._logsCachedRev = fontRev
self._logsFitted = fitText(self._logsLabel, FONTS.mod, maxW)
end

draw.SimpleText(self._logsFitted, FONTS.mod, labelX, math.floor(h * 0.5),
checked and THEME.text or THEME.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

return true
end

local function buildSidebarContent(view)
local scroll = view.sidebarScroll

if not IsValid(scroll) then return end

scroll:Clear()
local canvas = scroll:GetCanvas()
local compact = view.embedded

local allBtn = vgui.Create("DButton", canvas)
allBtn:Dock(TOP)
allBtn:SetTall(scale(36))
allBtn:DockMargin(scale(8), scale(8), scale(8), scale(4))
allBtn:SetText("")
allBtn.Paint = paintAllRow
allBtn.DoClick = function()
state.modules = {}
buildSidebarContent(view)
requestPage(view, 0, true)
end

local sep = vgui.Create("DPanel", canvas)
sep:Dock(TOP)
sep:SetTall(1)
sep:DockMargin(scale(12), scale(4), scale(12), scale(6))
sep.Paint = function(_, w, h) drawRect(0, 0, w, h, THEME.divider) end

local cats = logs.GetCategories()

if not view._expandedInit then
view._expandedInit = true

for category in pairs(cats) do
if string.lower(category):find("paragon", 1, true) then
state.expanded[category] = true
end
end
end

for category, modules in SortedPairs(cats) do
local expanded = state.expanded[category] == true
local row = vgui.Create("DButton", canvas)
row:Dock(TOP)
row:SetTall(scale(34))
row:DockMargin(scale(8), scale(2), scale(8), 0)
row:SetText("")
row._logsLabel = category
row._logsModules = modules
row._logsExpanded = expanded
row._logsCompact = compact
row.Paint = paintCategoryRow
row.DoClick = function(self)
local mx = self:CursorPos()
local chevZone = scale(24)

if mx <= chevZone then
state.expanded[category] = not state.expanded[category]
buildSidebarContent(view)

return
end

local shouldSelect = categoryCheckState(modules) ~= 2

for _, mod in pairs(modules) do
state.modules[mod.uid] = shouldSelect or nil
end

buildSidebarContent(view)
requestPage(view, 0, true)
end

if expanded then
for modName, mod in SortedPairs(modules) do
local mBtn = vgui.Create("DButton", canvas)
mBtn:Dock(TOP)
mBtn:SetTall(scale(30))
mBtn:DockMargin(scale(8), 0, scale(8), 0)
mBtn:SetText("")
mBtn._logsLabel = modName
mBtn._logsUID = mod.uid
mBtn._logsCompact = compact
mBtn.Paint = paintModuleRow
mBtn.DoClick = function()
state.modules[mod.uid] = not state.modules[mod.uid] or nil
buildSidebarContent(view)
requestPage(view, 0, true)
end
end
end
end
end

local function togglePlayerFilter(view, steamid, name)
if not Paragon.IsValidSteamID64(steamid) then return false end

if state.players[steamid] then
state.players[steamid] = nil
else
if countMap(state.players) >= MAX_PLAYERS then
view.setError("63 joueurs maximum.")

return false
end

state.players[steamid] = isstring(name) and name ~= "" and name or steamid
end

view.refreshPlayerChips()
view.refreshDetail()
requestPage(view, 0, true)

return true
end

local function paintChip(self, w, h)
local hovered = self:IsHovered()
drawRect(0, 0, w, h, hovered and THEME.hover or THEME.raised)
drawOutline(0, 0, w, h, hovered and THEME.accent or THEME.border, 1)

local padL = scale(10)
local closeW = self._logsOverflow and scale(10) or scale(24)
local maxW = math.max(16, w - padL - closeW)

if self._logsCachedW ~= maxW or self._logsCachedRev ~= fontRev then
self._logsCachedW = maxW
self._logsCachedRev = fontRev
self._logsFitted = fitText(self._logsLabel, FONTS.mod, maxW)
end

draw.SimpleText(self._logsFitted, FONTS.mod, padL, math.floor(h * 0.5),
THEME.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if not self._logsOverflow then
local sz = scale(12)
local cx = w - scale(18)
local cy = math.floor((h - sz) * 0.5)

if not drawIcon("close", cx, cy, sz, hovered and THEME.accent or THEME.muted) then
draw.SimpleText("×", FONTS.monoSmall, w - scale(12), math.floor(h * 0.5),
hovered and THEME.accent or THEME.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end

return true
end

local function rebuildChipsStrip(view)
local strip = view.chipsStrip

if not IsValid(strip) then return end

strip:Clear()
local totalCount = countMap(state.players)

if IsValid(view.playersBtn) then
view.playersBtn._logsLabel = totalCount > 0 and ("+ Joueurs (" .. totalCount .. ")") or "+ Joueurs"
end

if totalCount == 0 then return end

local availW = strip:GetWide()

if availW <= 32 then availW = scale(view.embedded and 740 or 800) end

local chipH = strip:GetTall()
local gap = scale(6)
local minW = scale(72)
local maxW = scale(192)
local overflowReserve = scale(58)
local usedW = 0
local shown = 0

surface.SetFont(FONTS.mod)

for steamid, name in SortedPairs(state.players) do
local remaining = totalCount - shown
local textW = surface.GetTextSize(name)
local chipW = math.Clamp(math.ceil(textW) + scale(38), minW, maxW)
local needReserve = remaining > 1 and (overflowReserve + gap) or 0

if usedW + chipW + needReserve > availW and shown > 0 then
local more = vgui.Create("DButton", strip)
more:Dock(LEFT)
more:SetWide(overflowReserve)
more:SetTall(chipH)
more:SetText("")
more._logsLabel = "+" .. remaining
more._logsOverflow = true
more.Paint = paintChip
more.DoClick = function() view.openPlayerPicker() end

return
end

local chip = vgui.Create("DButton", strip)
chip:Dock(LEFT)
chip:DockMargin(0, 0, gap, 0)
chip:SetWide(chipW)
chip:SetTall(chipH)
chip:SetText("")
chip._logsLabel = name
chip:SetTooltip(name .. " (" .. steamid .. ") — cliquer pour retirer")
chip.Paint = paintChip
chip.DoClick = function() togglePlayerFilter(view, steamid, name) end
usedW = usedW + chipW + gap
shown = shown + 1
end
end

local function closePlayerPicker(view)
if IsValid(view.pickerBackdrop) then view.pickerBackdrop:Remove() end

view.pickerBackdrop = nil
view.pickerPanel = nil
end

local function paintPickerRow(self, w, h)
local selected = state.players[self._logsSteamID] ~= nil
local hovered = self:IsHovered()

if selected then
drawRect(0, 0, w, h, THEME.selected)
elseif hovered then
drawRect(0, 0, w, h, THEME.hover)
end

local box = scale(16)
drawCheckbox(scale(8), math.floor((h - box) * 0.5), box, selected and 2 or 0)

local maxW = math.max(40, w - scale(40))

if self._logsCachedW ~= maxW or self._logsCachedRev ~= fontRev then
self._logsCachedW = maxW
self._logsCachedRev = fontRev
self._logsFitted = fitText(self._logsLabel, FONTS.body, maxW)
end

draw.SimpleText(self._logsFitted, FONTS.body, scale(32), math.floor(h * 0.5),
THEME.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

return true
end

local function openPlayerPicker(view)
if IsValid(view.pickerBackdrop) then
closePlayerPicker(view)

return
end

if not IsValid(view.workspace) then return end

local ws = view.workspace
local backdrop = vgui.Create("DButton", ws)
backdrop:SetPos(0, 0)
backdrop:SetSize(ws:GetWide(), ws:GetTall())
backdrop:SetZPos(60)
backdrop:SetText("")
backdrop.Paint = function() end
backdrop.DoClick = function() closePlayerPicker(view) end
view.pickerBackdrop = backdrop

local popW = math.min(scale(320), ws:GetWide() - scale(16))
local popH = math.min(scale(360), ws:GetTall() - scale(24))
local pop = vgui.Create("DPanel", backdrop)
pop:SetSize(popW, popH)
pop:SetZPos(61)
pop:DockPadding(scale(12), scale(12), scale(12), scale(12))
pop.Paint = function(_, w, h)
drawRect(0, 0, w, h, THEME.surface)
drawOutline(0, 0, w, h, THEME.accent, 1)
end

local px = math.max(scale(8), ws:GetWide() - popW - scale(12))
local py = scale(42)

if IsValid(view.playersBtn) then
local bx, by = view.playersBtn:LocalToScreen(view.playersBtn:GetWide(), view.playersBtn:GetTall())
local lx, ly = ws:ScreenToLocal(bx, by)
px = math.Clamp(lx - popW, scale(8), math.max(scale(8), ws:GetWide() - popW - scale(8)))
py = math.Clamp(ly + scale(4), scale(8), math.max(scale(8), ws:GetTall() - popH - scale(8)))
end

pop:SetPos(px, py)
view.pickerPanel = pop

local header = vgui.Create("DPanel", pop)
header:Dock(TOP)
header:SetTall(scale(22))
header:DockMargin(0, 0, 0, scale(8))
header._logsCountText = countMap(state.players) .. " / " .. MAX_PLAYERS
header.Paint = function(self, w, h)
draw.SimpleText("FILTRER PAR JOUEURS", FONTS.badge, 0, math.floor(h * 0.5),
THEME.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(self._logsCountText, FONTS.monoTiny, w, math.floor(h * 0.5),
THEME.accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local searchWrap = vgui.Create("DPanel", pop)
searchWrap:Dock(TOP)
searchWrap:SetTall(scale(34))
searchWrap:DockMargin(0, 0, 0, scale(8))
searchWrap.Paint = function(self, w, h)
local focused = IsValid(self._entry) and self._entry:HasFocus()
drawRect(0, 0, w, h, THEME.input)
drawOutline(0, 0, w, h, focused and THEME.accent or THEME.border, 1)
end

local addDirectBtn = makeButton(searchWrap, "Ajouter", {
font = FONTS.badge,
primary = true,
})
addDirectBtn:Dock(RIGHT)
addDirectBtn:SetWide(scale(68))
addDirectBtn:DockMargin(scale(4), scale(3), scale(3), scale(3))
addDirectBtn:SetVisible(false)

local entry = vgui.Create("DTextEntry", searchWrap)
entry:Dock(FILL)
entry:DockMargin(scale(8), scale(2), scale(6), scale(2))
entry:SetPaintBackground(false)
entry:SetDrawBorder(false)

if entry.SetDrawLanguageID then entry:SetDrawLanguageID(false) end

entry:SetUpdateOnType(true)
entry:SetFont(FONTS.body)
entry:SetTextColor(THEME.text)
entry:SetCursorColor(THEME.accent)
entry:SetPlaceholderColor(THEME.muted)
entry:SetPlaceholderText("Nom ou SteamID64…")
entry.OnKeyCodeTyped = function(_, code)
if code == KEY_ESCAPE then
triggerViewEscape(view)

return true
end
end
searchWrap._entry = entry

local listScroll = vgui.Create("DScrollPanel", pop)
listScroll:Dock(FILL)

local function rebuildPickerList(query)
if not IsValid(listScroll) then return end

header._logsCountText = countMap(state.players) .. " / " .. MAX_PLAYERS
listScroll:Clear()
local canvas = listScroll:GetCanvas()
local trimmed = string.Trim(query or "")
local low = string.lower(trimmed)
local directValid = Paragon.IsValidSteamID64(trimmed) and not state.players[trimmed]
addDirectBtn:SetVisible(directValid)

local entries = {}
local seen = {}

for steamid, name in SortedPairs(state.players) do
seen[steamid] = true
entries[#entries + 1] = {steamid = steamid, name = name, selected = true}
end

for _, ply in player.Iterator() do
local sid = ply:SteamID64()
local nick = ply:Nick()

if Paragon.IsValidSteamID64(sid) and not seen[sid] then
seen[sid] = true
entries[#entries + 1] = {steamid = sid, name = nick, selected = false}
end
end

local shown = 0

for _, item in ipairs(entries) do
local match = low == ""
or string.lower(item.name):find(low, 1, true)
or item.steamid:find(low, 1, true)

if match then
shown = shown + 1
local row = vgui.Create("DButton", canvas)
row:Dock(TOP)
row:SetTall(scale(34))
row:SetText("")
row._logsSteamID = item.steamid
row._logsLabel = item.name .. " · " .. item.steamid
row.Paint = paintPickerRow
row.DoClick = function()
togglePlayerFilter(view, item.steamid, item.name)
rebuildPickerList(entry:GetValue())
end
end
end

if shown == 0 then
local empty = vgui.Create("DPanel", canvas)
empty:Dock(TOP)
empty:SetTall(scale(38))
empty.Paint = function(_, w, h)
draw.SimpleText("Aucun joueur trouvé.", FONTS.mod, w * 0.5, h * 0.5,
THEME.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
end
end

addDirectBtn.DoClick = function()
local sid = string.Trim(entry:GetValue() or "")

if Paragon.IsValidSteamID64(sid) then
togglePlayerFilter(view, sid, sid)
entry:SetValue("")
rebuildPickerList("")
end
end

entry.OnValueChange = function(self) rebuildPickerList(self:GetValue()) end
entry.OnEnter = function() addDirectBtn:DoClick() end

rebuildPickerList("")
entry:RequestFocus()
end

local function paintRowMessage(self, msgX, msgW, h)
local entry = self._logsEntry
local segments = entry.segments

if self._logsMsgW ~= msgW or self._logsMsgRev ~= fontRev then
self._logsMsgW = msgW
self._logsMsgRev = fontRev
local rendered = {}
local cursor = 0

for _, seg in ipairs(segments) do
local font = seg.isPlayer and FONTS.bodyBold or FONTS.body
surface.SetFont(font)
local remaining = msgW - cursor

if remaining <= scale(12) then break end

local segW = surface.GetTextSize(seg.text)

if segW <= remaining then
rendered[#rendered + 1] = {
text = seg.text, font = font, x = cursor, isPlayer = seg.isPlayer,
}
cursor = cursor + segW
else
local clipped = fitText(seg.text, font, remaining)
rendered[#rendered + 1] = {
text = clipped, font = font, x = cursor, isPlayer = seg.isPlayer,
}
break
end
end

self._logsRendered = rendered
end

local cy = math.floor(h * 0.5)
local items = self._logsRendered or {}

for i = 1, #items do
local item = items[i]
draw.SimpleText(item.text, item.font, msgX + item.x, cy,
item.isPlayer and THEME.text or THEME.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

local function paintEventRow(self, w, h)
local entry = self._logsEntry
local selected = self._logsView.selectedEntry == entry
local hovered = self:IsHovered() or self:IsChildHovered()
local pressed = self:IsDown()

local bg = THEME.canvas

if pressed then
bg = THEME.canvas
elseif selected then
bg = THEME.selected
elseif hovered then
bg = THEME.hover
end

drawRect(0, 0, w, h, bg)

if selected then
drawRect(0, 0, scale(3), h, THEME.accent)
end

if self:HasFocus() then
drawOutline(0, 0, w, h, THEME.focus, 2)
end

local cy = math.floor(h * 0.5)
local dateX = scale(12)
draw.SimpleText(entry.dateShort, FONTS.mono, dateX, cy, THEME.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local badgeX = scale(144)
local badgeW = scale(184)
local badgeH = math.min(h - 4, scale(22))
local badgeY = math.floor((h - badgeH) * 0.5)
drawRect(badgeX, badgeY, badgeW, badgeH, THEME.surface)
drawRect(badgeX, badgeY, scale(2), badgeH, entry.tone)

if self._logsBadgeRev ~= fontRev or self._logsBadgeW ~= badgeW then
self._logsBadgeRev = fontRev
self._logsBadgeW = badgeW
surface.SetFont(FONTS.badge)
local sepStr = " / "
local sepW = surface.GetTextSize(sepStr)
local innerW = math.max(32, badgeW - scale(14))
local catMaxW = math.min(scale(92), math.floor(innerW * 0.48))
local catFit = fitText(entry.categoryUpper, FONTS.badge, catMaxW)
local catW = surface.GetTextSize(catFit)
local modMaxW = math.max(24, innerW - catW - sepW)
self._logsCatText = catFit
self._logsCatW = catW
self._logsSepW = sepW
self._logsModText = fitText(entry.moduleName, FONTS.badge, modMaxW)
end

local btx = badgeX + scale(8)
draw.SimpleText(self._logsCatText, FONTS.badge, btx, cy, entry.tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(" / ", FONTS.badge, btx + self._logsCatW, cy, THEME.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(self._logsModText, FONTS.badge, btx + self._logsCatW + self._logsSepW, cy,
THEME.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local msgX = scale(338)
local rightPad = entry.replay and scale(112) or scale(12)
local msgW = math.max(32, w - msgX - rightPad)
paintRowMessage(self, msgX, msgW, h)

drawRect(0, h - 1, w, 1, THEME.divider)

return true
end

local function paintPlayerCard(self, w, h)
drawRect(0, 0, w, h, THEME.raised)
drawOutline(0, 0, w, h, THEME.border, 1)

local pad = scale(12)
local maxW = math.max(40, w - pad * 2)

if self._logsCardW ~= maxW or self._logsCardRev ~= fontRev then
self._logsCardW = maxW
self._logsCardRev = fontRev
self._logsNameFit = fitText(self._logsName, FONTS.playerName, maxW)
self._logsRankFit = fitText(self._logsRank, FONTS.mod, maxW)
end

draw.SimpleText(self._logsNameFit, FONTS.playerName, pad, scale(8), THEME.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(self._logsRankFit, FONTS.mod, pad, scale(32), THEME.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
draw.SimpleText(self._logsSteamID, FONTS.mono, pad, scale(54), THEME.accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

local function isPlayerActionVisible(action, viewer, steamid, info, validSteam)
if action.visible then
return action.visible(viewer, steamid, info) == true
end

return validSteam
end

local function layoutPlayerActionGrid(buttons, bw)
local colGap = scale(6)
local rowGap = scale(6)
local itemH = scale(32)
local half = math.floor((bw - colGap) * 0.5)
local total = #buttons

for idx = 1, total do
local btn = buttons[idx]
local rowIdx = math.floor((idx - 1) / 2)
local colIdx = (idx - 1) % 2
local y = rowIdx * (itemH + rowGap)

if colIdx == 0 and idx == total then
btn:SetPos(0, y)
btn:SetSize(bw, itemH)
elseif colIdx == 0 then
btn:SetPos(0, y)
btn:SetSize(half, itemH)
else
btn:SetPos(half + colGap, y)
btn:SetSize(bw - half - colGap, itemH)
end
end
end

local function addPlayerCard(view, canvas, info)
local validSteam = Paragon.IsValidSteamID64(info.steamid)
local filtered = validSteam and state.players[info.steamid] ~= nil
local card = vgui.Create("DPanel", canvas)
card:Dock(TOP)
card:DockMargin(0, 0, 0, scale(10))
card._logsName = info.name ~= "" and info.name or "—"
card._logsRank = info.rank ~= "" and info.rank or "—"
card._logsSteamID = info.steamid ~= "" and info.steamid or "—"
card.Paint = paintPlayerCard

local btnBar = vgui.Create("EditablePanel", card)
btnBar:Dock(BOTTOM)
btnBar:DockMargin(scale(8), 0, scale(8), scale(8))

local buttons = {}
local copySidBtn = makeButton(btnBar, "Copier SteamID64", {
font = FONTS.badge,
onClick = function(self)
if not validSteam then return end

SetClipboardText(info.steamid)
setCopyFlash(self, "Copier SteamID64")
end,
})
copySidBtn:SetEnabled(validSteam)
buttons[1] = copySidBtn

local filterLabel = filtered and "Retirer du filtre" or "Filtrer ce joueur"
local filterBtn = makeButton(btnBar, filterLabel, {
font = FONTS.badge,
onClick = function()
if not validSteam then return end

togglePlayerFilter(view, info.steamid, info.name)
end,
})
filterBtn:SetEnabled(validSteam and (filtered or countMap(state.players) < MAX_PLAYERS))
buttons[2] = filterBtn

local viewer = isfunction(LocalPlayer) and LocalPlayer() or nil
local registered = logs._playerActions

if isstring(info.steamid) and info.steamid ~= "" then
for i = 1, #registered do
local action = registered[i]

if isPlayerActionVisible(action, viewer, info.steamid, info, validSteam) then
buttons[#buttons + 1] = makeButton(btnBar, action.label, {
font = FONTS.badge,
icon = action.icon,
tooltip = action.tooltip or action.label,
onClick = function()
action.onClick(info.steamid, info, view.frame)
end,
})
end
end
end

local rowCount = math.ceil(#buttons / 2)
local barH = rowCount * scale(32) + math.max(0, rowCount - 1) * scale(6)
card:SetTall(scale(84) + barH + scale(8))
btnBar:SetTall(barH)
btnBar.PerformLayout = function(_, bw)
layoutPlayerActionGrid(buttons, bw)
end
end

local function closeDetailOverlay(view)
if IsValid(view.detailBackdrop) then view.detailBackdrop:Remove() end

view.detailBackdrop = nil
view.detailOverlay = nil

if IsValid(view.lastSelectedRow) then
view.lastSelectedRow:RequestFocus()
end
end

local function closeSidebarOverlay(view)
if IsValid(view.sidebarBackdrop) then view.sidebarBackdrop:Remove() end

view.sidebarBackdrop = nil
view.sidebarOverlay = nil
end

local function populateDetailDrawer(view, container, entry, showCloseBtn)
if not IsValid(container) then return end

container:Clear()
container:DockPadding(scale(16), scale(12), scale(16), scale(14))

if not entry then
local empty = vgui.Create("DPanel", container)
empty:Dock(FILL)
empty.Paint = function(_, w, h)
local sz = scale(24)
local cy = math.floor(h * 0.44)
drawIcon("list", math.floor((w - sz) * 0.5), cy - sz - scale(8), sz, THEME.disabled)
draw.SimpleText("Sélectionnez un événement.", FONTS.body, w * 0.5, cy + scale(4),
THEME.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

return
end

local topRow = vgui.Create("DPanel", container)
topRow:Dock(TOP)
topRow:SetTall(scale(32))
topRow:DockMargin(0, 0, 0, scale(8))
topRow.Paint = function(_, _, h)
draw.SimpleText(entry.dateFull, FONTS.mono, 0, math.floor(h * 0.5),
THEME.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

if showCloseBtn then
local closeBtn = makeButton(topRow, "", {
icon = "close",
fallbackGlyph = "×",
tooltip = "Fermer le détail",
onClick = function() view.clearSelection() end,
})
closeBtn:Dock(RIGHT)
closeBtn:SetWide(scale(32))
end

local badgeRow = vgui.Create("DPanel", container)
badgeRow:Dock(TOP)
badgeRow:SetTall(scale(24))
badgeRow:DockMargin(0, 0, 0, scale(12))
badgeRow.Paint = function(self, w, h)
drawRect(0, 0, w, h, THEME.canvas)
drawRect(0, 0, scale(2), h, entry.tone)

if self._logsBadgeW ~= w or self._logsBadgeRev ~= fontRev then
self._logsBadgeW = w
self._logsBadgeRev = fontRev
surface.SetFont(FONTS.badge)
local innerW = math.max(40, w - scale(16))
local sepW = surface.GetTextSize(" / ")
local catMaxW = math.floor(innerW * 0.56)
local catFit = fitText(entry.categoryUpper, FONTS.badge, catMaxW)
local catW = surface.GetTextSize(catFit)
local modMaxW = math.max(24, innerW - catW - sepW)
self._logsCatFit = catFit
self._logsCatW = catW
self._logsSepW = sepW
self._logsModFit = fitText(entry.moduleName, FONTS.badge, modMaxW)
end

local cy = math.floor(h * 0.5)
local tx = scale(8)
draw.SimpleText(self._logsCatFit, FONTS.badge, tx, cy, entry.tone, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(" / ", FONTS.badge, tx + self._logsCatW, cy, THEME.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(self._logsModFit, FONTS.badge, tx + self._logsCatW + self._logsSepW, cy,
THEME.muted, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

if entry.replay then
local replayBtn = makeButton(container, "LANCER LE REPLAY 3D", {
font = FONTS.replayBig,
primary = true,
icon = "play",
onClick = function()
closePlayerPicker(view)
closeDetailOverlay(view)
closeSidebarOverlay(view)

if IsValid(view.host) then logs.OpenReplay(view.host, entry.replay) end
end,
})
replayBtn:Dock(BOTTOM)
replayBtn:SetTall(scale(44))
replayBtn:DockMargin(0, scale(12), 0, 0)
end

local scroll = vgui.Create("DScrollPanel", container)
scroll:Dock(FILL)
local canvas = scroll:GetCanvas()

local msgLabel = vgui.Create("DLabel", canvas)
msgLabel:Dock(TOP)
msgLabel:DockMargin(0, 0, 0, scale(10))
msgLabel:SetFont(FONTS.detailMsg)
msgLabel:SetTextColor(THEME.text)
msgLabel:SetWrap(true)
msgLabel:SetAutoStretchVertical(true)
msgLabel:SetText(entry.text)

local copyMsgBtn = makeButton(canvas, "Copier le message", {
font = FONTS.button,
icon = "copy",
onClick = function(self)
SetClipboardText(entry.text)
setCopyFlash(self, "Copier le message")
end,
})
copyMsgBtn:Dock(TOP)
copyMsgBtn:SetTall(scale(32))
copyMsgBtn:DockMargin(0, 0, 0, scale(12))

local sep = vgui.Create("DPanel", canvas)
sep:Dock(TOP)
sep:SetTall(1)
sep:DockMargin(0, 0, 0, scale(12))
sep.Paint = function(_, w, h) drawRect(0, 0, w, h, THEME.divider) end

for _, info in ipairs(entry.playerList) do
addPlayerCard(view, canvas, info)
end
end

local function openSidebarOverlay(view)
if IsValid(view.sidebarBackdrop) then
closeSidebarOverlay(view)

return
end

closeDetailOverlay(view)
closePlayerPicker(view)

if not IsValid(view.workspace) then return end

local ws = view.workspace
local backdrop = vgui.Create("DButton", ws)
backdrop:SetPos(0, 0)
backdrop:SetSize(ws:GetWide(), ws:GetTall())
backdrop:SetZPos(40)
backdrop:SetText("")
backdrop.Paint = function(_, w, h) drawRect(0, 0, w, h, SEMANTIC_BACKDROP) end
backdrop.DoClick = function() closeSidebarOverlay(view) end
view.sidebarBackdrop = backdrop

local drawerW = math.min(scale(208), ws:GetWide() - scale(24))
local drawer = vgui.Create("DPanel", backdrop)
drawer:SetPos(0, 0)
drawer:SetSize(drawerW, ws:GetTall())
drawer:SetZPos(41)
drawer.Paint = function(_, w, h)
drawRect(0, 0, w, h, THEME.surface)
drawOutline(0, 0, w, h, THEME.border, 1)
end
view.sidebarOverlay = drawer

local scroll = vgui.Create("DScrollPanel", drawer)
scroll:Dock(FILL)
view.sidebarScroll = scroll
buildSidebarContent(view)
end

local function openDetailOverlay(view, entry)
closeDetailOverlay(view)
closeSidebarOverlay(view)

if not IsValid(view.workspace) or not entry then return end

local ws = view.workspace
local backdrop = vgui.Create("DButton", ws)
backdrop:SetPos(0, 0)
backdrop:SetSize(ws:GetWide(), ws:GetTall())
backdrop:SetZPos(40)
backdrop:SetText("")
backdrop.Paint = function(_, w, h) drawRect(0, 0, w, h, SEMANTIC_BACKDROP) end
backdrop.DoClick = function() view.clearSelection() end
view.detailBackdrop = backdrop

local drawerW = math.min(scale(332), ws:GetWide() - scale(24))
local drawer = vgui.Create("DPanel", backdrop)
drawer:SetPos(ws:GetWide() - drawerW, 0)
drawer:SetSize(drawerW, ws:GetTall())
drawer:SetZPos(41)
drawer.Paint = function(_, w, h)
drawRect(0, 0, w, h, THEME.surface)
drawOutline(0, 0, w, h, THEME.border, 1)
end
view.detailOverlay = drawer

populateDetailDrawer(view, drawer, entry, true)
end

local function showFeedState(view, message, actionLabel, actionFn)
local scroll = view.feedScroll

if not IsValid(scroll) then return end

scroll:Clear()
local canvas = scroll:GetCanvas()
local box = vgui.Create("DPanel", canvas)
box:Dock(TOP)
box:SetTall(scale(120))
box.Paint = function(_, w, h)
draw.SimpleText(message, FONTS.body, w * 0.5, scale(42), THEME.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

if actionLabel and actionFn then
local btn = makeButton(box, actionLabel, {onClick = actionFn})
btn:SetSize(scale(136), scale(34))
box.PerformLayout = function(_, w)
btn:SetPos(math.floor((w - btn:GetWide()) * 0.5), scale(66))
end
end
end

local function addEventRow(view, canvas, entry, rowH, rowIndex)
local row = vgui.Create("DButton", canvas)
row:Dock(TOP)
row:SetTall(rowH)
row:SetText("")
row:SetTooltip(entry.text)
row._logsEntry = entry
row._logsView = view
row._logsIndex = rowIndex
row.Paint = paintEventRow
row.DoClick = function(self)
view.lastSelectedRow = self
view.selectEntry(entry)
end

row.OnKeyCodePressed = function(_, key)
if key == KEY_DOWN then
view.focusRow(rowIndex + 1)
elseif key == KEY_UP then
view.focusRow(rowIndex - 1)
elseif key == KEY_ENTER or key == KEY_PAD_ENTER then
view.selectEntry(entry)
elseif key == KEY_ESCAPE then
triggerViewEscape(view)
end
end

if entry.replay then
local btnH = math.min(rowH - 4, scale(26))
local vPad = math.floor((rowH - btnH) * 0.5)
local replayBtn = makeButton(row, "Replay 3D", {
font = FONTS.badge,
icon = "play",
tooltip = "Lancer le replay 3D",
onClick = function()
closePlayerPicker(view)
closeDetailOverlay(view)
closeSidebarOverlay(view)

if IsValid(view.host) then logs.OpenReplay(view.host, entry.replay) end
end,
})
replayBtn:Dock(RIGHT)
replayBtn:SetWide(scale(92))
replayBtn:DockMargin(scale(6), vPad, scale(10), vPad)
end

view.rows[rowIndex] = row
end

sendFetch = function()
local view = activeView

if not view or not IsValid(view.host) then return end

if not hasLogsAccess() then
showFeedState(view, "Accès aux logs refusé.")

return
end

local terms, err = parseSearchTerms(state.search)

if err then
view.setError(err)

return
end

view.setError(nil)
net.Start("Paradox.Logs.Fetch")
net.WriteUInt(sequence, 16)
net.WriteUInt(state.page, 16)
net.WriteUInt(countMap(state.modules), logs.IDBits)

for uid in pairs(state.modules) do net.WriteUInt(uid, logs.IDBits) end

net.WriteUInt(countMap(state.players), 6)

for steamid in pairs(state.players) do net.WriteString(steamid) end

net.WriteUInt(#terms, 4)

for _, term in ipairs(terms) do net.WriteString(term) end

net.SendToServer()
end

requestPage = function(view, page, immediate)
if not view or not IsValid(view.host) then return end

activeView = view
sequence = (sequence + 1) % 65536
state.page = math.max(0, page or 0)

if IsValid(view.countLabel) then view.countLabel._logsText = "Chargement…" end

if IsValid(view.prevBtn) then view.prevBtn:SetEnabled(false) end

if IsValid(view.nextBtn) then view.nextBtn:SetEnabled(false) end

timer.Remove("Paradox.Logs.Fetch")

if immediate then
sendFetch()

return
end

timer.Create("Paradox.Logs.Fetch", FETCH_DEBOUNCE_SEC, 1, sendFetch)
end

net.Receive("Paradox.Logs.Fetch", function()
local reqID = net.ReadUInt(16)
local view = activeView

if reqID ~= sequence or not view or not IsValid(view.host) then return end

local ok = net.ReadBool()

if not ok then
if IsValid(view.countLabel) then view.countLabel._logsText = "Erreur de chargement" end

showFeedState(view, "Impossible de charger les événements.", "Réessayer", function()
requestPage(view, state.page, true)
end)

return
end

local total = net.ReadUInt(32)
local count = net.ReadUInt(5)
local pages = math.max(1, math.ceil(total / logs.PerPage))

if state.page >= pages and total > 0 then
for _ = 1, count do readLog() end

requestPage(view, pages - 1, true)

return
end

local entries = {}

for i = 1, count do entries[i] = readLog() end

view.entries = entries
view.rows = {}

if IsValid(view.feedScroll) then
view.feedScroll:Clear()
view.feedScroll:GetVBar():SetScroll(0)
end

local label = count == 1 and "1 événement" or (count .. " événements")

if total > count then label = label .. " · " .. total .. " au total" end

if IsValid(view.countLabel) then view.countLabel._logsText = label end

if IsValid(view.pageLabel) then view.pageLabel._logsText = "Page " .. (state.page + 1) end

if IsValid(view.prevBtn) then view.prevBtn:SetEnabled(state.page > 0) end

if IsValid(view.nextBtn) then view.nextBtn:SetEnabled(state.page + 1 < pages) end

if count == 0 then
if hasActiveFilters() then
showFeedState(view, "Aucun événement ne correspond aux filtres.", "Réinitialiser", function()
view.resetFilters()
end)
else
showFeedState(view, "Aucun événement enregistré.")
end

return
end

local rowH = view.rowHeight
local canvas = view.feedScroll:GetCanvas()

for i = 1, count do addEventRow(view, canvas, entries[i], rowH, i) end
end)

local function buildSearchAndFilterBar(view, center, barH, compactCategories)
local bar = vgui.Create("EditablePanel", center)
bar:Dock(TOP)
bar:SetTall(barH)
bar:DockMargin(0, 0, 0, scale(6))

if compactCategories then
local catBtn = makeButton(bar, "", {
icon = "filter",
fallbackGlyph = "☰",
tooltip = "Catégories",
onClick = function() openSidebarOverlay(view) end,
})
catBtn:Dock(LEFT)
catBtn:SetWide(scale(36))
catBtn:DockMargin(0, 0, scale(8), 0)
end

local resetBtn = makeButton(bar, "Réinitialiser", {
font = FONTS.button,
onClick = function() view.resetFilters() end,
})
resetBtn:Dock(RIGHT)
resetBtn:SetWide(scale(100))
resetBtn:DockMargin(scale(8), 0, 0, 0)

local playersBtn = makeButton(bar, "+ Joueurs", {
font = FONTS.button,
onClick = function() view.openPlayerPicker() end,
})
playersBtn:Dock(RIGHT)
playersBtn:SetWide(scale(136))
playersBtn:DockMargin(scale(8), 0, 0, 0)
view.playersBtn = playersBtn

local searchWrap = vgui.Create("DPanel", bar)
searchWrap:Dock(FILL)
searchWrap.Paint = function(self, w, h)
local focused = IsValid(self._entry) and self._entry:HasFocus()
local border = view.searchError and SEMANTIC_COMBAT or (focused and THEME.accent or THEME.border)
drawRect(0, 0, w, h, THEME.input)
drawOutline(0, 0, w, h, border, 1)

local sz = scale(16)
drawIcon("search", scale(10), math.floor((h - sz) * 0.5), sz, focused and THEME.text or THEME.muted)

if view.termCount > 0 and view.termCountText then
draw.SimpleText(view.termCountText, FONTS.monoTiny,
w - scale(32), math.floor(h * 0.5),
view.searchError and SEMANTIC_COMBAT or THEME.muted, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end
end

local clearSearch = vgui.Create("DButton", searchWrap)
clearSearch:Dock(RIGHT)
clearSearch:SetWide(scale(28))
clearSearch:SetText("")
clearSearch:SetVisible(state.search ~= "")
clearSearch.Paint = function(self, w, h)
local sz = scale(13)

if not drawIcon("close", math.floor((w - sz) * 0.5), math.floor((h - sz) * 0.5), sz,
self:IsHovered() and THEME.text or THEME.muted) then
draw.SimpleText("×", FONTS.monoSmall, w * 0.5, h * 0.5, THEME.muted, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

return true
end

local entry = vgui.Create("DTextEntry", searchWrap)
entry:Dock(FILL)
entry:DockMargin(scale(32), scale(2), scale(38), scale(2))
entry:SetPaintBackground(false)
entry:SetDrawBorder(false)

if entry.SetDrawLanguageID then entry:SetDrawLanguageID(false) end

entry:SetUpdateOnType(true)
entry:SetFont(FONTS.body)
entry:SetTextColor(THEME.text)
entry:SetCursorColor(THEME.accent)
entry:SetPlaceholderColor(THEME.muted)
entry:SetPlaceholderText("Rechercher (termes séparés par des virgules)…")
entry:SetValue(state.search)
entry.OnKeyCodeTyped = function(_, code)
if code == KEY_ESCAPE then
triggerViewEscape(view)

return true
end
end
searchWrap._entry = entry
view.searchEntry = entry

local function updateSearchTermCount(text)
local terms, err = parseSearchTerms(text)
view.termCount = terms and #terms or MAX_SEARCH_TERMS
view.termCountText = view.termCount > 0 and (view.termCount .. "/" .. MAX_SEARCH_TERMS) or nil
view.setError(err)
clearSearch:SetVisible(text ~= "")
end

entry.OnValueChange = function(self)
local val = self:GetValue() or ""
state.search = val
updateSearchTermCount(val)

if not view.searchError then requestPage(view, 0, false) end
end

entry.OnEnter = function(self)
local val = self:GetValue() or ""
state.search = val
updateSearchTermCount(val)

if not view.searchError then requestPage(view, 0, true) end
end

clearSearch.DoClick = function()
state.search = ""
entry:SetValue("")
updateSearchTermCount("")
requestPage(view, 0, true)
end

updateSearchTermCount(state.search)
end

local function buildPaginationFooter(view, center, footerH)
local footer = vgui.Create("DPanel", center)
footer:Dock(BOTTOM)
footer:SetTall(footerH)
footer:DockMargin(0, scale(6), 0, 0)
footer:DockPadding(scale(10), scale(4), scale(8), scale(4))
footer.Paint = function(_, w, h)
drawRect(0, 0, w, h, THEME.surface)
drawOutline(0, 0, w, h, THEME.border, 1)
end

local nextBtn = makeButton(footer, "Suivant ›", {
font = FONTS.button,
onClick = function() requestPage(view, state.page + 1, true) end,
})
nextBtn:Dock(RIGHT)
nextBtn:SetWide(scale(96))
nextBtn:SetEnabled(false)
view.nextBtn = nextBtn

local pageLabel = vgui.Create("DPanel", footer)
pageLabel:Dock(RIGHT)
pageLabel:SetWide(scale(84))
pageLabel:DockMargin(scale(6), 0, scale(6), 0)
pageLabel._logsText = "Page " .. (state.page + 1)
pageLabel.Paint = function(self, w, h)
draw.SimpleText(self._logsText, FONTS.monoSmall, w * 0.5, h * 0.5,
THEME.text, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end
view.pageLabel = pageLabel

local prevBtn = makeButton(footer, "‹ Précédent", {
font = FONTS.button,
onClick = function() requestPage(view, state.page - 1, true) end,
})
prevBtn:Dock(RIGHT)
prevBtn:SetWide(scale(108))
prevBtn:SetEnabled(false)
view.prevBtn = prevBtn

local countLabel = vgui.Create("DPanel", footer)
countLabel:Dock(FILL)
countLabel._logsText = "Chargement…"
countLabel.Paint = function(self, _, h)
local text = view.searchError or self._logsText
local col = view.searchError and SEMANTIC_COMBAT or THEME.muted
draw.SimpleText(text, FONTS.monoSmall, 0, math.floor(h * 0.5), col, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
view.countLabel = countLabel
end

function logs.Mount(parent, opts)
opts = opts or {}
syncTheme()
ensureFontsCurrent()

local embedded = opts.embedded == true
local compactScreen = ScrW() <= 1366 or ScrH() <= 800
local host = vgui.Create("EditablePanel", parent)
host:Dock(FILL)

local workspace = vgui.Create("EditablePanel", host)
workspace:Dock(FILL)
host.Body = workspace

if not embedded then
local pad = scale(compactScreen and 12 or 16)
workspace:DockPadding(pad, pad, pad, pad)
end

local view = {
host = host,
frame = opts.frame or host,
workspace = workspace,
embedded = embedded,
pageState = opts.state,
compact = compactScreen,
rowHeight = scale(embedded and 30 or (compactScreen and 28 or 36)),
entries = {},
rows = {},
selectedEntry = nil,
searchError = nil,
termCount = 0,
}

view.setError = function(msg)
view.searchError = msg
end

view.refreshPlayerChips = function()
rebuildChipsStrip(view)
end

view.openPlayerPicker = function()
openPlayerPicker(view)
end

view.refreshDetail = function()
if embedded then
if IsValid(view.detailOverlay) and view.selectedEntry then
populateDetailDrawer(view, view.detailOverlay, view.selectedEntry, true)
end

return
end

if IsValid(view.detailPane) then
populateDetailDrawer(view, view.detailPane, view.selectedEntry, view.selectedEntry ~= nil)
end
end

view.selectEntry = function(entry)
view.selectedEntry = entry

if embedded then
openDetailOverlay(view, entry)

return
end

view.refreshDetail()
end

view.clearSelection = function()
view.selectedEntry = nil

if embedded then
closeDetailOverlay(view)

return
end

view.refreshDetail()
end

view.focusRow = function(idx)
local target = view.rows[idx]

if IsValid(target) then
target:RequestFocus()
view.lastSelectedRow = target
end
end

view.resetFilters = function()
state.modules = {}
state.players = {}
state.search = ""
state.page = 0
view.termCount = 0
view.termCountText = nil
view.setError(nil)

if IsValid(view.searchEntry) then view.searchEntry:SetValue("") end

buildSidebarContent(view)
rebuildChipsStrip(view)
view.clearSelection()
requestPage(view, 0, true)
end

view.refresh = function()
requestPage(view, state.page, true)
end

view.handleEscape = function()
if IsValid(view.host) and IsValid(view.host.Body) and not view.host.Body:IsVisible() then
local children = view.host.GetChildren and view.host:GetChildren() or {}

for _, child in ipairs(children) do
if child ~= view.host.Body and IsValid(child) then child:Remove() end
end

return true
end

if IsValid(view.pickerBackdrop) then
closePlayerPicker(view)

return true
end

if IsValid(view.sidebarBackdrop) then
closeSidebarOverlay(view)

return true
end

if embedded and IsValid(view.detailOverlay) then
view.clearSelection()

return true
end

if not embedded and view.selectedEntry then
view.clearSelection()

return true
end

if IsValid(view.searchEntry) and view.searchEntry:HasFocus() then
if view.searchEntry.KillFocus then view.searchEntry:KillFocus() end

if IsValid(view.workspace) and view.workspace.RequestFocus then
view.workspace:RequestFocus()
end

return true
end

return false
end

local compactCategories = embedded and compactScreen
local sidebarW = scale(embedded and 188 or (compactScreen and 188 or 220))
local gutter = scale(embedded and 10 or (compactScreen and 8 or 12))

if not compactCategories then
local sidebar = vgui.Create("DPanel", workspace)
sidebar:Dock(LEFT)
sidebar:SetWide(sidebarW)
sidebar:DockMargin(0, 0, gutter, 0)
sidebar.Paint = function(_, w, h)
drawRect(0, 0, w, h, THEME.surface)
drawOutline(0, 0, w, h, THEME.border, 1)
end

local sidebarScroll = vgui.Create("DScrollPanel", sidebar)
sidebarScroll:Dock(FILL)
view.sidebarScroll = sidebarScroll
end

if not embedded then
local detailW = scale(compactScreen and 312 or 352)
local detailPane = vgui.Create("DPanel", workspace)
detailPane:Dock(RIGHT)
detailPane:SetWide(detailW)
detailPane:DockMargin(gutter, 0, 0, 0)
detailPane.Paint = function(_, w, h)
drawRect(0, 0, w, h, THEME.surface)
drawOutline(0, 0, w, h, THEME.border, 1)
end
view.detailPane = detailPane
populateDetailDrawer(view, detailPane, nil, false)
end

local center = vgui.Create("EditablePanel", workspace)
center:Dock(FILL)

local barH = scale(embedded and 32 or (compactScreen and 32 or 36))
buildSearchAndFilterBar(view, center, barH, compactCategories)

local chipsStrip = vgui.Create("EditablePanel", center)
chipsStrip:Dock(TOP)
chipsStrip:SetTall(scale(embedded and 24 or 28))
chipsStrip:DockMargin(0, 0, 0, scale(6))
chipsStrip.OnSizeChanged = function() rebuildChipsStrip(view) end
view.chipsStrip = chipsStrip

local footerH = scale(embedded and 36 or (compactScreen and 40 or 44))
buildPaginationFooter(view, center, footerH)

local feedBox = vgui.Create("DPanel", center)
feedBox:Dock(FILL)
feedBox.Paint = function(_, w, h)
drawRect(0, 0, w, h, THEME.canvas)
drawOutline(0, 0, w, h, THEME.border, 1)
end

local feedScroll = vgui.Create("DScrollPanel", feedBox)
feedScroll:Dock(FILL)
feedScroll:DockMargin(1, 1, 1, 1)
view.feedScroll = feedScroll

workspace.OnKeyCodePressed = function(_, key)
if key == KEY_F and input and input.IsControlDown and input.IsControlDown()
and IsValid(view.searchEntry) then
view.searchEntry:RequestFocus()
end
end

host.OnRemove = function()
if activeView == view then
activeView = nil
timer.Remove("Paradox.Logs.Fetch")
end
end

buildSidebarContent(view)
rebuildChipsStrip(view)
requestPage(view, state.page, true)

return view
end

function logs.MountPage(parent, pageState)
local view = logs.Mount(parent, {embedded = true, state = pageState})

if istable(pageState) then
pageState.pageRefresh = view.refresh
pageState.onEscape = view.handleEscape
end

return view
end

local function detachWindowEscapeHook()
hook.Remove("PreRender", ESCAPE_HOOK)
escWasDown = false
wasGameUIOpen = false
escSuppressUntil = 0
escHandledFrame = -1
end

local function closeStandalone(suppressGameUI)
if suppressGameUI then
escHandledFrame = currentFrame()
escWasDown = true
wasGameUIOpen = false
escSuppressUntil = nowSec() + ESCAPE_SUPPRESS_SEC

if gui and isfunction(gui.HideGameUI) then gui.HideGameUI() end
end

if IsValid(standaloneWindow) then standaloneWindow:Remove() end

standaloneWindow = nil
end

local function consumeStandaloneEscape(view)
local frameNum = currentFrame()
local now = nowSec()

if (frameNum >= 0 and frameNum == escHandledFrame) or now < escSuppressUntil then
if gui and isfunction(gui.HideGameUI) then gui.HideGameUI() end

return true
end

escHandledFrame = frameNum
escWasDown = true
wasGameUIOpen = false
escSuppressUntil = now + ESCAPE_SUPPRESS_SEC

if gui and isfunction(gui.HideGameUI) then gui.HideGameUI() end

if view and view.handleEscape() then return true end

closeStandalone(true)

return true
end

triggerViewEscape = function(view)
if not view then return false end

if view.embedded then
local pageState = view.pageState

if istable(pageState) and isfunction(pageState.triggerEscape) then
return pageState.triggerEscape()
end

local handled = view.handleEscape()

if handled and gui and isfunction(gui.HideGameUI) then gui.HideGameUI() end

return handled
end

return consumeStandaloneEscape(view)
end

local function attachWindowEscapeHook(view)
escWasDown = input and isfunction(input.IsKeyDown) and input.IsKeyDown(KEY_ESCAPE) or false
wasGameUIOpen = gui and isfunction(gui.IsGameUIVisible) and gui.IsGameUIVisible() or false
escSuppressUntil = 0
escHandledFrame = -1

hook.Add("PreRender", ESCAPE_HOOK, function()
local now = nowSec()
local escDown = input and isfunction(input.IsKeyDown) and input.IsKeyDown(KEY_ESCAPE) or false
local gameUIOpen = gui and isfunction(gui.IsGameUIVisible) and gui.IsGameUIVisible() or false
local prevGameUIOpen = wasGameUIOpen
local escRising = escDown and not escWasDown
local uiRising = gameUIOpen and not prevGameUIOpen
escWasDown = escDown
wasGameUIOpen = gameUIOpen

if not IsValid(standaloneWindow) then
if escRising or now >= escSuppressUntil then
detachWindowEscapeHook()

return
end

if gameUIOpen and gui and isfunction(gui.HideGameUI) then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if prevGameUIOpen then
if escRising or not gameUIOpen then
escHandledFrame = currentFrame()
end

return
end

if now < escSuppressUntil then
if gameUIOpen and gui and isfunction(gui.HideGameUI) then
gui.HideGameUI()
wasGameUIOpen = false
end

return
end

if escRising or uiRising then
consumeStandaloneEscape(view)
end
end)
end

local function attachWindowDrag(frame, handle)
local dragging = false
local offsetX, offsetY = 0, 0
handle:SetCursor("sizeall")

handle.OnMousePressed = function(self, code)
if code ~= MOUSE_LEFT or not IsValid(frame) then return end

local mx, my = gui.MousePos()
local fx, fy = frame:GetPos()
dragging = true
offsetX = mx - fx
offsetY = my - fy

if self.MouseCapture then self:MouseCapture(true) end
end

handle.OnMouseReleased = function(self, code)
if code ~= MOUSE_LEFT or not dragging then return end

dragging = false

if self.MouseCapture then self:MouseCapture(false) end
end

handle.Think = function(self)
if not dragging then return end

if not IsValid(frame) or not (input and isfunction(input.IsMouseDown) and input.IsMouseDown(MOUSE_LEFT)) then
dragging = false

if self.MouseCapture then self:MouseCapture(false) end

return
end

local mx, my = gui.MousePos()
local maxX = math.max(0, ScrW() - frame:GetWide())
local maxY = math.max(0, ScrH() - frame:GetTall())
frame:SetPos(math.Clamp(mx - offsetX, 0, maxX), math.Clamp(my - offsetY, 0, maxY))
end
end

local function open()
if IsValid(standaloneWindow) then closeStandalone(false) end

syncTheme()
ensureFontsCurrent()
local sw, sh = ScrW(), ScrH()
local compact = sw <= 1366 or sh <= 800
local winW = math.min(scale(compact and 1248 or 1440), sw - scale(16))
local winH = math.min(scale(compact and 688 or 860), sh - scale(16))

local frame = vgui.Create("EditablePanel")
frame:SetSize(winW, winH)
frame:Center()
frame:MakePopup()
frame:SetKeyboardInputEnabled(true)
frame:MoveToFront()
frame.Paint = function(_, w, h)
drawRect(0, 0, w, h, THEME.canvas)
drawOutline(0, 0, w, h, THEME.border, 1)
end
standaloneWindow = frame

local headerH = scale(compact and 44 or 56)
local header = vgui.Create("DPanel", frame)
header:Dock(TOP)
header:SetTall(headerH)
header:DockPadding(scale(16), scale(compact and 4 or 10), scale(16), scale(compact and 4 or 10))
header.Paint = function(_, w, h)
drawRect(0, 0, w, h, THEME.surface)
drawRect(0, h - 1, w, 1, THEME.border)

local iconSz = scale(22)
drawIcon("list", scale(18), math.floor((h - iconSz) * 0.5), iconSz, THEME.accent)
draw.SimpleText("LOGS", FONTS.title, scale(52), math.floor(h * 0.5),
THEME.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local bodyWrap = vgui.Create("EditablePanel", frame)
bodyWrap:Dock(FILL)
frame.Body = bodyWrap

local view = logs.Mount(bodyWrap, {embedded = false, frame = frame})
local btnSz = scale(36)

local closeBtn = makeButton(header, "", {
icon = "close",
fallbackGlyph = "×",
tooltip = "Fermer",
onClick = function() closeStandalone(false) end,
})
closeBtn:Dock(RIGHT)
closeBtn:SetWide(btnSz)
closeBtn:DockMargin(scale(4), 0, 0, 0)

local gripBtn = makeButton(header, "", {
icon = "grip",
fallbackGlyph = "≡",
tooltip = "Déplacer",
})
gripBtn:Dock(RIGHT)
gripBtn:SetWide(btnSz)
gripBtn:DockMargin(scale(4), 0, 0, 0)
attachWindowDrag(frame, gripBtn)

local refreshBtn = makeButton(header, "", {
icon = "refresh",
fallbackGlyph = "↻",
tooltip = "Actualiser",
onClick = function() view.refresh() end,
})
refreshBtn:Dock(RIGHT)
refreshBtn:SetWide(btnSz)
refreshBtn:DockMargin(scale(4), 0, 0, 0)

frame.OnKeyCodePressed = function(_, key)
if key == KEY_ESCAPE then
if wasGameUIOpen then return end

consumeStandaloneEscape(view)
elseif key == KEY_F and input and input.IsControlDown and input.IsControlDown()
and IsValid(view.searchEntry) then
view.searchEntry:RequestFocus()
end
end

frame.OnRemove = function()
if standaloneWindow == frame then standaloneWindow = nil end

if nowSec() >= escSuppressUntil then detachWindowEscapeHook() end
end

attachWindowEscapeHook(view)
end

function logs.IsOpen()
return IsValid(standaloneWindow)
end

logs.Open = open
net.Receive("Paradox.Logs.Open", open)

