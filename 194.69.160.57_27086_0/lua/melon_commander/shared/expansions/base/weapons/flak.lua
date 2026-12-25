-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/flak.lua
local flak = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.Flak
)

flak.Type = MelonCommander.WeaponType.HitScan
flak.MaxRange = 980.0
flak.Damage = 18
flak.FireDelay = 0.65
flak.Radius = 50.0
flak.ClipSize = 7
flak.ClipReloadTime = 6
flak.ImpactEffect = MelonCommander.Utility.String.Decorate("flak_explosion")
flak.TracerEffect = MelonCommander.Utility.String.Decorate("flak_tracer")
flak.ClipReloadSound = "weapons/ar2/ar2_reload.wav"

flak.TargetFlags = {
  MelonCommander.UnitFlags.Air
}

flak.FireSounds = {
  "npc/strider/strider_minigun.wav",
  "npc/strider/strider_minigun2.wav"
}

flak.Model = "models/weapons/w_irifle.mdl"
