-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/advanced_flak.lua
local advancedFlak = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.AdvancedFlak
)

advancedFlak.DisplayName = "Advanced Flak"
advancedFlak.Description = [[
  Powerful anti-air unit.

  Empire improved upon original Flak, giving it a little more oomph.
]]

advancedFlak.Flags = {
  MelonCommander.UnitFlags.Ground
}

advancedFlak.Category = MelonCommander.UnitCategory.Units

advancedFlak.Buildable = true
advancedFlak.BuildCost = 350
advancedFlak.BuildTime = 25.0

advancedFlak.Weapon = MelonCommander.Expansions.Base.Weapon.AdvancedFlak
advancedFlak.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

advancedFlak.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/TrafficCone001a.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WeaponDraw),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    Upright = true,
    AngularDamping = 10,
    PhysProp = {
      GravityToggle = true,
      Material = "ice"
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 90,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  })
}

