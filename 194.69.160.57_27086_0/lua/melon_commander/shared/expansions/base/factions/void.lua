-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/factions/void.lua
local void = MelonCommander.RegisterFactionTemplate(
  MelonCommander.Expansions.Base.Faction.Void
)

void.DisplayName = "Void"
void.Description = "A faction that relies on invisibility, close-up combat, deadly poisons, and underground tunnel networks."

void.StartingUnit = MelonCommander.Expansions.Base.Unit.RepulsiveCommandCenter

void.AvailableUnits = {
  -- Units

  MelonCommander.Expansions.Base.Unit.StealthScout,
  MelonCommander.Expansions.Base.Unit.VoidCharge,
  MelonCommander.Expansions.Base.Unit.HighExplosiveBomb,
  MelonCommander.Expansions.Base.Unit.BattleMedic,
  MelonCommander.Expansions.Base.Unit.CombatShotgunner,
  MelonCommander.Expansions.Base.Unit.Missile,
  MelonCommander.Expansions.Base.Unit.Mammoth,
  MelonCommander.Expansions.Base.Unit.GasMortar,
  MelonCommander.Expansions.Base.Unit.Mole,
  MelonCommander.Expansions.Base.Unit.Flak,
  MelonCommander.Expansions.Base.Unit.Engineer,
  MelonCommander.Expansions.Base.Unit.MobileForcefieldGenerator,

  -- Buildings

  MelonCommander.Expansions.Base.Unit.Turret,
  MelonCommander.Expansions.Base.Unit.WaterWell,
  MelonCommander.Expansions.Base.Unit.WaterPump,
  MelonCommander.Expansions.Base.Unit.HealingStation,
  MelonCommander.Expansions.Base.Unit.Radar,
  MelonCommander.Expansions.Base.Unit.ForcefieldGenerator,
  MelonCommander.Expansions.Base.Unit.StealthGenerator,

  MelonCommander.Expansions.Base.Unit.Infection,

  MelonCommander.Expansions.Base.Unit.StealthScoutFactory,
  MelonCommander.Expansions.Base.Unit.VoidChargeFactory,
  MelonCommander.Expansions.Base.Unit.HighExplosiveBombFactory,
  MelonCommander.Expansions.Base.Unit.BattleMedicFactory,
  MelonCommander.Expansions.Base.Unit.CombatShotgunnerFactory,
  MelonCommander.Expansions.Base.Unit.MissileFactory,
  MelonCommander.Expansions.Base.Unit.MammothFactory,
  MelonCommander.Expansions.Base.Unit.GasMortarFactory,
  MelonCommander.Expansions.Base.Unit.FlakFactory,

  -- Construction

  unpack(MelonCommander.GetAvailableProps())
}

