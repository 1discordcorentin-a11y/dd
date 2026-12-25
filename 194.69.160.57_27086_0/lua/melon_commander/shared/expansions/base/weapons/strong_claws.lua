-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/strong_claws.lua
local strongClaws = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.StrongClaws
)

strongClaws.Type = MelonCommander.WeaponType.HitScan
strongClaws.MaxRange = 90.0
strongClaws.AggroRange = 250.0
strongClaws.Damage = 95
strongClaws.FireDelay = 4.5
strongClaws.Radius = 70.0
strongClaws.ClipSize = MelonCommander.InfiniteClip
strongClaws.FlipRotation = true
strongClaws.LeapAtTarget = true
strongClaws.LeapSound = "npc/antlion_guard/angry2.wav"
strongClaws.LeapSpeed = 15

strongClaws.FireSounds = {
  "npc/antlion_guard/shove1.wav"
}

strongClaws.Model = "models/weapons/w_crowbar.mdl"

