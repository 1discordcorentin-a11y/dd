-- oink.industries
-- lua source: @militaryrp/gamemode/modules/gestures/cl_gestures_ui.lua

local UI = Paradox.UI
local R = UI.Renderer
local Gestures = ParadoxMRP.Gestures
local Geom = Gestures._uiGeom

if Gestures._closeWheel then
Gestures._closeWheel()
end

local rebuildGeomCache = Geom.RebuildCache
local drawPolyBatch = Geom.DrawPolyBatch
local drawKeycap = Geom.DrawKeycap
local drawWheelSurface = Geom.DrawWheel
local setScratch = Geom.SetScratch
local SCRATCH = Geom.scratch

local TIMING = {
OPEN_DURATION = 0.12,
HOVER_IN = 0.09,
HOVER_OUT = 0.075,
HUB_FADE = 0.06,
BADGE_FADE_IN = 0.12,
HINT_HOLD = 3,
HINT_FADE_OUT = 0.15,
MOVE_SOUND_THROTTLE = 0.075,
USER_CONFIRM_WINDOW = 1.5,
ESC_SUPPRESS_GRACE = 0.25,
}

local SOUNDS = {
MOVE = "common/wpn_moveselect.wav",
SELECT = "common/wpn_select.wav",
DENY = "common/wpn_denyselect.wav",
}

local ESC_HOOK_NAME = "ParadoxMRP:GesturesEsc"

local FALLBACK_THEME = {
canvas = Color(16, 20, 25, 255),
surface = Color(23, 30, 37, 232),
elevated = Color(32, 42, 52, 255),
border = Color(82, 99, 113, 140),
accent = Color(192, 204, 214, 255),
text = Color(242, 246, 249, 255),
muted = Color(175, 191, 204, 255),
}

local fallbackFonts = nil

local wheel = {
overlay = nil,
reloadCode = nil,
reloadLabel = "R",
openedAt = 0,
openedWithHold = false,
awaitingRelease = false,
committed = false,
selected = 0,
lastHubKey = -1,
hubChangedAt = 0,
lastMoveSoundAt = 0,
lastRequestAt = 0,
pendingUserConfirmUntil = 0,
openAlpha = 0,
hubAlpha = 1,
hover = {
{from = 0, to = 0, startedAt = 0, duration = 0, value = 0},
{from = 0, to = 0, startedAt = 0, duration = 0, value = 0},
{from = 0, to = 0, startedAt = 0, duration = 0, value = 0},
},
}

local escState = {
escWasDown = false,
uiWasOpen = false,
suppressUntil = 0,
}

local hudState = {
wasHandsEquipped = false,
hintShownAt = 0,
hintDismissed = false,
badgeShownAt = 0,
}

local voiceCache = {
label = nil,
key = nil,
scale = nil,
totalW = 0,
}

local cache = {
sw = 0,
sh = 0,
scale = 0,
reloadLabel = nil,
}

local function getFonts()
local hudCL = ParadoxMRP.HUD and ParadoxMRP.HUD._cl
local hudFonts = hudCL and hudCL.hudFonts

if hudFonts and hudFonts.wepName then
return hudFonts
end

if not fallbackFonts then
fallbackFonts = {
wepName = UI.GetFont("action"),
sectorName = UI.GetFont("title20"),
announceTag = UI.GetFont("section"),
opMeta = UI.GetFont("meta"),
voice = UI.GetFont("body14"),
keycap = UI.GetFont("metaStrong12"),
}
end

return fallbackFonts
end

local function getTheme(ply)
local hud = ParadoxMRP.HUD

if hud and hud.GetTheme then
return hud.GetTheme(ply)
end

return FALLBACK_THEME
end

local function resolveReloadBind()
local raw = input and input.LookupBinding and input.LookupBinding("+reload", true)

if not isstring(raw) or raw == "" then
raw = input and input.LookupBinding and input.LookupBinding("+reload")
end

if not isstring(raw) or raw == "" then
return nil, "R"
end

local code = input.GetKeyCode and input.GetKeyCode(raw) or nil

if not isnumber(code) or code <= 0 then
return nil, string.upper(raw)
end

local label = string.upper(raw)

if ParadoxMRP.Binds and ParadoxMRP.Binds.GetKeyName then
label = ParadoxMRP.Binds.GetKeyName(code)
elseif input and input.GetKeyName then
local name = input.GetKeyName(code)

if isstring(name) and name ~= "" then
label = string.upper(name)
end
end

return code, label
end

local function isButtonDown(code)
if not isnumber(code) or code <= 0 then return false end

if MOUSE_FIRST and MOUSE_LAST and code >= MOUSE_FIRST and code <= MOUSE_LAST then
return input.IsMouseDown(code)
end

return input.IsKeyDown(code)
end

local function syncReloadBind()
local code, label = resolveReloadBind()
wheel.reloadCode = code
wheel.reloadLabel = label
end

local function isReloadHeld(ply)
if wheel.reloadCode then
return isButtonDown(wheel.reloadCode)
end

return IsValid(ply) and ply:KeyDown(IN_RELOAD)
end

local function easeOutCubic(t)
local inv = 1 - math.Clamp(t, 0, 1)

return 1 - inv * inv * inv
end

local function easeOutQuad(t)
local inv = 1 - math.Clamp(t, 0, 1)

return 1 - inv * inv
end

local function ensureCache()
local sw = ScrW()
local sh = ScrH()
local scale = UI.Options and UI.Options.scale or 1

if cache.sw ~= sw
or cache.sh ~= sh
or cache.scale ~= scale
or cache.reloadLabel ~= wheel.reloadLabel then
rebuildGeomCache(cache, sw, sh, scale, UI.Scale, getFonts(), wheel.reloadLabel)
end
end

local function isConcurrentMenuOpen()
if gui.IsGameUIVisible() then return true end

if gui.IsConsoleVisible and gui.IsConsoleVisible() then return true end

local ply = LocalPlayer()

if IsValid(ply) and ply:IsTyping() then return true end

local focus = vgui.GetKeyboardFocus and vgui.GetKeyboardFocus() or nil

if IsValid(focus) and focus ~= wheel.overlay then return true end

if g_SpawnMenu and g_SpawnMenu:IsVisible() then return true end

if g_ContextMenu and g_ContextMenu:IsVisible() then return true end

if ParadoxMRP.HUD and ParadoxMRP.HUD.ShouldDraw and not ParadoxMRP.HUD.ShouldDraw() then
return true
end

return false
end

local function closeWheel(preserveEscHook)
local overlay = wheel.overlay
wheel.overlay = nil

if IsValid(overlay) then
overlay:Remove()
end

if not preserveEscHook and RealTime() >= escState.suppressUntil then
hook.Remove("PreRender", ESC_HOOK_NAME)
end
end

Gestures._closeWheel = function()
closeWheel(false)
end

local function dismissByEscape(ply)
wheel.awaitingRelease = isReloadHeld(ply)
escState.escWasDown = true
escState.uiWasOpen = false
escState.suppressUntil = RealTime() + TIMING.ESC_SUPPRESS_GRACE
gui.HideGameUI()
closeWheel(true)
end

local function bindEscapeWatcher()
escState.escWasDown = input.IsKeyDown(KEY_ESCAPE)
escState.uiWasOpen = gui.IsGameUIVisible()
escState.suppressUntil = 0

hook.Add("PreRender", ESC_HOOK_NAME, function()
local escDown = input.IsKeyDown(KEY_ESCAPE)
local uiOpen = gui.IsGameUIVisible()
local escRising = escDown and not escState.escWasDown
local uiRising = uiOpen and not escState.uiWasOpen
escState.escWasDown = escDown
escState.uiWasOpen = uiOpen

if not IsValid(wheel.overlay) then
if escRising or RealTime() >= escState.suppressUntil then
hook.Remove("PreRender", ESC_HOOK_NAME)

return
end

if uiOpen then
gui.HideGameUI()
escState.uiWasOpen = false
end

return
end

if escRising or uiRising then
dismissByEscape(LocalPlayer())
end
end)
end

local function sendPoseRequest(poseID)
local now = CurTime()

if now - wheel.lastRequestAt < Gestures.REQUEST_COOLDOWN then return end

wheel.lastRequestAt = now
wheel.pendingUserConfirmUntil = now + TIMING.USER_CONFIRM_WINDOW
net.Start(Gestures.NET_REQUEST)
net.WriteUInt(poseID, Gestures.PoseBits)
net.SendToServer()
end

local function commitSelection()
if wheel.committed then return end

wheel.committed = true

local ply = LocalPlayer()
local activePose = Gestures.GetPose(ply)
local targetPose = nil

if wheel.selected == 0 then
if activePose ~= Gestures.NONE then
targetPose = Gestures.NONE
end
else
local chosen = Gestures.Order[wheel.selected]

if chosen == activePose then
targetPose = Gestures.NONE
else
targetPose = chosen
end
end

closeWheel(false)

if targetPose ~= nil then
sendPoseRequest(targetPose)
end
end

local function setSectorHoverTarget(index, target, now, reducedMotion)
local slot = wheel.hover[index]

if not slot or slot.to == target then return end

slot.from = slot.value
slot.to = target
slot.startedAt = now
slot.duration = reducedMotion and 0 or (target > 0.5 and TIMING.HOVER_IN or TIMING.HOVER_OUT)

if reducedMotion then
slot.value = target
end
end

local function updateWheelThink()
local ply = LocalPlayer()

if input.IsKeyDown(KEY_ESCAPE) or gui.IsGameUIVisible() then
dismissByEscape(ply)

return
end

if not IsValid(ply)
or not Gestures.CanHoldPose(ply)
or isConcurrentMenuOpen()
or (system and system.HasFocus and not system.HasFocus()) then
wheel.awaitingRelease = isReloadHeld(ply)
closeWheel(false)

return
end

local now = RealTime()
local holdDown = isReloadHeld(ply)

if wheel.openedWithHold and not holdDown then
commitSelection()

return
elseif not wheel.openedWithHold and holdDown then
wheel.openedWithHold = true
end

ensureCache()

local mx, my = gui.MousePos()
local dx = mx - cache.cx
local dy = my - cache.cy
local distSqr = dx * dx + dy * dy
local nextSel = 0

if distSqr > cache.deadRadiusSqr then
local angle = math.deg(math.atan2(dy, dx))
nextSel = (math.floor(((angle + 150) % 360) / 120) % 3) + 1
end

local reducedMotion = UI.Options and UI.Options.reducedMotion == true

if nextSel ~= wheel.selected then
if wheel.selected > 0 then
setSectorHoverTarget(wheel.selected, 0, now, reducedMotion)
end

if nextSel > 0 then
setSectorHoverTarget(nextSel, 1, now, reducedMotion)
end

if now - wheel.lastMoveSoundAt >= TIMING.MOVE_SOUND_THROTTLE then
surface.PlaySound(SOUNDS.MOVE)
wheel.lastMoveSoundAt = now
end

wheel.selected = nextSel
end

local activePose = Gestures.GetPose(ply)
local hubKey = wheel.selected * 8 + activePose

if hubKey ~= wheel.lastHubKey then
wheel.lastHubKey = hubKey
wheel.hubChangedAt = now
end

if reducedMotion then
wheel.openAlpha = 1
wheel.hubAlpha = 1
else
wheel.openAlpha = easeOutCubic((now - wheel.openedAt) / TIMING.OPEN_DURATION)
wheel.hubAlpha = math.Clamp((now - wheel.hubChangedAt) / TIMING.HUB_FADE, 0, 1)
end

for i = 1, 3 do
local slot = wheel.hover[i]

if slot.duration <= 0 then
slot.value = slot.to
else
local t = (now - slot.startedAt) / slot.duration
slot.value = slot.from + (slot.to - slot.from) * easeOutQuad(t)
end
end
end

local function paintWheel()
local ply = LocalPlayer()
drawWheelSurface(cache, wheel, Gestures.GetPose(ply), getTheme(ply))
end

function Gestures.OpenWheel()
if IsValid(wheel.overlay) then return end

syncReloadBind()

local ply = LocalPlayer()

if wheel.awaitingRelease then
if isReloadHeld(ply) then return end

wheel.awaitingRelease = false
end

if not Gestures.CanHoldPose(ply) then return end

if isConcurrentMenuOpen() then return end

if ParadoxMRP.Binds and not ParadoxMRP.Binds.CanTriggerShortcut() then return end

if vgui.CursorVisible() then return end

ensureCache()

local now = RealTime()
local reducedMotion = UI.Options and UI.Options.reducedMotion == true

hudState.hintDismissed = true
wheel.openedAt = now
wheel.hubChangedAt = now
wheel.openedWithHold = isReloadHeld(ply)
wheel.committed = false
wheel.selected = 0
wheel.lastHubKey = Gestures.GetPose(ply)
wheel.openAlpha = reducedMotion and 1 or 0
wheel.hubAlpha = 1

for i = 1, 3 do
local slot = wheel.hover[i]
slot.from, slot.to, slot.startedAt, slot.duration, slot.value = 0, 0, now, 0, 0
end

local overlay = ParadoxMRP.UI.CreateOverlay("ParadoxMRPGestures", paintWheel, true)
overlay:SetKeyboardInputEnabled(false)
wheel.overlay = overlay

bindEscapeWatcher()

overlay.Think = function(self)
if self ~= wheel.overlay then return end

updateWheelThink()
end

overlay.OnMousePressed = function(self, mouseCode)
if self ~= wheel.overlay then return end

if wheel.reloadCode and mouseCode == wheel.reloadCode then return end

if mouseCode == MOUSE_LEFT then
wheel.awaitingRelease = isReloadHeld(LocalPlayer())
commitSelection()
elseif mouseCode == MOUSE_RIGHT then
wheel.awaitingRelease = isReloadHeld(LocalPlayer())
closeWheel(false)
end
end

overlay.OnRemove = function(self)
if wheel.overlay == self then
wheel.overlay = nil
end

if RealTime() >= escState.suppressUntil then
hook.Remove("PreRender", ESC_HOOK_NAME)
end
end

input.SetCursorPos(cache.cx, cache.cy)
end

function Gestures.OnHandsDeploy()
hudState.wasHandsEquipped = true
hudState.hintShownAt = RealTime()
hudState.hintDismissed = false
end

function Gestures.OnHandsHolster()
hudState.wasHandsEquipped = false
hudState.hintShownAt = 0
hudState.hintDismissed = false
closeWheel(false)
end

function Gestures.OnLocalPoseSynced(poseID, previous)
if poseID == previous then return end

if CurTime() <= wheel.pendingUserConfirmUntil then
wheel.pendingUserConfirmUntil = 0
surface.PlaySound(SOUNDS.SELECT)
end

if poseID ~= Gestures.NONE and previous == Gestures.NONE then
hudState.badgeShownAt = RealTime()
end
end

function Gestures.OnLocalPoseDenied()
wheel.pendingUserConfirmUntil = 0
surface.PlaySound(SOUNDS.DENY)
end

hook.Add("PlayerButtonDown", "ParadoxMRP:GesturesWheelKey", function(actor, button)
if actor ~= LocalPlayer() or not IsFirstTimePredicted() then return end

if not Gestures.HasHandsEquipped(actor) then return end

syncReloadBind()

if not wheel.reloadCode or button ~= wheel.reloadCode then return end

Gestures.OpenWheel()
end)

hook.Add("PlayerButtonUp", "ParadoxMRP:GesturesWheelRelease", function(actor, button)
if actor ~= LocalPlayer() then return end

if wheel.reloadCode and button == wheel.reloadCode then
wheel.awaitingRelease = false
end
end)

local function getVoiceRight(ply, sw, S, fonts)
local voiceLabel = ParadoxMRP.VoiceModes and ParadoxMRP.VoiceModes.GetModeLabel(ply) or "Parler"
local voiceKey = ParadoxMRP.Binds and ParadoxMRP.Binds.GetKeyLabel("voice") or "H"
local scale = UI.Options and UI.Options.scale or 1

if voiceCache.label ~= voiceLabel or voiceCache.key ~= voiceKey or voiceCache.scale ~= scale then
voiceCache.label = voiceLabel
voiceCache.key = voiceKey
voiceCache.scale = scale
surface.SetFont(fonts.voice)
local textW = surface.GetTextSize(voiceLabel)
surface.SetFont(fonts.keycap)
local keyW = math.max(S(28), surface.GetTextSize(voiceKey) + S(12))
voiceCache.totalW = S(20) + S(8) + textW + S(10) + keyW
end

return math.floor((sw - voiceCache.totalW) * 0.5) + voiceCache.totalW
end

local function drawActiveBadge(activePose, theme, voiceRight)
local fonts = cache.fonts
local reducedMotion = UI.Options and UI.Options.reducedMotion == true
local elapsed = RealTime() - hudState.badgeShownAt
local alphaMul = reducedMotion and 1 or easeOutQuad(elapsed / TIMING.BADGE_FADE_IN)

if alphaMul <= 0.001 then return end

if cache.badgeX >= voiceRight + cache.voiceMargin then
local bgCol = setScratch(SCRATCH.bg, theme.surface, 232 * alphaMul)
local borderCol = setScratch(SCRATCH.border, theme.border, 140 * alphaMul)
local accentCol = setScratch(SCRATCH.accent, theme.accent, 255 * alphaMul)
local textCol = setScratch(SCRATCH.text, theme.text, 255 * alphaMul)

R.Rect(cache.badgeX, cache.badgeY, cache.badgeW, cache.badgeH, cache.badgeRadius, bgCol)
R.Outline(cache.badgeX, cache.badgeY, cache.badgeW, cache.badgeH, cache.badgeRadius, borderCol, 1)
R.Rect(
cache.badgeX, cache.badgeAccentY,
cache.badgeAccentW, cache.badgeAccentH, 0, accentCol
)

local icon = cache.badgeIcons[activePose]

if icon then
draw.NoTexture()
drawPolyBatch(icon.fg, theme.accent.r, theme.accent.g, theme.accent.b, math.floor(255 * alphaMul))

if icon.bg then
drawPolyBatch(icon.bg, theme.surface.r, theme.surface.g, theme.surface.b, math.floor(255 * alphaMul))
end
end

local label = cache.badgeLabels[activePose] or ""
draw.SimpleText(
label, fonts.sectorName, cache.badgeTextX, cache.badgeTextY,
textCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
)

drawKeycap(
cache.badgeKeyX, cache.badgeKeyY, cache.badgeKeyW, cache.badgeKeyH,
cache.badgeKeyRadius, cache.reloadLabel, fonts.keycap, theme, alphaMul
)

return
end

local compactW = cache.compactWidths[activePose] or 0
local compactLeft = cache.badgeRightX - compactW

if compactLeft < voiceRight + cache.voiceMargin then return end

local meta = Gestures.List[activePose]

drawKeycap(
compactLeft, cache.badgeKeyY, cache.badgeKeyW, cache.badgeKeyH,
cache.badgeKeyRadius, cache.reloadLabel, fonts.keycap, theme, alphaMul
)

local textCol = setScratch(SCRATCH.text, theme.text, 255 * alphaMul)
draw.SimpleText(
meta.short, fonts.sectorName, cache.badgeRightX, cache.badgeTextY,
textCol, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER
)
end

local function drawEquipHint(theme, voiceRight)
if hudState.hintDismissed or hudState.hintShownAt <= 0 then return end

local elapsed = RealTime() - hudState.hintShownAt
local reducedMotion = UI.Options and UI.Options.reducedMotion == true

if elapsed >= TIMING.HINT_HOLD + TIMING.HINT_FADE_OUT then return end

if reducedMotion and elapsed >= TIMING.HINT_HOLD then return end

if cache.hintKeyX < voiceRight + cache.voiceMargin then return end

local fade = 1

if elapsed > TIMING.HINT_HOLD then
fade = math.Clamp(1 - (elapsed - TIMING.HINT_HOLD) / TIMING.HINT_FADE_OUT, 0, 1)
end

if fade <= 0.001 then return end

local fonts = cache.fonts

drawKeycap(
cache.hintKeyX, cache.hintKeyY, cache.badgeKeyW, cache.badgeKeyH,
cache.badgeKeyRadius, cache.reloadLabel, fonts.keycap, theme, fade
)

local hintCol = setScratch(SCRATCH.text, theme.muted, 220 * fade)
draw.SimpleText(
"Postures", fonts.voice, cache.hintTextX, cache.hintCenterY,
hintCol, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
)
end

hook.Add("HUDPaint", "ParadoxMRP:GesturesHUD", function()
local ply = LocalPlayer()

if wheel.awaitingRelease and not isReloadHeld(ply) then
wheel.awaitingRelease = false
end

if IsValid(wheel.overlay) then return end

if not IsValid(ply) or not ply:Alive() or ply:InVehicle() then
hudState.wasHandsEquipped = false

return
end

if ParadoxMRP.HUD and ParadoxMRP.HUD.ShouldDraw and not ParadoxMRP.HUD.ShouldDraw() then
return
end

if not Gestures.HasHandsEquipped(ply) then
hudState.wasHandsEquipped = false

return
end

if not hudState.wasHandsEquipped then
Gestures.OnHandsDeploy()
end

ensureCache()

local theme = getTheme(ply)
local voiceRight = getVoiceRight(ply, cache.sw, UI.Scale, cache.fonts)
local activePose = Gestures.GetPose(ply)

if activePose ~= Gestures.NONE then
drawActiveBadge(activePose, theme, voiceRight)
else
drawEquipHint(theme, voiceRight)
end
end)

local function invalidateCache()
cache.sw = 0
cache.sh = 0
voiceCache.scale = nil
end

hook.Add("Paradox.UIScaleChanged", "ParadoxMRP:GesturesUIScale", invalidateCache, HOOK_LOW)

hook.Add("OnScreenSizeChanged", "ParadoxMRP:GesturesUIResize", function()
invalidateCache()

if IsValid(wheel.overlay) then
wheel.overlay:SetSize(ScrW(), ScrH())
end
end, HOOK_LOW)

hook.Add("ShutDown", "ParadoxMRP:GesturesUIShutdown", function()
closeWheel(false)
end)

hook.Add("OnReloaded", "ParadoxMRP:GesturesUIReload", function()
closeWheel(false)
invalidateCache()
end)

syncReloadBind()

