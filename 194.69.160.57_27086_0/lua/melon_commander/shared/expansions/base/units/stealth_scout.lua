-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/stealth_scout.lua
local stealthScout = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.StealthScout
)

stealthScout.DisplayName = "Stealth Scout"
stealthScout.Description = [[
  Cheap weak unit. Can turn invisible.

  Void agents promise mercenaries big money. In the end the only currency they get is body modifications and attunement to hive mind.
]]

stealthScout.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Scout
}

stealthScout.Category = MelonCommander.UnitCategory.Units

stealthScout.Buildable = true
stealthScout.BuildCost = 85
stealthScout.BuildTime = 6.0

stealthScout.Weapon = MelonCommander.Expansions.Base.Weapon.SmallPistol
stealthScout.Locomotor = MelonCommander.Expansions.Base.Locomotor.FastGround

stealthScout.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/watermelon01.mdl",
    Material = "models/debug/debugwhite",
    Scale = 0.7
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WeaponDraw),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    SphereRadius = 5
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 24,
    DeathFX = {
      Sounds = {
        "phx/eggcrack.wav",
        "npc/barnacle/neck_snap2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("flesh_death")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Stealth, {
    StartStealthed = true,
    StealthDelay = 5.0
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.StealthDetector, {
    AffectRadius = 100.0
  })
}

