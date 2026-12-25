-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/bomb.lua
local bomb = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.Bomb
)

bomb.Type = MelonCommander.WeaponType.HitScan
bomb.MaxRange = 75.0
bomb.AggroRange = 300.0
bomb.Damage = 90.0
bomb.Radius = 80.0
bomb.FireDelay = 0.0
bomb.ClipSize = 1
bomb.ClipReloadTime = 999999.0
bomb.IsSuicide = true
bomb.NeedsLineOfSight = false
bomb.ShootEffect = MelonCommander.Utility.String.Decorate("explosion")

bomb.FireSounds = {
  "npc/roller/mine/rmine_predetonate.wav"
}

