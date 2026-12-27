-- oink.industries
-- lua source: @militaryrp/gamemode/modules/hud/cl_thirdperson.lua

ParadoxMRP.ThirdPerson = ParadoxMRP.ThirdPerson or {}

local TP = ParadoxMRP.ThirdPerson
local UI = Paradox.UI

local DEFAULT_KEY = KEY_F1 or 92
local TOGGLE_DEBOUNCE = 0.25
local OVERLAY_PROBE_INTERVAL = 0.15
local OFFSET_BACK = 68
local OFFSET_RIGHT = 18
local OFFSET_UP = 6
local SMOOTH_SPEED = 14
local MAX_DT = 0.05
local ACTIVE_EPSILON = 0.001
local DRAW_LOCAL_THRESHOLD = 0.05
local ADS_THRESHOLD = 0.12
local WALL_PUSH = 2

local BLOCKING_OVERLAY_NAMES = {
"ParadoxMRPWardrobe",
"ParadoxMRPArmory",
"ParadoxMRPCarDealer",
"ParadoxMRPComputerOS",
"ParadoxMRPGarage",
}
local cachedOverlays = {}

local enabled = false
local frac = 0
local lastTime = 0
local nextToggleAt = 0
local nextOverlayProbeAt = 0

local hullMins = Vector(-6, -6, -6)
local hullMaxs = Vector(6, 6, 6)
local targetPos = Vector(0, 0, 0)
local outOrigin = Vector(0, 0, 0)
local traceRes = {}
local traceData = {
start = nil,
endpos = targetPos,
mins = hullMins,
maxs = hullMaxs,
mask = MASK_SOLID_BRUSHONLY,
filter = nil,
output = traceRes,
}
local viewOut = {
origin = outOrigin,
angles = nil,
fov = nil,
drawviewer = true,
}

function TP.IsEnabled()
return enabled
end

function TP.SetEnabled(state)
enabled = state == true
end

function TP.Toggle()
enabled = not enabled

return enabled
end

function TP.GetFraction()
return frac
end

local function getToggleKey()
local binds = ParadoxMRP.Binds

if binds and binds.GetKey then
return binds.GetKey("thirdperson")
end

return DEFAULT_KEY
end

local function isNamedPanelVisible(index, world)
local panel = cachedOverlays[index]

if IsValid(panel) then return panel:IsVisible() end

if not (IsValid(world) and world.Find) then return false end

local found = world:Find(BLOCKING_OVERLAY_NAMES[index])

if not IsValid(found) then return false end

cachedOverlays[index] = found

return found:IsVisible()
end

local function isBlockingOverlayOpen()
local charUI = ParadoxMRP.Characters and ParadoxMRP.Characters._cl

if charUI and IsValid(charUI.overlay) then return true end

local comp = ParadoxMRP.Computer

if comp and comp.IsOpen and comp.IsOpen() then return true end

local dealer = ParadoxMRP.CarDealer

if dealer and dealer.IsOpen and dealer.IsOpen() then return true end

local cursorUp = vgui and vgui.CursorVisible and vgui.CursorVisible()
local now = CurTime()
local canProbe = cursorUp and now >= nextOverlayProbeAt
local world = canProbe and vgui.GetWorldPanel and vgui.GetWorldPanel() or nil

if canProbe then
nextOverlayProbeAt = now + OVERLAY_PROBE_INTERVAL
end

for i = 1, #BLOCKING_OVERLAY_NAMES do
if isNamedPanelVisible(i, world) then return true end
end

return false
end

local function isWeaponAiming(wep)
if not IsValid(wep) then return false end

if wep.radioZoom then return true end

if isfunction(wep.GetIronSights) and wep:GetIronSights() then return true end

if isfunction(wep.GetIronSightsProgress) then
local progress = wep:GetIronSightsProgress()

if isnumber(progress) and progress > ADS_THRESHOLD then return true end
end

return false
end


local function evaluateState(ply)
if not IsValid(ply) or not ply:Alive() or not ply:GetChar() then
return false, true
end

if ply:InVehicle() then
return false, true
end

if ply.GetObserverMode and ply:GetObserverMode() ~= OBS_MODE_NONE then
return false, true
end

local medical = ParadoxMRP.Medical

if medical and medical.State and medical.State(ply) ~= medical.NORMAL then
return false, true
end

local wep = ply:GetActiveWeapon()

if IsValid(wep) and wep:GetClass() == "gmod_camera" then
return false, true
end

if isBlockingOverlayOpen() then
return false, true
end

if not enabled then
return false, false
end

if isWeaponAiming(wep) then
return false, false
end

return true, false
end

local function updateFraction(target, snap)
local now = SysTime()

if lastTime == 0 then lastTime = now end

local dt = math.Clamp(now - lastTime, 0, MAX_DT)
lastTime = now

if snap or (UI and UI.Options and UI.Options.reducedMotion) then
frac = target

return
end

if frac == target then return end

local alpha = 1 - math.exp(-SMOOTH_SPEED * dt)
frac = frac + (target - frac) * alpha

if math.abs(target - frac) <= ACTIVE_EPSILON then
frac = target
end
end

local function computeTargetPosition(origin, angles, weight, offset)
local pr = math.rad(angles.p or 0)
local yr = math.rad(angles.y or 0)
local rr = math.rad(angles.r or 0)
local sp, cp = math.sin(pr), math.cos(pr)
local sy, cy = math.sin(yr), math.cos(yr)
local sr, cr = math.sin(rr), math.cos(rr)

local fwdX, fwdY, fwdZ = cp * cy, cp * sy, -sp
local rightX = -sr * sp * cy + cr * sy
local rightY = -sr * sp * sy - cr * cy
local rightZ = -sr * cp
local upX = cr * sp * cy + sr * sy
local upY = cr * sp * sy - sr * cy
local upZ = cr * cp

local back = (offset and offset.back or OFFSET_BACK) * weight
local right = (offset and offset.right or OFFSET_RIGHT) * weight
local up = (offset and offset.up or OFFSET_UP) * weight

targetPos.x = origin.x - fwdX * back + rightX * right + upX * up
targetPos.y = origin.y - fwdY * back + rightY * right + upY * up
targetPos.z = origin.z - fwdZ * back + rightZ * right + upZ * up
end

hook.Add("CalcView", "ParadoxMRP:ThirdPersonView", function(ply, origin, angles, fov)
if ply ~= LocalPlayer() then return end

local want, snap = evaluateState(ply)
updateFraction(want and 1 or 0, snap)

if frac <= ACTIVE_EPSILON then return end


local parachute = ParadoxMRP.Parachute and ParadoxMRP.Parachute.Get(ply)

local offset, drag, roll, wider

if parachute then
angles = Angle(angles.p, angles.y + ParadoxMRP.Parachute.SteerYaw(parachute), angles.r)
offset, drag, roll, wider = ParadoxMRP.Parachute.ChaseCamera(ply, parachute, OFFSET_BACK, OFFSET_RIGHT, OFFSET_UP)
end

computeTargetPosition(origin, angles, frac, offset)

if offset then
targetPos:Add(drag * frac)
angles.r = angles.r + roll * frac
fov = fov + wider * frac
end

traceData.start = origin
traceData.filter = ply

local tr = util.TraceHull(traceData) or traceRes

if tr.StartSolid then
outOrigin.x = origin.x
outOrigin.y = origin.y
outOrigin.z = origin.z
elseif tr.Hit and tr.HitPos then
local hp = tr.HitPos
local hn = tr.HitNormal
outOrigin.x = hp.x + (hn and hn.x or 0) * WALL_PUSH
outOrigin.y = hp.y + (hn and hn.y or 0) * WALL_PUSH
outOrigin.z = hp.z + (hn and hn.z or 0) * WALL_PUSH
else
outOrigin.x = targetPos.x
outOrigin.y = targetPos.y
outOrigin.z = targetPos.z
end

viewOut.angles = angles
viewOut.fov = fov
viewOut.drawviewer = frac > DRAW_LOCAL_THRESHOLD

return viewOut
end)

hook.Add("ShouldDrawLocalPlayer", "ParadoxMRP:ThirdPersonDrawLocal", function()
if frac <= DRAW_LOCAL_THRESHOLD then return end



local ply = LocalPlayer()

if IsValid(ply) and ply:InVehicle() then
frac = 0

return
end

local charUI = ParadoxMRP.Characters and ParadoxMRP.Characters._cl

if charUI and IsValid(charUI.overlay) then return end

return true
end)

hook.Add("PlayerButtonDown", "ParadoxMRP:ThirdPersonToggle", function(_, button)
local key = getToggleKey()

if not isnumber(key) or key <= 0 or button ~= key or not IsFirstTimePredicted() then return end

local binds = ParadoxMRP.Binds

if binds and binds.CanTriggerShortcut then
if not binds.CanTriggerShortcut() then return end
else
if gui and gui.IsGameUIVisible and gui.IsGameUIVisible() then return end

if vgui and vgui.GetKeyboardFocus and IsValid(vgui.GetKeyboardFocus()) then return end
end

if vgui and vgui.CursorVisible and vgui.CursorVisible() then return end

local ply = LocalPlayer()

if not IsValid(ply) or not ply:Alive() or not ply:GetChar() then return end

local now = CurTime()

if now < nextToggleAt then return end

nextToggleAt = now + TOGGLE_DEBOUNCE
TP.Toggle()
end)

