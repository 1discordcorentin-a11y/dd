-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/light_mortar.lua
local lightMortar = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.LightMortar
)

lightMortar.Type = MelonCommander.WeaponType.Projectile
lightMortar.MaxRange = 600.0
lightMortar.Damage = 15
lightMortar.FireDelay = 0.3
lightMortar.ClipSize = 3
lightMortar.ClipReloadTime = 6
lightMortar.ImpactEffect = MelonCommander.Utility.String.Decorate("explosion_small")
lightMortar.Homing = false
lightMortar.Radius = 120.0
lightMortar.NeedsLineOfSight = false
lightMortar.LaunchForce = 800
lightMortar.DoLob = true
lightMortar.ProjectileModel = "models/props_phx/cannonball.mdl"
lightMortar.ClipReloadSound = "weapons/m249/m249_boxout.wav"
lightMortar.FlipRotation = false
lightMortar.ProjectileScale = 0.3

lightMortar.FireSounds = {
  "weapons/ar2/npc_ar2_altfire.wav"
}

lightMortar.Model = "models/weapons/w_rocket_launcher.mdl"
