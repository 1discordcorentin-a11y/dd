-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/bomber.lua
local bomber = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Bomber
)

bomber.DisplayName = "Bomber"
bomber.Description = [[
  Big plane with bombs inside.

  — I love smell of napalm in the morning.
]]

bomber.Category = MelonCommander.UnitCategory.Units

bomber.Flags = {
  MelonCommander.UnitFlags.Air
}

bomber.Buildable = true
bomber.BuildCost = 800
bomber.BuildTime = 50.0

bomber.SpawnOffset = Vector(0, 0, 10)
bomber.SpawnRotation = 45

bomber.Transportable = false
bomber.CanBeTurret = false

bomber.ShouldFaceMoveTarget = true

bomber.Weapon = MelonCommander.Expansions.Base.Weapon.Bomber
bomber.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowPlane

bomber.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_phx/construct/metal_plate2x2_tri.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    AngularDamping = 999999.0,
    NoAngularVelocity = true
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 100,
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
    StartWidth = 20,
    EndWidth = 11,
    LifeTime = 6
  })
}

