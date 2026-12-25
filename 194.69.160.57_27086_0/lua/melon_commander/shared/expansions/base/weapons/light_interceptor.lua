-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/light_interceptor.lua
local lightInterceptor = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.LightInterceptor
)

lightInterceptor.Type = MelonCommander.WeaponType.HitScan
lightInterceptor.MaxRange = 500.0
lightInterceptor.AggroRange = 1000.0
lightInterceptor.AggressiveMove = true
lightInterceptor.Damage = 10
lightInterceptor.FireDelay = 0.3
lightInterceptor.ClipSize = 25
lightInterceptor.ClipReloadTime = 7
lightInterceptor.TracerEffect = MelonCommander.Utility.String.Decorate("small_tracer")
lightInterceptor.ClipReloadSound = "weapons/usp/usp_sliderelease.wav"
lightInterceptor.FlipRotation = true

lightInterceptor.TargetFlags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Air
}

lightInterceptor.FireSounds = {
  "weapons/usp/usp1.wav"
}

lightInterceptor.Model = "models/weapons/w_pist_usp_silencer.mdl"
