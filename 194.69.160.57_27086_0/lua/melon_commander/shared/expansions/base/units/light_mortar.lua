-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/light_mortar.lua
local lightMortar = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.LightMortar
)

lightMortar.DisplayName = "Light Mortar"
lightMortar.Description = [[
  Fast unit that fires 3 small bombs in quick succession.
  
  It's bombs are made of explosives that did not fit inside Heavy Mortars' bombs.
]]

lightMortar.Flags = {
  MelonCommander.UnitFlags.Ground
}

lightMortar.Category = MelonCommander.UnitCategory.Units

lightMortar.Buildable = true
lightMortar.BuildCost = 170
lightMortar.BuildTime = 22.0
lightMortar.SpawnOffset = Vector(0, 0, 0)

lightMortar.Weapon = MelonCommander.Expansions.Base.Weapon.LightMortar
lightMortar.Locomotor = MelonCommander.Expansions.Base.Locomotor.RegularGround

lightMortar.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_c17/oildrum001.mdl",
    Material = "models/debug/debugwhite",
    Scale = 0.8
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
  })
}
