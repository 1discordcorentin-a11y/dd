-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/gas_mortar.lua
local gasMortar = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.GasMortar
)

gasMortar.Type = MelonCommander.WeaponType.Projectile
gasMortar.MaxRange = 800.0
gasMortar.Damage = 25
gasMortar.FireDelay = 0
gasMortar.ClipSize = 1
gasMortar.ClipReloadTime = 8
gasMortar.ImpactEffect = MelonCommander.Utility.String.Decorate("explosion_toxic")
gasMortar.Homing = false
gasMortar.Radius = 120.0
gasMortar.NeedsLineOfSight = false
gasMortar.LaunchForce = 800
gasMortar.DoLob = true
gasMortar.ProjectileModel = "models/props_phx/misc/smallcannonball.mdl"
gasMortar.ClipReloadSound = "weapons/m249/m249_boxout.wav"
gasMortar.ProjectileTrail = "trails/plasma"
gasMortar.FlipRotation = false
gasMortar.QuickNoCollide = true

gasMortar.CreateEntityAtImpact = "ent_melon_commander_gas"

gasMortar.FireSounds = {
  "weapons/mortar/mortar_fire1.wav"
}

gasMortar.Model = "models/weapons/w_rocket_launcher.mdl"
