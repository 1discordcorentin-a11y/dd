-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/weapons/energy_bomb.lua
local energyBomb = MelonCommander.RegisterWeaponTemplate(
  MelonCommander.Expansions.Base.Weapon.EnergyBomb
)

energyBomb.Type = MelonCommander.WeaponType.HitScan
energyBomb.MaxRange = 60.0
energyBomb.AggroRange = 150.0
energyBomb.Damage = 60.0
energyBomb.Radius = 80.0
energyBomb.FireDelay = 0.0
energyBomb.ClipSize = 1
energyBomb.ClipReloadTime = 999999.0
energyBomb.IsSuicide = true
energyBomb.NeedsLineOfSight = false
energyBomb.ShootEffect = MelonCommander.Utility.String.Decorate("explosion_void")
energyBomb.LeapAtTarget = true
energyBomb.LeapSpeed = 5

energyBomb.FireSounds = {
  "ambient/energy/newspark01.wav",
  "ambient/energy/newspark02.wav",
  "ambient/energy/newspark03.wav",
  "ambient/energy/newspark04.wav",
  "ambient/energy/newspark05.wav",
  "ambient/energy/newspark06.wav",
  "ambient/energy/newspark07.wav",
  "ambient/energy/newspark08.wav",
  "ambient/energy/newspark09.wav"
}

