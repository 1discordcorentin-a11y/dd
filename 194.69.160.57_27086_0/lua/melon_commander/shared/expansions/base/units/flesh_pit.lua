-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/flesh_pit.lua
local fleshPit = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.FleshPit
)

fleshPit.DisplayName = "Flesh Pit"
fleshPit.Description = [[
  Produces abominations.

  Amalgamation of melon flesh and concrete. Can you hear heartbeats of those who is stuck inside there?
]]

fleshPit.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building
}

fleshPit.Category = MelonCommander.UnitCategory.Buildings

fleshPit.Buildable = true
fleshPit.BuildCost = 0
fleshPit.BuildTime = 0.0

fleshPit.SpawnOffset = Vector(0, 0, 0)
fleshPit.SpaceRequired = 140

fleshPit.Healable = false
fleshPit.Selectable = false
fleshPit.Sellable = false
fleshPit.CanBeTurret = false

fleshPit.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_wasteland/antlionhill.mdl",
    Material = "models/flesh"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE,
    DisableCollisions = true
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 1300,
    DeathFX = {
      Sounds = {
        "physics/flesh/flesh_squishy_impact_hard3.wav",
        "physics/flesh/flesh_squishy_impact_hard2.wav",
        "physics/flesh/flesh_squishy_impact_hard1.wav",
        "physics/flesh/flesh_bloody_break.wav"
      },

      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Factory, {
    ProducedUnitIdentifier = MelonCommander.Expansions.Base.Unit.Abomination,
    MaxUnits = 10,
    ProduceOffset = Vector(200, 10, 0),
    ProduceSound = "physics/flesh/flesh_bloody_impact_hard1.wav"
  })
}

