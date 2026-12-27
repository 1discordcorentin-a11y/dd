-- oink.industries
-- lua source: @militaryrp/gamemode/modules/parachute/sh_parachute.lua



ParadoxMRP.Parachute = ParadoxMRP.Parachute or {}

local P = ParadoxMRP.Parachute

P.Class = "mrp_parachute"
P.NONE, P.FREEFALL, P.CANOPY = 0, 1, 2


P.Jobs = {
parachutiste2rep = true,
tireurprecision2rep = true,
mitrailleur2rep = true,
specialiste2rep = true,
parachutiste137aero = true,
tireurprecision137aero = true,
mitrailleur137aero = true,
specialiste137aero = true,
marnalgign = true,
operateur1rpima = true,
operateurspetnaz = true,
}

P.Config = {


testMode = false,



freeSkins = true,


visual = "marnal",


groundTime = 30,
repackTime = 7,
repackDistance = 150,
repackAim = 0.5,
repackMaxSpeed = 15,


freefallSpeed = 700,
freefallHeight = 1200,
openSpeed = 200,
openHeight = 600,


terminalSpeed = 2300,
diveSpeed = 3200,
flatSpeed = 1950,
diveRate = 1.7,
diveBoost = 0.8,
freefallDrift = 420,
freefallAccel = 260,
freefallTurn = 60,
freefallTurnAccel = 150,


pullTime = 0.38,
stretchTime = 0.8,
inflateTime = 1.7,
grabTime = 1.12,
lowerTime = 1.3,
openTime = 2.9,

recoilTime = 0.55,
recoilSpeed = 190,
recoilAccel = 900,
surgeAccel = 240,

openRoom = 900,
openRoomSpeed = 1.9,
openPaceMax = 3,


descentSpeed = 200,
fastDescentSpeed = 300,
brakeDescentSpeed = 220,
flareLift = 130,
turnDescent = 70,

hardOpenForce = 5,
hardOpenSpeed = 400,
cruiseSpeed = 235,
fullSpeed = 300,
brakeSpeed = 80,
canopyAccel = 110,
turnRate = 84,
turnAccel = 130,
steerAccel = 300,
}

local C = P.Config
local TRACE_MASK = MASK_PLAYERSOLID_BRUSHONLY
local traceResult = {}
local traceData = {mask = TRACE_MASK, output = traceResult}
local DOWN = Vector(0, 0, 0)
local LANDING_PUNCH = Angle(5, 0, 1.5)
local HEIGHT_RANGE = 8000
local GRAVITY = GetConVar("sv_gravity")

P.Visuals = {
marnal = {
canopy = "models/prm/a.mdl",
canopyArms = "models/prm/b.mdl",
freefallArms = "models/prm/b.mdl",
pack = "models/prm/d.mdl",
fallSequence = "fall",
pullSequence = "pull",
animated = true,
scale = 1,
yaw = 0,
height = 56,
base = 0,
landTime = 3.5,
handsLandTime = 1.15,
},
workshop = {
canopy = "models/ventrische/wvr_parachute.mdl",
canopyArms = "models/ventrische/vr_parachute.mdl",
freefallArms = "models/ventowie/w_skydiving.mdl",
fallSequence = "skydive",
pullSequence = "pullchute",
scale = 2.2,
yaw = -90,
height = 52,
handsLandTime = 0,
base = 13.8,
},
}


if SERVER then
hook.Add("InitPostEntity", "ParadoxMRP:ParachuteModels", function()
local visual = P.Visuals[C.visual]

for _, key in ipairs({"canopy", "canopyArms", "freefallArms", "pack"}) do
local path = visual[key]

if path and file.Exists(path, "GAME") then util.PrecacheModel(path) end
end
end)
end


function P.Visual()
local visual = P.Visuals[C.visual]

return util.IsValidModel(visual.canopy) and visual or nil
end


function P.IsGroundEntity(ent)
local root = ent

while IsValid(root:GetParent()) do
root = root:GetParent()
end

return not (root:IsPlayer() or root:IsNPC() or root:IsNextBot() or root:IsWeapon() or root:IsRagdoll() or root:IsVehicle()
or root.LVS or root.IsSimfphyscar or root.IsGlideVehicle)
end

function P.CanUse(job)
return C.testMode or P.Jobs[job] == true
end

local function clamp(value, low, high)
return math.min(math.max(value, low), high)
end

local function approach(value, target, amount)
return value < target and math.min(value + amount, target) or math.max(value - amount, target)
end


local function approach2D(x, y, wishX, wishY, amount)
local dx, dy = wishX - x, wishY - y
local distance = math.sqrt(dx * dx + dy * dy)

if distance <= amount then return wishX, wishY end

return x + dx / distance * amount, y + dy / distance * amount
end


function P.StepDive(dive, forward, dt)
return approach(dive, forward, C.diveRate * dt)
end


function P.StepKeyTurn(keyTurn, side, rate, accel, dt)
return approach(keyTurn, -side * rate, accel * dt)
end


function P.StepFreefall(x, y, z, yaw, forward, side, dive, gravity, dt)
local terminal = C.terminalSpeed + (dive > 0 and C.diveSpeed - C.terminalSpeed or C.terminalSpeed - C.flatSpeed) * dive
local drag = gravity / (terminal * terminal)
local drift = C.freefallDrift * (1 - 0.3 * math.max(dive, 0))
local speed = math.sqrt(x * x + y * y)
local slow = math.max(0, 1 - drag * speed * dt)
x, y = x * slow, y * slow

local wishX, wishY = 0, 0

if forward ~= 0 or side ~= 0 then

local angle = math.rad(yaw) - math.atan2(side, forward)
drift = forward < 0 and side == 0 and drift * 0.35 or drift
wishX, wishY = math.cos(angle) * drift, math.sin(angle) * drift
end

x, y = approach2D(x, y, wishX, wishY, C.freefallAccel * dt)

z = z + (-gravity + (z < 0 and drag * z * z or 0)) * (1 + C.diveBoost * math.abs(dive)) * dt

return x, y, z
end


function P.OpenPace(speed, height)
if not height then return 1 end

return clamp((C.openRoom + C.openRoomSpeed * speed) / math.max(height, 1), 1, C.openPaceMax)
end



function P.StepCanopy(x, y, z, heading, turn, yaw, forward, keyTurn, open, pace, gravity, dt, height)

if open < C.stretchTime then
x, y, z = P.StepFreefall(x, y, z, heading, 0, 0, 0, gravity, dt)

return x, y, z, heading, turn
end

local inflated = clamp((open - C.stretchTime) / C.inflateTime, 0, 1)
inflated = inflated * inflated * (3 - 2 * inflated)

local difference = (yaw - heading + 180) % 360 - 180
local wishTurn = clamp(keyTurn + difference * 1.6, -C.turnRate, C.turnRate) * inflated
turn = approach(turn, wishTurn, C.steerAccel * dt)
heading = (heading + turn * dt + 180) % 360 - 180

local speed = forward > 0 and C.fullSpeed or forward < 0 and C.brakeSpeed or C.cruiseSpeed
local current = math.sqrt(x * x + y * y)


if current > C.fullSpeed then
local slow = math.max(C.fullSpeed / current, math.exp(-1.5 * inflated * dt))
x, y = x * slow, y * slow
end


local swing = math.rad(turn * dt)
local cos, sin = math.cos(swing), math.sin(swing)
x, y = x * cos - y * sin, x * sin + y * cos

local angle = math.rad(heading)
local accel = (open < C.openTime and C.surgeAccel or C.canopyAccel) * inflated

if open < C.stretchTime + C.recoilTime then speed, accel = -C.recoilSpeed, C.recoilAccel * pace end

x, y = approach2D(x, y, math.cos(angle) * speed, math.sin(angle) * speed, accel * dt)

local bank = turn / C.turnRate
local descent = C.descentSpeed + C.turnDescent * bank * bank

if forward > 0 then
descent = C.fastDescentSpeed + C.turnDescent * bank * bank
elseif forward < 0 then
local momentum = clamp((current - C.brakeSpeed) / (C.cruiseSpeed - C.brakeSpeed), 0, 1)
descent = C.brakeDescentSpeed - C.flareLift * momentum
end

descent = -descent

if z > descent then
z = math.max(descent, z + (descent - z) * (1 - math.exp(-2.5 * dt)) - (inflated < 1 and gravity * dt or 0))
else
local slowed = z + (descent - z) * (1 - math.exp(-(0.8 + 2 * inflated) * pace * dt))

if height and z < -C.hardOpenSpeed then
local needed = (z * z - descent * descent) / (2 * math.max(height, 1))
slowed = math.max(slowed, math.min(z + math.min(needed, C.hardOpenForce * gravity) * dt, descent))
end

z = slowed
end

return x, y, z, heading, turn
end

function P.Get(ply)
local wep = ply:GetWeapon(P.Class)

return IsValid(wep) and wep.GetChuteState and wep or nil
end

function P.State(ply)
local wep = P.Get(ply)

return wep and wep:GetChuteState() or P.NONE, wep
end


function P.OpenProgress(wep)
return (CurTime() - wep:GetChuteStateAt()) * wep:GetOpenPace()
end

local function heightBelow(ply, origin)
DOWN:SetUnpacked(origin.x, origin.y, origin.z - HEIGHT_RANGE)
traceData.start, traceData.endpos, traceData.filter = origin, DOWN, ply
util.TraceLine(traceData)

return traceResult.Hit and traceResult.Fraction * HEIGHT_RANGE or nil
end

local function clearBelow(ply, origin, height)
DOWN:SetUnpacked(origin.x, origin.y, origin.z - height)
traceData.start, traceData.endpos, traceData.filter = origin, DOWN, ply
util.TraceLine(traceData)

return not traceResult.Hit
end

local function setState(ply, wep, state, now)
local old = wep:GetChuteState()
wep:SetChuteState(state)
wep:SetChuteStateAt(now)

if SERVER then P.StateChanged(ply, wep, old, state) end
end

local function canFly(ply)
return ply:Alive() and not ply:InVehicle() and ply:GetMoveType() == MOVETYPE_WALK
and not ply:OnGround() and ply:WaterLevel() < 2
end

local function isConscious(ply)
local medical = ParadoxMRP.Medical

return not medical or medical.State(ply) == medical.NORMAL
end

local function sign(value)
return value > 0 and 1 or value < 0 and -1 or 0
end

hook.Add("SetupMove", "ParadoxMRP:Parachute", function(ply, mv)
local wep = P.Get(ply)

if not wep then return end

local state = wep:GetChuteState()

if not canFly(ply) then
if state ~= P.NONE then

if state == P.CANOPY and ply:OnGround() and IsFirstTimePredicted() then ply:ViewPunch(LANDING_PUNCH) end

setState(ply, wep, P.NONE, CurTime())
wep:SetSteer(0)
end

return
end

local velocity = mv:GetVelocity()
local conscious = isConscious(ply)
local now = CurTime()

if state ~= P.CANOPY and conscious and velocity.z < -C.openSpeed and mv:KeyPressed(IN_JUMP)
and clearBelow(ply, mv:GetOrigin(), C.openHeight) then
if wep:GetPacked() then
local wasFalling = state == P.FREEFALL
wep:SetPacked(false)


if not wasFalling then wep:SetSteer(0) end

wep:SetHeading(not wasFalling and velocity:Length2DSqr() > 10000 and velocity:Angle().y or mv:GetAngles().y + wep:GetSteer())
wep:SetTurnRate(0)
wep:SetKeyTurn(0)
wep:SetOpenPace(P.OpenPace(-velocity.z, heightBelow(ply, mv:GetOrigin())))
setState(ply, wep, P.CANOPY, now)
state = P.CANOPY
elseif SERVER then
P.NotifyEmpty(ply)
end
elseif state == P.NONE and wep:GetPacked() and velocity.z < -C.freefallSpeed
and clearBelow(ply, mv:GetOrigin(), C.freefallHeight) then
wep:SetDive(0)
wep:SetSteer(0)
wep:SetKeyTurn(0)
setState(ply, wep, P.FREEFALL, now)
state = P.FREEFALL
end

if state == P.NONE then return end

local dt = FrameTime()

if dt <= 0 then return end

local gravityScale = ply:GetGravity()
local gravity = GRAVITY:GetFloat() * (gravityScale ~= 0 and gravityScale or 1)
local forward = conscious and sign(mv:GetForwardSpeed()) or 0
local side = conscious and sign(mv:GetSideSpeed()) or 0

local falling = state == P.FREEFALL
local steering = falling or P.OpenProgress(wep) > C.stretchTime + C.inflateTime * 0.5
local keyTurn = P.StepKeyTurn(wep:GetKeyTurn(), steering and side or 0, falling and C.freefallTurn or C.turnRate,
falling and C.freefallTurnAccel or C.turnAccel, dt)
local steer = math.NormalizeAngle(wep:GetSteer() + keyTurn * dt)
wep:SetKeyTurn(keyTurn)
wep:SetSteer(steer)

local yaw = mv:GetAngles().y + steer
local x, y, z = velocity.x, velocity.y, velocity.z

if state == P.CANOPY then
local heading, turn = wep:GetHeading(), wep:GetTurnRate()

if not conscious then yaw = heading end

x, y, z, heading, turn = P.StepCanopy(x, y, z, heading, turn, yaw, forward, keyTurn, P.OpenProgress(wep),
wep:GetOpenPace(), gravity, dt, z < -C.hardOpenSpeed and heightBelow(ply, mv:GetOrigin()) or nil)
wep:SetHeading(heading)
wep:SetTurnRate(turn)
else
local dive = P.StepDive(wep:GetDive(), forward, dt)
wep:SetDive(dive)
x, y, z = P.StepFreefall(x, y, z, yaw, forward, side, dive, gravity, dt)
end


velocity:SetUnpacked(x, y, z + gravity * dt)
mv:SetVelocity(velocity)
mv:SetForwardSpeed(0)
mv:SetSideSpeed(0)
end)


hook.Add("PlayerSwitchWeapon", "ParadoxMRP:Parachute", function(ply, _, nextWeapon)
if P.State(ply) == P.NONE or not isConscious(ply) then return end
if IsValid(nextWeapon) and nextWeapon:GetClass() == P.Class then return end

return true
end)

hook.Add("CalcMainActivity", "ParadoxMRP:Parachute", function(ply)
if ply:OnGround() or P.State(ply) == P.NONE or not isConscious(ply) then return end


return ACT_MP_STAND_IDLE, ply:LookupSequence("idle_all_01")
end)

