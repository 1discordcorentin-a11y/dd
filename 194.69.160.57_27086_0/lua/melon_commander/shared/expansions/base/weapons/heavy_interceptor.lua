-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/heavy_interceptor.lua
local heavyInterceptor = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.HeavyInterceptor
)

heavyInterceptor.Type = MelonCommander.WeaponType.HitScan
heavyInterceptor.MaxRange = 620.0
heavyInterceptor.Damage = 35
heavyInterceptor.FireDelay = 0.3
heavyInterceptor.ClipSize = 15
heavyInterceptor.ClipReloadTime = 6
heavyInterceptor.TracerEffect = MelonCommander.Utility.String.Decorate("regular_tracer")
heavyInterceptor.ClipReloadSound = "weapons/sg552/sg552_clipin.wav"
heavyInterceptor.FlipRotation = true
heavyInterceptor.ReloadOnlyWithinOutpost = true

heavyInterceptor.TargetFlags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Air
}

heavyInterceptor.FireSounds = {
  "weapons/sg552/sg552-1.wav"
}

heavyInterceptor.Model = "models/weapons/w_rif_sg552.mdl"
