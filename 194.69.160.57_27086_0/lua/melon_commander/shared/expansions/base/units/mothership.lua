-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/mothership.lua
local mothership = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Mothership
)

mothership.DisplayName = "Mothership"
mothership.Description = [[
  A flying unit that spawns up to 7 mosquitos around itself. Mosquitos are small, weak flying drones that swarm the enemy.

  — We're going to ruin somebody's day.
]]

mothership.Category = MelonCommander.UnitCategory.Units

mothership.Flags = {
  MelonCommander.UnitFlags.Air
}

mothership.Buildable = true
mothership.BuildCost = 1800
mothership.BuildTime = 80.0
mothership.CanBeTurret = false

mothership.SpawnOffset = Vector(0, 0, 10)
mothership.SpawnRotation = 45

mothership.ShouldFaceMoveTarget = true

mothership.Transportable = false

mothership.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowPlane

mothership.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_phx/construct/metal_plate4x4_tri.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    AngularDamping = 999999.0,
    NoAngularVelocity = true
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 500,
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
    Trail = "trails/physbeam",
    StartWidth = 20,
    EndWidth = 11,
    LifeTime = 6
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Factory, {
    ProducedUnitIdentifier = MelonCommander.Expansions.Base.Unit.Mosquito,
    MaxUnits = 7,
    ProduceOffset = Vector(0, 0, -10.0),
    ProducedUnitsFollowFactory = true,
    MaxFollowDistance = 1100.0,
    BuildTimeMultiplier = 0.5
  })
}

