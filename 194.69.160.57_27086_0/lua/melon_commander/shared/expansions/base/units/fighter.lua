-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/fighter.lua
local fighter = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Fighter
)

fighter.DisplayName = "Fighter"
fighter.Description = [[
  A plane armed with medium turret. Needs nearby outpost to recharge.

  — Alpha one, shoot this riper to pieces.
]]

fighter.Category = MelonCommander.UnitCategory.Units

fighter.Flags = {
  MelonCommander.UnitFlags.Air
}

fighter.Buildable = true
fighter.BuildCost = 400
fighter.BuildTime = 20.0

fighter.ShouldFaceMoveTarget = true

fighter.SpawnOffset = Vector(0, 0, 10)
fighter.SpawnRotation = 136

fighter.Transportable = false
fighter.CanBeTurret = false

fighter.Weapon = MelonCommander.Expansions.Base.Weapon.Interceptor
fighter.Locomotor = MelonCommander.Expansions.Base.Locomotor.FastPlane

fighter.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/hunter/plates/tri1x1.mdl",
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

