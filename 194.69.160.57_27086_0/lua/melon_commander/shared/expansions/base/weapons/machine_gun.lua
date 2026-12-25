-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/machine_gun.lua
local machineGun = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.MachineGun
)

machineGun.TargetFlags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Air
}

machineGun.Type = MelonCommander.WeaponType.HitScan
machineGun.MaxRange = 340.0
machineGun.Damage = 18
machineGun.FireDelay = 0.3
machineGun.ClipSize = MelonCommander.InfiniteClip
machineGun.TracerEffect = MelonCommander.Utility.String.Decorate("regular_tracer")
machineGun.FlipRotation = true
machineGun.FireSounds = {
  "weapons/m249/m249-1.wav"
}

machineGun.Model = "models/weapons/w_mach_m249para.mdl"
