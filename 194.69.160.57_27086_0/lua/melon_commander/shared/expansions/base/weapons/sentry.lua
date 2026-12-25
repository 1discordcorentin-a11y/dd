-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/sentry.lua
local sentry = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.Sentry
)

sentry.Type = MelonCommander.WeaponType.HitScan
sentry.MaxRange = 400.0
sentry.Damage = 9
sentry.FireDelay = 0.2
sentry.ClipSize = MelonCommander.InfiniteClip
sentry.TracerEffect = MelonCommander.Utility.String.Decorate("regular_tracer")
sentry.RotateTowardsTarget = true
sentry.NeedsLineOfSight = false

sentry.TargetFlags = {
  MelonCommander.UnitFlags.Air,
  MelonCommander.UnitFlags.Ground
}

sentry.FireSounds = {
  "weapons/ar2/fire1.wav"
}

sentry.Model = "models/combine_turrets/ground_turret.mdl"
