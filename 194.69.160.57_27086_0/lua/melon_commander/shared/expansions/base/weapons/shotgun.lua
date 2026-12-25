-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/shotgun.lua
local shotgun = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.Shotgun
)

shotgun.Type = MelonCommander.WeaponType.HitScan
shotgun.MaxRange = 220.0
shotgun.Damage = 34
shotgun.FireDelay = 2.0
shotgun.ClipSize = 3
shotgun.ClipReloadTime = 5.0
shotgun.TracerEffect = MelonCommander.Utility.String.Decorate("buckshot_tracer")
shotgun.Radius = 30.0
shotgun.ClipReloadSound = "weapons/m3/m3_pump.wav"
shotgun.FlipRotation = true
shotgun.FireSounds = {
  "weapons/m3/m3-1.wav"
}

shotgun.Model = "models/weapons/w_shot_m3super90.mdl"
