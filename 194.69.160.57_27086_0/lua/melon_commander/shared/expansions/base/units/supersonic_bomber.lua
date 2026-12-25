-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/supersonic_bomber.lua
local supersonicBomber = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.SupersonicBomber
)

supersonicBomber.DisplayName = "Supersonic Bomber"
supersonicBomber.Description = [[
  Fast plane that carries 1 bomb, has 40% chance to evade attacks.

  Built for tactical precision bombings, Falcon R&D is proud of this one. 
]]

supersonicBomber.Category = MelonCommander.UnitCategory.Units

supersonicBomber.Flags = {
  MelonCommander.UnitFlags.Air
}

supersonicBomber.Buildable = true
supersonicBomber.BuildCost = 1300
supersonicBomber.BuildTime = 60.0

supersonicBomber.SpawnOffset = Vector(0, 0, 10)
supersonicBomber.SpawnRotation = 180

supersonicBomber.ShouldFaceMoveTarget = true

supersonicBomber.Transportable = false
supersonicBomber.CanBeTurret = false

supersonicBomber.Weapon = MelonCommander.Expansions.Base.Weapon.HeavyBomber
supersonicBomber.Locomotor = MelonCommander.Expansions.Base.Locomotor.VeryFastPlane

supersonicBomber.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/hunter/triangles/trapezium.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    AngularDamping = 999999.0,
    NoAngularVelocity = true
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 80,
    MissChance = 40,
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
    Trail = "trails/plasma",
    StartWidth = 20,
    EndWidth = 11,
    LifeTime = 6
  })
}

