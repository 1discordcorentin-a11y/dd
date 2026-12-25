-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/repulsive_command_center.lua
local repulsiveCommandCenter = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.RepulsiveCommandCenter
)

repulsiveCommandCenter.DisplayName = "Repulsive Command Center"
repulsiveCommandCenter.Description = [[
  The heart of your base. Throws away nearby enemy units. Passively generates water.
]]

repulsiveCommandCenter.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Air,
  MelonCommander.UnitFlags.Building,
  MelonCommander.UnitFlags.Outpost
}

repulsiveCommandCenter.OutpostRadius = 800.0

repulsiveCommandCenter.Healable = false
repulsiveCommandCenter.Selectable = false
repulsiveCommandCenter.Sellable = false
repulsiveCommandCenter.Repairable = false
repulsiveCommandCenter.CanBeTurret = false

repulsiveCommandCenter.NeverDormant = true

repulsiveCommandCenter.Components = {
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
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Repulsor, {
    AffectRadius = 700.0,
    RepulseInterval = 10.0,
    RepulseForce = 80,
    RepulseSound = "ambient/energy/whiteflash.wav"
  }),
}


