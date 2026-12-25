-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/chinook.lua
local chinook = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Chinook
)

chinook.DisplayName = "Chinook"
chinook.Description = [[
  A flying transport that can contain up to 7 units. Interact with it to board/evacuate units.

  Do not ask how it flies.
]]

chinook.Category = MelonCommander.UnitCategory.Units

chinook.Flags = {
  MelonCommander.UnitFlags.Air
}

chinook.Buildable = true
chinook.BuildCost = 450
chinook.BuildTime = 35.0

chinook.ShouldFaceMoveTarget = true

chinook.Sellable = false
chinook.Healable = false
chinook.Transportable = false
chinook.CanBeTurret = false

chinook.SpawnOffset = Vector(0, 0, 10)

chinook.Locomotor = MelonCommander.Expansions.Base.Locomotor.RegularAir

chinook.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_docks/dock01_cleat01a.mdl",
    Material = "models/debug/debugwhite",
    Scale = 2.5
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    AngularDamping = 999999.0,
    NoAngularVelocity = true
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 200,
    DeathFX = {
      Sounds = {
        "phx/epicmetal_hard1.wav",
        "phx/epicmetal_hard2.wav",
        "phx/epicmetal_hard3.wav",
        "phx/epicmetal_hard4.wav",
        "phx/epicmetal_hard5.wav",
        "phx/epicmetal_hard6.wav",
        "phx/epicmetal_hard7.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("metal_death")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Trail, {
    Trail = "trails/laser",
    StartWidth = 14,
    EndWidth = 8,
    LifeTime = 4
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.UnitTransport, {
    AffectRadius = 80,
    HorizontalRadius = true,
    UseDelay = 5.0,
    Cap = 7,
    RallyUnder = true
  })
}

