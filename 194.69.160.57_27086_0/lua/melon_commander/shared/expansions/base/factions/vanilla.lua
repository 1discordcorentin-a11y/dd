-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/factions/vanilla.lua
local vanilla = MelonCommander.RegisterFactionTemplate(
  MelonCommander.Expansions.Base.Faction.Vanilla
)

vanilla.DisplayName = "Vanilla"
vanilla.Description = "A balanced faction that is moderately efficient in all play styles."

vanilla.StartingUnit = MelonCommander.Expansions.Base.Unit.CommandCenter

vanilla.AvailableUnits = {
  -- Units

  MelonCommander.Expansions.Base.Unit.Scout,
  MelonCommander.Expansions.Base.Unit.Jetpack,
  MelonCommander.Expansions.Base.Unit.Marine,
  MelonCommander.Expansions.Base.Unit.Medic,
  MelonCommander.Expansions.Base.Unit.Bomb,
  MelonCommander.Expansions.Base.Unit.Gunner,
  MelonCommander.Expansions.Base.Unit.Sniper,
  MelonCommander.Expansions.Base.Unit.Missile,
  MelonCommander.Expansions.Base.Unit.Shotgunner,
  MelonCommander.Expansions.Base.Unit.Mortar,
  MelonCommander.Expansions.Base.Unit.Flak,
  MelonCommander.Expansions.Base.Unit.Transport,
  MelonCommander.Expansions.Base.Unit.Engineer,
  MelonCommander.Expansions.Base.Unit.MobileForcefieldGenerator,
  MelonCommander.Expansions.Base.Unit.Fighter,
  MelonCommander.Expansions.Base.Unit.Bomber,

  -- Buildings

  MelonCommander.Expansions.Base.Unit.Turret,
  MelonCommander.Expansions.Base.Unit.WaterWell,
  MelonCommander.Expansions.Base.Unit.WaterPump,
  MelonCommander.Expansions.Base.Unit.HealingStation,
  MelonCommander.Expansions.Base.Unit.Radar,
  MelonCommander.Expansions.Base.Unit.ForcefieldGenerator,

  MelonCommander.Expansions.Base.Unit.MeloniumRocket,

  MelonCommander.Expansions.Base.Unit.ScoutFactory,
  MelonCommander.Expansions.Base.Unit.JetpackFactory,
  MelonCommander.Expansions.Base.Unit.MarineFactory,
  MelonCommander.Expansions.Base.Unit.MedicFactory,
  MelonCommander.Expansions.Base.Unit.BombFactory,
  MelonCommander.Expansions.Base.Unit.GunnerFactory,
  MelonCommander.Expansions.Base.Unit.SniperFactory,
  MelonCommander.Expansions.Base.Unit.MissileFactory,
  MelonCommander.Expansions.Base.Unit.ShotgunnerFactory,
  MelonCommander.Expansions.Base.Unit.MortarFactory,
  MelonCommander.Expansions.Base.Unit.FlakFactory,
  MelonCommander.Expansions.Base.Unit.FighterFactory,
  MelonCommander.Expansions.Base.Unit.BomberFactory,

  -- Construction

  unpack(MelonCommander.GetAvailableProps())
}

