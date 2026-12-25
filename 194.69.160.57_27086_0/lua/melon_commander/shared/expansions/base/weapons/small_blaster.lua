-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/small_blaster.lua
local smallBlaster = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.SmallBlaster
)

smallBlaster.Type = MelonCommander.WeaponType.HitScan
smallBlaster.MaxRange = 280.0
smallBlaster.Damage = 3
smallBlaster.FireDelay = 0.3
smallBlaster.ClipSize = 8
smallBlaster.ClipReloadTime = 1.5
smallBlaster.TracerEffect = MelonCommander.Utility.String.Decorate("small_laser_tracer")
smallBlaster.ClipReloadSound = "weapons/pistol/pistol_reload1.wav"

smallBlaster.FireSounds = {
  "melon_commander/laser_a_small.wav"
}

smallBlaster.Model = "models/weapons/w_alyx_gun.mdl"

