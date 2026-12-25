-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/combat_shotgunner.lua
local combatShotgunner = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.CombatShotgunner
)

combatShotgunner.DisplayName = "Combat Shotgunner"
combatShotgunner.Description = [[
  Unit that is fast on their feet, armed with shotgun that shoots explosive slugs.

  A twisted replica of a captured and dissected Vanilla Shotgunner.
]]

combatShotgunner.Flags = {
  MelonCommander.UnitFlags.Ground
}

combatShotgunner.Category = MelonCommander.UnitCategory.Units

combatShotgunner.Buildable = true
combatShotgunner.BuildCost = 300
combatShotgunner.BuildTime = 13.0

combatShotgunner.SpawnOffset = Vector(0, 0, 0)

combatShotgunner.Weapon = MelonCommander.Expansions.Base.Weapon.CombatShotgun
combatShotgunner.Locomotor = MelonCommander.Expansions.Base.Locomotor.RegularGround

combatShotgunner.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_junk/terracotta01.mdl",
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
    MaxHealth = 135,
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

