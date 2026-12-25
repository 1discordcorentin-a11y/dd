-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/combat_shotgun.lua
local combatShotgun = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.CombatShotgun
)

combatShotgun.Type = MelonCommander.WeaponType.HitScan
combatShotgun.MaxRange = 350.0
combatShotgun.Damage = 25
combatShotgun.FireDelay = 0.8
combatShotgun.ClipSize = 4
combatShotgun.ClipReloadTime = 3
combatShotgun.TracerEffect = MelonCommander.Utility.String.Decorate("buckshot_tracer")
combatShotgun.Radius = 20.0
combatShotgun.ClipReloadSound = "weapons/xm1014/xm1014_insertshell.wav"
combatShotgun.FlipRotation = true
combatShotgun.FireSounds = {
  "weapons/xm1014/xm1014-1.wav"
}

combatShotgun.Model = "models/weapons/w_shot_xm1014.mdl"
