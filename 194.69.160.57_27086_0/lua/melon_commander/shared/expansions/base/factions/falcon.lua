-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/factions/falcon.lua
local falcon = MelonCommander.RegisterFactionTemplate(
  MelonCommander.Expansions.Base.Faction.Falcon
)

falcon.DisplayName = "Falcon"
falcon.Description = "A faction that relies on air superiority and technology."

falcon.StartingUnit = MelonCommander.Expansions.Base.Unit.AirforceCommandCenter

falcon.AvailableUnits = {
  -- Units

  MelonCommander.Expansions.Base.Unit.LaserScout,
  MelonCommander.Expansions.Base.Unit.Medic,
  MelonCommander.Expansions.Base.Unit.Ranger,
  MelonCommander.Expansions.Base.Unit.AssaultJetpack,
  MelonCommander.Expansions.Base.Unit.Bomb,
  MelonCommander.Expansions.Base.Unit.LaserSniper,
  MelonCommander.Expansions.Base.Unit.Missile,
  MelonCommander.Expansions.Base.Unit.Flak,
  MelonCommander.Expansions.Base.Unit.Engineer,
  MelonCommander.Expansions.Base.Unit.MobileForcefieldGenerator,
  MelonCommander.Expansions.Base.Unit.Chinook,
  MelonCommander.Expansions.Base.Unit.Mothership,
  MelonCommander.Expansions.Base.Unit.KingFighter,
  MelonCommander.Expansions.Base.Unit.SupersonicBomber,

  -- Buildings

  MelonCommander.Expansions.Base.Unit.Turret,
  MelonCommander.Expansions.Base.Unit.WaterWell,
  MelonCommander.Expansions.Base.Unit.WaterPump,
  MelonCommander.Expansions.Base.Unit.HealingStation,
  MelonCommander.Expansions.Base.Unit.Radar,
  MelonCommander.Expansions.Base.Unit.ForcefieldGenerator,

  MelonCommander.Expansions.Base.Unit.IonCannon,

  MelonCommander.Expansions.Base.Unit.LaserScoutFactory,
  MelonCommander.Expansions.Base.Unit.AssaultJetpackFactory,
  MelonCommander.Expansions.Base.Unit.RangerFactory,
  MelonCommander.Expansions.Base.Unit.MedicFactory,
  MelonCommander.Expansions.Base.Unit.BombFactory,
  MelonCommander.Expansions.Base.Unit.LaserSniperFactory,
  MelonCommander.Expansions.Base.Unit.MissileFactory,
  MelonCommander.Expansions.Base.Unit.FlakFactory,
  MelonCommander.Expansions.Base.Unit.MothershipFactory,
  MelonCommander.Expansions.Base.Unit.KingFighterFactory,
  MelonCommander.Expansions.Base.Unit.SupersonicBomberFactory,

  -- Construction

  unpack(MelonCommander.GetAvailableProps())
}

