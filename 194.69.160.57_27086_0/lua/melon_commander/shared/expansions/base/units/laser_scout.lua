-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/laser_scout.lua
local laserScout = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.LaserScout
)

laserScout.DisplayName = "Laser Scout"
laserScout.Description = [[
  Cheap mercenary
  Primarily used to capture early game objectives and to disrupt the enemy.
  Equipped with a laser blaster. Stronger than an ordinary pistol.

  Lasers should do the trick!
]]

laserScout.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Scout
}

laserScout.Category = MelonCommander.UnitCategory.Units

laserScout.Buildable = true
laserScout.BuildCost = 75
laserScout.BuildTime = 6.5

laserScout.Weapon = MelonCommander.Expansions.Base.Weapon.SmallBlaster
laserScout.Locomotor = MelonCommander.Expansions.Base.Locomotor.FastGround

laserScout.Components = {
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
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.StealthDetector, {
    AffectRadius = 100.0
  })
}

