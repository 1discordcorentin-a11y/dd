-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/ranger.lua
local ranger = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Ranger
)

ranger.DisplayName = "Ranger"
ranger.Description = [[
  Heavy armored soldier armed with a tactical rifle.

   — All our armor is made from aircraft-grade aluminum — our metal factories just produce too much of it... — From an interview with a ranger squad
]]

ranger.Flags = {
  MelonCommander.UnitFlags.Ground
}

ranger.Category = MelonCommander.UnitCategory.Units

ranger.Buildable = true
ranger.BuildCost = 250
ranger.BuildTime = 13.0

ranger.Weapon = MelonCommander.Expansions.Base.Weapon.RifleTactical
ranger.Locomotor = MelonCommander.Expansions.Base.Locomotor.SlowGround

ranger.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/roller_spikes.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WeaponDraw),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    SphereRadius = 13
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 250,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  })
}

