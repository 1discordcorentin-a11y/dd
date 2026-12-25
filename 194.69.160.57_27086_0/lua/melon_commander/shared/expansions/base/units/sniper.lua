-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/sniper.lua
local sniper = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Sniper
)
 
sniper.DisplayName = "Sniper"
sniper.Description = [[
  Long-range slow unit.

  Professionals have standards.
]]

sniper.Flags = {
  MelonCommander.UnitFlags.Ground
}

sniper.Category = MelonCommander.UnitCategory.Units

sniper.Buildable = true
sniper.BuildCost = 450
sniper.BuildTime = 25

sniper.Weapon = MelonCommander.Expansions.Base.Weapon.SniperRifle
sniper.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

sniper.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/propane_tank001a.mdl",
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
  })
}
