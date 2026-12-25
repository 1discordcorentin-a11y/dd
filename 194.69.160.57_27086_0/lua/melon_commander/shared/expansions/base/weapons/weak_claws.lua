-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/weak_claws.lua
local weakClaws = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.WeakClaws
)

weakClaws.Type = MelonCommander.WeaponType.HitScan
weakClaws.MaxRange = 90.0
weakClaws.AggroRange = 40000.0
weakClaws.AggressiveMove = true
weakClaws.Damage = 10
weakClaws.FireDelay = 0.5
weakClaws.ClipSize = MelonCommander.InfiniteClip
weakClaws.FlipRotation = true
weakClaws.LeapAtTarget = true
weakClaws.LeapSound = "npc/zombie/zombie_voice_idle11.wav"
weakClaws.LeapSpeed = 10

weakClaws.FireSounds = {
  "npc/zombie/claw_strike1.wav",
  "npc/zombie/claw_strike2.wav",
  "npc/zombie/claw_strike3.wav"
}

weakClaws.Model = "models/weapons/w_crowbar.mdl"

