-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/sniper_rifle.lua
local sniperRifle = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.SniperRifle
)

sniperRifle.Type = MelonCommander.WeaponType.HitScan
sniperRifle.MaxRange = 850.0
sniperRifle.Damage = 75
sniperRifle.FireDelay = 0.0
sniperRifle.ClipSize = 1
sniperRifle.ClipReloadTime = 12
sniperRifle.TracerEffect = MelonCommander.Utility.String.Decorate("fat_tracer")
sniperRifle.ClipReloadSound = "weapons/awp/awp_clipin.wav"
sniperRifle.FlipRotation = true

sniperRifle.FireSounds = {
  "weapons/awp/awp1.wav"
}

sniperRifle.Model = "models/weapons/w_snip_awp.mdl"
