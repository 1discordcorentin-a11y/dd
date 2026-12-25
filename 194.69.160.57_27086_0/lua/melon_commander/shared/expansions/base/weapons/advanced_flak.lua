-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/advanced_flak.lua
local advancedFlak = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.AdvancedFlak
)

advancedFlak.Type = MelonCommander.WeaponType.HitScan
advancedFlak.MaxRange = 980.0
advancedFlak.Damage = 21
advancedFlak.FireDelay = 0.4
advancedFlak.Radius = 50.0
advancedFlak.ClipSize = 10
advancedFlak.ClipReloadTime = 3
advancedFlak.ImpactEffect = MelonCommander.Utility.String.Decorate("flak_explosion")
advancedFlak.TracerEffect = MelonCommander.Utility.String.Decorate("advanced_flak_tracer")
advancedFlak.ClipReloadSound = "weapons/ar2/ar2_reload.wav"

advancedFlak.TargetFlags = {
  MelonCommander.UnitFlags.Air
}

advancedFlak.FireSounds = {
  "npc/strider/strider_minigun.wav",
  "npc/strider/strider_minigun2.wav"
}

advancedFlak.Model = "models/weapons/w_irifle.mdl"
