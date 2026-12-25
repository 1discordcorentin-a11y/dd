-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/knife.lua
local knife = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.Knife
)

knife.Type = MelonCommander.WeaponType.HitScan
knife.MaxRange = 50.0
knife.AggroRange = 100.0
knife.Damage = 6
knife.FireDelay = 1
knife.ClipSize = MelonCommander.InfiniteClip
knife.FlipRotation = true

knife.FireSounds = {
  "weapons/knife/knife_hit1.wav",
  "weapons/knife/knife_hit2.wav",
  "weapons/knife/knife_hit3.wav",
  "weapons/knife/knife_hit4.wav"
}

knife.Model = "models/weapons/w_knife_ct.mdl"

