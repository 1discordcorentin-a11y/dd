-- oink.industries
-- lua source: @entities/marnal_mrp_lvs_wheeldrive_bmpt72/sh_turret.lua
include("entities/lvs_tank_wheeldrive/modules/sh_turret.lua")
include("entities/lvs_tank_wheeldrive/modules/sh_turret_ballistics.lua")

ENT.TurretBallisticsProjectileVelocity = ENT.ProjectileVelocityCoaxial
ENT.TurretBallisticsMuzzleAttachment = "muzzle_coax"
ENT.TurretBallisticsViewAttachment = "sight"

ENT.TurretAimRate = 40

ENT.TurretRotationSound = "lvs/vehicles/t80/turret.wav"

ENT.TurretPitchPoseParameterName = "turret_pitch"
ENT.TurretPitchMin = -45
ENT.TurretPitchMax = 5
ENT.TurretPitchMul = -1
ENT.TurretPitchOffset = 0

ENT.TurretYawPoseParameterName = "turret_yaw"
ENT.TurretYawMul = 1
ENT.TurretYawOffset = 0
ENT.TurretAimRate = 65
ENT.TurretPodIndex = 2
ENT.TurretPitchMax = 10
ENT.TurretBallisticsProjectileVelocity = 30000

