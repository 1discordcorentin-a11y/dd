-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/rifle_tactical.lua
local rifleTactical = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.RifleTactical
)

rifleTactical.Type = MelonCommander.WeaponType.HitScan
rifleTactical.MaxRange = 450.0
rifleTactical.Damage = 5
rifleTactical.FireDelay = 0.3
rifleTactical.ClipSize = 4
rifleTactical.ClipReloadTime = 0.7
rifleTactical.TracerEffect = MelonCommander.Utility.String.Decorate("regular_tracer")
rifleTactical.ClipReloadSound = "weapons/m4a1/m4a1_clipin.wav"
rifleTactical.FlipRotation = true
rifleTactical.FireSounds = {
  "weapons/m4a1/m4a1_unsil-1.wav"
}

rifleTactical.Model = "models/weapons/w_rif_m4a1.mdl"

