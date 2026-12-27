-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_upd_panhard_vps/sh_turret.lua
include("entities/lvs_tank_wheeldrive/modules/sh_turret.lua")

ENT.TurretPodIndex = 3

ENT.TurretAimRate = 50

ENT.TurretRotationSound = "common/null.wav"

ENT.TurretPitchPoseParameterName = "turret_pitch"
ENT.TurretPitchMin = -20
ENT.TurretPitchMax = 20
ENT.TurretPitchMul = -1
ENT.TurretPitchOffset = 0

ENT.TurretYawPoseParameterName = "turret_yaw"
ENT.TurretYawMul = 1
ENT.TurretYawOffset = 0
