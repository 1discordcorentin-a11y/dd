-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/scout.lua
local scout = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Scout
)

scout.DisplayName = "Scout"
scout.Description = [[
  Cheap mercenary
  Primarily used to capture early game objectives and to disrupt the enemy.

  He's just happy being paid.
]]

scout.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Scout
}

scout.Category = MelonCommander.UnitCategory.Units

scout.Buildable = true
scout.BuildCost = 75
scout.BuildTime = 5.0

scout.Weapon = MelonCommander.Expansions.Base.Weapon.SmallPistol
scout.Locomotor = MelonCommander.Expansions.Base.Locomotor.FastGround

scout.Components = {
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

