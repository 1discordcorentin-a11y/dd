-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/props.lua
function MelonCommander.RegisterProp(identifier, name, model, cost, time, health)
  local prop = MelonCommander.RegisterUnitTemplate(identifier)

  prop.DisplayName = name
  prop.Description = [[
    A prop to build your base with.
  ]]

  prop.Category = MelonCommander.UnitCategory.Construction

  prop.Flags = {
    MelonCommander.UnitFlags.Ground,
    MelonCommander.UnitFlags.Prop,
    MelonCommander.UnitFlags.Weldable
  }

  prop.Buildable = true
  prop.BuildCost = cost
  prop.BuildTime = time

  prop.SpaceRequired = nil
  prop.SpawnOffset = Vector(0, 0, 0)

  prop.Healable = false
  prop.Selectable = false
  prop.CanBeTurret = false

  prop.Components = {
    MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
      Model = model,
      Material = "models/debug/debugwhite"
    }),
    MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
      MoveType = MOVETYPE_NONE
    }),
    MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
      MaxHealth = health,
      DeathFX = {
        Sounds = {
          "physics/concrete/boulder_impact_hard1.wav",
          "physics/concrete/boulder_impact_hard2.wav",
          "physics/concrete/boulder_impact_hard3.wav",
          "physics/concrete/boulder_impact_hard4.wav",
          "physics/concrete/concrete_break2.wav",
          "physics/concrete/concrete_break3.wav"
        },
        Effect = MelonCommander.Utility.String.Decorate("destroy_prop")
      }
    })
  }

  return prop
end

function MelonCommander.GetAvailableProps()
  return {
    MelonCommander.Expansions.Base.Unit.FadingGate,
    MelonCommander.Expansions.Base.Unit.Wall,
    MelonCommander.Expansions.Base.Unit.HalfWall,
    MelonCommander.Expansions.Base.Unit.ConcreteBarrier,
    MelonCommander.Expansions.Base.Unit.Barricade,
    MelonCommander.Expansions.Base.Unit.Fence,
    MelonCommander.Expansions.Base.Unit.Booth,
    MelonCommander.Expansions.Base.Unit.Plate
  }
end

MelonCommander.RegisterProp(
  MelonCommander.Expansions.Base.Unit.Wall,
  "Wall", 
  "models/props_lab/blastdoor001c.mdl", 
  70, 
  20.0, 
  450
)

MelonCommander.RegisterProp(
  MelonCommander.Expansions.Base.Unit.HalfWall,
  "Half Wall", 
  "models/props_lab/blastdoor001b.mdl", 
  35, 
  20.0, 
  450
)

MelonCommander.RegisterProp(
  MelonCommander.Expansions.Base.Unit.ConcreteBarrier,
  "Concrete Barrier", 
  "models/props_c17/concrete_barrier001a.mdl", 
  20, 
  8.0, 
  200
)

local barricade = MelonCommander.RegisterProp(
  MelonCommander.Expansions.Base.Unit.Barricade, 
  "Barricade", 
  "models/props_wasteland/barricade002a.mdl", 
  10, 
  4.0, 
  160
)

barricade.SpawnOffset = nil
barricade.SpawnRotation = 90

local fence = MelonCommander.RegisterProp(
  MelonCommander.Expansions.Base.Unit.Fence,
  "Fence",
  "models/props_wasteland/wood_fence01a.mdl",
  60,
  8.0,
  170
)

fence.SpawnOffset = Vector(0, 0, 68.5)
fence.SpawnRotation = 90

local booth = MelonCommander.RegisterProp(
  MelonCommander.Expansions.Base.Unit.Booth,
  "Booth",
  "models/props_combine/combine_booth_short01a.mdl",
  100,
  15.0,
  600.0
)

booth.SpawnOffset = Vector(0, 0, 30.5)
booth.SpawnRotation = 0

local plate = MelonCommander.RegisterProp(
  MelonCommander.Expansions.Base.Unit.Plate,
  "Plate",
  "models/hunter/plates/plate2x2.mdl",
  100,
  15.0,
  600.0
)

plate.SpawnOffset = Vector(0, 0, 0.0)
plate.SpawnRotation = 0

