-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/rifle.lua
local rifle = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.Rifle
)

rifle.Type = MelonCommander.WeaponType.HitScan
rifle.MaxRange = 400.0
rifle.Damage = 10
rifle.FireDelay = 0.3
rifle.ClipSize = 4
rifle.ClipReloadTime = 0.7
rifle.TracerEffect = MelonCommander.Utility.String.Decorate("regular_tracer")
rifle.ClipReloadSound = "weapons/famas/famas_forearm.wav"
rifle.FlipRotation = true
rifle.FireSounds = {
  "weapons/famas/famas-1.wav"
}

rifle.Model = "models/weapons/w_rif_famas.mdl"
