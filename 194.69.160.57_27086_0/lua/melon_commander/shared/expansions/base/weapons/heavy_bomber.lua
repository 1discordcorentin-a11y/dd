-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/heavy_bomber.lua
local heavyBomber = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.HeavyBomber
)

heavyBomber.Type = MelonCommander.WeaponType.Projectile
heavyBomber.MaxRange = 550.0
heavyBomber.Damage = 450
heavyBomber.FireDelay = 0
heavyBomber.ClipSize = 1
heavyBomber.ClipReloadTime = 30
heavyBomber.ImpactEffect = MelonCommander.Utility.String.Decorate("explosion")
heavyBomber.Homing = false
heavyBomber.Radius = 75
heavyBomber.RadiusFalloffFactor = 0.2
heavyBomber.LaunchForce = 500
heavyBomber.ProjectileModel = "models/props_phx/ww2bomb.mdl"
heavyBomber.FlipRotation = false
heavyBomber.NeedsLineOfSight = false
heavyBomber.ProjectileScale = 0.5
heavyBomber.ProjectileTrail = "trails/smoke"
heavyBomber.ReloadOnlyWithinOutpost = true

heavyBomber.FireSounds = {
  "npc/combine_soldier/zipline_clip1.wav",
  "npc/combine_soldier/zipline_clip2.wav"
}

heavyBomber.Model = "models/weapons/w_rocket_launcher.mdl"
