-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/mortar.lua
local mortar = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.Mortar
)

mortar.Type = MelonCommander.WeaponType.Projectile
mortar.MaxRange = 800.0
mortar.Damage = 65
mortar.FireDelay = 0
mortar.ClipSize = 1
mortar.ClipReloadTime = 10
mortar.ImpactEffect = MelonCommander.Utility.String.Decorate("explosion")
mortar.Homing = false
mortar.Radius = 150.0
mortar.NeedsLineOfSight = false
mortar.LaunchForce = 800
mortar.DoLob = true
mortar.ProjectileModel = "models/props_phx/cannonball.mdl"
mortar.ClipReloadSound = "weapons/m249/m249_boxout.wav"
mortar.FlipRotation = false
mortar.ProjectileScale = 0.5
mortar.QuickNoCollide = true

mortar.FireSounds = {
  "weapons/mortar/mortar_fire1.wav"
}

mortar.Model = "models/weapons/w_rocket_launcher.mdl"
