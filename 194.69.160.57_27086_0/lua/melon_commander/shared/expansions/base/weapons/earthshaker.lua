-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/earthshaker.lua
local earthshaker = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.Earthshaker
)

earthshaker.Type = MelonCommander.WeaponType.Projectile
earthshaker.MaxRange = 1100.0
earthshaker.Damage = 0
earthshaker.FireDelay = 0
earthshaker.ClipSize = 1
earthshaker.ClipReloadTime = 10
earthshaker.Homing = false
earthshaker.Radius = 0.0
earthshaker.NeedsLineOfSight = false
earthshaker.LaunchForce = 1100
earthshaker.DoLob = true
earthshaker.ProjectileModel = "models/props_phx/ww2bomb.mdl"
earthshaker.ClipReloadSound = "weapons/m249/m249_boxout.wav"
earthshaker.ProjectileTrail = "trails/smoke"
earthshaker.FlipRotation = false
earthshaker.QuickNoCollide = true

earthshaker.CreateEntityAtImpact = "ent_melon_commander_tremor_shell"

earthshaker.FireSounds = {
  "weapons/irifle/irifle_fire2.wav"
}

earthshaker.Model = "models/weapons/w_rocket_launcher.mdl"
