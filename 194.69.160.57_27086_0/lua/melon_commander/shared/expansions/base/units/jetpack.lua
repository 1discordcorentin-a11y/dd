-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/jetpack.lua
local jetpack = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Jetpack
)

jetpack.DisplayName = "Jetpack"
jetpack.Description = [[
  Scout with a jetpack, flying low enough to avoid getting flak'ed.
  
  ROCKETMAN
]]

jetpack.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Hover
}

jetpack.Category = MelonCommander.UnitCategory.Units

jetpack.Buildable = true
jetpack.BuildCost = 130
jetpack.BuildTime = 10.0
jetpack.CanBeTurret = false

jetpack.Transportable = false

jetpack.Weapon = MelonCommander.Expansions.Base.Weapon.NormalPistol
jetpack.Locomotor = MelonCommander.Expansions.Base.Locomotor.RegularLowAir

jetpack.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/watermelon01.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WeaponDraw),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    SphereRadius = 7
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

