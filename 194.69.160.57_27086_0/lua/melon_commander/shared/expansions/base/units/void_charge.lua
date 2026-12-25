-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/void_charge.lua
local voidCharge = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.VoidCharge
)

voidCharge.DisplayName = "Void Charge"
voidCharge.Description = [[
  Critter from Void's homeworld, tamed with pheromones. Leaps at its targets in close range.
]]

voidCharge.Category = MelonCommander.UnitCategory.Units

voidCharge.Flags = {
  MelonCommander.UnitFlags.Ground
}

voidCharge.Buildable = true
voidCharge.BuildCost = 120
voidCharge.BuildTime = 6.0

voidCharge.Healable = false

voidCharge.Weapon = MelonCommander.Expansions.Base.Weapon.EnergyBomb
voidCharge.Locomotor = MelonCommander.Expansions.Base.Locomotor.FastGround

voidCharge.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_lab/cactus.mdl",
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
    MaxHealth = 20,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      }
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Stealth, {
    StealthDelay = 5.0
  })
}

