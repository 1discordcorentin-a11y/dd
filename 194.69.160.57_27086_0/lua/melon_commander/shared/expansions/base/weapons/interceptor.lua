-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/interceptor.lua
local interceptor = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.Interceptor
)

interceptor.Type = MelonCommander.WeaponType.HitScan
interceptor.MaxRange = 600.0
interceptor.Damage = 20
interceptor.FireDelay = 0.3
interceptor.ClipSize = 15
interceptor.ClipReloadTime = 6
interceptor.TracerEffect = MelonCommander.Utility.String.Decorate("regular_tracer")
interceptor.ClipReloadSound = "weapons/aug/aug_forearm.wav"
interceptor.FlipRotation = true
interceptor.ReloadOnlyWithinOutpost = true

interceptor.TargetFlags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Air
}

interceptor.FireSounds = {
  "weapons/aug/aug-1.wav"
}

interceptor.Model = "models/weapons/w_rif_aug.mdl"
