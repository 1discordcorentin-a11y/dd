-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/laser_sniper_rifle.lua
local laserSniperRifle = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.LaserSniperRifle
)

laserSniperRifle.Type = MelonCommander.WeaponType.HitScan
laserSniperRifle.MaxRange = 850.0
laserSniperRifle.Damage = 85
laserSniperRifle.FireDelay = 0.0
laserSniperRifle.ClipSize = 1
laserSniperRifle.ClipReloadTime = 8
laserSniperRifle.TracerEffect = MelonCommander.Utility.String.Decorate("laser_tracer")
laserSniperRifle.ClipReloadSound = "npc/sniper/reload1.wav"
laserSniperRifle.FlipRotation = false

laserSniperRifle.FireSounds = {
  "melon_commander/laser_a.wav",
  "melon_commander/laser_b.wav"
}

laserSniperRifle.Model = "models/weapons/w_combine_sniper.mdl"
