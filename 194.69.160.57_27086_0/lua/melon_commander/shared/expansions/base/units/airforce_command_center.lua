-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/airforce_command_center.lua
local airforceCommandCenter = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.AirforceCommandCenter
)

airforceCommandCenter.DisplayName = "Airforce Command Center"
airforceCommandCenter.Description = [[
  The main building. Produces 3 mosquitos for free to defend itself. Passively generates water.
]]

airforceCommandCenter.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
  MelonCommander.UnitFlags.Outpost
}

airforceCommandCenter.OutpostRadius = 800.0

airforceCommandCenter.Healable = false
airforceCommandCenter.Selectable = false
airforceCommandCenter.Sellable = false
airforceCommandCenter.Repairable = false
airforceCommandCenter.CanBeTurret = false

airforceCommandCenter.NeverDormant = true

airforceCommandCenter.Components = {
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
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Factory, {
    ProducedUnitIdentifier = MelonCommander.Expansions.Base.Unit.Mosquito,
    MaxUnits = 3,
    ProduceOffset = Vector(0, 0, 500.0),
    ProducedUnitsFollowFactory = true,
    MaxFollowDistance = 1100.0,
    NoDraw = true
  })
}


