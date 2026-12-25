-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/water_pump.lua
local waterPump = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.WaterPump
)

waterPump.DisplayName = "Water Pump"
waterPump.Description = [[
  Increases your water income per second by 30.
]]

waterPump.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building
}

waterPump.Category = MelonCommander.UnitCategory.Buildings

waterPump.Buildable = true
waterPump.BuildCost = 5000
waterPump.BuildTime = 45.0

waterPump.SpawnOffset = Vector(0, 0, 99)
waterPump.SpaceRequired = 100

waterPump.Healable = false
waterPump.Selectable = false
waterPump.CanBeTurret = false

waterPump.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_wasteland/coolingtank01.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 900,
    DeathFX = {
      Sounds = {
        "ambient/explosions/explode_1.wav",
        "ambient/explosions/explode_2.wav",
        "ambient/explosions/explode_3.wav",
        "ambient/explosions/explode_4.wav",
        "ambient/explosions/explode_5.wav",
        "ambient/explosions/explode_7.wav",
        "ambient/explosions/explode_8.wav",
        "ambient/explosions/explode_9.wav"
      },

      Effect = MelonCommander.Utility.String.Decorate("destroy_building")
    }
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WaterGenerator, {
    IncomeAmount = 30.0
  })
}

