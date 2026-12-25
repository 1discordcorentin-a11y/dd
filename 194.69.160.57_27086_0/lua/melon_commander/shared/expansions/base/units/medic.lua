-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/medic.lua
local medic = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Medic
)

medic.DisplayName = "Medic"
medic.Description = [[
  Unit that heals your army around itself in a radius. Equipped with a knife.

  — I'm just here to hold your hand when you die.
]]

medic.Flags = {
  MelonCommander.UnitFlags.Ground
}

medic.Category = MelonCommander.UnitCategory.Units

medic.Buildable = true
medic.BuildCost = 200
medic.BuildTime = 10.0

medic.Healable = false
medic.AdditionalBrightness = 0.5

medic.Weapon = MelonCommander.Expansions.Base.Weapon.Knife
medic.Locomotor = MelonCommander.Expansions.Base.Locomotor.RegularGround

medic.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/watermelon01.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WeaponDraw),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    SphereRadius = 7
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 25,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.HealStation, {
    MaxHealingEnergy = 5,
    RegainInterval = 3.8,
    HealingRadius = 100.0,
    HealingAmount = 16,
    HealingInterval = 0.5,

    HealingEffect = "StunstickImpact"
  })
}

