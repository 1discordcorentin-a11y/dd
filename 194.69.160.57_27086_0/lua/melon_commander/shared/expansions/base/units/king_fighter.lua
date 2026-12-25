-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/king_fighter.lua
local kingFighter = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.KingFighter
)

kingFighter.DisplayName = "King Fighter"
kingFighter.Description = [[
  A plane armed with heavy turret. Needs nearby outpost to recharge.

  Falcons spend at least a year in aviasimulators just to sit inside one of these, y'know?
]]

kingFighter.Category = MelonCommander.UnitCategory.Units

kingFighter.Flags = {
  MelonCommander.UnitFlags.Air
}

kingFighter.Buildable = true
kingFighter.BuildCost = 400
kingFighter.BuildTime = 25.0
kingFighter.CanBeTurret = false

kingFighter.SpawnOffset = Vector(0, 0, 10)
kingFighter.SpawnRotation = 45

kingFighter.Transportable = false

kingFighter.ShouldFaceMoveTarget = true

kingFighter.Weapon = MelonCommander.Expansions.Base.Weapon.HeavyInterceptor
kingFighter.Locomotor = MelonCommander.Expansions.Base.Locomotor.FastPlane

kingFighter.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_phx/construct/metal_plate1_tri.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    AngularDamping = 999999.0,
    NoAngularVelocity = true
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 80,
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
  })
}

