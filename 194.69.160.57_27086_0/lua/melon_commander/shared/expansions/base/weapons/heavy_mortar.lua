-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/heavy_mortar.lua
local heavyMortar = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.HeavyMortar
)

heavyMortar.Type = MelonCommander.WeaponType.Projectile
heavyMortar.MaxRange = 800.0
heavyMortar.Damage = 85
heavyMortar.FireDelay = 0
heavyMortar.ClipSize = 1
heavyMortar.ClipReloadTime = 6
heavyMortar.ImpactEffect = MelonCommander.Utility.String.Decorate("explosion")
heavyMortar.Homing = false
heavyMortar.Radius = 180.0
heavyMortar.NeedsLineOfSight = false
heavyMortar.LaunchForce = 800
heavyMortar.DoLob = true
heavyMortar.ProjectileModel = "models/props_phx/cannonball.mdl"
heavyMortar.ClipReloadSound = "weapons/m249/m249_boxout.wav"
heavyMortar.FlipRotation = false
heavyMortar.ProjectileScale = 0.8
heavyMortar.QuickNoCollide = true

heavyMortar.FireSounds = {
  "weapons/ar2/npc_ar2_altfire.wav"
}

heavyMortar.Model = "models/weapons/w_rocket_launcher.mdl"
