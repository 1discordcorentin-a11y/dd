-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/gunner.lua
local gunner = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Gunner
)

gunner.DisplayName = "Gunner"
gunner.Description = [[
  Heavy armored unit armed with a rifle.
  
  — I've yet to meet a melon who can outsmart bullet
]]

gunner.Flags = {
  MelonCommander.UnitFlags.Ground
}

gunner.Category = MelonCommander.UnitCategory.Units

gunner.Buildable = true
gunner.BuildCost = 300
gunner.BuildTime = 15.0

gunner.Weapon = MelonCommander.Expansions.Base.Weapon.Rifle
gunner.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

gunner.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/Roller.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WeaponDraw),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    SphereRadius = 9
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 300,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  })
}

