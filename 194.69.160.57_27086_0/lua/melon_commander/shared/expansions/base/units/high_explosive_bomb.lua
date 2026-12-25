-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/high_explosive_bomb.lua
local highExplosiveBomb = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.HighExplosiveBomb
)

highExplosiveBomb.DisplayName = "High Explosive Bomb"
highExplosiveBomb.Description = [[
  A suicide bomber. Deals a lot of damage in a big radius.

  Bloated shell of an unfortunate Missle.
]]

highExplosiveBomb.Category = MelonCommander.UnitCategory.Units

highExplosiveBomb.Flags = {
  MelonCommander.UnitFlags.Ground
}

highExplosiveBomb.Buildable = true
highExplosiveBomb.BuildCost = 500
highExplosiveBomb.BuildTime = 30.0

highExplosiveBomb.Healable = false

highExplosiveBomb.Weapon = MelonCommander.Expansions.Base.Weapon.HighExplosiveBomb
highExplosiveBomb.Locomotor = MelonCommander.Expansions.Base.Locomotor.RegularGround

highExplosiveBomb.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/hunter/misc/sphere075x075.mdl"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    SphereRadius = 16
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 200,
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

