-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/mobile_forcefield_generator.lua
local mobileForcefieldGenerator = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.MobileForcefieldGenerator
)

mobileForcefieldGenerator.DisplayName = "Mobile Forcefield"
mobileForcefieldGenerator.Description = [[
  This unit generates a small shield around itself that dissolves enemy projectiles.
  It has a limited charge but slowly regenerates.
]]

mobileForcefieldGenerator.Flags = {
  MelonCommander.UnitFlags.Ground
}

mobileForcefieldGenerator.Category = MelonCommander.UnitCategory.Units

mobileForcefieldGenerator.Healable = false
mobileForcefieldGenerator.CanBeTurret = false

mobileForcefieldGenerator.Buildable = true
mobileForcefieldGenerator.BuildCost = 1000
mobileForcefieldGenerator.BuildTime = 20.0

mobileForcefieldGenerator.SpawnOffset = Vector(0, 0, 18)

mobileForcefieldGenerator.Locomotor = MelonCommander.Expansions.Base.Locomotor.RegularGround

mobileForcefieldGenerator.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/mechanics/wheels/wheel_extruded_48.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    Upright = true,
    AngularDamping = 10,
    PhysProp = {
      GravityToggle = true,
      Material = "ice"
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 150,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("metal_death")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Forcefield, {
    ProtectRadius = 300.0,
    MaxShieldHealth = 50,
    DamagePerDissolve = 10,
    RegenerationAmount = 5,
    RegenerationTime = 5
  })
}

