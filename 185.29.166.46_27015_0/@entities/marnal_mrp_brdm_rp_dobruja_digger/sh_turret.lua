-- oink.industries
-- lua source: @entities/marnal_mrp_brdm_rp_dobruja_digger/sh_turret.lua
include("entities/lvs_tank_wheeldrive/modules/sh_turret.lua")

ENT.TurretAimRate = 30

ENT.TurretPodIndex = 3

ENT.TurretRotationSound = "lvs/vehicles/brdm/turret_loop_brdm.wav"

ENT.TurretPitchPoseParameterName = "turret_pitch"
ENT.TurretPitchMin = -30
ENT.TurretPitchMax = 5
ENT.TurretPitchMul = -1
ENT.TurretPitchOffset = 0

ENT.TurretYawPoseParameterName = "turret_yaw"
ENT.TurretYawMul = 1
ENT.TurretYawOffset = 0
