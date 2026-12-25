-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/bomber.lua
local bomber = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.Bomber
)

bomber.Type = MelonCommander.WeaponType.Projectile
bomber.MaxRange = 550.0
bomber.Damage = 250
bomber.FireDelay = 3
bomber.ClipSize = 3
bomber.ClipReloadTime = 20
bomber.ImpactEffect = MelonCommander.Utility.String.Decorate("explosion")
bomber.Homing = false
bomber.Radius = 250.0
bomber.LaunchForce = 400
bomber.ProjectileModel = "models/props_phx/ww2bomb.mdl"
bomber.FlipRotation = false
bomber.NeedsLineOfSight = false
bomber.ProjectileScale = 0.5
bomber.ProjectileTrail = "trails/smoke"
bomber.ReloadOnlyWithinOutpost = true

bomber.FireSounds = {
  "npc/combine_soldier/zipline_clip1.wav",
  "npc/combine_soldier/zipline_clip2.wav"
}

bomber.Model = "models/weapons/w_rocket_launcher.mdl"
