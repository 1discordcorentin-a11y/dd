-- oink.industries
-- lua source: @militaryrp/gamemode/modules/restart_screen/cl_restart_screen.lua

local UI = Paradox.UI
local R = UI.Renderer
local MRPUI = ParadoxMRP.UI

local NET_RESTART_SCREEN = "ParadoxMRP:RestartScreen"
local DELAY_BITS = 6
local CRASH_TRIGGER_SEC = 4
local CRASH_RECOVER_SEC = 1
local CRASH_RETRY_DELAY = 20

local MODE_NONE = 0
local MODE_REBOOT = 1
local MODE_CRASH = 2

local COL_BACKDROP = Color(8, 12, 18, 246)
local COL_CARD = Color(15, 22, 33, 242)
local COL_BORDER = Color(235, 240, 255, 46)
local COL_TRACK = Color(255, 255, 255, 24)
local COL_TEXT = Color(241, 240, 234, 255)
local COL_MUTED = Color(179, 181, 182, 255)
local COL_SUBTLE = Color(132, 142, 152, 255)
local COL_ACCENT_REBOOT = Color(222, 197, 139, 255)
local COL_ACCENT_CRASH = Color(237, 143, 131, 255)

local TAG_REBOOT = "ANOMALIE · MAINTENANCE"
local TAG_CRASH = "ANOMALIE · CONNEXION INTERROMPUE"
local TITLE_REBOOT = "Redémarrage du serveur"
local TITLE_CRASH = "Connexion au serveur perdue"
local SUBTITLE_TEXT = "Ne quittez pas — reconnexion automatique"
local FOOTER_REBOOT = "Vos données ont été sauvegardées."
local FOOTER_CRASH = "Tentative de retour en jeu automatique."
local COUNTDOWN_CONNECTING = "RECONNEXION EN COURS..."

local activeMode = MODE_NONE
local startAt = 0
local retryAt = 0
local duration = 1
local retrySent = false
local lastShownSec = -1
local cachedCountdown = ""

local fontTitle = "DermaLarge"
local fontBody = "DermaDefault"
local fontData = "DermaDefaultBold"
local fontMeta = "DermaDefault"

local layout = {
sw = 0,
sh = 0,
cx = 0,
cardX = 0,
cardY = 0,
cardW = 0,
cardH = 0,
cardRad = 12,
accentH = 3,
brandY = 0,
brandSize = 54,
tagY = 0,
titleY = 0,
subY = 0,
barX = 0,
barY = 0,
barW = 0,
barH = 8,
barRad = 4,
countY = 0,
footerY = 0,
}

local function scalePx(px)
if UI and isfunction(UI.Scale) then
return UI.Scale(px)
end

return math.floor(px * (ScrH() / 1080) + 0.5)
end

local function refreshLayout()
local sw = ScrW()
local sh = ScrH()
local cardW = math.min(scalePx(560), sw - scalePx(48))
local cardH = scalePx(316)
local cardX = math.floor((sw - cardW) * 0.5)
local cardY = math.floor((sh - cardH) * 0.5)
local padX = scalePx(44)
local barW = cardW - padX * 2
local barH = math.max(6, scalePx(8))

layout.sw = sw
layout.sh = sh
layout.cx = math.floor(sw * 0.5)
layout.cardX = cardX
layout.cardY = cardY
layout.cardW = cardW
layout.cardH = cardH
layout.cardRad = math.max(6, scalePx(12))
layout.accentH = math.max(2, scalePx(3))
layout.brandSize = scalePx(56)
layout.brandY = cardY + scalePx(54)
layout.tagY = cardY + scalePx(104)
layout.titleY = cardY + scalePx(134)
layout.subY = cardY + scalePx(172)
layout.barX = cardX + padX
layout.barY = cardY + scalePx(212)
layout.barW = barW
layout.barH = barH
layout.barRad = math.floor(barH * 0.5)
layout.countY = cardY + scalePx(242)
layout.footerY = cardY + scalePx(280)

if UI and isfunction(UI.GetFont) and UI.Theme and UI.Theme.fonts then
fontTitle = UI.Theme.fonts.title and UI.GetFont("title") or "DermaLarge"
fontBody = UI.Theme.fonts.body and UI.GetFont("body") or "DermaDefault"
fontData = UI.Theme.fonts.data and UI.GetFont("data") or "DermaDefaultBold"
fontMeta = UI.Theme.fonts.meta and UI.GetFont("meta") or "DermaDefault"
end
end

local function clearOverlay()
activeMode = MODE_NONE
retrySent = false
lastShownSec = -1
cachedCountdown = ""
end

local function activateOverlay(mode, delay)
local now = RealTime()
activeMode = mode
startAt = now
duration = math.max(1, delay)
retryAt = now + duration
retrySent = false
lastShownSec = -1
cachedCountdown = ""
end

local function updateOverlayState(now)
local isTimingOut, timeSinceLast = GetTimeoutInfo()

if activeMode == MODE_NONE then
if isTimingOut and timeSinceLast >= CRASH_TRIGGER_SEC then
activateOverlay(MODE_CRASH, CRASH_RETRY_DELAY)

return true
end

return false
end

if activeMode == MODE_CRASH and not isTimingOut and timeSinceLast < CRASH_RECOVER_SEC then
clearOverlay()

return false
end

return true
end

local function updateCountdownLabel(remainingSec)
if retrySent or remainingSec <= 0 then
if lastShownSec ~= 0 then
lastShownSec = 0
cachedCountdown = COUNTDOWN_CONNECTING
end

return
end

if remainingSec ~= lastShownSec then
lastShownSec = remainingSec
cachedCountdown = string.format("RECONNEXION DANS %ds", remainingSec)
end
end

local function drawRestartOverlay()
local now = RealTime()

if not updateOverlayState(now) then return end

if not retrySent and now >= retryAt then
retrySent = true
RunConsoleCommand("retry")
end

local remaining = math.max(0, retryAt - now)
local progress = math.Clamp((now - startAt) / duration, 0, 1)
updateCountdownLabel(math.ceil(remaining))

local isReboot = activeMode == MODE_REBOOT
local accentCol = isReboot and COL_ACCENT_REBOOT or COL_ACCENT_CRASH
local tagText = isReboot and TAG_REBOOT or TAG_CRASH
local titleText = isReboot and TITLE_REBOOT or TITLE_CRASH
local footerText = isReboot and FOOTER_REBOOT or FOOTER_CRASH

surface.SetDrawColor(COL_BACKDROP)
surface.DrawRect(0, 0, layout.sw, layout.sh)

R.Rect(layout.cardX, layout.cardY, layout.cardW, layout.cardH, layout.cardRad, COL_CARD)
R.Outline(layout.cardX, layout.cardY, layout.cardW, layout.cardH, layout.cardRad, COL_BORDER, 1)
R.Rect(layout.cardX + layout.cardRad, layout.cardY, layout.cardW - layout.cardRad * 2, layout.accentH, 0, accentCol)

if MRPUI and isfunction(MRPUI.DrawBrand) then
MRPUI.DrawBrand(layout.cx, layout.brandY, layout.brandSize)
end

draw.SimpleText(tagText, fontMeta, layout.cx, layout.tagY, accentCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(titleText, fontTitle, layout.cx, layout.titleY, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(SUBTITLE_TEXT, fontBody, layout.cx, layout.subY, COL_MUTED, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

R.Rect(layout.barX, layout.barY, layout.barW, layout.barH, layout.barRad, COL_TRACK)

local fillW = math.floor(layout.barW * progress + 0.5)

if fillW > 0 then
R.Rect(layout.barX, layout.barY, fillW, layout.barH, math.min(layout.barRad, math.floor(fillW * 0.5)), accentCol)
end

draw.SimpleText(cachedCountdown, fontData, layout.cx, layout.countY, COL_TEXT, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(footerText, fontMeta, layout.cx, layout.footerY, COL_SUBTLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

refreshLayout()

net.Receive(NET_RESTART_SCREEN, function()
local delay = net.ReadUInt(DELAY_BITS)

if delay == 0 then
clearOverlay()

return
end

activateOverlay(MODE_REBOOT, delay)
end)

hook.Add("DrawOverlay", "ParadoxMRP:RestartScreen", drawRestartOverlay)
hook.Add("OnScreenSizeChanged", "ParadoxMRP:RestartScreen", refreshLayout)
hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:RestartScreen", refreshLayout)

