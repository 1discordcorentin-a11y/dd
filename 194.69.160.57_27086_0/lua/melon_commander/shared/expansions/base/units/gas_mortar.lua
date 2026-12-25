-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/gas_mortar.lua
local gasMortar = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.GasMortar
)

gasMortar.DisplayName = "Gas Mortar"
gasMortar.Description = [[
  Long-ranged unit that shoots bombs filled with pesticides.

  Aaahhhh... intoxicating!
]]

gasMortar.Flags = {
  MelonCommander.UnitFlags.Ground
}

gasMortar.Category = MelonCommander.UnitCategory.Units

gasMortar.Buildable = true
gasMortar.BuildCost = 650
gasMortar.BuildTime = 30.0
gasMortar.SpawnOffset = Vector(0, 0, 0)

gasMortar.Weapon = MelonCommander.Expansions.Base.Weapon.GasMortar
gasMortar.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

gasMortar.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_phx/oildrum001.mdl",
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
    MaxHealth = 60,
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
