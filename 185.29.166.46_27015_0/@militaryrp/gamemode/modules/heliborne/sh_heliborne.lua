-- oink.industries
-- lua source: @militaryrp/gamemode/modules/heliborne/sh_heliborne.lua



ParadoxMRP.Heliborne = ParadoxMRP.Heliborne or {}

local H = ParadoxMRP.Heliborne

H.LineClass = "mrp_heli_line"

H.Config = {

maxDeploySpeed = 260,
minHeight = 160,
ropeLength = 1470,
ropeSlack = 150,
ropeDropAccel = 620,
ropeRetractSpeed = 750,
rampDelay = 1.3,


ropeStart = 10,
ropeGap = 14,
handHeight = 62,
slideSpeed = 240,
fastSpeed = 400,
slideAccel = 420,
exitAccel = 95,
exitLength = 60,
brakeAccel = 900,
landingSpeed = 170,
spacing = 95,
warnSpeed = 330,
cutSpeed = 630,
cutDelay = 1.2,
smoke = true,
smokeCooldown = 45,


drag = 0.35,
maxSwing = 0.72,
}

local C = H.Config



local caracal = {
bracket = "models/prm/e.mdl",
ropes = {Vector(-8, 60, 100), Vector(-20, -60, 100)},
brackets = {{Vector(-8, 40, 103), 90}, {Vector(-20, -40, 103), -90}},
}
local mi17 = {
bracket = "models/prm/f.mdl",
ropes = {Vector(-206, 20, 88), Vector(-206, -20, 88)},
brackets = {{Vector(-168, 20, 91), 180}, {Vector(-168, -20, 91), 180}},
ramp = true,
}

H.Vehicles = {
marnal_mrp_lvs_helicopter_caracal_unarmed = caracal,
marnal_mrp_lvs_helicopter_caracal_armed = caracal,
marnal_mrp_sw_mi17md = mi17,
marnal_mrp_sw_mi17md_armed = mi17,
}


local DT_LINE, DT_YAW, DT_ALONG, DT_SPEED = 27, 25, 26, 27

function H.Spec(vehicle)
return IsValid(vehicle) and H.Vehicles[vehicle:GetClass()] or nil
end

function H.Line(ply)
local line = ply:GetDTEntity(DT_LINE)

return IsValid(line) and line.mrpHeliLine and line or nil
end

function H.Along(ply) return ply:GetDTFloat(DT_ALONG) end
function H.Speed(ply) return ply:GetDTFloat(DT_SPEED) end
function H.BodyYaw(ply) return ply:GetDTFloat(DT_YAW) end

function H.SetRide(ply, line, along, yaw)
ply:SetDTEntity(DT_LINE, line or NULL)
ply:SetDTFloat(DT_ALONG, along or 0)
ply:SetDTFloat(DT_SPEED, 0)
ply:SetDTFloat(DT_YAW, yaw or 0)
end

function H.IsDown(ply)
local medical = ParadoxMRP.Medical

return medical ~= nil and medical.IsDown(ply)
end


function H.Landed(vehicle)
return vehicle:HitGround() and vehicle:GetVelocity():LengthSqr() < 2500
end

local function approach(value, target, amount)
return value < target and math.min(value + amount, target) or math.max(value - amount, target)
end



function H.StepPendulum(px, py, pz, vx, vy, vz, ax, ay, az, length, gravity, dt)
local slow = math.exp(-C.drag * dt)
vx, vy, vz = vx * slow, vy * slow, vz * slow - gravity * dt

local nx, ny, nz = px + vx * dt, py + vy * dt, pz + vz * dt
local dx, dy, dz = nx - ax, ny - ay, nz - az
local distance = math.sqrt(dx * dx + dy * dy + dz * dz)

if distance > length and distance > 0.001 then
local scale = length / distance
dx, dy, dz = dx * scale, dy * scale, dz * scale
distance = length
end


local flat = math.sqrt(dx * dx + dy * dy)
local limit = math.max(distance * C.maxSwing, 0.01)

if flat > limit or dz > 0 then
local scale = flat > 0.001 and math.min(1, limit / flat) or 0
dx, dy = dx * scale, dy * scale
dz = -math.sqrt(math.max(distance * distance - dx * dx - dy * dy, 0))
end

nx, ny, nz = ax + dx, ay + dy, az + dz

return nx, ny, nz, (nx - px) / dt, (ny - py) / dt, (nz - pz) / dt
end


function H.StepSlide(speed, fast, brake, ground, dt, leaving)
local wish = brake and 0 or fast and C.fastSpeed or C.slideSpeed

if ground and not fast and not brake then
wish = math.min(wish, math.max(C.landingSpeed, ground * 2.4))
end

return approach(speed, wish, (wish < speed and C.brakeAccel or leaving and C.exitAccel or C.slideAccel) * dt)
end


function H.RidePosition(anchor, tip, along, yaw)
local angle = math.rad(yaw)
local fx, fy = math.cos(angle), math.sin(angle)
local direction = tip - anchor
local reach = direction:Length()

if reach > 0.01 then direction:Mul(math.min(along, reach) / reach) end

local held = anchor + direction

return Vector(held.x - fx * C.ropeGap, held.y - fy * C.ropeGap, held.z - C.handHeight), held
end

local ignoredVehicle
local function solidForRider(ent)
if ent:IsPlayer() or ent:IsWeapon() or ent.mrpHeliLine or ent:IsRagdoll() then return false end
if ent == ignoredVehicle or ent:GetParent() == ignoredVehicle or ent:GetOwner() == ignoredVehicle then return false end
if not IsValid(ignoredVehicle) or ent == ignoredVehicle.rampCollider then return false end

return not (isfunction(ent.GetBase) and ent:GetBase() == ignoredVehicle)
end

local result = {}
local trace = {mask = MASK_PLAYERSOLID, output = result, filter = solidForRider}
local groundTrace = {mask = MASK_PLAYERSOLID, output = result, filter = solidForRider}
local GROUND_REACH = Vector(0, 0, 220)


local function sweep(ply, vehicle, from, to)
ignoredVehicle = vehicle
trace.mins, trace.maxs = ply:GetHull()
trace.start, trace.endpos = from, to
util.TraceHull(trace)

if result.StartSolid or not result.Hit then return to end
if result.HitNormal.z > 0.65 then return result.HitPos, true end

local stop, normal = result.HitPos, result.HitNormal
local rest = to - stop
rest:Sub(normal * rest:Dot(normal))
trace.start, trace.endpos = stop, stop + rest
util.TraceHull(trace)

return result.HitPos, result.Hit and result.HitNormal.z > 0.65
end

local function groundBelow(vehicle, position)
ignoredVehicle = vehicle
groundTrace.start, groundTrace.endpos = position, position - GROUND_REACH
util.TraceLine(groundTrace)

return result.Hit and result.Fraction * GROUND_REACH.z or nil
end

local function roomBelow(ply, line, along)
local limit = C.ropeLength

for _, other in player.Iterator() do
if other ~= ply and other:GetDTEntity(DT_LINE) == line then
local ahead = H.Along(other)

if ahead > along then limit = math.min(limit, ahead - C.spacing) end
end
end

return limit
end

function H.Release(ply)
H.SetRide(ply)

if SERVER then H.OnReleased(ply) end
end

local function rideRope(ply, mv, line, vehicle, anchor, tip, dt)
local along, speed = H.Along(ply), H.Speed(ply)
local from = mv:GetOrigin()
local ground = groundBelow(vehicle, from)
speed = H.StepSlide(speed, mv:KeyDown(IN_FORWARD), mv:KeyDown(IN_JUMP) or mv:KeyDown(IN_BACK), ground, dt,
along < C.exitLength)

local limit = math.min(roomBelow(ply, line, along), anchor:Distance(tip))
local nextAlong = math.min(along + speed * dt, limit)


if nextAlong <= along then nextAlong, speed = along, 0 end

ply:SetDTFloat(DT_ALONG, nextAlong)
ply:SetDTFloat(DT_SPEED, speed)

return nextAlong
end

hook.Add("Move", "ParadoxMRP:Heliborne", function(ply, mv)
local line = H.Line(ply)

if not line then return end

local vehicle = line:GetVehicle()

if not ply:Alive() or ply:InVehicle() or ply:GetMoveType() ~= MOVETYPE_WALK
or line:GetCutAt() > 0 or not IsValid(vehicle) then
H.Release(ply)

return
end

local dt = FrameTime()
local anchor, tip = line:GetAnchor(), line:GetPos()
local yaw, eye = H.BodyYaw(ply), mv:GetMoveAngles().y


yaw = math.NormalizeAngle(math.ApproachAngle(yaw, eye, 140 * dt))
ply:SetDTFloat(DT_YAW, yaw)

local along = rideRope(ply, mv, line, vehicle, anchor, tip, dt)
local from = mv:GetOrigin()
local target = H.RidePosition(anchor, tip, along, yaw)
local position, landed = sweep(ply, vehicle, from, target)
local velocity = (position - from) / math.max(dt, 0.001)


if velocity:LengthSqr() > 640000 then velocity = vehicle:GetVelocity() end

mv:SetOrigin(position)
mv:SetVelocity(velocity)
ply:SetGroundEntity(NULL)

if landed and along > C.ropeStart + 60 or position:DistToSqr(target) > 14400 then H.Release(ply) end

return true
end, HOOK_HIGH)

local HANG_KEYS = bit.bor(IN_FORWARD, IN_BACK, IN_JUMP, IN_USE)

hook.Add("StartCommand", "ParadoxMRP:Heliborne", function(ply, cmd)
if not H.Line(ply) then return end

cmd:SetButtons(bit.band(cmd:GetButtons(), HANG_KEYS))
cmd:SetImpulse(0)
end)


hook.Add("SetupMove", "ParadoxMRP:Heliborne", function(ply)
if H.Line(ply) then return true end
end, HOOK_HIGH)

hook.Add("PlayerSwitchWeapon", "ParadoxMRP:Heliborne", function(ply, _, new)
if H.Line(ply) and IsValid(new) and new:GetClass() ~= "mrp_hands" then return true end
end)


hook.Add("CalcMainActivity", "ParadoxMRP:Heliborne", function(ply)
if not H.Line(ply) then return end

local sequence = ply:LookupSequence("idle_all_01")

if sequence >= 0 then return ACT_MP_STAND_IDLE, sequence end
end, HOOK_HIGH)


local function icon(x, y, width, height, color)
surface.SetDrawColor(color)

local cx, top, size = x + width * 0.5, y + height * 0.14, height * 0.72
surface.DrawRect(cx - size * 0.45, top, size * 0.9, size * 0.07)

for side = -1, 1, 2 do
surface.DrawRect(cx + side * size * 0.28 - size * 0.025, top, size * 0.05, size)
end

surface.DrawRect(cx + size * 0.12, top + size * 0.34, size * 0.13, size * 0.13)
surface.DrawRect(cx + size * 0.08, top + size * 0.5, size * 0.15, size * 0.3)
end

function H.AddWeapons(vehicle)
if not H.Spec(vehicle) then return end

vehicle:AddWeapon({
Icon = true,
Ammo = -1,
Delay = 0.4,
HeatRateUp = 0,
HeatRateDown = 0,
UseableByAI = false,
StartAttack = function()
if SERVER then H.PilotCommand(vehicle) end
end,
})

if not CLIENT then return end

local slot = #vehicle.WEAPONS[1]

vehicle.DrawWeaponIcon = function(_, pod, id, x, y, width, height, _, color)
if pod == 1 and id == slot then icon(x, y, width, height, color) end
end
end

hook.Add("ParadoxMRP:HelicopterWeapons", "ParadoxMRP:Heliborne", H.AddWeapons)


for _, model in ipairs({caracal.bracket, mi17.bracket}) do
util.PrecacheModel(model)
end

