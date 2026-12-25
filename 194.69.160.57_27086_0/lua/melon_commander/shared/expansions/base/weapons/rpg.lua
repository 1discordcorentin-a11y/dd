-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/rpg.lua
local rpg = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.RPG
)

rpg.Type = MelonCommander.WeaponType.Projectile
rpg.MaxRange = 600.0
rpg.Damage = 50
rpg.FireDelay = 0
rpg.ClipSize = 1
rpg.ClipReloadTime = 6
rpg.ImpactEffect = MelonCommander.Utility.String.Decorate("explosion")
rpg.ProjectileSpeed = 15
rpg.DoLob = false
rpg.Homing = true
rpg.Radius = 150.0
rpg.ProjectileModel = "models/weapons/w_missile_launch.mdl"
rpg.ClipReloadSound = "weapons/m249/m249_boxout.wav"
rpg.FlipRotation = false
rpg.ProjectileTrail = "trails/smoke"
rpg.ProjectileCollisionRadius = 1
rpg.QuickNoCollide = true

rpg.TargetFlags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Air
}

rpg.FireSounds = {
  "weapons/rpg/rocketfire1.wav"
}

rpg.Model = "models/weapons/w_rocket_launcher.mdl"
