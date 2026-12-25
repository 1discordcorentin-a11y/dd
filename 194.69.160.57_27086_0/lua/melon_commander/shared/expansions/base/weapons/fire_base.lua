-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/fire_base.lua
local fireBase = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.FireBase
)

fireBase.Type = MelonCommander.WeaponType.Projectile
fireBase.MaxRange = 600.0
fireBase.Damage = 40
fireBase.FireDelay = 6
fireBase.ClipSize = MelonCommander.InfiniteClip
fireBase.ImpactEffect = MelonCommander.Utility.String.Decorate("explosion")
fireBase.Homing = false
fireBase.Radius = 150.0
fireBase.NeedsLineOfSight = false
fireBase.LaunchForce = 800
fireBase.DoLob = true
fireBase.ProjectileModel = "models/props_phx/misc/potato.mdl"
fireBase.FlipRotation = false
fireBase.ProjectileScale = 1
fireBase.ProjectileTrail = "trails/smoke"
fireBase.QuickNoCollide = true

fireBase.FireSounds = {
  "weapons/irifle/irifle_fire2.wav"
}

fireBase.Model = "models/props_combine/combine_mortar01a.mdl"
