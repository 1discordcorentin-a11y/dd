-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/turret.lua
local turret = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.Turret
)

turret.Type = MelonCommander.WeaponType.HitScan
turret.MaxRange = 400.0
turret.Damage = 20
turret.FireDelay = 0.3
turret.ClipSize = MelonCommander.InfiniteClip
turret.TracerEffect = MelonCommander.Utility.String.Decorate("regular_tracer")
turret.RotateTowardsTarget = true
turret.NeedsLineOfSight = false

turret.TargetFlags = {
  MelonCommander.UnitFlags.Air,
  MelonCommander.UnitFlags.Ground
}

turret.FireSounds = {
  "weapons/ar1/ar1_dist1.wav",
  "weapons/ar1/ar1_dist2.wav"
}

turret.Model = "models/props_combine/bunker_gun01.mdl"
