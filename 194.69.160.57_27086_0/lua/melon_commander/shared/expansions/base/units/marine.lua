-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/marine.lua
local marine = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Marine
)

marine.DisplayName = "Marine"
marine.Description = [[
  A lightweight assault unit, ready to jump into action.
  
  — It is not a warcrime if you had fun!!! :)
]]

marine.Flags = {
  MelonCommander.UnitFlags.Ground
}

marine.Category = MelonCommander.UnitCategory.Units

marine.Buildable = true
marine.BuildCost = 175
marine.BuildTime = 10.0

marine.Weapon = MelonCommander.Expansions.Base.Weapon.SMG
marine.Locomotor = MelonCommander.Expansions.Base.Locomotor.RegularGround

marine.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/watermelon01.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WeaponDraw),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    SphereRadius = 7
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 100,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  })
}

