-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/mammoth.lua
local mammoth = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Mammoth
)

mammoth.DisplayName = "Mammoth"
mammoth.Description = [[
  Tough melee unit that leaps at its targets when in close range.

  Apex predator from Void's homeworld, released on melons.
]]

mammoth.Flags = {
  MelonCommander.UnitFlags.Ground
}

mammoth.Category = MelonCommander.UnitCategory.Units

mammoth.Buildable = true
mammoth.BuildCost = 360
mammoth.BuildTime = 15.0
mammoth.CanBeTurret = false

mammoth.SpawnOffset = Vector(0, 0, 10)

mammoth.Weapon = MelonCommander.Expansions.Base.Weapon.StrongClaws
mammoth.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

mammoth.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/Mechanics/gears2/gear_18t2.mdl",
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
    MaxHealth = 350,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Stealth, {
    StealthDelay = 5.0
  })
}

