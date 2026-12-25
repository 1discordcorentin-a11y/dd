-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/flak.lua
local flak = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Flak
)

flak.DisplayName = "Flak"
flak.Description = [[
  Powerful anti-air unit.
  
  — What a nice plane, mind if I- BRTTTTTTTTTTT
]]

flak.Flags = {
  MelonCommander.UnitFlags.Ground
}

flak.Category = MelonCommander.UnitCategory.Units

flak.Buildable = true
flak.BuildCost = 300
flak.BuildTime = 20.0

flak.Weapon = MelonCommander.Expansions.Base.Weapon.Flak
flak.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

flak.Components = {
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
    MaxHealth = 70,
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
