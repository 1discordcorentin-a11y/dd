-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/small_pistol.lua
local smallPistol = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.SmallPistol
)

smallPistol.Type = MelonCommander.WeaponType.HitScan
smallPistol.MaxRange = 200.0
smallPistol.Damage = 3
smallPistol.FireDelay = 0.35
smallPistol.ClipSize = 8
smallPistol.ClipReloadTime = 1.5
smallPistol.TracerEffect = MelonCommander.Utility.String.Decorate("small_tracer")
smallPistol.ClipReloadSound = "weapons/pistol/pistol_reload1.wav"

smallPistol.FireSounds = {
  "weapons/pistol/pistol_fire2.wav"
}

smallPistol.Model = "models/weapons/w_pistol.mdl"

