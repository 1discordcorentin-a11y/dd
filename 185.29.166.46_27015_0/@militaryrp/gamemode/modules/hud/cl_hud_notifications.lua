-- oink.industries
-- lua source: @militaryrp/gamemode/modules/hud/cl_hud_notifications.lua

local UI = Paradox.UI
local R = UI.Renderer
local HUD = ParadoxMRP.HUD
local K = HUD.Colors
local CL = HUD._cl
local hudFonts = CL.hudFonts
local toUpperFR = CL.toUpperFR

local announcements = {}
local notifications = {}
local progressByUid = {}

local NOTIF_MAX_VISIBLE = 4
local NOTIF_WIDTH = 380
local NOTIF_HEIGHT_ONE = 72
local NOTIF_HEIGHT_TWO = 94
local NOTIF_MARGIN_R = 36
local NOTIF_GAP_Y = 8
local NOTIF_ICON_X = 18
local NOTIF_ICON_SZ = 32
local NOTIF_TEXT_X = 64
local NOTIF_TEXT_W = 300
local NOTIF_TITLE_Y = 10
local NOTIF_BODY_Y = 38
local NOTIF_BODY_LINE_H = 22
local NOTIF_FADE_IN = 0.16
local NOTIF_FADE_OUT = 0.18
local NOTIF_SLIDE_X = 16
local NOTIF_ANCHOR_FOOT = 96
local NOTIF_ANCHOR_VEH = 188

local COL_SUCCESS = Color(146, 228, 191, 255)
local COL_WARNING = Color(255, 202, 100, 255)
local COL_DANGER = Color(255, 118, 109, 255)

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

local notifStyles = {
info = {icon = "info", iconColor = nil, defaultTitle = "Information"},
success = {icon = "check", iconColor = COL_SUCCESS, defaultTitle = "Confirmation"},
warning = {icon = "warning", iconColor = COL_WARNING, defaultTitle = "Avertissement"},
danger = {icon = "error", iconColor = COL_DANGER, defaultTitle = "Erreur"},
voice = {icon = "volume", iconColor = nil, defaultTitle = "Portée vocale"},
undo = {icon = "undo", iconColor = nil, defaultTitle = "Annulation"},
}

local legacyTypeMap = {
[NOTIFY_GENERIC or 0] = {kind = "info", title = "Information"},
[NOTIFY_ERROR or 1] = {kind = "danger", title = "Erreur"},
[NOTIFY_UNDO or 2] = {kind = "undo", title = "Annulation"},
[NOTIFY_HINT or 3] = {kind = "warning", title = "Conseil"},
[NOTIFY_CLEANUP or 4] = {kind = "success", title = "Nettoyage"},
}


if ParadoxMRP.UI then
function ParadoxMRP.UI.DrawToastSurface(x, y, w, h, alpha)
if UI and UI.DrawToastGradient then
UI.DrawToastGradient(x, y, w, h, alpha or 1)
end
end

function ParadoxMRP.UI.Toast(kind, title, message, duration, illustration)
return UI.Toast(kind, title, message, duration, illustration)
end
end

local function normalizeKind(kind, illustration)
if illustration == "voice" then return "voice" end
if illustration == "undo" then return "undo" end

return KIND_ALIASES[kind] or "info"
end

local function trimNotifTitle(title, font, maxW)
if not isstring(title) or title == "" then return "" end

surface.SetFont(font)
if surface.GetTextSize(title) <= maxW then return title end

local out = title

while #out > 4 and surface.GetTextSize(out .. "…") > maxW do
local cut = #out - 1

while cut > 1 do
local b = string.byte(out, cut + 1)
if not b or b < 128 or b >= 192 then break end

cut = cut - 1
end

out = string.sub(out, 1, cut)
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
local candidate = line1 == "" and word or (line1 .. " " .. word)

if surface.GetTextSize(candidate) <= maxW or line1 == "" then
line1 = candidate
else
onSecond = true
line2 = word
end
else
line2 = line2 == "" and word or (line2 .. " " .. word)
end
end

if surface.GetTextSize(line1) > maxW then
line1 = trimNotifTitle(line1, font, maxW)
end

if line2 ~= "" and surface.GetTextSize(line2) > maxW then
line2 = trimNotifTitle(line2, font, maxW)
end

return line1, line2
end

local function splitNotifText(rawText, fallbackTitle)
local cleaned = string.Trim(tostring(rawText or ""))
if cleaned == "" then return fallbackTitle, "" end

local nl = string.find(cleaned, "\n", 1, true)

if nl then
local head = string.Trim(string.sub(cleaned, 1, nl - 1))
local tail = string.Trim(string.sub(cleaned, nl + 1))

if head ~= "" and tail ~= "" then
return head, tail
end
end

local head, tail = string.match(cleaned, "^([^:]+)%s*:%s*(.+)$")

if head and tail then
head = string.Trim(head)
tail = string.Trim(tail)

if head ~= "" and tail ~= "" and #head <= 34 then
return head, tail
end
end

return fallbackTitle, cleaned
end

local function refreshNotifLayout(item)
local S = UI.Scale
local maxW = S(NOTIF_TEXT_W)
local upperTitle = toUpperFR and toUpperFR(item.title) or string.upper(item.title)

item.titleDisplay = trimNotifTitle(upperTitle, hudFonts.notifTitle, maxW)
item.line1, item.line2 = wrapTwoLines(item.message, hudFonts.notifMsg, maxW)
item.hasSecondLine = item.line2 ~= ""
item.height = S(item.hasSecondLine and NOTIF_HEIGHT_TWO or NOTIF_HEIGHT_ONE)
item.scaleRef = UI.Options.scale
end

local function relayoutAllNotifications()
for i = 1, #notifications do
refreshNotifLayout(notifications[i])
end
end

hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:RelayoutNotifications", relayoutAllNotifications)
hook.Add("OnScreenSizeChanged", "ParadoxMRP:RelayoutNotificationsResize", relayoutAllNotifications)

local function pushNotification(title, message, kind, duration, uid, progressFrac, illustration)
local resolvedKind = normalizeKind(kind, illustration)
local style = notifStyles[resolvedKind] or notifStyles.info

if uid == nil then
local dur = isnumber(duration) and duration or DEFAULT_DURATIONS[resolvedKind]

return UI.Toast(resolvedKind, title or style.defaultTitle, message, dur, illustration)
end

local now = SysTime()
local dur = tonumber(duration)
local existing = progressByUid[uid]

if existing then
existing.title = (isstring(title) and title ~= "") and title or existing.title
existing.message = isstring(message) and message or existing.message
existing.style = style
existing.progressFrac = progressFrac
existing.expiresAt = dur and dur > 0 and (now + dur) or nil
refreshNotifLayout(existing)

return existing
end

local item = {
uid = uid,
title = (isstring(title) and title ~= "") and title or style.defaultTitle,
message = isstring(message) and message or "",
style = style,
createdAt = now,
expiresAt = (dur and dur > 0) and (now + dur) or nil,
isProgress = true,
progressFrac = progressFrac,
offsetX = UI.Options.reducedMotion and 0 or UI.Scale(NOTIF_SLIDE_X),
}
refreshNotifLayout(item)
notifications[#notifications + 1] = item
progressByUid[uid] = item

while #notifications > NOTIF_MAX_VISIBLE do
local dropped = table.remove(notifications, 1)

if dropped and dropped.uid ~= nil and progressByUid[dropped.uid] == dropped then
progressByUid[dropped.uid] = nil
end
end

return item
end

function HUD.ShowProgressToast(uid, title, message, progressFrac, duration)
local key = uid ~= nil and uid or "progress"
local resolvedTitle, resolvedMsg = title, message

if not isstring(resolvedMsg) then
resolvedTitle, resolvedMsg = splitNotifText(resolvedTitle or "", "En cours")
end

local frac = isnumber(progressFrac) and math.Clamp(progressFrac, 0, 1) or nil

return pushNotification(resolvedTitle, resolvedMsg, "info", duration or -1, key, frac)
end

function HUD.KillProgressToast(uid)
local item = uid ~= nil and progressByUid[uid] or nil
if not item then return end

item.expiresAt = SysTime() + NOTIF_FADE_OUT
progressByUid[uid] = nil
end

function HUD.PushAnnouncement(text, color, duration, badge)
if not isstring(text) or text == "" then return end

announcements[#announcements + 1] = {
text = text,
color = color or K.text,
badge = isstring(badge) and badge ~= "" and badge or nil,
expiresAt = CurTime() + (tonumber(duration) or 6.5),
}

while #announcements > 2 do
table.remove(announcements, 1)
end
end

function HUD.HasActiveAnnouncement()
local now = CurTime()

for i = #announcements, 1, -1 do
if announcements[i].expiresAt <= now then
table.remove(announcements, i)
end
end

return #announcements > 0
end

function ParadoxMRP.Notify(title, message, kind, duration)
if not isstring(title) and not isstring(message) then return end

return pushNotification(title, message or "", kind or "info", duration)
end

function ParadoxMRP.Toast(text, kind, duration, explicitTitle, illustration)
if not isstring(text) or text == "" then return end

local resolvedKind = normalizeKind(kind, illustration)
local style = notifStyles[resolvedKind] or notifStyles.info
local title, msg

if isstring(explicitTitle) and explicitTitle ~= "" then
title, msg = explicitTitle, text
else
title, msg = splitNotifText(text, style.defaultTitle)
end

return pushNotification(title, msg, resolvedKind, duration, nil, nil, illustration)
end


if istable(notification) then
hook.Remove("Think", "NotificationThink")



local mode = GM or GAMEMODE

function mode:AddNotify(text, notifType, length)
notification.AddLegacy(text, notifType, length)
end

local lastUndo, lastSubject, undoCount

function notification.AddLegacy(text, notifType, length)
if not isstring(text) or text == "" then return end

local mapped = legacyTypeMap[notifType] or legacyTypeMap[0]
local dur = tonumber(length)

if dur then
dur = math.max(1.2, dur)
end

if notifType == NOTIFY_UNDO then
local subject = text:match("^Undone \"(.+)\"$") or text:match("^Undone (.+)$") or text
local title = mapped.title

if subject == lastSubject and IsValid(lastUndo) then
lastUndo:Remove()
undoCount = undoCount + 1
title = title .. " ×" .. undoCount
else
undoCount = 1
end

lastSubject = subject
local prop = subject == "Physics Prop" or subject == "Physics Prop enlevé"
local body = prop and "Objet physique retiré." or subject
lastUndo = pushNotification(title, body, "undo", dur, nil, nil, "undo")

return
end

local title, msg = splitNotifText(text, mapped.title)
pushNotification(title, msg, mapped.kind, dur)
end

function notification.AddProgress(uid, text, frac)
if uid == nil then return end

local title, msg = splitNotifText(text or "", "En cours")
pushNotification(title, msg, "info", -1, uid, isnumber(frac) and math.Clamp(frac, 0, 1) or nil)
end

function notification.Kill(uid)
HUD.KillProgressToast(uid)
end
end


local scrGlass = Color(0, 0, 0, 0)
local scrBorder = Color(0, 0, 0, 0)
local scrIconBg = Color(0, 0, 0, 0)
local scrIconBorder = Color(0, 0, 0, 0)
local scrIcon = Color(0, 0, 0, 0)
local scrTitle = Color(0, 0, 0, 0)
local scrMsg = Color(0, 0, 0, 0)
local scrShadow = Color(0, 0, 0, 0)
local scrSheen = Color(255, 255, 255, 0)
local scrProgBg = Color(242, 246, 249, 0)

local function copyAlpha(dst, src, mul)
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


local lastAnchorVehicle = nil
local lastAnchorW, lastAnchorH = 0, 0

local function anchorToasts()
if not (UI and UI.SetToastAnchor) then return end

local sw, sh = ScrW(), ScrH()
local ply = LocalPlayer and LocalPlayer() or nil
local vehicle = IsValid(ply) and ply:InVehicle() == true

if vehicle == lastAnchorVehicle and sw == lastAnchorW and sh == lastAnchorH then
return
end

lastAnchorVehicle = vehicle
lastAnchorW, lastAnchorH = sw, sh
UI.SetToastAnchor(NOTIF_MARGIN_R, vehicle and NOTIF_ANCHOR_VEH or NOTIF_ANCHOR_FOOT)
end

anchorToasts()
hook.Add("Think", "ParadoxMRP:ToastAnchor", anchorToasts)
hook.Add("OnScreenSizeChanged", "ParadoxMRP:ToastAnchorResize", function()
lastAnchorW, lastAnchorH = 0, 0
anchorToasts()
end)

function HUD.HasActiveNotifications()
local hasStd = UI and UI.HasActiveToasts and UI.HasActiveToasts() or false

return hasStd or #notifications > 0
end

function HUD.NotificationTop(S)
local hasStd = UI and UI.HasActiveToasts and UI.HasActiveToasts() or false
local top = (UI and UI.ToastTop) and UI.ToastTop() or (ScrH() - S(NOTIF_ANCHOR_FOOT))

if #notifications == 0 then return top end

local gap = S(NOTIF_GAP_Y)

if hasStd then
top = top - gap
end

for i = #notifications, 1, -1 do
top = top - notifications[i].height

if i > 1 then
top = top - gap
end
end

return top
end

local function drawProgressCard(item, x, y, cardW, theme, alpha, now, S)
local h = item.height

if UI.DrawToastGradient then
UI.DrawToastGradient(x, y, cardW, h, alpha)
else
R.Rect(x, y, cardW, h, 0, copyAlpha(scrGlass, theme.notifGlass, alpha))
end

local iconSz = S(NOTIF_ICON_SZ)
local semanticCol = item.style.iconColor or theme.accent
UI.Icon(item.style.icon, x + S(NOTIF_ICON_X), y + math.floor((h - iconSz) * 0.5),
iconSz, copyAlpha(scrIcon, semanticCol, alpha))

local tx = x + S(NOTIF_TEXT_X)
draw.SimpleText(item.titleDisplay, hudFonts.notifTitle, tx, y + S(NOTIF_TITLE_Y),
copyAlpha(scrTitle, theme.text or K.text, alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

local msgCol = copyAlpha(scrMsg, theme.muted, alpha)
local msgY = y + S(NOTIF_BODY_Y)

if item.line1 ~= "" then
draw.SimpleText(item.line1, hudFonts.notifMsg, tx, msgY, msgCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end

if item.hasSecondLine then
draw.SimpleText(item.line2, hudFonts.notifMsg, tx, msgY + S(NOTIF_BODY_LINE_H),
msgCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end


local barH = math.max(2, S(2))
local barY = y + h - barH
scrProgBg.a = math.floor(38 * alpha + 0.5)
R.Rect(x, barY, cardW, barH, 0, scrProgBg)

local fillCol = copyAlpha(scrIcon, theme.accent, alpha)

if item.progressFrac ~= nil then
local fw = math.floor(cardW * item.progressFrac + 0.5)

if fw > 0 then
R.Rect(x, barY, math.max(S(4), fw), barH, 0, fillCol)
end
else
local segW = math.floor(cardW * 0.28)
local sweep = ((now * 1.1) % 1) * (cardW - segW)
R.Rect(x + math.floor(sweep), barY, segW, barH, 0, fillCol)
end
end

local function drawNotificationsOverlay()
if #notifications == 0 then return end

local ply = LocalPlayer and LocalPlayer() or nil

if IsValid(ply) then
local wep = ply:GetActiveWeapon()
if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end
end

local now = SysTime()

for i = #notifications, 1, -1 do
local item = notifications[i]

if item.expiresAt and now >= item.expiresAt then
if item.uid ~= nil and progressByUid[item.uid] == item then
progressByUid[item.uid] = nil
end

table.remove(notifications, i)
end
end

if #notifications == 0 then return end

local sw = ScrW()
local S = UI.Scale
local cardW = S(NOTIF_WIDTH)
local baseX = sw - S(NOTIF_MARGIN_R) - cardW
local gapY = S(NOTIF_GAP_Y)
local reduced = UI.Options and UI.Options.reducedMotion == true
local slideDist = reduced and 0 or S(NOTIF_SLIDE_X)
local theme = HUD.GetTheme(ply)
local hasStd = UI and UI.HasActiveToasts and UI.HasActiveToasts() or false
local baseTop = (UI and UI.ToastTop) and UI.ToastTop() or (ScrH() - S(NOTIF_ANCHOR_FOOT))
local cursorY = hasStd and (baseTop - gapY) or baseTop

for i = #notifications, 1, -1 do
local item = notifications[i]

if item.scaleRef ~= UI.Options.scale then
refreshNotifLayout(item)
end

cursorY = cursorY - item.height
local age = now - item.createdAt
local inFrac = math.Clamp(age / NOTIF_FADE_IN, 0, 1)
local inEase = easeOutQuad(inFrac)
local outAlpha = 1

if item.expiresAt then
local rem = item.expiresAt - now

if rem < NOTIF_FADE_OUT then
outAlpha = math.Clamp(rem / NOTIF_FADE_OUT, 0, 1)
end
end

local alpha = math.min(inEase, outAlpha)

if alpha > 0.01 then
local slideX = slideDist > 0 and math.floor((1 - inEase) * slideDist + 0.5) or 0
local x = math.floor(baseX + slideX + 0.5)
local y = math.floor(cursorY + 0.5)
drawProgressCard(item, x, y, cardW, theme, alpha, now, S)
end

cursorY = cursorY - gapY
end
end

hook.Add("DrawOverlay", "ParadoxMRP:Notifications", drawNotificationsOverlay)

CL.announcements = announcements
CL.trimNotifTitle = trimNotifTitle
CL.copyAlpha = copyAlpha
CL.scrGlass = scrGlass
CL.scrBorder = scrBorder
CL.scrIconBg = scrIconBg
CL.scrIconBorder = scrIconBorder
CL.scrIcon = scrIcon
CL.scrTitle = scrTitle
CL.scrMsg = scrMsg
CL.scrShadow = scrShadow
CL.scrSheen = scrSheen
CL.scrProgBg = scrProgBg


do
local NET_ALERT = "ParadoxMRP:TeamkillAlert"
local HUD_HOOK = "ParadoxMRP:TeamkillAlertHUD"
local FONT_HOOK = "ParadoxMRP:TeamkillFonts"
local ALERT_TEXT = "Attention au tir allié !"
local SUB_TEXT = "Les dégâts infligés vous ont été renvoyés."
local ALERT_DURATION = 2.4
local FADE_IN = 0.12
local FADE_OUT = 0.5
local SOUND_COOLDOWN = 0.35
local ALERT_SOUND = "buttons/button10.wav"
local SCREEN_Y_RATIO = 0.42
local FONT_TITLE = "ParadoxMRP.Teamkill.Title"
local FONT_SUB = "ParadoxMRP.Teamkill.Sub"

local colBg = Color(28, 10, 12, 224)
local colBorder = Color(235, 68, 68, 220)
local colAccent = Color(242, 72, 72, 255)
local colTitle = Color(255, 86, 86, 255)
local colShadow = Color(0, 0, 0, 210)
local colSub = Color(240, 208, 208, 225)

local alertStartedAt = 0
local alertUntil = 0
local nextSoundAt = 0
local hookAttached = false
local cardW = 420
local cardH = 74
local accentH = 3
local titleOffsetY = 18
local subOffsetY = 48

local function scale(px)
if UI and UI.Scale then
return math.max(1, math.Round(UI.Scale(px)))
end

return math.max(1, math.Round(px * ScrH() / 1080))
end

local function createFonts()
surface.CreateFont(FONT_TITLE, {
font = "Barlow Condensed",
size = scale(26),
weight = 700,
antialias = true,
})
surface.CreateFont(FONT_SUB, {
font = "Manrope",
size = scale(15),
weight = 500,
antialias = true,
})

surface.SetFont(FONT_TITLE)
local tw, th = surface.GetTextSize(ALERT_TEXT)

surface.SetFont(FONT_SUB)
local sw, sh = surface.GetTextSize(SUB_TEXT)

local padX = scale(28)
local padY = scale(14)
local gap = scale(4)

accentH = math.max(2, scale(3))
cardW = math.max(tw, sw) + padX * 2
cardH = accentH + padY + th + gap + sh + padY
titleOffsetY = accentH + padY + th * 0.5
subOffsetY = accentH + padY + th + gap + sh * 0.5
end

local function computeAlpha(now)
local elapsed = now - alertStartedAt

if elapsed < FADE_IN then
return math.Clamp(elapsed / FADE_IN, 0, 1)
end

local remaining = alertUntil - now

if remaining < FADE_OUT then
return math.Clamp(remaining / FADE_OUT, 0, 1)
end

return 1
end

local function drawAlert()
local now = CurTime()

if now >= alertUntil then
hook.Remove("HUDPaint", HUD_HOOK)
hookAttached = false

return
end

local ply = LocalPlayer()
local wep = IsValid(ply) and ply:GetActiveWeapon()

if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end

local alpha = computeAlpha(now)

if alpha <= 0 then return end

colBg.a = math.floor(224 * alpha)
colBorder.a = math.floor(220 * alpha)
colAccent.a = math.floor(255 * alpha)
colTitle.a = math.floor(255 * alpha)
colShadow.a = math.floor(210 * alpha)
colSub.a = math.floor(225 * alpha)

local cx = ScrW() * 0.5
local x = math.floor(cx - cardW * 0.5)
local y = math.floor(ScrH() * SCREEN_Y_RATIO - cardH * 0.5)

surface.SetDrawColor(colBg)
surface.DrawRect(x, y, cardW, cardH)

surface.SetDrawColor(colBorder)
surface.DrawOutlinedRect(x, y, cardW, cardH, 1)

surface.SetDrawColor(colAccent)
surface.DrawRect(x, y, cardW, accentH)

draw.SimpleText(ALERT_TEXT, FONT_TITLE, cx + 1, y + titleOffsetY + 1,
colShadow, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(ALERT_TEXT, FONT_TITLE, cx, y + titleOffsetY,
colTitle, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
draw.SimpleText(SUB_TEXT, FONT_SUB, cx, y + subOffsetY,
colSub, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

createFonts()

hook.Add("OnScreenSizeChanged", FONT_HOOK, createFonts)
hook.Add("Paradox.UIScaleChanged", FONT_HOOK, createFonts)

net.Receive(NET_ALERT, function()
local now = CurTime()
alertStartedAt = now
alertUntil = now + ALERT_DURATION

if now >= nextSoundAt then
nextSoundAt = now + SOUND_COOLDOWN
surface.PlaySound(ALERT_SOUND)
end

if not hookAttached then
hookAttached = true
hook.Add("HUDPaint", HUD_HOOK, drawAlert)
end
end)
end

