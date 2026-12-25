-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/sentry.lua
local sentry = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Sentry
)

sentry.DisplayName = "Sentry"
sentry.Description = [[
  A defense building that attacks nearby enemies.
]]

sentry.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
  MelonCommander.UnitFlags.BaseDefense
}

sentry.Category = MelonCommander.UnitCategory.Buildings

sentry.ShouldNotStickToGround = true
sentry.Buildable = true
sentry.BuildCost = 300
sentry.BuildTime = 20.0

sentry.SpaceRequired = nil
sentry.SpawnOffset = nil

sentry.Healable = false
sentry.Selectable = false
sentry.CanBeTurret = false --hehe.....

sentry.Weapon = MelonCommander.Expansions.Base.Weapon.Sentry

sentry.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/combine_turrets/ground_turret.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 250,
    DeathFX = {
      Sounds = {
        "phx/epicmetal_hard1.wav",
        "phx/epicmetal_hard2.wav",
        "phx/epicmetal_hard3.wav",
        "phx/epicmetal_hard4.wav",
        "phx/epicmetal_hard5.wav",
        "phx/epicmetal_hard6.wav",
        "phx/epicmetal_hard7.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("metal_death")
    }
  })
}

