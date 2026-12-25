-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/transport.lua
local transport = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Transport
)

transport.DisplayName = "Transport"
transport.Description = [[
  A moving transport that can carry 7 units. Interact with it to board/evacuate units. Comes with a little turret.

  With a dozen lifeless melon bodies donated to science Vanilla came to conclusion that round objects cannot be easily run over by transport. Then they gave up and installed light turret.
]]

transport.Flags = {
  MelonCommander.UnitFlags.Ground
}

transport.Category = MelonCommander.UnitCategory.Units

transport.Buildable = true
transport.BuildCost = 400
transport.BuildTime = 30.0

transport.SpaceRequired = 20
transport.SpawnOffset = Vector(0, 0, 20)

transport.Sellable = false
transport.Healable = false
transport.Transportable = false
transport.CanBeTurret = false

transport.ShouldFaceMoveTarget = true

transport.Locomotor = MelonCommander.Expansions.Base.Locomotor.FastGround
transport.Weapon = MelonCommander.Expansions.Base.Weapon.SmallPistol

transport.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/wheebarrow01a.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    Upright = true,
    AngularDamping = 10,
    UseBoundingBox = true,
    PhysProp = {
      GravityToggle = true,
      Material = "ice"
    }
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
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.UnitTransport, {
    AffectRadius = 80,
    UseDelay = 2.0,
    Cap = 7
  })
}

