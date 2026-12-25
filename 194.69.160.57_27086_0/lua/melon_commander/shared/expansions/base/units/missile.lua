-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/missile.lua
local missile = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Missile
)

missile.DisplayName = "Missile"
missile.Description = [[
  A rocket shooting unit. Shoots out a homing rocket which targets both ground and air.

  — YOU ARE NOT WELCOME IN MY WORLD!
]]

missile.Flags = {
  MelonCommander.UnitFlags.Ground
}

missile.Category = MelonCommander.UnitCategory.Units

missile.Buildable = true
missile.BuildCost = 350
missile.BuildTime = 14.0

missile.Weapon = MelonCommander.Expansions.Base.Weapon.RPG
missile.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

missile.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/Combine_Helicopter/helicopter_bomb01.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WeaponDraw),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    SphereRadius = 15
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Stealth, {
    StealthDelay = 5.0
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 85,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  })
}
