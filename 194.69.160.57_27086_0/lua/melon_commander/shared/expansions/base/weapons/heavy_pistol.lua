-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/heavy_pistol.lua
local heavyPistol = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.HeavyPistol
)

heavyPistol.Type = MelonCommander.WeaponType.HitScan
heavyPistol.MaxRange = 400.0
heavyPistol.Damage = 12
heavyPistol.FireDelay = 0.4
heavyPistol.ClipSize = 8
heavyPistol.ClipReloadTime = 3
heavyPistol.TracerEffect = MelonCommander.Utility.String.Decorate("regular_tracer")
heavyPistol.ClipReloadSound = "weapons/deagle/de_clipin.wav"
heavyPistol.FlipRotation = true

heavyPistol.TargetFlags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Air
}

heavyPistol.FireSounds = {
  "weapons/deagle/deagle-1.wav"
}

heavyPistol.Model = "models/weapons/w_pist_deagle.mdl"

