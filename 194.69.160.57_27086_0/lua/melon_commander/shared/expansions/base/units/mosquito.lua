-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/mosquito.lua
local mosquito = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Mosquito
)

mosquito.DisplayName = "Mosquito"
mosquito.Description = [[
  A weak flying unit that deals very little damage.

  A little UAV that is simple in producing.
]]

mosquito.Category = MelonCommander.UnitCategory.Units

mosquito.Flags = {
  MelonCommander.UnitFlags.Air
}

mosquito.Selectable = false
mosquito.Sellable = false
mosquito.Healable = false
mosquito.CanBeTurret = false

mosquito.Buildable = true
mosquito.BuildCost = 0
mosquito.BuildTime = 10

mosquito.Transportable = false

mosquito.SpawnOffset = Vector(0, 0, 0)
mosquito.SpawnRotation = 45

mosquito.ShouldFaceMoveTarget = true

mosquito.Weapon = MelonCommander.Expansions.Base.Weapon.LightInterceptor
mosquito.Locomotor = MelonCommander.Expansions.Base.Locomotor.FastPlaneCircling

mosquito.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/hunter/triangles/05x05.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    AngularDamping = 999999.0,
    NoAngularVelocity = true
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 30,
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
    LifeTime = 2
  })
}

