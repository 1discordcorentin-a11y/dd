-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/high_explosive_bomb.lua
local highExplosiveBomb = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.HighExplosiveBomb
)

highExplosiveBomb.Type = MelonCommander.WeaponType.HitScan
highExplosiveBomb.MaxRange = 80.0
highExplosiveBomb.AggroRange = 400.0
highExplosiveBomb.Damage = 160.0
highExplosiveBomb.Radius = 200.0
highExplosiveBomb.FireDelay = 0.0
highExplosiveBomb.ClipSize = 1
highExplosiveBomb.ClipReloadTime = 999999.0
highExplosiveBomb.IsSuicide = true
highExplosiveBomb.NeedsLineOfSight = false
highExplosiveBomb.ShootEffect = MelonCommander.Utility.String.Decorate("explosion")

highExplosiveBomb.FireSounds = {
  "npc/roller/mine/rmine_predetonate.wav"
}

