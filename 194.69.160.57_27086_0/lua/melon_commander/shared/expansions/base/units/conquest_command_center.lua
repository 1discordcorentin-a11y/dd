-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/conquest_command_center.lua
local conquestCommandCenter = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.ConquestCommandCenter
)

conquestCommandCenter.DisplayName = "Conquest Command Center"
conquestCommandCenter.Description = [[
  The flying city. Can move very slowly. Passively generates water.
]]

conquestCommandCenter.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Air,
  MelonCommander.UnitFlags.Building,
  MelonCommander.UnitFlags.Outpost
}

conquestCommandCenter.OutpostRadius = 800.0

conquestCommandCenter.Healable = false
conquestCommandCenter.Selectable = true
conquestCommandCenter.Sellable = false
conquestCommandCenter.Repairable = false
conquestCommandCenter.CanBeTurret = false

conquestCommandCenter.NeverDormant = true

conquestCommandCenter.ShouldFaceMoveTarget = true

conquestCommandCenter.Locomotor = MelonCommander.Expansions.Base.Locomotor.VerySlowLowAir

conquestCommandCenter.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_combine/combinethumper002.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    Upright = true,
    AngularDamping = 10,
    PhysProp = {
      GravityToggle = true,
      Material = "ice"
    }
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
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Trail, {
    Trail = "trails/laser",
    StartWidth = 30,
    EndWidth = 20,
    LifeTime = 24
  })
}


