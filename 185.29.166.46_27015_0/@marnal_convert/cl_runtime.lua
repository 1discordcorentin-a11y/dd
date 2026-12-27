-- oink.industries
-- lua source: @marnal_convert/cl_runtime.lua
local MarnalPackChemins = MarnalPackChemins or include("marnal_pack/chemins.lua")
MarnalConvert = MarnalConvert or {}
local FULL_ROTATION = 360
local ROTOR_RATE = 2000
local CARACAL_ROTOR_RATE = 1250
local NO_ROTOR_BONES = {}
function MarnalConvert.RemoveVisuals(vehicle)
for _, rotor in ipairs(vehicle.MarnalRotorModels or {}) do
if IsValid(rotor) then rotor:Remove() end
end
end

function MarnalConvert.Frame(vehicle)
local config = vehicle.MarnalConfig
local turret = config.turret
if turret then
local aim = vehicle:GetMarnalTurretAim()
if turret.yawPose then
vehicle:SetPoseParameter(turret.yawPose, aim.y * turret.yawSign)
vehicle:SetPoseParameter(turret.pitchPose, aim.p)
else
if not vehicle.MarnalTurretBones then
vehicle.MarnalTurretBones = {
yaw = vehicle:LookupBone(turret.yawBone),
pitch = vehicle:LookupBone(turret.pitchBone)
}
end

vehicle.MarnalTurretAngle = vehicle.MarnalTurretAngle or Angle()
local angle = vehicle.MarnalTurretAngle
local bones = vehicle.MarnalTurretBones
angle:SetUnpacked(0, aim.y, 0)
if bones.yaw then vehicle:ManipulateBoneAngles(bones.yaw, angle) end
angle:SetUnpacked(aim.p, 0, 0)
if bones.pitch then vehicle:ManipulateBoneAngles(bones.pitch, angle) end
end
end

if not config.rotors then return end
local frameTime = RealFrameTime()
local throttle = vehicle:GetThrottle()
local detailedRotors = config.rotors[1].model ~= nil
if detailedRotors then
local current = vehicle.MarnalRotorThrottle or 0
local rate = throttle > current and 0.65 or 0.3
vehicle.MarnalRotorThrottle = math.Approach(current, throttle, frameTime * rate)
throttle = vehicle.MarnalRotorThrottle
end

vehicle.MarnalRotorAngle = ((vehicle.MarnalRotorAngle or 0) + throttle * frameTime * (detailedRotors and CARACAL_ROTOR_RATE or ROTOR_RATE)) % FULL_ROTATION
local spin = vehicle.MarnalRotorAngle
vehicle.MarnalAngles = vehicle.MarnalAngles or Angle()
vehicle.MarnalAngles:SetUnpacked(0, spin, 0)
if config.rotorPose then vehicle:SetPoseParameter(config.rotorPose, spin) end
vehicle.MarnalBoneIds = vehicle.MarnalBoneIds or {}
for _, rotor in ipairs(config.rotorBones or NO_ROTOR_BONES) do
local key = rotor.name or rotor.id
local bone = vehicle.MarnalBoneIds[key]
if bone == nil then
bone = rotor.id or vehicle:LookupBone(rotor.name)
vehicle.MarnalBoneIds[key] = bone or false
end

if bone then
vehicle.MarnalAngles:SetUnpacked(spin * rotor.rate, 0, 0)
vehicle:ManipulateBoneAngles(bone, vehicle.MarnalAngles)
end
end

vehicle.MarnalRotorModels = vehicle.MarnalRotorModels or {}
for index, rotor in ipairs(config.rotors) do
if not rotor.model then continue end
local visual = vehicle.MarnalRotorModels[index]
if IsValid(visual) == false then
visual = ClientsideModel(MarnalPackChemins.Model(rotor.model), RENDERGROUP_OPAQUE)
if IsValid(visual) == false then continue end
visual:SetParent(vehicle)
visual:SetLocalPos(rotor.pos)
visual:DestroyShadow()
vehicle.MarnalRotorModels[index] = visual
end

if rotor.tail then
vehicle.MarnalAngles:SetUnpacked((spin * 4) % FULL_ROTATION, 0, 0)
else
vehicle.MarnalAngles:SetUnpacked(0, spin, 0)
end

visual:SetLocalAngles(vehicle.MarnalAngles)
visual:InvalidateBoneCache()
local destroyed = vehicle:GetMarnalMainRotorDestroyed()
if rotor.tail then destroyed = vehicle:GetMarnalTailRotorDestroyed() end
visual:SetNoDraw(destroyed)
end
end

