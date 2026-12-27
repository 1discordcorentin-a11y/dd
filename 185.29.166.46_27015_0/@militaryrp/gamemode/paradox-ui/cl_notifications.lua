-- oink.industries
-- lua source: @militaryrp/gamemode/paradox-ui/cl_notifications.lua

local UI = Paradox.UI

local MAX_TOASTS = 4
local DEFAULT_RIGHT = 36
local GAP = 8
local WIDTH = 380
local HEIGHT_ONE = 72
local HEIGHT_TWO = 94
local ICON_SIZE = 32
local ICON_LEFT = 18
local TEXT_LEFT = 64
local TEXT_RIGHT = 16
local TITLE_TOP = 10
local BODY_TOP = 38
local BODY_LINE_H = 22
local ANIM_IN = 0.16
local ANIM_OUT = 0.18
local SLIDE_PX = 16
local GRAD_MID_FRAC = 0.46
local MIN_VISIBLE_ALPHA = 0.01

local KIND_ALIASES = {
info = "info",
success = "success",
warn = "warning",
warning = "warning",
gold = "warning",
error = "danger",
danger = "danger",
voice = "voice",
undo = "undo",
}

local DEFAULT_DURATIONS = {
info = 4.5,
success = 4.0,
warning = 5.0,
danger = 6.0,
voice = 2.2,
undo = 4.5,
}

local KIND_GLYPHS = {
info = "info",
success = "check",
warning = "warning",
danger = "error",
voice = "volume",
undo = "rotate",
}

local DEFAULT_TITLES = {
info = "Information",
success = "Confirmation",
warning = "Avertissement",
danger = "Erreur",
voice = "Portée vocale",
undo = "Annulation",
}

local VOICE_MODES = {"Chuchoter", "Parler", "Crier"}

local FR_ACCENT_UPPER = {
["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["ç"] = "Ç",
["è"] = "È", ["é"] = "É", ["ê"] = "Ê", ["ë"] = "Ë",
["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö",
["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["œ"] = "Œ",
["æ"] = "Æ",
}

local GRAD_FR_0 = Color(15, 18, 20, 255)
local GRAD_FR_1 = Color(18, 22, 25, 245)
local GRAD_FR_2 = Color(17, 20, 23, 194)
local GRAD_RU_0 = Color(16, 19, 15, 255)
local GRAD_RU_1 = Color(21, 26, 19, 245)
local GRAD_RU_2 = Color(18, 22, 16, 194)

local COL_FR_TEXT = Color(242, 246, 249, 255)
local COL_RU_TEXT = Color(244, 247, 241, 255)
local COL_FR_MUTED = Color(175, 191, 204, 255)
local COL_RU_MUTED = Color(185, 196, 177, 255)
local COL_FR_ACCENT = Color(85, 173, 255, 255)
local COL_RU_ACCENT = Color(196, 223, 153, 255)
local COL_SUCCESS = Color(146, 228, 191, 255)
local COL_WARNING = Color(255, 202, 100, 255)
local COL_DANGER = Color(255, 118, 109, 255)
local COL_WHITE = Color(255, 255, 255, 255)

local scrGrad0 = Color(0, 0, 0, 0)
local scrGrad1 = Color(0, 0, 0, 0)
local scrGrad2 = Color(0, 0, 0, 0)
local scrIcon = Color(0, 0, 0, 0)
local scrTitle = Color(0, 0, 0, 0)
local scrBody = Color(0, 0, 0, 0)
local scrAccent = Color(0, 0, 0, 0)
local scrTex = Color(255, 255, 255, 255)

local icons = {}

if isfunction(Material) then
icons.contact = Material("paradox/ui/toast/toast-contact.png", "smooth mips")
icons.sector = Material("paradox/ui/toast/toast-sector.png", "smooth mips")
icons.access = Material("paradox/ui/toast/toast-access.png", "smooth mips")
icons.payment = Material("paradox/ui/toast/toast-payment.png", "smooth mips")
end

local active = {}
local rightInset = DEFAULT_RIGHT
local bottomInset = nil
local stackTopY = nil

local function isRussianTheme()
local hud = ParadoxMRP and ParadoxMRP.HUD

if hud and hud.GetTheme then
local theme = hud.GetTheme()
if theme and theme.id == "russie" then return true end
if theme and theme.id == "france" then return false end
end

local palettes = ParadoxMRP and ParadoxMRP.Palettes

if palettes and palettes.GetActiveID then
return palettes.GetActiveID() == "green"
end

return UI.GetActivePalette and UI.GetActivePalette() == "green" or false
end

local function isCameraHidden()
local ply = LocalPlayer and LocalPlayer() or nil
if not IsValid(ply) then return false end

local wep = ply:GetActiveWeapon()

return IsValid(wep) and wep:GetClass() == "gmod_camera"
end

local function setMulAlpha(dst, src, mul)
dst.r = src.r
dst.g = src.g
dst.b = src.b
dst.a = math.floor((src.a or 255) * mul + 0.5)

return dst
end

local function easeOutQuad(t)
local inv = 1 - t

return 1 - inv * inv
end

local function toUpperFR(value)
if not isstring(value) or value == "" then return "" end

return (string.upper(value):gsub("[\195\197][\128-\191]", FR_ACCENT_UPPER))
end

local function utf8PrevCut(str, idx)
local cut = idx - 1

while cut > 1 do
local b = string.byte(str, cut + 1)
if not b or b < 128 or b >= 192 then break end

cut = cut - 1
end

return cut
end

local function trimText(text, font, maxW)
if not isstring(text) or text == "" then return "" end

surface.SetFont(font)
if surface.GetTextSize(text) <= maxW then return text end

local out = text

while #out > 3 and surface.GetTextSize(out .. "…") > maxW do
out = string.sub(out, 1, utf8PrevCut(out, #out))
end

return string.Trim(out) .. "…"
end

local function wrapTwoLines(text, font, maxW)
if not isstring(text) or text == "" then return "", "" end

surface.SetFont(font)
if surface.GetTextSize(text) <= maxW then return text, "" end

local line1 = ""
local line2 = ""
local onSecond = false

for word in string.gmatch(text, "%S+") do
if not onSecond then
local cand = line1 == "" and word or (line1 .. " " .. word)

if surface.GetTextSize(cand) <= maxW or line1 == "" then
line1 = cand
else
onSecond = true
line2 = word
end
else
line2 = line2 == "" and word or (line2 .. " " .. word)
end
end

if surface.GetTextSize(line1) > maxW then
line1 = trimText(line1, font, maxW)
end

if line2 ~= "" and surface.GetTextSize(line2) > maxW then
line2 = trimText(line2, font, maxW)
end

return line1, line2
end

local function resolveFonts()
local hudFonts = ParadoxMRP and ParadoxMRP.HUD and ParadoxMRP.HUD._cl and ParadoxMRP.HUD._cl.hudFonts
local titleFont = (hudFonts and hudFonts.notifTitle) or UI.GetFont("action")
local bodyFont = (hudFonts and hudFonts.notifMsg) or UI.GetFont("body")

return titleFont, bodyFont
end

local function resolveKindColor(kind, isRU)
if kind == "success" then return COL_SUCCESS end
if kind == "warning" then return COL_WARNING end
if kind == "danger" then return COL_DANGER end

return isRU and COL_RU_ACCENT or COL_FR_ACCENT
end

local function parseVoiceLine(panel, line, bodyFont)
panel.voicePrefix = ""
panel.voiceAccent = ""
panel.voiceSuffix = ""
panel.voicePrefixW = 0
panel.voiceAccentW = 0

if not panel.isVoice or line == "" then return end

local lower = string.lower(line)

for i = 1, #VOICE_MODES do
local token = VOICE_MODES[i]
local sPos, ePos = string.find(lower, string.lower(token), 1, true)

if sPos then
panel.voicePrefix = string.sub(line, 1, sPos - 1)
panel.voiceAccent = string.sub(line, sPos, ePos)
panel.voiceSuffix = string.sub(line, ePos + 1)
surface.SetFont(bodyFont)
panel.voicePrefixW = panel.voicePrefix ~= "" and surface.GetTextSize(panel.voicePrefix) or 0
panel.voiceAccentW = surface.GetTextSize(panel.voiceAccent)

return
end
end

panel.voiceAccent = line
surface.SetFont(bodyFont)
panel.voiceAccentW = surface.GetTextSize(line)
end

local function prepareToastContent(panel, textWidth)
local titleFont, bodyFont = resolveFonts()
local S = UI.Scale

panel.titleFont = titleFont
panel.bodyFont = bodyFont
panel.titleDisplay = trimText(toUpperFR(panel.rawTitle), titleFont, textWidth)
panel.line1, panel.line2 = wrapTwoLines(panel.rawMessage, bodyFont, textWidth)
panel.hasSecondLine = panel.line2 ~= ""
panel.cardH = S(panel.hasSecondLine and HEIGHT_TWO or HEIGHT_ONE)

parseVoiceLine(panel, panel.line1, bodyFont)
end


local function drawToastGradient(x, y, w, h, alpha, isRU)
local R = UI.Renderer

if not R or w <= 0 or h <= 0 then return end

local a = alpha or 1

if a <= MIN_VISIBLE_ALPHA then return end

local s0 = isRU and GRAD_RU_0 or GRAD_FR_0
local s1 = isRU and GRAD_RU_1 or GRAD_FR_1
local s2 = isRU and GRAD_RU_2 or GRAD_FR_2
local midW = math.floor(w * GRAD_MID_FRAC + 0.5)

setMulAlpha(scrGrad0, s0, a)
setMulAlpha(scrGrad1, s1, a)
setMulAlpha(scrGrad2, s2, a)

R.Gradient(x, y, midW, h, 0, scrGrad0, scrGrad1, false)
R.Gradient(x + midW, y, w - midW, h, 0, scrGrad1, scrGrad2, false)
end

function UI.DrawToastGradient(x, y, w, h, alpha)
if not UI.Renderer or w <= 0 or h <= 0 or (alpha or 1) <= MIN_VISIBLE_ALPHA then return end

drawToastGradient(x, y, w, h, alpha, isRussianTheme())
end

local function paintToast(self, w, h)
if isCameraHidden() then return end

local alpha = self.toastAlpha or 1

if alpha <= MIN_VISIBLE_ALPHA then return end

local S = UI.Scale
local isRU = isRussianTheme()

drawToastGradient(0, 0, w, h, alpha, isRU)

local iconSz = S(ICON_SIZE)
local iconX = S(ICON_LEFT)
local iconY = math.floor((h - iconSz) * 0.5)

if self.icon and not self.icon:IsError() then
UI.Renderer.Texture(iconX, iconY, iconSz, iconSz, 0, setMulAlpha(scrTex, COL_WHITE, alpha), self.icon)
else
local glyph = KIND_GLYPHS[self.kind] or "info"
local iconCol = setMulAlpha(scrIcon, resolveKindColor(self.kind, isRU), alpha)
UI.Icon(glyph, iconX, iconY, iconSz, iconCol)
end

local tx = S(TEXT_LEFT)
local titleCol = setMulAlpha(scrTitle, isRU and COL_RU_TEXT or COL_FR_TEXT, alpha)
local bodyCol = setMulAlpha(scrBody, isRU and COL_RU_MUTED or COL_FR_MUTED, alpha)

draw.SimpleText(self.titleDisplay, self.titleFont, tx, S(TITLE_TOP),
titleCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

local bodyY = S(BODY_TOP)

if self.isVoice and self.voiceAccent ~= "" then
local accentCol = setMulAlpha(scrAccent, isRU and COL_RU_ACCENT or COL_FR_ACCENT, alpha)
local cx = tx

if self.voicePrefix ~= "" then
draw.SimpleText(self.voicePrefix, self.bodyFont, cx, bodyY, bodyCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
cx = cx + self.voicePrefixW
end

draw.SimpleText(self.voiceAccent, self.bodyFont, cx, bodyY, accentCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

if self.voiceSuffix ~= "" then
draw.SimpleText(self.voiceSuffix, self.bodyFont, cx + self.voiceAccentW, bodyY,
bodyCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end
elseif self.line1 ~= "" then
draw.SimpleText(self.line1, self.bodyFont, tx, bodyY, bodyCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

if self.hasSecondLine then
draw.SimpleText(self.line2, self.bodyFont, tx, bodyY + S(BODY_LINE_H),
bodyCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end
end

local function layoutToasts(reflowContent)
if #active == 0 then
stackTopY = nil

return
end

local S = UI.Scale
local margin = S(rightInset)
local sw, sh = ScrW(), ScrH()
local width = math.min(S(WIDTH), sw - 2 * margin)
local textWidth = math.max(S(120), width - S(TEXT_LEFT) - S(TEXT_RIGHT))
local gap = S(GAP)
local bottom = bottomInset and (sh - S(bottomInset)) or nil
local x = sw - width - margin
local cursorY = bottom or margin
local topMost = cursorY

for index = 1, #active do
local panel = active[bottom and (#active - index + 1) or index]

if IsValid(panel) then
if reflowContent or not panel.cardH then
prepareToastContent(panel, textWidth)
end

local h = panel.cardH
local targetY = bottom and (cursorY - h) or cursorY

panel.targetX = x
panel.targetY = targetY

if panel.curY == nil or UI.Options.reducedMotion then
panel.curY = targetY
end

if panel:GetWide() ~= width or panel:GetTall() ~= h then
panel:SetSize(width, h)
end

local slideX = panel.slideX or 0
local px = math.floor(x + slideX + 0.5)
local py = math.floor(panel.curY + 0.5)

if panel:GetX() ~= px or panel:GetY() ~= py then
panel:SetPos(px, py)
end

if bottom then
topMost = targetY
cursorY = targetY - gap
else
cursorY = targetY + h + gap
end
end
end

stackTopY = bottom and topMost or margin
end

local function updateToastPanel(panel, now, slideDist, lerpRate)
local age = now - panel.createdAt
local inFrac = math.Clamp(age / ANIM_IN, 0, 1)
local inEase = easeOutQuad(inFrac)
local rem = panel.expiresAt - now
local outAlpha = rem < ANIM_OUT and math.Clamp(rem / ANIM_OUT, 0, 1) or 1

panel.toastAlpha = math.min(inEase, outAlpha)
panel.slideX = slideDist > 0 and math.floor((1 - inEase) * slideDist + 0.5) or 0

if panel.curY ~= panel.targetY then
panel.curY = Lerp(lerpRate, panel.curY, panel.targetY)

if math.abs(panel.curY - panel.targetY) < 0.5 then
panel.curY = panel.targetY
end
end

local px = math.floor(panel.targetX + panel.slideX + 0.5)
local py = math.floor(panel.curY + 0.5)

if panel:GetX() ~= px or panel:GetY() ~= py then
panel:SetPos(px, py)
end
end

local function tickToasts()
if #active == 0 then return end

local now = SysTime()
local S = UI.Scale
local reduced = UI.Options and UI.Options.reducedMotion == true
local slideDist = reduced and 0 or S(SLIDE_PX)
local dt = math.min(0.05, RealFrameTime())
local lerpRate = reduced and 1 or math.min(1, dt * 16)
local removedAny = false

for i = #active, 1, -1 do
local panel = active[i]

if not IsValid(panel) then
table.remove(active, i)
removedAny = true
elseif now >= panel.expiresAt then
panel.toastRemoving = true
table.remove(active, i)
panel:Remove()
removedAny = true
end
end

if removedAny then
layoutToasts(false)
end

for i = 1, #active do
local panel = active[i]

if IsValid(panel) then
updateToastPanel(panel, now, slideDist, lerpRate)
end
end
end

hook.Add("Think", "Paradox.UI.ToastsTick", tickToasts)


function UI.SetToastAnchor(right, bottom)
right = right or DEFAULT_RIGHT
if rightInset == right and bottomInset == bottom then return end

rightInset, bottomInset = right, bottom
layoutToasts(false)
end

function UI.HasActiveToasts()
return #active > 0
end

function UI.ToastTop()
if #active > 0 and stackTopY ~= nil then
return stackTopY
end

return bottomInset and (ScrH() - UI.Scale(bottomInset)) or UI.Scale(DEFAULT_RIGHT)
end

local function removeToast(self)
if self.toastRemoving then return end

if table.RemoveByValue(active, self) then
layoutToasts(false)
end
end

local function removeExistingVoiceToasts()
for i = #active, 1, -1 do
local existing = active[i]

if IsValid(existing) and existing.isVoice then
existing.toastRemoving = true
table.remove(active, i)
existing:Remove()
end
end
end

function UI.Toast(kind, title, message, duration, illustration)
local resolvedKind = KIND_ALIASES[kind] or "info"

if illustration == "voice" then
resolvedKind = "voice"
elseif illustration == "undo" then
resolvedKind = "undo"
end

local isVoice = resolvedKind == "voice"

if isVoice then
removeExistingVoiceToasts()
end

if not isnumber(duration) or duration ~= duration then
duration = DEFAULT_DURATIONS[resolvedKind] or 4.5
end

if #active >= MAX_TOASTS then
local oldest = table.remove(active, 1)

if IsValid(oldest) then
oldest.toastRemoving = true
oldest:Remove()
end
end

local panel = vgui.Create("Panel", GetOverlayPanel and GetOverlayPanel() or nil)
panel:SetMouseInputEnabled(false)
panel:SetKeyboardInputEnabled(false)

local now = SysTime()
local reduced = UI.Options and UI.Options.reducedMotion == true

panel.kind = resolvedKind
panel.isVoice = isVoice
panel.icon = icons[illustration]
panel.rawTitle = (isstring(title) and title ~= "") and title or (DEFAULT_TITLES[resolvedKind] or "Information")
panel.rawMessage = isstring(message) and message or ""
panel.createdAt = now
panel.expiresAt = now + math.Clamp(duration, 0.1, 60)
panel.toastAlpha = 0
panel.slideX = reduced and 0 or UI.Scale(SLIDE_PX)
panel.Paint = paintToast
panel.OnRemove = removeToast

active[#active + 1] = panel
layoutToasts(true)

return panel
end

local function relayoutAllToasts()
layoutToasts(true)
end

hook.Add("OnScreenSizeChanged", "Paradox.UI.Toasts", relayoutAllToasts)
hook.Add("Paradox.UIScaleChanged", "Paradox.UI.Toasts", relayoutAllToasts)
hook.Add("Paradox.UIPaletteChanged", "Paradox.UI.Toasts", relayoutAllToasts)

