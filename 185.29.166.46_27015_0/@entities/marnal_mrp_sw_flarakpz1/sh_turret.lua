-- oink.industries
-- lua source: @entities/marnal_mrp_sw_flarakpz1/sh_turret.lua
include("entities/lvs_tank_wheeldrive/modules/sh_turret.lua")
include("entities/lvs_tank_wheeldrive/modules/sh_turret_ballistics.lua")

ENT.TurretBallisticsProjectileVelocity = ENT.ProjectileVelocityArmorPiercing
ENT.TurretBallisticsMuzzleAttachment = "muzzle_1"
ENT.TurretBallisticsViewAttachment = "view"

ENT.TurretAimRate = 70

ENT.TurretPodIndex = 2

ENT.TurretRotationSound = "vehicles/tank_turret_loop1.wav"

ENT.TurretPitchPoseParameterName = "pitch"
ENT.TurretPitchMin = -80
ENT.TurretPitchMax = 10
ENT.TurretPitchMul = -1
ENT.TurretPitchOffset = 0

ENT.TurretYawPoseParameterName = "yaw"
ENT.TurretYawMul = 1
ENT.TurretYawOffset = 0

