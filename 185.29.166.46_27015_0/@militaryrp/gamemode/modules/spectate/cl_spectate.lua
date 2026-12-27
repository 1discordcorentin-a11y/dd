-- oink.industries
-- lua source: @militaryrp/gamemode/modules/spectate/cl_spectate.lua
local Spectate = ParadoxMRP.Spectate
local Action = Spectate.Action
local Mode = Spectate.Mode
local ActionBits = Spectate.ActionBits
local ModeBits = Spectate.ModeBits
local UI = Paradox.UI
local R = UI.Renderer
local MRPUI = ParadoxMRP.UI
local HUD = ParadoxMRP.HUD
local hud = HUD._cl
local fonts = hud.hudFonts
local S = UI.Scale
local camIgnoreZ = _G.cam.IgnoreZ

local NET_ESP = Spectate.NET_ESP or "ParadoxMRP:SpectateESP"
local ESPFlag = Spectate.ESPFlag or {
ALIVE = 1,
IN_CHAR = 2,
CLOAKED = 4,
DOWNED = 8,
}
local ESPFlagBits = Spectate.ESPFlagBits or 4
local ESPFaction = Spectate.ESPFaction or {
NONE = 0,
FRANCE = 1,
RUSSIE = 2,
}
local ESPFactionBits = Spectate.ESPFactionBits or 2

local CFG = {
PRE_RENDER_HOOK = "ParadoxMRP:SpectateInput",
HUD_HOOK = "ParadoxMRP:SpectateHUD",
CALC_VIEW_HOOK = "ParadoxMRP:SpectateCalcView",
DRAW_LOCAL_HOOK = "ParadoxMRP:SpectateDrawLocal",
DRAW_VM_HOOK = "ParadoxMRP:SpectateDrawVM",
PRE_PLAYER_DRAW_HOOK = "ParadoxMRP:SpectateHideTarget",
HUD_SHOULD_DRAW_HOOK = "ParadoxMRP:SpectateHUDFilter",
BIND_PRESS_HOOK = "ParadoxMRP:SpectateBindPress",
THINK_HOOK = "ParadoxMRP:SpectateThink",
AIM_LINES_HOOK = "ParadoxMRP:SpectateAimLines",
SHUTDOWN_HOOK = "ParadoxMRP:SpectateShutDown",
CVAR_DIST_NAME = "mrp_spectate_dist",
CVAR_DIST_CB = "ParadoxMRP:SpectateDist",

ESC_SUPPRESS_DURATION = 0.3,
OVERLAY_GRACE_DURATION = 0.12,
NET_MIN_GAP = 0.08,
ACTION_COOLDOWN = 0.18,
STOP_COOLDOWN = 0.25,
POS_SYNC_INTERVAL = 0.35,
POS_SYNC_DIST_SQR = 64 * 64,
MAX_WORLD_COORD = 16384,

DIST_MIN = 40,
DIST_MAX = 500,
DIST_DEFAULT = 110,
DIST_STEP = 20,
CHASE_WALL_PUSH = 10,
VEHICLE_PIVOT_Z = 24,
VEHICLE_RADIUS_MIN = 60,
VEHICLE_RADIUS_MAX = 260,
TELEPORT_EYE_OFFSET = 56,

ROAM_SPEED_BASE = 1000,
ROAM_SPEED_FAST = 2500,
ROAM_SPEED_SLOW = 300,
ROAM_DASH_DIST = 500,
AIM_TRACE_DIST = 8000,
AIM_CONE_DOT = 0.975,
DIR_EPSILON = 0.0001,

ESP_MODE_FULL = 1,
ESP_MODE_DOTS = 2,
ESP_MODE_OFF = 3,

AIM_LINE_OFF = 1,
AIM_LINE_ALL = 2,
AIM_LINE_TARGET = 3,
AIM_LINE_MAX_DIST = 6000,
AIM_LINE_RENDER_DIST_SQR = 8000 * 8000,
AIM_LINE_INEYE_OFFSET = 18,
AIM_LINE_INEYE_OFFSET_SQR = 18 * 18,
AIM_LINE_WIDTH_DEFAULT = 1.6,
AIM_LINE_WIDTH_TARGET = 2.2,
AIM_LINE_WIDTH_HIT = 2.6,
AIM_LINE_WIDTH_GHOST = 1,

MOVE_BINDS = {
["+forward"] = "forward",
["+back"] = "back",
["+moveleft"] = "left",
["+moveright"] = "right",
["+speed"] = "speed",
["+walk"] = "walk",
["+duck"] = "duck",
},

PASSTHROUGH_BINDS = {
["+showscores"] = true,
showscores = true,
messagemode = true,
messagemode2 = true,
["+voicerecord"] = true,
voicerecord = true,
toggleconsole = true,
cancelselect = true,
},

HIDDEN_HUD_ELEMENTS = {
CHudDamageIndicator = true,
CHudCrosshair = true,
},

ESP_HEAD_ALIVE_Z = 14,
ESP_HEAD_DOWN_Z = 28,
ESP_LERP_SPEED = 10,
ESP_SNAP_DIST_SQR = 400 * 400,
MAX_FRAME_DT = 0.1,
UNITS_PER_METER = 52.5,
CULL_PAD_X = 220,
CULL_PAD_TOP = 140,
CULL_PAD_BOTTOM = 60,
SCALE_PROBE_REF = 1000,
HP_CRIT_THRESHOLD = 0.3,
HP_WARN_THRESHOLD = 0.65,

CARD_W = 208,
CARD_H = 52,
PILL_W = 208,
PILL_H = 34,
SEP_TEXT = " · ",
NO_CHAR_LABEL = "Sans personnage",
FEEDBACK_HOOK = "ParadoxMRP:SpectateFeedback",
}


local showDetailsSqr = (30 * CFG.UNITS_PER_METER) ^ 2
local hideDetailsSqr = (34 * CFG.UNITS_PER_METER) ^ 2

CFG.ESP_MODE_LABELS = {
[CFG.ESP_MODE_FULL] = "Repères complets",
[CFG.ESP_MODE_DOTS] = "Repères en points",
[CFG.ESP_MODE_OFF] = "Repères masqués",
}

CFG.AIM_LINE_LABELS = {
[CFG.AIM_LINE_OFF] = "Visée masquée",
[CFG.AIM_LINE_ALL] = "Visée : tous",
[CFG.AIM_LINE_TARGET] = "Visée : cible",
}

local COL = {
factionFrance = Color(120, 194, 255),
factionRussie = HUD.Colors.ruSector,
factionNeutral = HUD.Colors.neutral,
critical = Color(228, 74, 74),
warning = HUD.Colors.warning,
healthy = HUD.Colors.success,
cloak = Color(196, 152, 245),
staff = Color(222, 197, 139),
cardBg = Color(16, 20, 25, 220),
clear = HUD.Colors.compassGradBot,
shade = HUD.Colors.compassGradTop,
textPrimary = HUD.Colors.text,
textSecondary = HUD.Colors.meta,
dotFrame = Color(6, 9, 12, 235),
crossShadow = HUD.Colors.shadow,

aimFrance = Color(120, 194, 255, 220),
aimFranceGhost = Color(120, 194, 255, 55),
aimRussie = Color(172, 220, 140, 220),
aimRussieGhost = Color(172, 220, 140, 55),
aimNeutral = Color(178, 186, 196, 200),
aimNeutralGhost = Color(178, 186, 196, 55),
aimTarget = Color(222, 197, 139, 240),
aimTargetGhost = Color(222, 197, 139, 55),
aimHit = Color(245, 72, 72, 255),
aimHitGhost = Color(245, 72, 72, 55),
}

local cvThirdPersonDist = CreateClientConVar(
CFG.CVAR_DIST_NAME,
tostring(CFG.DIST_DEFAULT),
true,
false,
"Distance caméra 3e personne en mode spectateur",
CFG.DIST_MIN,
CFG.DIST_MAX
)

local state = {
active = false,
mode = Mode.NONE,
hasTarget = false,
targetEntIndex = 0,
targetName = "",
}

local cam = {
roamPos = Vector(0, 0, 0),
lastSentRoamPos = Vector(0, 0, 0),
pendingRoamPos = Vector(0, 0, 0),
camOrigin = Vector(0, 0, 0),
camAngles = Angle(0, 0, 0),
pivotPos = Vector(0, 0, 0),
chaseEndPos = Vector(0, 0, 0),
aimEndPos = Vector(0, 0, 0),
losEndPos = Vector(0, 0, 0),
tpPos = Vector(0, 0, 0),
scratchPos = Vector(0, 0, 0),
chaseFilter = {},
chaseTraceOut = {},
aimTraceOut = {},
losTraceOut = {},
}

cam.viewOut = {
origin = cam.camOrigin,
angles = cam.camAngles,
fov = 90,
drawviewer = false,
}
cam.chaseTrace = {
start = cam.pivotPos,
endpos = cam.chaseEndPos,
mask = MASK_SOLID_BRUSHONLY,
filter = cam.chaseFilter,
output = cam.chaseTraceOut,
}
cam.aimTrace = {
start = cam.roamPos,
endpos = cam.aimEndPos,
mask = MASK_SHOT,
filter = nil,
output = cam.aimTraceOut,
}
cam.losTrace = {
start = cam.roamPos,
endpos = cam.losEndPos,
mask = MASK_SOLID_BRUSHONLY,
filter = nil,
output = cam.losTraceOut,
}

local aimRay = {
startPos = Vector(0, 0, 0),
endPos = Vector(0, 0, 0),
filter = {},
traceOut = {},
dotMins = Vector(-2, -2, -2),
dotMaxs = Vector(2, 2, 2),
dotHitMins = Vector(-3.5, -3.5, -3.5),
dotHitMaxs = Vector(3.5, 3.5, 3.5),
zeroAng = Angle(0, 0, 0),
}

aimRay.traceData = {
start = aimRay.startPos,
endpos = aimRay.endPos,
mask = MASK_SHOT,
filter = aimRay.filter,
output = aimRay.traceOut,
}

local rt = {
thirdPersonDist = math.Clamp(cvThirdPersonDist:GetFloat(), CFG.DIST_MIN, CFG.DIST_MAX),
roamInitialized = false,
hasPendingRoamPos = false,
hiddenTargetWeapon = nil,
keysDown = {
forward = false,
back = false,
left = false,
right = false,
speed = false,
walk = false,
duck = false,
},
keyCodes = {},
espByEnt = {},
drawList = {},
lastDrawCount = 0,
espSeenTick = 0,
espMode = CFG.ESP_MODE_FULL,
aimLineMode = CFG.AIM_LINE_OFF,
aimHintText = "",
aimHintW = 0,
layoutEpoch = 1,
lastScaleProbe = 0,
aimedEntIndex = 0,
bannerDirty = true,
feedbackUntil = 0,
preRenderAttached = false,
sessionHooksAttached = false,
escWasDown = false,
hWasDown = false,
vWasDown = false,
wasGameUIOpen = false,
wasBlockingOverlay = false,
escSuppressUntil = 0,
overlayGraceUntil = 0,
nextNetSendAt = 0,
nextActionAt = 0,
nextStopAt = 0,
nextPosSendAt = 0,
pendingStop = false,
}

cvars.RemoveChangeCallback(CFG.CVAR_DIST_NAME, CFG.CVAR_DIST_CB)
cvars.AddChangeCallback(CFG.CVAR_DIST_NAME, function(_, _, newVal)
local num = tonumber(newVal)

if num then
rt.thirdPersonDist = math.Clamp(num, CFG.DIST_MIN, CFG.DIST_MAX)
end
end, CFG.CVAR_DIST_CB)

function Spectate.IsActive(ply)
if ply ~= nil and ply ~= LocalPlayer() then return false end

return state.active
end

function Spectate.IsSpectatingTarget(ply)
return state.active and state.mode ~= Mode.ROAMING and state.hasTarget
and IsValid(ply) and ply:EntIndex() == state.targetEntIndex
end

local function clearKeysDown()
for k in pairs(rt.keysDown) do
rt.keysDown[k] = false
end

for k in pairs(rt.keyCodes) do
rt.keyCodes[k] = nil
end
end

local function clearAimedTarget()
rt.aimedEntIndex = 0
end

local function refreshBannerText()
if state.mode == Mode.ROAMING then
rt.titleText = "CAMÉRA LIBRE"
rt.primaryHint, rt.secondaryHint = "Observer", "Dash"
elseif state.mode == Mode.CHASE then
rt.titleText = "3ᵉ PERSONNE"
rt.primaryHint, rt.secondaryHint = "Caméra libre", "1ʳᵉ personne"
else
rt.titleText = "1ʳᵉ PERSONNE"
rt.primaryHint, rt.secondaryHint = "Caméra libre", "3ᵉ personne"
end

rt.hintText = CFG.ESP_MODE_LABELS[rt.espMode]
rt.aimHintText = CFG.AIM_LINE_LABELS[rt.aimLineMode]
rt.bannerDirty = true
end

local function clearESP()
for entIndex in pairs(rt.espByEnt) do
rt.espByEnt[entIndex] = nil
end

for i = 1, rt.lastDrawCount do
rt.drawList[i] = nil
end

rt.lastDrawCount = 0
end

local function onDuty()
local staff = ParadoxMRP.StaffMode
return staff and staff.IsLocalActive and staff.IsLocalActive()
end

function Spectate.ClearStaffMarkers()
if not state.active then clearESP() end
end

local function snapAllESPPositions()
for _, entry in pairs(rt.espByEnt) do
entry.smoothPos.x = entry.serverPos.x
entry.smoothPos.y = entry.serverPos.y
entry.smoothPos.z = entry.serverPos.z
end
end

local function isBlockingOverlayOpen()
if gui.IsConsoleVisible() then return true end
if vgui.CursorVisible() then return true end

local ply = LocalPlayer()

if IsValid(ply) and ply:IsTyping() then return true end

local focus = vgui.GetKeyboardFocus()

if IsValid(focus) then return true end

local sb = ParadoxMRP.Scoreboard and ParadoxMRP.Scoreboard._cl

if sb and IsValid(sb.rootOverlay) then return true end

local f4 = ParadoxMRP.F4 and ParadoxMRP.F4._cl

if f4 and IsValid(f4.overlay) then return true end

local ranks = ParadoxMRP.Ranks and ParadoxMRP.Ranks._cl

if ranks and IsValid(ranks.overlay) then return true end

local chars = ParadoxMRP.Characters and ParadoxMRP.Characters._cl

if chars and IsValid(chars.overlay) then return true end

local comp = ParadoxMRP.Computer

if comp and comp.IsOpen and comp.IsOpen() then return true end

local dealer = ParadoxMRP.CarDealer

if dealer and dealer.IsOpen and dealer.IsOpen() then return true end

return false
end

local function beginActionMessage(action, isStop)
local now = SysTime()

if now < rt.nextNetSendAt then return false end

if isStop then
if now < rt.nextStopAt then return false end

rt.nextStopAt = now + CFG.STOP_COOLDOWN
else
if now < rt.nextActionAt then return false end

rt.nextActionAt = now + CFG.ACTION_COOLDOWN
end

rt.nextNetSendAt = now + CFG.NET_MIN_GAP
rt.nextPosSendAt = math.max(rt.nextPosSendAt, now + CFG.POS_SYNC_INTERVAL * 0.5)
net.Start(Spectate.NET_ACTION)
net.WriteUInt(action, ActionBits)

return true
end

local function sendSimpleAction(action, bypassCooldown)
if not beginActionMessage(action, bypassCooldown) then return false end

net.SendToServer()

return true
end

local function sendFreeCamAction()
if not rt.roamInitialized then return false end
if not beginActionMessage(Action.FREE_CAM, false) then return false end

net.WriteBool(true)
net.WriteVector(cam.roamPos)
net.SendToServer()
cam.lastSentRoamPos.x = cam.roamPos.x
cam.lastSentRoamPos.y = cam.roamPos.y
cam.lastSentRoamPos.z = cam.roamPos.z

return true
end

local function sendSelectTargetAction(entIndex)
if not beginActionMessage(Action.SELECT_TARGET, false) then return false end

net.WriteUInt(entIndex, 16)
net.SendToServer()

return true
end

local function sendTeleportHereAction(ply)
if not rt.roamInitialized then return false end
if not beginActionMessage(Action.TELEPORT_HERE, false) then return false end

cam.tpPos.x = cam.roamPos.x
cam.tpPos.y = cam.roamPos.y
cam.tpPos.z = cam.roamPos.z - CFG.TELEPORT_EYE_OFFSET
net.WriteVector(cam.tpPos)
net.WriteBool(true)
net.WriteAngle(ply:EyeAngles())
net.SendToServer()

return true
end

local function requestStop()
if sendSimpleAction(Action.STOP, true) then
rt.pendingStop = false

return true
end

rt.pendingStop = true

return false
end

local function detachPreRender()
if not rt.preRenderAttached then return end

rt.preRenderAttached = false
hook.Remove("PreRender", CFG.PRE_RENDER_HOOK)
end

local function detachSessionHooks()
if not rt.sessionHooksAttached then return end

rt.sessionHooksAttached = false
hook.Remove("HUDPaint", CFG.HUD_HOOK)
hook.Remove("ChatText", CFG.FEEDBACK_HOOK)
rt.feedbackUntil = 0
hook.Remove("CalcView", CFG.CALC_VIEW_HOOK)
hook.Remove("ShouldDrawLocalPlayer", CFG.DRAW_LOCAL_HOOK)
hook.Remove("PreDrawViewModel", CFG.DRAW_VM_HOOK)
hook.Remove("PrePlayerDraw", CFG.PRE_PLAYER_DRAW_HOOK)
hook.Remove("HUDShouldDraw", CFG.HUD_SHOULD_DRAW_HOOK)
hook.Remove("PlayerBindPress", CFG.BIND_PRESS_HOOK)
hook.Remove("Think", CFG.THINK_HOOK)
hook.Remove("PostDrawTranslucentRenderables", CFG.AIM_LINES_HOOK)
end

local function restoreHiddenTargetWeapon()
local wep = rt.hiddenTargetWeapon

if not wep then return end

rt.hiddenTargetWeapon = nil

if not IsValid(wep) then return end

local owner = wep:GetOwner()
local cloak = ParadoxMRP.Cloak

if IsValid(owner) and cloak and isfunction(cloak.IsHidden) and cloak.IsHidden(owner) then
return
end

wep:SetNoDraw(false)
end

local function hideTargetWeaponLocally(target)
local wep = IsValid(target) and target:GetActiveWeapon() or nil

if not IsValid(wep) then
restoreHiddenTargetWeapon()

return
end

if rt.hiddenTargetWeapon == wep then
if not wep:GetNoDraw() then wep:SetNoDraw(true) end

return
end

restoreHiddenTargetWeapon()

if wep:GetNoDraw() then return end

wep:SetNoDraw(true)
rt.hiddenTargetWeapon = wep
end

local function detachAllHooks(forcePreRender)
restoreHiddenTargetWeapon()
detachSessionHooks()
clearKeysDown()
clearAimedTarget()
if forcePreRender or not onDuty() then clearESP() end
rt.roamInitialized = false
rt.hasPendingRoamPos = false
rt.pendingStop = false

if forcePreRender or SysTime() >= rt.escSuppressUntil then
detachPreRender()
end
end

local function extractValidDriver(ent, localPly)
if not IsValid(ent) or not isfunction(ent.GetDriver) then return nil end

local driver = ent:GetDriver()

if IsValid(driver) and driver:IsPlayer() and driver ~= localPly then
return driver
end

return nil
end

local function resolveVehicleOccupant(ent, localPly)
local direct = extractValidDriver(ent, localPly)

if direct then return direct end

local base = isfunction(ent.GetBase) and ent:GetBase() or nil
local root = IsValid(base) and base or ent
local rootDriver = root ~= ent and extractValidDriver(root, localPly) or nil

if rootDriver then return rootDriver end

local lvs = isfunction(root.lvsGetVehicle) and root:lvsGetVehicle() or root
local lvsDriver = lvs ~= root and extractValidDriver(lvs, localPly) or nil

if lvsDriver then return lvsDriver end

if not IsValid(lvs) or not isfunction(lvs.GetPassengerSeats) then return nil end

local seats = lvs:GetPassengerSeats()

if not istable(seats) then return nil end

for i = 1, #seats do
local passenger = extractValidDriver(seats[i], localPly)

if passenger then return passenger end
end

return nil
end

local function resolveEntryAimPoint(entIndex, entry)
local ent = Entity(entIndex)

if IsValid(ent) and ent:IsPlayer() and not ent:IsDormant() then
local eye = ent:EyePos()

return eye.x, eye.y, eye.z
end

local pos = entry.smoothPos

return pos.x, pos.y, pos.z
end

local function computeAimCandidate(entIndex, entry, aimX, aimY, aimZ)
local tx, ty, tz = resolveEntryAimPoint(entIndex, entry)
local dx = tx - cam.roamPos.x
local dy = ty - cam.roamPos.y
local dz = tz - cam.roamPos.z
local distSqr = dx * dx + dy * dy + dz * dz

if distSqr <= 1 then return nil end

local dot = (dx * aimX + dy * aimY + dz * aimZ) / math.sqrt(distSqr)

if dot < CFG.AIM_CONE_DOT then return nil end

return dot, tx, ty, tz
end

local function hasAimLineOfSight(tx, ty, tz)
cam.losEndPos.x = tx
cam.losEndPos.y = ty
cam.losEndPos.z = tz
util.TraceLine(cam.losTrace)

return not cam.losTraceOut.Hit
end

local function findAimedInCone(ply, aimX, aimY, aimZ)
local localEntIndex = ply:EntIndex()
local bestLOSIndex
local bestLOSDot = CFG.AIM_CONE_DOT
local bestAnyIndex
local bestAnyDot = CFG.AIM_CONE_DOT
cam.losTrace.filter = ply

for entIndex, entry in pairs(rt.espByEnt) do
local dot, tx, ty, tz

if entIndex ~= localEntIndex and entry.inChar then
dot, tx, ty, tz = computeAimCandidate(entIndex, entry, aimX, aimY, aimZ)
end

if dot and dot > bestAnyDot then
bestAnyDot = dot
bestAnyIndex = entIndex
end

if dot and dot > bestLOSDot and hasAimLineOfSight(tx, ty, tz) then
bestLOSDot = dot
bestLOSIndex = entIndex
end
end

return bestLOSIndex or bestAnyIndex
end

local function findAimedPlayer(ply)
if not IsValid(ply) then return nil end

local ang = ply:EyeAngles()
local pr = math.rad(ang.p)
local yr = math.rad(ang.y)
local cp = math.cos(pr)
local aimX = cp * math.cos(yr)
local aimY = cp * math.sin(yr)
local aimZ = -math.sin(pr)

cam.aimEndPos.x = cam.roamPos.x + aimX * CFG.AIM_TRACE_DIST
cam.aimEndPos.y = cam.roamPos.y + aimY * CFG.AIM_TRACE_DIST
cam.aimEndPos.z = cam.roamPos.z + aimZ * CFG.AIM_TRACE_DIST
cam.aimTrace.filter = ply
util.TraceLine(cam.aimTrace)

local hitEnt = cam.aimTraceOut.Entity

if IsValid(hitEnt) then
if hitEnt:IsPlayer() and hitEnt ~= ply and hitEnt:InChar() then
return hitEnt:EntIndex()
end

local occupant = resolveVehicleOccupant(hitEnt, ply)

if occupant and occupant:InChar() then
return occupant:EntIndex()
end
end

return findAimedInCone(ply, aimX, aimY, aimZ)
end

local function dashForward(ply)
if not rt.roamInitialized then return end

local ang = ply:EyeAngles()
local pr = math.rad(ang.p)
local yr = math.rad(ang.y)
local cp = math.cos(pr)
local fwdX = cp * math.cos(yr)
local fwdY = cp * math.sin(yr)
local fwdZ = -math.sin(pr)

cam.roamPos.x = math.Clamp(cam.roamPos.x + fwdX * CFG.ROAM_DASH_DIST, -CFG.MAX_WORLD_COORD, CFG.MAX_WORLD_COORD)
cam.roamPos.y = math.Clamp(cam.roamPos.y + fwdY * CFG.ROAM_DASH_DIST, -CFG.MAX_WORLD_COORD, CFG.MAX_WORLD_COORD)
cam.roamPos.z = math.Clamp(cam.roamPos.z + fwdZ * CFG.ROAM_DASH_DIST, -CFG.MAX_WORLD_COORD, CFG.MAX_WORLD_COORD)
end

local function adjustThirdPersonDist(delta)
rt.thirdPersonDist = math.Clamp(rt.thirdPersonDist + delta, CFG.DIST_MIN, CFG.DIST_MAX)
local rounded = math.floor(rt.thirdPersonDist + 0.5)

if isfunction(cvThirdPersonDist.SetInt) then
cvThirdPersonDist:SetInt(rounded)
else
RunConsoleCommand(CFG.CVAR_DIST_NAME, tostring(rounded))
end
end

local function handleAttackBind(ply)
if state.mode ~= Mode.ROAMING then
if sendFreeCamAction() then
cam.pendingRoamPos.x = cam.roamPos.x
cam.pendingRoamPos.y = cam.roamPos.y
cam.pendingRoamPos.z = cam.roamPos.z
rt.hasPendingRoamPos = true
end

return
end

local targetIndex = findAimedPlayer(ply)

if targetIndex then
sendSelectTargetAction(targetIndex)
end
end

local function handleAttack2Bind(ply)
if state.mode == Mode.ROAMING then
dashForward(ply)

return
end

sendSimpleAction(Action.CYCLE_MODE, false)
end

local function onPlayerBindPress(ply, bind, pressed, code)
if not state.active then return end
if isBlockingOverlayOpen() or gui.IsGameUIVisible() then return end

local lowBind = string.lower(bind)

if CFG.PASSTHROUGH_BINDS[lowBind] then return end

local moveKey = CFG.MOVE_BINDS[lowBind]

if moveKey then
rt.keysDown[moveKey] = pressed == true
rt.keyCodes[moveKey] = pressed and isnumber(code) and code > 0 and code or nil

return true
end

if lowBind == "+jump" then
if pressed then requestStop() end

return true
end

if lowBind == "+attack" then
if pressed then handleAttackBind(ply) end

return true
end

if lowBind == "+attack2" then
if pressed then handleAttack2Bind(ply) end

return true
end

if lowBind == "+reload" then
if pressed then sendTeleportHereAction(ply) end

return true
end

if lowBind == "invnext" or lowBind == "invprev" then
if pressed and state.mode == Mode.CHASE then
adjustThirdPersonDist(lowBind == "invnext" and CFG.DIST_STEP or -CFG.DIST_STEP)
end

return true
end

if lowBind == "+use" or lowBind == "noclip" or lowBind == "lastinv"
or string.match(lowBind, "^slot%d+$") then
return true
end
end

local function stepRoamMovement(ply, dt)
local forwardInput = (rt.keysDown.forward and 1 or 0) - (rt.keysDown.back and 1 or 0)
local rightInput = (rt.keysDown.right and 1 or 0) - (rt.keysDown.left and 1 or 0)

if forwardInput == 0 and rightInput == 0 then return end

local speed = CFG.ROAM_SPEED_BASE

if rt.keysDown.speed then
speed = CFG.ROAM_SPEED_FAST
elseif rt.keysDown.walk or rt.keysDown.duck then
speed = CFG.ROAM_SPEED_SLOW
end

local ang = ply:EyeAngles()
local pr = math.rad(ang.p)
local yr = math.rad(ang.y)
local cp = math.cos(pr)
local sp = math.sin(pr)
local cy = math.cos(yr)
local sy = math.sin(yr)

local dirX = cp * cy * forwardInput + sy * rightInput
local dirY = cp * sy * forwardInput - cy * rightInput
local dirZ = -sp * forwardInput
local len = math.sqrt(dirX * dirX + dirY * dirY + dirZ * dirZ)

if len <= CFG.DIR_EPSILON then return end

local step = speed * dt / len
cam.roamPos.x = math.Clamp(cam.roamPos.x + dirX * step, -CFG.MAX_WORLD_COORD, CFG.MAX_WORLD_COORD)
cam.roamPos.y = math.Clamp(cam.roamPos.y + dirY * step, -CFG.MAX_WORLD_COORD, CFG.MAX_WORLD_COORD)
cam.roamPos.z = math.Clamp(cam.roamPos.z + dirZ * step, -CFG.MAX_WORLD_COORD, CFG.MAX_WORLD_COORD)
end

local function onThink()
if not state.active then return end

if rt.pendingStop then
if sendSimpleAction(Action.STOP, true) then
rt.pendingStop = false
end

return
end

local ply = LocalPlayer()

if not IsValid(ply) then return end

if isBlockingOverlayOpen() or gui.IsGameUIVisible() then
clearKeysDown()
clearAimedTarget()

return
end

for key, code in pairs(rt.keyCodes) do
if code > 0 and not input.IsButtonDown(code) then
rt.keysDown[key] = false
rt.keyCodes[key] = nil
end
end

if state.mode ~= Mode.ROAMING then
if rt.aimedEntIndex ~= 0 then clearAimedTarget() end

return
end

local dt = math.Clamp(RealFrameTime(), 0, CFG.MAX_FRAME_DT)
stepRoamMovement(ply, dt)
rt.aimedEntIndex = findAimedPlayer(ply) or 0

local now = SysTime()

if now >= rt.nextPosSendAt and now >= rt.nextNetSendAt
and cam.roamPos:DistToSqr(cam.lastSentRoamPos) > CFG.POS_SYNC_DIST_SQR then
rt.nextPosSendAt = now + CFG.POS_SYNC_INTERVAL
rt.nextNetSendAt = now + CFG.NET_MIN_GAP
cam.lastSentRoamPos.x = cam.roamPos.x
cam.lastSentRoamPos.y = cam.roamPos.y
cam.lastSentRoamPos.z = cam.roamPos.z
net.Start(Spectate.NET_ACTION)
net.WriteUInt(Action.UPDATE_POS, ActionBits)
net.WriteVector(cam.roamPos)
net.SendToServer()
end
end

local function resolveChasePivot(ply, target, targetLive, origin)
if targetLive then
local veh = isfunction(target.lvsGetVehicle) and target:lvsGetVehicle() or nil

if not IsValid(veh) and target:InVehicle() then
veh = target:GetVehicle()
end

if IsValid(veh) then
local center = veh:WorldSpaceCenter()
cam.pivotPos.x = center.x
cam.pivotPos.y = center.y
cam.pivotPos.z = center.z + CFG.VEHICLE_PIVOT_Z
cam.chaseFilter[1] = ply
cam.chaseFilter[2] = target
cam.chaseFilter[3] = veh

return math.Clamp(veh:BoundingRadius(), CFG.VEHICLE_RADIUS_MIN, CFG.VEHICLE_RADIUS_MAX)
end

local eye = target:EyePos()
cam.pivotPos.x = eye.x
cam.pivotPos.y = eye.y
cam.pivotPos.z = eye.z
cam.chaseFilter[1] = ply
cam.chaseFilter[2] = target
cam.chaseFilter[3] = nil

return 0
end

local entry = rt.espByEnt[state.targetEntIndex]

if entry then
cam.pivotPos.x = entry.smoothPos.x
cam.pivotPos.y = entry.smoothPos.y
cam.pivotPos.z = entry.smoothPos.z - CFG.ESP_HEAD_ALIVE_Z
elseif rt.roamInitialized then
cam.pivotPos.x = cam.roamPos.x
cam.pivotPos.y = cam.roamPos.y
cam.pivotPos.z = cam.roamPos.z
else
cam.pivotPos.x = origin.x
cam.pivotPos.y = origin.y
cam.pivotPos.z = origin.z
end

cam.chaseFilter[1] = ply
cam.chaseFilter[2] = nil
cam.chaseFilter[3] = nil

return 0
end

local function applyInEyeView(target, targetLive, origin)
if targetLive then
hideTargetWeaponLocally(target)

local eye = target:EyePos()
local eyeAng = target:EyeAngles()
cam.camOrigin.x = eye.x
cam.camOrigin.y = eye.y
cam.camOrigin.z = eye.z
cam.camAngles.p = eyeAng.p
cam.camAngles.y = eyeAng.y
cam.camAngles.r = eyeAng.r
else
restoreHiddenTargetWeapon()

local entry = rt.espByEnt[state.targetEntIndex]

if entry then
cam.camOrigin.x = entry.smoothPos.x
cam.camOrigin.y = entry.smoothPos.y
cam.camOrigin.z = entry.smoothPos.z - CFG.ESP_HEAD_ALIVE_Z
elseif rt.roamInitialized then
cam.camOrigin.x = cam.roamPos.x
cam.camOrigin.y = cam.roamPos.y
cam.camOrigin.z = cam.roamPos.z
else
cam.camOrigin.x = origin.x
cam.camOrigin.y = origin.y
cam.camOrigin.z = origin.z
end
end

cam.roamPos.x = cam.camOrigin.x
cam.roamPos.y = cam.camOrigin.y
cam.roamPos.z = cam.camOrigin.z
rt.roamInitialized = true
end

local function onCalcView(ply, origin, angles, fov)
if not state.active or ply ~= LocalPlayer() then return end

cam.camAngles.p = angles.p
cam.camAngles.y = angles.y
cam.camAngles.r = angles.r
cam.viewOut.fov = fov
cam.viewOut.drawviewer = false

if state.mode == Mode.ROAMING then
restoreHiddenTargetWeapon()

if not rt.roamInitialized then
cam.roamPos.x = origin.x
cam.roamPos.y = origin.y
cam.roamPos.z = origin.z
rt.roamInitialized = true
end

cam.camOrigin.x = cam.roamPos.x
cam.camOrigin.y = cam.roamPos.y
cam.camOrigin.z = cam.roamPos.z

return cam.viewOut
end

local target = state.hasTarget and state.targetEntIndex > 0 and Entity(state.targetEntIndex) or nil
local targetLive = IsValid(target) and target:IsPlayer() and not target:IsDormant()

if state.mode == Mode.IN_EYE then
applyInEyeView(target, targetLive, origin)

return cam.viewOut
end

restoreHiddenTargetWeapon()

local vehOffset = resolveChasePivot(ply, target, targetLive, origin)
local effectiveDist = rt.thirdPersonDist + vehOffset

local pr = math.rad(angles.p)
local yr = math.rad(angles.y)
local cp = math.cos(pr)
local fwdX = cp * math.cos(yr)
local fwdY = cp * math.sin(yr)
local fwdZ = -math.sin(pr)

cam.chaseEndPos.x = cam.pivotPos.x - fwdX * effectiveDist
cam.chaseEndPos.y = cam.pivotPos.y - fwdY * effectiveDist
cam.chaseEndPos.z = cam.pivotPos.z - fwdZ * effectiveDist
util.TraceLine(cam.chaseTrace)

if cam.chaseTraceOut.Hit then
local hp = cam.chaseTraceOut.HitPos
local hn = cam.chaseTraceOut.HitNormal
cam.camOrigin.x = hp.x + hn.x * CFG.CHASE_WALL_PUSH
cam.camOrigin.y = hp.y + hn.y * CFG.CHASE_WALL_PUSH
cam.camOrigin.z = hp.z + hn.z * CFG.CHASE_WALL_PUSH
else
cam.camOrigin.x = cam.chaseEndPos.x
cam.camOrigin.y = cam.chaseEndPos.y
cam.camOrigin.z = cam.chaseEndPos.z
end

cam.roamPos.x = cam.camOrigin.x
cam.roamPos.y = cam.camOrigin.y
cam.roamPos.z = cam.camOrigin.z
rt.roamInitialized = true

return cam.viewOut
end

local function onShouldDrawLocalPlayer()
if state.active then return false end
end

local function onPreDrawViewModel()
if state.active then return true end
end

local function onPrePlayerDraw(ply)

if state.active and state.mode == Mode.IN_EYE and state.hasTarget
and ply:EntIndex() == state.targetEntIndex then
return true
end
end

local function onHUDShouldDraw(name)
if state.active and CFG.HIDDEN_HUD_ELEMENTS[name] then return false end
end

local function onPreRender()
local now = SysTime()
local escDown = input.IsKeyDown(KEY_ESCAPE)
local hDown = input.IsKeyDown(KEY_H)
local vDown = input.IsKeyDown(KEY_V)
local gameUIOpen = gui.IsGameUIVisible()

local escRising = escDown and not rt.escWasDown
local hRising = hDown and not rt.hWasDown
local vRising = vDown and not rt.vWasDown
local uiRising = gameUIOpen and not rt.wasGameUIOpen

rt.escWasDown = escDown
rt.hWasDown = hDown
rt.vWasDown = vDown
rt.wasGameUIOpen = gameUIOpen

if not state.active then
if escRising or now >= rt.escSuppressUntil then
detachPreRender()

return
end

if gameUIOpen then
gui.HideGameUI()
rt.wasGameUIOpen = false
end

return
end

if now < rt.escSuppressUntil then
if gameUIOpen then
gui.HideGameUI()
rt.wasGameUIOpen = false
end

return
end

local blocking = isBlockingOverlayOpen()

if blocking then
rt.wasBlockingOverlay = true

return
end

if rt.wasBlockingOverlay then
rt.wasBlockingOverlay = false
rt.overlayGraceUntil = now + CFG.OVERLAY_GRACE_DURATION

return
end

if now < rt.overlayGraceUntil then return end

if escRising or uiRising then
rt.escSuppressUntil = now + CFG.ESC_SUPPRESS_DURATION
gui.HideGameUI()
rt.wasGameUIOpen = false
requestStop()

return
end

if gameUIOpen then return end

if hRising then
local wasOff = rt.espMode == CFG.ESP_MODE_OFF
rt.espMode = rt.espMode % CFG.ESP_MODE_OFF + 1

if wasOff then
snapAllESPPositions()
end

refreshBannerText()
end

if vRising then
if state.hasTarget and state.mode ~= Mode.ROAMING then
rt.aimLineMode = rt.aimLineMode % CFG.AIM_LINE_TARGET + 1
elseif rt.aimLineMode == CFG.AIM_LINE_OFF then
rt.aimLineMode = CFG.AIM_LINE_ALL
else
rt.aimLineMode = CFG.AIM_LINE_OFF
end

refreshBannerText()
end
end

local function textWidth(text, font)
surface.SetFont(font)
return (surface.GetTextSize(text))
end

local function fitText(text, font, maxW)
local result = MRPUI.FitText(text, font, maxW)
return result, textWidth(result, font)
end

local function resolveAccentColor(entry)
if not entry.alive then return COL.critical end
if entry.downed then return COL.warning end
if entry.onDuty then return COL.staff end
if entry.cloaked then return COL.cloak end
if entry.factionCode == ESPFaction.FRANCE then return COL.factionFrance end
if entry.factionCode == ESPFaction.RUSSIE then return COL.factionRussie end

return COL.factionNeutral
end

local function resolveHealthColor(entry)
if entry.downed then return COL.warning end
if not entry.alive or entry.hpFrac <= CFG.HP_CRIT_THRESHOLD then return COL.critical end
if entry.hpFrac <= CFG.HP_WARN_THRESHOLD then return COL.warning end

return COL.healthy
end

local function updateEntryHealth(entry, hp, maxHp, alive)
local safeMax = math.max(1, maxHp)
local safeHp = alive and math.max(0, hp) or 0
local frac = alive and math.Clamp(safeHp / safeMax, 0, 1) or 0

if entry.hp == safeHp and entry.maxHp == safeMax
and entry.hpFrac == frac and entry.hpText ~= nil then
return
end

entry.hp = safeHp
entry.maxHp = safeMax
entry.hpFrac = frac
entry.hpText = safeMax == 100 and tostring(safeHp) or (safeHp .. "/" .. safeMax)
entry.layoutDirty = true
end

local function updateEntryText(entry, rpName, steamName, rankLabel, statusTag)
local displayRP = rpName ~= "" and rpName or CFG.NO_CHAR_LABEL
local changed = entry.displayRP ~= displayRP
or entry.steamName ~= steamName
or entry.rankLabel ~= rankLabel
or entry.statusTag ~= statusTag

if not changed then return end

entry.displayRP = displayRP
entry.steamName = steamName
entry.rankLabel = rankLabel
entry.statusTag = statusTag

entry.title = MRPUI.Upper(displayRP)

entry.layoutDirty = true
end

local function fitSubLine(entry, meta, width)

if entry.rankLabel == "" then return MRPUI.FitText(entry.steamName, meta, width) end

local role, roleW = fitText(entry.rankLabel, meta, width)
local room = width - roleW - textWidth(CFG.SEP_TEXT, meta)
if entry.steamName == "" or room < S(20) then return role end

return MRPUI.FitText(entry.steamName, meta, room) .. CFG.SEP_TEXT .. role
end

local function refreshEntryLayout(entry)
local meta = fonts.opMeta
local innerW = S(CFG.CARD_W) - S(10) * 2
local distW = textWidth(entry.distText, meta)
entry.distW = distW

entry.fitRP = MRPUI.FitText(entry.title, fonts.announceTag, innerW - S(8) - distW)
entry.aimName, entry.aimNameW = fitText(entry.title, fonts.sector, S(220) - distW)
entry.hpW = textWidth(entry.hpText, meta) + S(20)
local detailsW = innerW - entry.hpW - S(8)
entry.extraRow = entry.statusTag ~= nil or detailsW < textWidth(entry.rankLabel, meta) + S(52)
entry.subLine = fitSubLine(entry, meta, entry.extraRow and innerW or detailsW)
entry.fitStatus = entry.statusTag and MRPUI.FitText(entry.statusTag, meta, detailsW)

local dotW = S(CFG.PILL_W) - S(52) - distW
entry.fitDotRP, entry.fitDotRPW = fitText(entry.displayRP, fonts.announceTag, dotW)
entry.layoutDirty = false
entry.layoutEpoch = rt.layoutEpoch
end

local function updateEntryLive(entry, ent)
local livePos

if entry.alive and not entry.downed then
livePos = ent:EyePos()
cam.scratchPos.x = livePos.x
cam.scratchPos.y = livePos.y
cam.scratchPos.z = livePos.z + CFG.ESP_HEAD_ALIVE_Z
else
livePos = ent:GetPos()
cam.scratchPos.x = livePos.x
cam.scratchPos.y = livePos.y
cam.scratchPos.z = livePos.z + CFG.ESP_HEAD_DOWN_Z
end

entry.smoothPos.x = cam.scratchPos.x
entry.smoothPos.y = cam.scratchPos.y
entry.smoothPos.z = cam.scratchPos.z
entry.serverPos.x = cam.scratchPos.x
entry.serverPos.y = cam.scratchPos.y
entry.serverPos.z = cam.scratchPos.z

if not entry.alive then return end

local liveHp = math.floor(ent:Health())
local liveMax = math.floor(ent:GetMaxHealth())

if liveMax <= 0 then
liveMax = entry.maxHp
end

updateEntryHealth(entry, liveHp, liveMax, true)
end

local function stepEntryPosition(entry, lerpAlpha)
local ent = Entity(entry.entIndex)

if IsValid(ent) and ent:IsPlayer() and not ent:IsDormant() then
updateEntryLive(entry, ent)

return
end

local sPos = entry.smoothPos
local tPos = entry.serverPos
sPos.x = Lerp(lerpAlpha, sPos.x, tPos.x)
sPos.y = Lerp(lerpAlpha, sPos.y, tPos.y)
sPos.z = Lerp(lerpAlpha, sPos.z, tPos.z)
end

local function updateEntryDistance(entry, distSqr, metaFont)
local meters = math.floor(math.sqrt(distSqr) / CFG.UNITS_PER_METER + 0.5)

if entry.lastMeters == meters then return end

entry.lastMeters = meters
entry.distText = meters .. " m"
surface.SetFont(metaFont)
local newDistW = surface.GetTextSize(entry.distText)

if newDistW ~= entry.distW then
entry.distW = newDistW
entry.layoutDirty = true
end
end

local function projectEntry(entry, camPos, sw, sh, lerpAlpha)
stepEntryPosition(entry, lerpAlpha)

local screen = entry.smoothPos:ToScreen()

if not screen.visible then return false end

local sx = screen.x
local sy = screen.y

if sx < -CFG.CULL_PAD_X or sx > sw + CFG.CULL_PAD_X
or sy < -CFG.CULL_PAD_TOP or sy > sh + CFG.CULL_PAD_BOTTOM then
return false
end

local distSqr = camPos:DistToSqr(entry.smoothPos)
entry.nearby = distSqr <= (entry.nearby and hideDetailsSqr or showDetailsSqr)
entry.screenX = math.floor(sx + 0.5)
entry.screenY = math.floor(sy + 0.5)
entry.distSqr = distSqr

return true
end

local function sortFarToNear(a, b)
return a.distSqr > b.distSqr
end

local function collectVisibleEntries(localEntIndex, sw, sh, lerpAlpha)
local camPos = state.active and rt.roamInitialized and cam.camOrigin or EyePos()
local skipTarget = state.active and state.mode == Mode.IN_EYE and state.targetEntIndex or 0
local drawCount = 0

for entIndex, entry in pairs(rt.espByEnt) do
if entIndex ~= localEntIndex and entIndex ~= skipTarget
and projectEntry(entry, camPos, sw, sh, lerpAlpha) then
drawCount = drawCount + 1
rt.drawList[drawCount] = entry
end
end

for i = drawCount + 1, rt.lastDrawCount do
rt.drawList[i] = nil
end

rt.lastDrawCount = drawCount

return drawCount
end

local function drawHealth(entry, x, y, w, h)
if w < 1 then return end
local fillW = math.floor(w * entry.hpFrac + 0.5)

R.Rect(x, y, w, h, 0, COL.textSecondary)
if fillW > 0 then R.Rect(x, y, fillW, h, 0, resolveHealthColor(entry)) end
end

local pointer = {{}, {}, {}}
local function drawPointer(cx, tip, size, color)

local notch = tip - size + S(3)
pointer[1].x, pointer[1].y = cx - size, tip - size
pointer[2].x, pointer[2].y = cx, notch
pointer[3].x, pointer[3].y = cx, tip
surface.SetDrawColor(color)
surface.DrawPoly(pointer)
pointer[1].x, pointer[1].y = cx, notch
pointer[2].x, pointer[2].y = cx + size, tip - size
surface.DrawPoly(pointer)
end

local function drawEntryFull(entry)
local accent = resolveAccentColor(entry)
local w, h = S(CFG.CARD_W), S(CFG.CARD_H) + (entry.extraRow and S(18) or 0)
local x = math.floor(entry.screenX - w * 0.5)
local y = entry.screenY - h - S(12)
local left, right = x + S(10), x + w - S(10)
local meta = fonts.opMeta

R.Shadow(x, y, w, h, 0, HUD.Colors.notifShadow, S(6), 0, 0, S(1))
R.Rect(x, y, w, h, 0, COL.cardBg)
draw.NoTexture()
drawPointer(entry.screenX, entry.screenY + S(1), S(9), COL.dotFrame)
drawPointer(entry.screenX, entry.screenY - S(1), S(6), accent)

draw.SimpleText(entry.fitRP, fonts.announceTag, left, y + S(14), accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(entry.distText, meta, right, y + S(14), COL.textPrimary, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
draw.SimpleText(entry.subLine, meta, left, y + S(34), COL.textSecondary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

local rowY = y + h - S(18)
if entry.fitStatus then
draw.SimpleText(entry.fitStatus, meta, left, rowY, accent, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

if entry.extraRow and not entry.fitStatus then
drawHealth(entry, left, rowY - S(2), right - entry.hpW - left - S(8), S(3))
else
drawHealth(entry, x, y + h - S(3), w, S(3))
end
UI.Icon("heart", right - entry.hpW, rowY - S(8), S(16), resolveHealthColor(entry))
draw.SimpleText(entry.hpText, meta, right, rowY, COL.textPrimary, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function drawStrip(cx, y, w, h)
local left = math.floor(cx - w * 0.5)
local fade = S(42)
R.Gradient(left, y, fade, h, 0, COL.clear, COL.cardBg, false)
R.Rect(left + fade, y, w - fade * 2, h, 0, COL.cardBg)
R.Gradient(left + w - fade, y, fade, h, 0, COL.cardBg, COL.clear, false)
end

local function drawPoint(cx, cy, accent, outer, inner)
R.Rect(cx - outer, cy - outer, outer * 2, outer * 2, outer, COL.dotFrame)
R.Rect(cx - inner, cy - inner, inner * 2, inner * 2, inner, accent)
end


function Spectate.DrawAllyPoint(cx, cy)
drawPoint(cx, cy, COL.factionFrance, S(6), S(4))
end

local function drawEntryDot(entry)
local accent = resolveAccentColor(entry)
local cx, cy = entry.screenX, entry.screenY
local rowW = entry.fitDotRPW + S(12) + entry.distW
local x = math.floor(cx - rowW * 0.5)
local y = cy - S(14) - S(CFG.PILL_H)

drawStrip(cx, y, S(CFG.PILL_W), S(CFG.PILL_H))
draw.SimpleText(entry.fitDotRP, fonts.announceTag, x, y + S(17), COL.textPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
draw.SimpleText(entry.distText, fonts.opMeta, x + rowW, y + S(17), accent, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
drawHealth(entry, cx - S(50), cy - S(15), S(100), S(3))
drawPoint(cx, cy, accent, S(8), S(6))
end


function Spectate.DrawStaffPeer(entry, name, cx, cy, distanceSqr)
if not onDuty() or state.active then return end

local colors = HUD.Colors
if distanceSqr then
entry.nearby = distanceSqr <= (entry.nearby and hideDetailsSqr or showDetailsSqr)
end
if not entry.nearby then
drawPoint(cx, cy, colors.warning, S(6), S(4))
return
end

if entry.peerName ~= name or entry.peerScale ~= UI.Options.scale then
entry.peerName, entry.peerScale = name, UI.Options.scale
entry.peerLabel = MRPUI.FitText(name, fonts.opSpecialty, S(200))
entry.peerOffset = S(40) + hud.indicatorWidth("STAFF", "section")
entry.peerWidth = entry.peerOffset + hud.indicatorWidth(entry.peerLabel, "body")
end

local x = math.floor(cx - entry.peerWidth * 0.5)
local y = math.floor(cy - S(18))
hud.drawIconGlyphShadow("regiment", x, y - S(12), S(24), colors.warning)
hud.drawIndicatorText("STAFF", "section", x + S(32), y, colors.warning)
hud.drawIndicatorText(entry.peerLabel, "body", x + entry.peerOffset, y, colors.text)
end

local function drawESP(localEntIndex, sw, sh, mode)
local dt = math.Clamp(FrameTime(), 0, CFG.MAX_FRAME_DT)
local lerpAlpha = math.min(1, dt * CFG.ESP_LERP_SPEED)
local drawCount = collectVisibleEntries(localEntIndex, sw, sh, lerpAlpha)

if drawCount > 1 then table.sort(rt.drawList, sortFarToNear) end

local drawEntry = mode == CFG.ESP_MODE_FULL and drawEntryFull or drawEntryDot
for i = 1, drawCount do
local entry = rt.drawList[i]
if not state.active and entry.onDuty then
Spectate.DrawStaffPeer(entry, entry.steamName, entry.screenX, entry.screenY)
elseif entry.nearby then
updateEntryDistance(entry, entry.distSqr, fonts.opMeta)
if entry.layoutDirty or entry.layoutEpoch ~= rt.layoutEpoch then refreshEntryLayout(entry) end
drawEntry(entry)
else
drawPoint(entry.screenX, entry.screenY, resolveAccentColor(entry), S(6), S(4))
end
end
end

local function drawMouse(x, cy, button)
local y = cy - S(15)
R.Outline(x, y + 1, S(20), S(30), S(8), COL.crossShadow, S(2))
R.Outline(x, y, S(20), S(30), S(8), COL.textPrimary, math.max(1, S(1.5)))
if button == "wheel" then
R.Rect(x + S(8), y + S(4), S(4), S(9), S(2), COL.textPrimary)
R.Rect(x + 1, cy, S(20) - 2, 1, 0, COL.textPrimary)
else
R.Rect(x + S(button == "left" and 4 or 11), y + S(4), S(5), S(10), S(2), COL.textPrimary)
end
end

local function drawRoamCrosshair(sw, sh)
local cx = math.floor(sw * 0.5)
local cy = math.floor(sh * 0.5)
local aimedEntry = rt.aimedEntIndex > 0 and rt.espByEnt[rt.aimedEntIndex] or nil

local armLen = math.max(5, S(7))
local gap = math.max(3, S(4))
local thick = math.max(1, S(2))
local halfT = math.floor(thick * 0.5)
local col = COL.textPrimary

surface.SetDrawColor(COL.crossShadow.r, COL.crossShadow.g, COL.crossShadow.b, COL.crossShadow.a)
surface.DrawRect(cx - gap - armLen - 1, cy - halfT - 1, armLen + 2, thick + 2)
surface.DrawRect(cx + gap - 1, cy - halfT - 1, armLen + 2, thick + 2)
surface.DrawRect(cx - halfT - 1, cy - gap - armLen - 1, thick + 2, armLen + 2)
surface.DrawRect(cx - halfT - 1, cy + gap - 1, thick + 2, armLen + 2)

surface.SetDrawColor(col.r, col.g, col.b, col.a)
surface.DrawRect(cx - gap - armLen, cy - halfT, armLen, thick)
surface.DrawRect(cx + gap, cy - halfT, armLen, thick)
surface.DrawRect(cx - halfT, cy - gap - armLen, thick, armLen)
surface.DrawRect(cx - halfT, cy + gap, thick, armLen)

if not aimedEntry then return end

surface.DrawRect(cx - halfT, cy - halfT, thick, thick)


if rt.espMode ~= CFG.ESP_MODE_OFF then return end

local tx, ty, tz = resolveEntryAimPoint(rt.aimedEntIndex, aimedEntry)
local dx = tx - cam.roamPos.x
local dy = ty - cam.roamPos.y
local dz = tz - cam.roamPos.z
updateEntryDistance(aimedEntry, dx * dx + dy * dy + dz * dz, fonts.opMeta)

if aimedEntry.layoutDirty or aimedEntry.layoutEpoch ~= rt.layoutEpoch then refreshEntryLayout(aimedEntry) end

local rowW = S(56) + aimedEntry.aimNameW + aimedEntry.distW
local x = math.floor(cx - rowW * 0.5)
local y = cy + S(58)
drawStrip(cx, y - S(24), S(308), S(48))
drawMouse(x, y, "left")
draw.SimpleText(aimedEntry.aimName, fonts.sector, x + S(32), y, COL.textPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
R.Rect(x + S(44) + aimedEntry.aimNameW, y - S(10), 1, S(20), 0, COL.textSecondary)
draw.SimpleText(aimedEntry.distText, fonts.opMeta, x + rowW, y, COL.textSecondary, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function drawKey(x, y, w, label)
R.Shadow(x, y - S(15), w, S(30), 0, HUD.Colors.shadowSoft, S(7), 0, 0, S(2))
R.Rect(x, y - S(15), w, S(30), 0, HUD.Colors.keyBg)
R.Outline(x, y - S(15), w, S(30), 0, COL.textSecondary, 1)
draw.SimpleText(label, fonts.opMeta, x + w * 0.5, y, COL.textPrimary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

local function drawHint(x, y, text)
hud.drawShadowText(text, fonts.announceBody, x, y, COL.textPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function refreshBannerLayout(sw, margin)
local hint = fonts.announceBody
rt.bannerWidth = sw
rt.bannerDirty = false
rt.hintW = textWidth(rt.hintText, hint)
rt.aimHintW = textWidth(rt.aimHintText, hint)
rt.titleW = textWidth(rt.titleText, fonts.opName)
rt.primaryW = textWidth(rt.primaryHint, hint)
rt.secondaryW = textWidth(rt.secondaryHint, hint)
rt.zoomW = textWidth("Zoom", hint)
rt.quitW = textWidth("Quitter", hint)
rt.jumpKey = string.upper(input.LookupBinding("+jump") or "SPACE")
if rt.jumpKey == "SPACE" then rt.jumpKey = "ESPACE" end
rt.jumpW = math.max(S(80), textWidth(rt.jumpKey, fonts.opMeta) + S(20))
rt.reloadKey = string.upper(input.LookupBinding("+reload") or "R")
rt.reloadW = math.max(S(36), textWidth(rt.reloadKey, fonts.opMeta) + S(16))
rt.exitX = sw - margin - rt.jumpW - S(114) - rt.quitW
local rightHintW = math.max(rt.hintW, rt.aimHintW)
local targetW = sw - margin * 2 - rightHintW - rt.titleW - S(156)
rt.targetLabel = state.hasTarget and state.mode ~= Mode.ROAMING
and MRPUI.FitText(state.targetName, fonts.wepName, math.max(0, targetW)) or ""

local zoom = state.mode == Mode.CHASE
local controlsW = S(76) + rt.primaryW + rt.secondaryW + rt.reloadW + textWidth("Se téléporter", hint)
if zoom then controlsW = controlsW + S(32) + rt.zoomW end
local gap = math.floor((rt.exitX - margin - controlsW) / (zoom and 4 or 3))
rt.controlGap = math.Clamp(gap, S(12), S(42))
rt.wrapControls = gap < S(12)
end

local function drawBanner(sw, sh)
local margin = math.min(S(64), math.floor(sw / 30))
local top = math.min(S(60), math.floor(sh / 18))
if rt.bannerDirty or rt.bannerWidth ~= sw then refreshBannerLayout(sw, margin) end

local icon = state.mode == Mode.CHASE and "user" or "crosshair"
hud.drawIconGlyphShadow(icon, margin, top - S(12), S(24), COL.textPrimary)
local x = margin + S(38)
hud.drawShadowText(rt.titleText, fonts.opName, x, top, COL.textPrimary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

if rt.targetLabel ~= "" then
x = x + rt.titleW + S(14)
R.Rect(x, top - S(12), 1, S(25), 0, COL.textSecondary)
hud.drawShadowText(rt.targetLabel, fonts.wepName, x + S(14), top, COL.textSecondary, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

x = sw - margin - rt.hintW
drawKey(x - S(50), top, S(36), "H")
drawHint(x, top, rt.hintText)

local aimTop = top + S(40)
local aimX = sw - margin - rt.aimHintW
drawKey(aimX - S(50), aimTop, S(36), "V")
drawHint(aimX, aimTop, rt.aimHintText)

local bottom = sh - top
local y = rt.wrapControls and bottom - S(48) or bottom
local gap = rt.controlGap
drawMouse(margin, y, "left")
x = margin + S(32)
drawHint(x, y, rt.primaryHint)
x = x + rt.primaryW + gap
drawMouse(x, y, "right")
x = x + S(32)
drawHint(x, y, rt.secondaryHint)
x = x + rt.secondaryW + gap
if state.mode == Mode.CHASE then
drawMouse(x, y, "wheel")
x = x + S(32)
drawHint(x, y, "Zoom")
x = x + rt.zoomW + gap
end
drawKey(x, y, rt.reloadW, rt.reloadKey)
drawHint(x + rt.reloadW + S(12), y, "Se téléporter")

drawKey(rt.exitX, bottom, rt.jumpW, rt.jumpKey)
x = rt.exitX + rt.jumpW
hud.drawShadowText("/", fonts.opMeta, x + S(17), bottom, COL.textSecondary, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
drawKey(x + S(34), bottom, S(68), "ÉCHAP")
drawHint(x + S(114), bottom, "Quitter")

if rt.feedbackUntil > SysTime() then
y = y - S(112)
hud.drawIconGlyphShadow("warning", margin, y - S(12), S(24), COL.warning)
hud.drawShadowText(rt.feedback, fonts.wepName, margin + S(38), y, COL.warning, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end
end

local function onSpectateFeedback(index, _, text)
if not state.active or index ~= 0 or not isstring(text) or text:sub(1, 8) ~= "[Staff] " then return end
local message = text:sub(9)
if not message:find("^Impossible de vous téléporter") and not message:find("^Permission insuffisante pour vous téléporter")
and not message:find("^Impossible d'observer") then return end

rt.feedback = string.Trim(message)
rt.feedbackUntil = SysTime() + 4
end

local function updateLayoutScale()
local scaleProbe = S(CFG.SCALE_PROBE_REF)
if scaleProbe ~= rt.lastScaleProbe then
rt.lastScaleProbe = scaleProbe
rt.layoutEpoch = rt.layoutEpoch + 1
rt.bannerDirty = true
end
end

local function showStaffMarkers()
return not state.active and onDuty() and next(rt.espByEnt) ~= nil and not isBlockingOverlayOpen()
end

function Spectate.GetStaffMarkerPosition(target)
if not showStaffMarkers() then return end
local entry = rt.espByEnt[target:EntIndex()]
if entry then return entry.smoothPos end
end


function Spectate.DrawStaffMarkers(ply)
if not showStaffMarkers() then return false end
updateLayoutScale()
drawESP(ply:EntIndex(), ScrW(), ScrH(), CFG.ESP_MODE_FULL)
return true
end

local function onHUDPaint()
if not state.active then return end
local ply = LocalPlayer()
if not IsValid(ply) then return end
local wep = ply:GetActiveWeapon()
if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end

local sw, sh = ScrW(), ScrH()
updateLayoutScale()

local topH = math.min(S(208), math.floor(sh * 0.24))
local bottomH = math.min(S(325), math.floor(sh * 0.35))
R.Gradient(0, 0, sw, topH, 0, COL.shade, COL.clear, true)
R.Gradient(0, sh - bottomH, sw, bottomH, 0, COL.clear, COL.shade, true)

if rt.espMode ~= CFG.ESP_MODE_OFF then drawESP(ply:EntIndex(), sw, sh, rt.espMode) end
if state.mode == Mode.ROAMING and not isBlockingOverlayOpen() then drawRoamCrosshair(sw, sh) end
drawBanner(sw, sh)
end

local function resolveAimLineStyle(hittingPlayer, isLockedTarget, entry)
if hittingPlayer then
return COL.aimHit, COL.aimHitGhost, CFG.AIM_LINE_WIDTH_HIT, aimRay.dotHitMins, aimRay.dotHitMaxs
end

if isLockedTarget then
return COL.aimTarget, COL.aimTargetGhost, CFG.AIM_LINE_WIDTH_TARGET, aimRay.dotMins, aimRay.dotMaxs
end

local faction = entry and entry.factionCode or ESPFaction.NONE

if faction == ESPFaction.FRANCE then
return COL.aimFrance, COL.aimFranceGhost, CFG.AIM_LINE_WIDTH_DEFAULT, aimRay.dotMins, aimRay.dotMaxs
end

if faction == ESPFaction.RUSSIE then
return COL.aimRussie, COL.aimRussieGhost, CFG.AIM_LINE_WIDTH_DEFAULT, aimRay.dotMins, aimRay.dotMaxs
end

return COL.aimNeutral, COL.aimNeutralGhost, CFG.AIM_LINE_WIDTH_DEFAULT, aimRay.dotMins, aimRay.dotMaxs
end

local function populateAimFilter(target)
aimRay.filter[1] = target
local count = 1

if target:InVehicle() then
local seat = target:GetVehicle()

if IsValid(seat) then
count = count + 1
aimRay.filter[count] = seat
end

local lvsVeh = isfunction(target.lvsGetVehicle) and target:lvsGetVehicle() or nil

if IsValid(lvsVeh) and lvsVeh ~= seat then
count = count + 1
aimRay.filter[count] = lvsVeh
end
end

for i = count + 1, 3 do
aimRay.filter[i] = nil
end
end

local function drawPlayerAimLine(target, localPly, camPos)
if target == localPly or target:IsDormant() or not target:Alive() then return end

local entIndex = target:EntIndex()
local isLockedTarget = state.hasTarget and state.mode ~= Mode.ROAMING
and entIndex == state.targetEntIndex

if rt.aimLineMode == CFG.AIM_LINE_TARGET and not isLockedTarget then return end

local entry = rt.espByEnt[entIndex]

if not isLockedTarget and (target:GetNoDraw() or (entry and entry.cloaked)) then return end

local eyePos = target:EyePos()

if camPos:DistToSqr(eyePos) > CFG.AIM_LINE_RENDER_DIST_SQR then return end

local aimDir = target:GetAimVector()
local startPos = aimRay.startPos
local endPos = aimRay.endPos

startPos.x = eyePos.x
startPos.y = eyePos.y
startPos.z = eyePos.z
endPos.x = eyePos.x + aimDir.x * CFG.AIM_LINE_MAX_DIST
endPos.y = eyePos.y + aimDir.y * CFG.AIM_LINE_MAX_DIST
endPos.z = eyePos.z + aimDir.z * CFG.AIM_LINE_MAX_DIST

populateAimFilter(target)
util.TraceLine(aimRay.traceData)

local traceOut = aimRay.traceOut
local hitPos = traceOut.HitPos
local hitEnt = traceOut.Entity
local hittingPlayer = IsValid(hitEnt) and hitEnt:IsPlayer() and hitEnt ~= localPly
local mainCol, ghostCol, width, boxMins, boxMaxs = resolveAimLineStyle(
hittingPlayer, isLockedTarget, entry
)

local drawBeam = true

if state.mode == Mode.IN_EYE and isLockedTarget then
if startPos:DistToSqr(hitPos) <= CFG.AIM_LINE_INEYE_OFFSET_SQR then
drawBeam = false
else
startPos.x = eyePos.x + aimDir.x * CFG.AIM_LINE_INEYE_OFFSET
startPos.y = eyePos.y + aimDir.y * CFG.AIM_LINE_INEYE_OFFSET
startPos.z = eyePos.z + aimDir.z * CFG.AIM_LINE_INEYE_OFFSET
end
end

if drawBeam then
camIgnoreZ(true)
render.DrawBeam(startPos, hitPos, CFG.AIM_LINE_WIDTH_GHOST, 0, 1, ghostCol)
camIgnoreZ(false)

render.DrawBeam(startPos, hitPos, width, 0, 1, mainCol)
end

if traceOut.Hit then
render.DrawBox(hitPos, aimRay.zeroAng, boxMins, boxMaxs, mainCol)
end
end

local function onDrawAimLines(bDrawingDepth, bDrawingSkybox, bDraw3DSkybox)
if bDrawingDepth or bDrawingSkybox or bDraw3DSkybox then return end
if not state.active or rt.aimLineMode == CFG.AIM_LINE_OFF then return end

local localPly = LocalPlayer()

if not IsValid(localPly) then return end

local wep = localPly:GetActiveWeapon()

if IsValid(wep) and wep:GetClass() == "gmod_camera" then return end

local camPos = rt.roamInitialized and cam.camOrigin or EyePos()
render.SetColorMaterial()

for _, target in player.Iterator() do
drawPlayerAimLine(target, localPly, camPos)
end
end

local function attachHooks()
if not rt.preRenderAttached then
rt.escWasDown = input.IsKeyDown(KEY_ESCAPE)
rt.hWasDown = input.IsKeyDown(KEY_H)
rt.vWasDown = input.IsKeyDown(KEY_V)
rt.wasGameUIOpen = gui.IsGameUIVisible()
rt.wasBlockingOverlay = isBlockingOverlayOpen()
rt.overlayGraceUntil = 0
rt.preRenderAttached = true
hook.Add("PreRender", CFG.PRE_RENDER_HOOK, onPreRender)
end

if not rt.sessionHooksAttached then
rt.sessionHooksAttached = true
hook.Add("HUDPaint", CFG.HUD_HOOK, onHUDPaint)
hook.Add("ChatText", CFG.FEEDBACK_HOOK, onSpectateFeedback, HOOK_MONITOR_HIGH)
hook.Add("CalcView", CFG.CALC_VIEW_HOOK, onCalcView, HOOK_HIGH)
hook.Add("ShouldDrawLocalPlayer", CFG.DRAW_LOCAL_HOOK, onShouldDrawLocalPlayer, HOOK_HIGH)
hook.Add("PreDrawViewModel", CFG.DRAW_VM_HOOK, onPreDrawViewModel, HOOK_HIGH)
hook.Add("PrePlayerDraw", CFG.PRE_PLAYER_DRAW_HOOK, onPrePlayerDraw, HOOK_HIGH)
hook.Add("HUDShouldDraw", CFG.HUD_SHOULD_DRAW_HOOK, onHUDShouldDraw)
hook.Add("PlayerBindPress", CFG.BIND_PRESS_HOOK, onPlayerBindPress, HOOK_HIGH)
hook.Add("Think", CFG.THINK_HOOK, onThink)
hook.Add("PostDrawTranslucentRenderables", CFG.AIM_LINES_HOOK, onDrawAimLines)
end
end

local function resolveStatusTag(alive, downed, cloaked, staff)
if not alive then return "MORT" end
if downed then return "À TERRE" end
if staff then return "MODE STAFF" end
if cloaked then return "INVISIBLE" end

return nil
end

local function upsertESPEntry(entIndex, headPos, hp, maxHp, flags, factionCode, rpName, steamName, rankLabel)
local alive = bit.band(flags, ESPFlag.ALIVE) ~= 0
local inChar = bit.band(flags, ESPFlag.IN_CHAR) ~= 0
local cloaked = bit.band(flags, ESPFlag.CLOAKED) ~= 0
local downed = bit.band(flags, ESPFlag.DOWNED) ~= 0
local staff = ParadoxMRP.StaffMode
local inService = staff and staff.IsInRoster and staff.IsInRoster(Entity(entIndex))
local statusTag = resolveStatusTag(alive, downed, cloaked, inService)
local entry = rt.espByEnt[entIndex]

if not entry then
entry = {
entIndex = entIndex,
serverPos = headPos,
smoothPos = Vector(headPos.x, headPos.y, headPos.z),
seenTick = rt.espSeenTick,
lastMeters = -1,
distText = "0 m",
distW = 0,
fitRP = "",
fitDotRP = "",
fitDotRPW = 0,
layoutDirty = true,
layoutEpoch = 0,
}
rt.espByEnt[entIndex] = entry
else
entry.serverPos.x = headPos.x
entry.serverPos.y = headPos.y
entry.serverPos.z = headPos.z
entry.seenTick = rt.espSeenTick

if (state.active and rt.espMode == CFG.ESP_MODE_OFF) or entry.smoothPos:DistToSqr(entry.serverPos) > CFG.ESP_SNAP_DIST_SQR then
entry.smoothPos.x = headPos.x
entry.smoothPos.y = headPos.y
entry.smoothPos.z = headPos.z
end
end

entry.alive = alive
entry.inChar = inChar
entry.cloaked = cloaked
entry.onDuty = inService
entry.downed = downed
entry.factionCode = factionCode
updateEntryHealth(entry, hp, maxHp, alive)
updateEntryText(entry, rpName, steamName, rankLabel, statusTag)
end

net.Receive(NET_ESP, function()
if not state.active and not onDuty() then return end

local count = net.ReadUInt(8)
if count == 0 then
clearESP()
return
end
rt.espSeenTick = rt.espSeenTick + 1

for _ = 1, count do
local entIndex = net.ReadUInt(16)
local headPos = net.ReadVector()
local hp = net.ReadUInt(14)
local maxHp = net.ReadUInt(14)
local flags = net.ReadUInt(ESPFlagBits)
local factionCode = net.ReadUInt(ESPFactionBits)
local rpName = net.ReadString()
local steamName = net.ReadString()
local rankLabel = net.ReadString()

upsertESPEntry(entIndex, headPos, hp, maxHp, flags, factionCode, rpName, steamName, rankLabel)
end

for entIndex, entry in pairs(rt.espByEnt) do
if entry.seenTick ~= rt.espSeenTick then
rt.espByEnt[entIndex] = nil
end
end
end)

local function initRoamFromLocalPlayer()
local ply = LocalPlayer()

if not IsValid(ply) then return end

local eye = ply:EyePos()
cam.roamPos.x = eye.x
cam.roamPos.y = eye.y
cam.roamPos.z = eye.z
cam.lastSentRoamPos.x = eye.x
cam.lastSentRoamPos.y = eye.y
cam.lastSentRoamPos.z = eye.z
rt.roamInitialized = true
end

net.Receive(Spectate.NET_STATE, function()
local active = net.ReadBool()
local mode = net.ReadUInt(ModeBits)
local hasTarget = net.ReadBool()
local targetEntIndex = 0
local targetName = ""

if hasTarget then
targetEntIndex = net.ReadUInt(16)
targetName = net.ReadString()
end

local wasActive = state.active
local prevTarget = state.targetEntIndex
state.active = active
state.mode = mode
state.hasTarget = hasTarget
state.targetEntIndex = targetEntIndex
state.targetName = targetName

if not active then
refreshBannerText()
detachAllHooks(false)

return
end

if not wasActive then
rt.roamInitialized = false
rt.hasPendingRoamPos = false
clearKeysDown()
clearAimedTarget()
rt.nextPosSendAt = 0
end

if mode ~= Mode.IN_EYE or targetEntIndex ~= prevTarget then
restoreHiddenTargetWeapon()
end

if (mode == Mode.ROAMING or not hasTarget) and rt.aimLineMode == CFG.AIM_LINE_TARGET then
rt.aimLineMode = CFG.AIM_LINE_ALL
end

if mode == Mode.ROAMING then
if rt.hasPendingRoamPos then
cam.roamPos.x = cam.pendingRoamPos.x
cam.roamPos.y = cam.pendingRoamPos.y
cam.roamPos.z = cam.pendingRoamPos.z
cam.lastSentRoamPos.x = cam.pendingRoamPos.x
cam.lastSentRoamPos.y = cam.pendingRoamPos.y
cam.lastSentRoamPos.z = cam.pendingRoamPos.z
rt.roamInitialized = true
rt.hasPendingRoamPos = false
elseif not rt.roamInitialized then
initRoamFromLocalPlayer()
end
else
rt.hasPendingRoamPos = false
clearAimedTarget()
end

refreshBannerText()
attachHooks()
end)

hook.Add("ShutDown", CFG.SHUTDOWN_HOOK, function()
state.active = false
detachAllHooks(true)
end)

