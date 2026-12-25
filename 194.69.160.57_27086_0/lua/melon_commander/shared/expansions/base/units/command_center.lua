-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/command_center.lua
local commandCenter = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.CommandCenter
)

commandCenter.DisplayName = "Command Center"
commandCenter.Description = [[
  The main building. Passively generates water.
]]

commandCenter.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
  MelonCommander.UnitFlags.Outpost
}

commandCenter.OutpostRadius = 800.0

commandCenter.Healable = false
commandCenter.Selectable = false
commandCenter.Sellable = false
commandCenter.Repairable = false
commandCenter.CanBeTurret = false

commandCenter.NeverDormant = true

commandCenter.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_combine/combinethumper002.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    DrawHealth = true,
    MaxHealth = 5000,
    DeathFX = {
      Sounds = {
        "ambient/explosions/citadel_end_explosion1.wav",
        "ambient/explosions/citadel_end_explosion2.wav"
      },
      Effect = MelonCommander.Utility.String.Decorate("explosion"),
      EffectCount = 12,
      EffectInterval = 0.2,
      EffectRandomness = 300.0
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WaterGenerator, {
    IncomeAmount = 10.0
  })
}


