-- oink.industries
-- lua source: @entities/lvs_amx10rc/sh_turret.lua
include("entities/lvs_tank_wheeldrive/modules/sh_turret.lua")
include("entities/lvs_tank_wheeldrive/modules/sh_turret_ballistics.lua")

ENT.TurretBallisticsProjectileVelocity = ENT.ProjectileVelocity
ENT.TurretBallisticsMuzzleAttachment = "muzzle"
ENT.TurretBallisticsViewAttachment = "sight"

ENT.TurretAimRate = 30
ENT.TurretPitchAimRate = 8

ENT.TurretPitchPoseParameterName = "gun_pitch"
ENT.TurretPitchMin = -20
ENT.TurretPitchMax = 8
ENT.TurretPitchMul = -1
ENT.TurretPitchOffset = 0

ENT.TurretYawPoseParameterName = "turret_yaw"
ENT.TurretYawMul = -1
ENT.TurretYawOffset = 0

ENT.TurretYawSectors = {
{ angle_range = {135, 235},   pitch_range = {-20, 2} },
{ angle_range = {-235, -135},   pitch_range = {-20, 2} },
}

ENT.StabilizerEnabled = true

function ENT:GetTurretViewOrigin()
local ID = self:LookupAttachment( self.TurretBallisticsViewAttachment )

local Att = self:GetAttachment( ID )

if not Att then return self:GetPos(), false end

local Pos = Att.Pos + Att.Ang:Forward()*9


return Pos, true
end

if SERVER then
local SetTurretPitch = ENT.SetTurretPitch
local SetTurretYaw = ENT.SetTurretYaw

local function LimitPitch(vehicle, pitch, yaw)
yaw = yaw % 360
for _, sector in ipairs(vehicle.TurretYawSectors) do
local start = sector.angle_range[1] % 360
local finish = sector.angle_range[2] % 360
if (yaw - start) % 360 <= (finish - start) % 360 then
return math.Clamp(pitch, sector.pitch_range[1], sector.pitch_range[2])
end
end
return pitch
end

function ENT:SetTurretPitch(pitch)
local nextPitch = math.ApproachAngle(self:GetTurretPitch(), pitch, self.TurretPitchAimRate * FrameTime())
SetTurretPitch(self, LimitPitch(self, nextPitch, self:GetTurretYaw()))
end

function ENT:SetTurretYaw(yaw)
SetTurretYaw(self, yaw)
local pitch = self:GetTurretPitch()
local limited = LimitPitch(self, pitch, yaw)
if limited ~= pitch then SetTurretPitch(self, limited) end
end
end

