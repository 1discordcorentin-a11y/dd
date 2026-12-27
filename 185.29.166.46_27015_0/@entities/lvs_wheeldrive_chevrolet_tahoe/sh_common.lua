-- oink.industries
-- lua source: @entities/lvs_wheeldrive_chevrolet_tahoe/sh_common.lua

LVS_TAHOE = {}

local TAHOE = LVS_TAHOE
if SERVER then AddCSLuaFile("tahoe/wheel_trace.lua") end
local InstallTireTrace = include("tahoe/wheel_trace.lua")

TAHOE.SoundPath = "codeecho/tahoe/"
local soundPath = TAHOE.SoundPath
TAHOE.EngineSounds = {
{
sound = soundPath .. "engine_idle.wav", sound_int = soundPath .. "engine_idle_int.wav",
Volume = 0.52, Pitch = 96, PitchMul = 12, SoundLevel = 75,
SoundType = LVS.SOUNDTYPE_IDLE_ONLY, UseDoppler = false,
},
{
sound = soundPath .. "engine_drive.wav", sound_int = soundPath .. "engine_drive_int.wav",
Volume = 0.7, Pitch = 56, PitchMul = 65, SoundLevel = 78,
},
{
sound = "common/null.wav", sound_int = soundPath .. "cabin.wav",
Volume = 0.09, Pitch = 100, PitchMul = 1, SoundLevel = 63,
SoundType = LVS.SOUNDTYPE_ALL, UseDoppler = false,
},
}
ENT.FlyBySound = soundPath .. "flyby.wav"
ENT.TransShiftSound = "common/null.wav"
ENT.AllowTurbo = false
ENT.AllowSuperCharger = false

ENT.WheelPhysicsMass = 82
ENT.WheelTickInterval = 0.085
ENT.WheelSideForce = 580
ENT.WheelDownForce = 260
ENT.ForceAngleMultiplier = 2.6
ENT.PhysicsDampingSpeed = 2800
ENT.PhysicsDampingReverse = true
ENT.FastSteerActiveVelocity = 615
ENT.FastSteerAngleClamp = 4.1

if CLIENT then
function ENT:StartWindSounds()
self:StopWindSounds()
end

function ENT:DoTireSound()
end

function ENT:OnChangeGear()
self:SuppressViewPunch(self.TransShiftSpeed)
end

function ENT:OnEngineStallBroken()
end

function ENT:OnEngineActiveChanged(active)
local clip = active and "engine_start.wav" or "engine_stop.wav"
if self.TahoeEngineTransition then self:StopSound(self.TahoeEngineTransition) end
self.TahoeEngineTransition = soundPath .. clip
self:EmitSound(self.TahoeEngineTransition, 73, 100, LVS.EngineVolume)
end

function ENT:OnFlyBy()
self:StopFlyBy()
self.flybysnd = CreateSound(self, self.FlyBySound)
self.flybysnd:SetSoundLevel(86)
self.flybysnd:PlayEx(0.65 * LVS.EngineVolume, 100)
end
end

TAHOE.Wheels = {
{
Name = "fl",
Pos = Vector(72.692737, 40.010208, 20.166262),
},
{
Name = "fr",
Pos = Vector(72.692742, -40.010797, 20.166262),
},
{
Name = "rl",
Pos = Vector(-64.364601, 40.010206, 20.166262),
},
{
Name = "rr",
Pos = Vector(-64.364601, -40.010797, 20.166262),
},
}

TAHOE.WheelRadius = 19.533903
TAHOE.WheelWidth = 12.0614
TAHOE.WheelModelAngle = Angle(0, 0, 0)

TAHOE.SeatAngle = Angle(0, -90, 0)
TAHOE.Seats = {
Driver = Vector(0.073, 20.476, 30.6),
FrontPassenger = Vector(10.3, -20.476, 35.1),
MiddleLeft = Vector(-34.7, 20.7, 35.1),
MiddleCenter = Vector(-34.7, 0, 35.1),
MiddleRight = Vector(-34.7, -20.7, 35.1),
RearLeft = Vector(-78.2, 18.3, 41.1),
RearCenter = Vector(-78.2, 0, 41.1),
RearRight = Vector(-78.2, -18.3, 41.1),
Gunner = Vector(-46.5, 0, 44.6),
}

TAHOE.EnginePos = Vector(75.597, 0, 62.079)
TAHOE.FuelTankPos = Vector(-88, 0, 24)

TAHOE.Lights = {
{
Trigger = "main",
Sprites = {
[1] = { pos = Vector(104.12, 37.37, 44.65), colorR = 255, colorG = 245, colorB = 220, width = 34, height = 34 },
[2] = { pos = Vector(104.12, -37.37, 44.65), colorR = 255, colorG = 245, colorB = 220, width = 34, height = 34 },
},
ProjectedTextures = {
[1] = { pos = Vector(104.12, 37.37, 44.65), ang = Angle(0, 0, 0), colorR = 255, colorG = 245, colorB = 220, brightness = 3.5, farz = 2800, fov = 55, shadows = true },
[2] = { pos = Vector(104.12, -37.37, 44.65), ang = Angle(0, 0, 0), colorR = 255, colorG = 245, colorB = 220, brightness = 3.5, farz = 2800, fov = 55, shadows = true },
},
},
{
Trigger = "high",
Sprites = {
[1] = { pos = Vector(101.898, 31.461, 45.922), colorR = 255, colorG = 250, colorB = 230, width = 38, height = 38 },
[2] = { pos = Vector(101.898, -31.461, 45.922), colorR = 255, colorG = 250, colorB = 230, width = 38, height = 38 },
},
ProjectedTextures = {
[1] = { pos = Vector(101.898, 31.461, 45.922), ang = Angle(0, 0, 0), colorR = 255, colorG = 250, colorB = 230, brightness = 5, farz = 3800, fov = 42, shadows = true },
[2] = { pos = Vector(101.898, -31.461, 45.922), ang = Angle(0, 0, 0), colorR = 255, colorG = 250, colorB = 230, brightness = 5, farz = 3800, fov = 42, shadows = true },
},
},
{ Trigger = "main+high", SubMaterialID = "marnal/vehicules/codeecho/tahoe/light" },
{
Trigger = "fog",
Sprites = {
[1] = { pos = Vector(104.062, 36.047, 22.609), colorR = 255, colorG = 235, colorB = 190, width = 28, height = 24 },
[2] = { pos = Vector(104.062, -36.047, 22.609), colorR = 255, colorG = 235, colorB = 190, width = 28, height = 24 },
},
},
{
Trigger = "turnleft",
Sprites = {
[1] = { pos = Vector(96.757, 40.927, 45.845), colorR = 255, colorG = 135, colorB = 20, width = 26, height = 26 },
[2] = { pos = Vector(100, 31.671, 40.293), colorR = 255, colorG = 135, colorB = 20, width = 18, height = 18 },
},
},
{
Trigger = "turnright",
Sprites = {
[1] = { pos = Vector(96.757, -40.927, 45.845), colorR = 255, colorG = 135, colorB = 20, width = 26, height = 26 },
[2] = { pos = Vector(100.65, -30.949, 40.293), colorR = 255, colorG = 135, colorB = 20, width = 18, height = 18 },
},
},
{
Trigger = "main+brake",
SubMaterialID = "marnal/vehicules/codeecho/tahoe/texred",
Sprites = {
[1] = { pos = Vector(-111.4, 40.5, 45.6), colorR = 255, colorG = 25, colorB = 10, width = 30, height = 30 },
[2] = { pos = Vector(-111.4, -40.5, 45.6), colorR = 255, colorG = 25, colorB = 10, width = 30, height = 30 },
},
},
{
Trigger = "brake",
Sprites = {
[1] = { pos = Vector(-111.4, 40.5, 56.2), colorR = 255, colorG = 15, colorB = 5, width = 26, height = 28 },
[2] = { pos = Vector(-111.4, -40.5, 56.2), colorR = 255, colorG = 15, colorB = 5, width = 26, height = 28 },
},
},
{
Trigger = "brake",
SubMaterialID = "marnal/vehicules/codeecho/tahoe/tahoe_brake_center",
Sprites = {
[1] = { pos = "center_brake_light", colorR = 255, colorG = 20, colorB = 10, width = 28, height = 20 },
},
},
{
Trigger = "turnleft",
Sprites = {
[1] = { pos = Vector(-111.4, 40.5, 56.2), colorR = 255, colorG = 20, colorB = 10, width = 28, height = 28 },
},
},
{
Trigger = "turnright",
Sprites = {
[1] = { pos = Vector(-111.4, -40.5, 56.2), colorR = 255, colorG = 20, colorB = 10, width = 28, height = 28 },
},
},
{
Trigger = "reverse",
SubMaterialID = "marnal/vehicules/codeecho/tahoe/texwhite",
Sprites = {
[1] = { pos = Vector(-110.8, 39.964, 51.201), colorR = 255, colorG = 255, colorB = 255, width = 24, height = 24 },
[2] = { pos = Vector(-110.8, -39.722, 51.073), colorR = 255, colorG = 255, colorB = 255, width = 24, height = 24 },
},
},
}

local DoorBounds = {
frontLeft = {
Name = "door_fl",
Pos = Vector(44, 42, 38),
Mins = Vector(-53.25, -10.85, -17.97),
Maxs = Vector(3.29, 15.0, 47.41),
OpenAngle = Angle(0, -72, 0),
},
frontRight = {
Name = "door_fr",
Pos = Vector(44, -42, 38),
Mins = Vector(-53.25, -15.0, -17.97),
Maxs = Vector(3.29, 10.85, 47.41),
OpenAngle = Angle(0, 72, 0),
},
rearLeft = {
Name = "door_rl",
Pos = Vector(-8, 43, 38),
Mins = Vector(-46.31, -11.98, -17.43),
Maxs = Vector(0.85, 4.18, 48.05),
OpenAngle = Angle(0, -69, 0),
},
rearRight = {
Name = "door_rr",
Pos = Vector(-8, -43, 38),
Mins = Vector(-46.31, -4.18, -17.43),
Maxs = Vector(0.85, 11.98, 48.05),
OpenAngle = Angle(0, 69, 0),
},
tailgate = {
Name = "tailgate",
Pos = Vector(-100, 0, 83.25),
Mins = Vector(-15.97, -37.74, -50.28),
Maxs = Vector(1.85, 37.74, 0.68),
OpenAngle = Angle(87, 0, 0),
},
}

local function OpenDoorBounds(data)
local min, max = Vector(math.huge, math.huge, math.huge), Vector(-math.huge, -math.huge, -math.huge)
for _, x in ipairs({data.Mins.x, data.Maxs.x}) do
for _, y in ipairs({data.Mins.y, data.Maxs.y}) do
for _, z in ipairs({data.Mins.z, data.Maxs.z}) do
local corner = Vector(x, y, z)
corner:Rotate(data.OpenAngle)
min.x, min.y, min.z = math.min(min.x, corner.x), math.min(min.y, corner.y), math.min(min.z, corner.z)
max.x, max.y, max.z = math.max(max.x, corner.x), math.max(max.y, corner.y), math.max(max.z, corner.z)
end
end
end
return min, max
end

local function SetPose(ent, name, value)
if not ent:HasTahoePoseParameter(name) then return false end

local min, max = ent:GetTahoePoseRange(name)
ent:SetPoseParameter(name, math.Clamp(value, min, max))

return true
end

function ENT:HasTahoePoseParameter(name)
if not isstring(name) then return false end

local model = self:GetModel()
local cache = self._TahoePoseCache

if not istable(cache) or cache.Model ~= model then
cache = { Model = model, Names = {} }
self._TahoePoseCache = cache

if isfunction(self.LookupPoseParameter) then
local index = self:LookupPoseParameter(name)
if isnumber(index) and index >= 0 then cache.Names[name] = index end
end

if isfunction(self.GetNumPoseParameters) and isfunction(self.GetPoseParameterName) then
for index = 0, self:GetNumPoseParameters() - 1 do
local poseName = self:GetPoseParameterName(index)
if isstring(poseName) then cache.Names[poseName] = index end
end
end
end

return cache.Names[name] ~= nil
end

function ENT:GetTahoePoseRange(name)
local cache = self._TahoePoseCache
local index = istable(cache) and cache.Names and cache.Names[name]

if index ~= nil and isfunction(self.GetPoseParameterRange) then
local min, max = self:GetPoseParameterRange(index)
if isnumber(min) and isnumber(max) then return min, max end
end

return 0, 1
end

function ENT:TahoeWarnOnce(key, message)
self._TahoeWarnings = self._TahoeWarnings or {}
if self._TahoeWarnings[key] then return end

self._TahoeWarnings[key] = true
ErrorNoHalt("[Chevrolet Tahoe] " .. message .. "\n")
end

function ENT:AddTahoeDoorHandler(data, seat)
if not self:HasTahoePoseParameter(data.Name) then
self:TahoeWarnOnce("pose_" .. data.Name, "compiled model is missing required pose parameter '" .. data.Name .. "'; its door handler was skipped")
return
end

local openMins, openMaxs = OpenDoorBounds(data)
local handler = self:AddDoorHandler(data.Name, data.Pos, angle_zero, data.Mins, data.Maxs, openMins, openMaxs)
if not IsValid(handler) then
self:TahoeWarnOnce("door_" .. data.Name, "failed to create door handler '" .. data.Name .. "'")
return
end

handler:SetRate(8)
handler:SetRateExponent(2)
local family = data.Name == "tailgate" and "car_hood" or "car_door"
handler:SetSoundOpen("lvs/vehicles/generic/" .. family .. "_open.wav")
handler:SetSoundClose("lvs/vehicles/generic/" .. family .. "_close.wav")

if IsValid(seat) then
handler:LinkToSeat(seat)
end

return handler
end

function ENT:CreateTahoeDoors(seats)
self:AddTahoeDoorHandler(DoorBounds.frontLeft, seats.driver)
self:AddTahoeDoorHandler(DoorBounds.frontRight, seats.frontPassenger)
self:AddTahoeDoorHandler(DoorBounds.rearLeft, seats.rearDoorLeft)
self:AddTahoeDoorHandler(DoorBounds.rearRight, seats.rearDoorRight)
self:AddTahoeDoorHandler(DoorBounds.tailgate)
end

local function SetSeatExit(seat, pos)
if not IsValid(seat) then return end

seat.ExitPos = pos
end

function ENT:CreateTahoeSeats()
local seatAngle = TAHOE.SeatAngle
local seats = {}

seats.driver = self:AddDriverSeat(TAHOE.Seats.Driver, seatAngle)
seats.frontPassenger = self:AddPassengerSeat(TAHOE.Seats.FrontPassenger, seatAngle)
SetSeatExit(seats.driver, Vector(16, 66, 0))
SetSeatExit(seats.frontPassenger, Vector(16, -66, 0))

seats.middleLeft = self:AddPassengerSeat(TAHOE.Seats.MiddleLeft, seatAngle)
seats.middleCenter = self:AddPassengerSeat(TAHOE.Seats.MiddleCenter, seatAngle)
seats.middleRight = self:AddPassengerSeat(TAHOE.Seats.MiddleRight, seatAngle)
seats.rearLeft = self:AddPassengerSeat(TAHOE.Seats.RearLeft, seatAngle)
seats.rearCenter = self:AddPassengerSeat(TAHOE.Seats.RearCenter, seatAngle)
seats.rearRight = self:AddPassengerSeat(TAHOE.Seats.RearRight, seatAngle)
seats.rearDoorLeft = seats.middleLeft
seats.rearDoorRight = seats.middleRight
SetSeatExit(seats.middleLeft, Vector(-27, 66, 0))
SetSeatExit(seats.middleCenter, Vector(-27, -66, 0))
SetSeatExit(seats.middleRight, Vector(-27, -66, 0))
SetSeatExit(seats.rearLeft, Vector(-70, 66, 0))
SetSeatExit(seats.rearCenter, Vector(-124, 0, 0))
SetSeatExit(seats.rearRight, Vector(-70, -66, 0))

return seats
end

function ENT:CreateTahoeWheels()
local wheels = {}

for _, data in ipairs(TAHOE.Wheels) do
local wheel = self:AddWheel({
pos = data.Pos,
mdl = "models/marnal/vehicules/codeecho/tahoe/wheel_civ_" .. data.Name .. ".mdl",
mdl_ang = TAHOE.WheelModelAngle,
radius = TAHOE.WheelRadius,
width = TAHOE.WheelWidth,
MaxHealth = 120,
})

if not IsValid(wheel) then
self:TahoeWarnOnce("wheel_" .. data.Name, "failed to create wheel '" .. data.Name .. "'; LVS terminated the vehicle")
return false
end

wheel:SetCollisionGroup(COLLISION_GROUP_VEHICLE)
InstallTireTrace(wheel)
wheels[data.Name] = wheel
end

local suspension = {
Height = 5.5,
MaxTravel = 9.5,
ControlArmLength = 25,
SpringConstant = 30500,
SpringDamping = 2350,
SpringRelativeDamping = 2750,
}
local rear = table.Copy(suspension)
rear.SpringConstant = suspension.SpringConstant - 3000

self:DefineAxle({
Axle = {
ForwardAngle = angle_zero,
SteerType = LVS.WHEEL_STEER_FRONT,
SteerAngle = 29,
TorqueFactor = 0.5,
BrakeFactor = 1,
},
Wheels = { wheels.fl, wheels.fr },
Suspension = suspension,
})

self:DefineAxle({
Axle = {
ForwardAngle = angle_zero,
SteerType = LVS.WHEEL_STEER_NONE,
TorqueFactor = 0.5,
BrakeFactor = 1,
UseHandbrake = true,
},
Wheels = { wheels.rl, wheels.rr },
Suspension = rear,
})

return true
end

function ENT:SpawnTahoeCommon()
local seats = self:CreateTahoeSeats()
self:CreateTahoeDoors(seats)

self:AddEngine(TAHOE.EnginePos, angle_zero, Vector(-20, -28, -18), Vector(20, 28, 18))
self:AddFuelTank(TAHOE.FuelTankPos, angle_zero, 600, LVS.FUELTYPE_PETROL, Vector(-18, -16, -8), Vector(18, 16, 8))
self:CreateTahoeWheels()
end

if SERVER then
function ENT:SteerTo(target, fullAngle)
local requested = target * fullAngle
local speed = self:GetVelocity():Length2D()
local blend = math.Clamp((speed - 280) / (self.FastSteerActiveVelocity - 280), 0, 1)
local highway = 730 / math.max(speed, 730)
local limit = Lerp(blend, self:GetMaxSteerAngle(), self.FastSteerAngleClamp * highway)
if limit < 1 then return end
local current = self:GetSteer()
if math.abs(current) > limit then self:SetSteer(math.Clamp(current, -limit, limit)) end
local base = scripted_ents.GetStored("lvs_base_wheeldrive").t
base.SteerTo(self, math.Clamp(requested / limit, -1, 1), limit)
end

function ENT:OnRemoveAI()
self:SetThrottle(0)
self:SetSteer(0)
self:StopEngine()
self:EnableHandbrake()
end
end

function ENT:UpdatePoseParameters(steer, speedKmh, engineRPM, throttle, brake, handbrake, clutch, gear, temperature, fuel, oil, ammeter)
SetPose(self, "vehicle_steer", steer)
SetPose(self, "gauge_speed", math.Clamp(speedKmh / self.TahoeSpeedometerMax, 0, 1))
SetPose(self, "gauge_rpm", math.Clamp(engineRPM / (self.EngineMaxRPM or 6000), 0, 1))
SetPose(self, "pedal_throttle", math.Clamp(throttle or 0, 0, 1))
SetPose(self, "pedal_brake", math.Clamp(brake or 0, 0, 1))

local gearPose
if gear < 0 then
gearPose = 0.25
elseif gear <= 0 then
gearPose = 0.4
else
local maxForwardGear = math.max(self.TransGears or 4, 1)
gearPose = 0.5 + math.Clamp((gear - 1) / math.max(maxForwardGear - 1, 1), 0, 1) * 0.5
end

self._TahoeGearPose = Lerp(math.Clamp(RealFrameTime() * 12, 0, 1), self._TahoeGearPose or gearPose, gearPose)
SetPose(self, "gear_selector", self._TahoeGearPose)

end


