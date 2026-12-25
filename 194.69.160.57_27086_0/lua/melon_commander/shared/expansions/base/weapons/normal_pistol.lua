-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/normal_pistol.lua
local normalPistol = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.NormalPistol
)

normalPistol.Type = MelonCommander.WeaponType.HitScan
normalPistol.MaxRange = 300.0
normalPistol.Damage = 5
normalPistol.FireDelay = 0.40
normalPistol.ClipSize = 8
normalPistol.ClipReloadTime = 3
normalPistol.TracerEffect = MelonCommander.Utility.String.Decorate("small_tracer")
normalPistol.ClipReloadSound = "weapons/p228/p228_clipout.wav"
normalPistol.FlipRotation = true

normalPistol.TargetFlags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Air
}

normalPistol.FireSounds = {
  "weapons/p228/p228-1.wav"
}

normalPistol.Model = "models/weapons/w_pist_p228.mdl"

