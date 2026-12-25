-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/smg.lua
local smg = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.SMG
)

smg.Type = MelonCommander.WeaponType.HitScan
smg.MaxRange = 350.0
smg.Damage = 15
smg.FireDelay = 0.3
smg.ClipSize = 20
smg.ClipReloadTime = 5
smg.TracerEffect = MelonCommander.Utility.String.Decorate("regular_tracer")
smg.ClipReloadSound = "weapons/smg1/smg1_reload.wav"
smg.FlipRotation = true

smg.FireSounds = {
  "weapons/smg1/npc_smg1_fire1.wav"
}

smg.Model = "models/weapons/w_smg1.mdl"
