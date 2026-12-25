-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/factions/empire.lua
local empire = MelonCommander.RegisterFactionTemplate(
  MelonCommander.Expansions.Base.Faction.Empire
)

empire.DisplayName = "Empire"
empire.Description = "A faction that relies on building a heavily fortified and defended base, defeating its foes through the use of powerful artillery."

empire.StartingUnit = MelonCommander.Expansions.Base.Unit.ConquestCommandCenter

empire.AvailableUnits = {
  -- Units

  MelonCommander.Expansions.Base.Unit.Guardian,
  MelonCommander.Expansions.Base.Unit.Medic,
  MelonCommander.Expansions.Base.Unit.Missile,
  MelonCommander.Expansions.Base.Unit.Sniper,
  MelonCommander.Expansions.Base.Unit.LightMortar,
  MelonCommander.Expansions.Base.Unit.HeavyMortar,
  MelonCommander.Expansions.Base.Unit.Earthshaker,
  MelonCommander.Expansions.Base.Unit.AdvancedFlak,
  MelonCommander.Expansions.Base.Unit.ListeningOutpost,
  MelonCommander.Expansions.Base.Unit.MobileForcefieldGenerator,

  -- Buildings

  MelonCommander.Expansions.Base.Unit.Sentry,
  MelonCommander.Expansions.Base.Unit.FireBase,
  MelonCommander.Expansions.Base.Unit.WaterWell,
  MelonCommander.Expansions.Base.Unit.WaterPump,
  MelonCommander.Expansions.Base.Unit.HealingStation,
  MelonCommander.Expansions.Base.Unit.Radar,
  MelonCommander.Expansions.Base.Unit.ForcefieldGenerator,

  MelonCommander.Expansions.Base.Unit.Tremor,

  MelonCommander.Expansions.Base.Unit.GuardianFactory,
  MelonCommander.Expansions.Base.Unit.MedicFactory,
  MelonCommander.Expansions.Base.Unit.LightMortarFactory,
  MelonCommander.Expansions.Base.Unit.HeavyMortarFactory,
  MelonCommander.Expansions.Base.Unit.EarthshakerFactory,
  MelonCommander.Expansions.Base.Unit.MissileFactory,
  MelonCommander.Expansions.Base.Unit.SniperFactory,
  MelonCommander.Expansions.Base.Unit.AdvancedFlakFactory,

  -- Construction

  unpack(MelonCommander.GetAvailableProps())
}

