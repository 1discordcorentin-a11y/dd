-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/water_well.lua
local waterWell = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.WaterWell
)

waterWell.DisplayName = "Water Well"
waterWell.Description = [[
  Increases your water income per second by 8. Gets depleted and self-destructs after 6 minutes.
]]

waterWell.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building
}

waterWell.Category = MelonCommander.UnitCategory.Buildings

waterWell.Buildable = true
waterWell.BuildCost = 1000
waterWell.BuildTime = 20.0

waterWell.SpawnOffset = Vector(0, 0, 0)
waterWell.SpaceRequired = 60

waterWell.Healable = false
waterWell.Selectable = false
waterWell.CanBeTurret = false

waterWell.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props/de_inferno/de_inferno_well.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 250,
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
    IncomeAmount = 8.0
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Temporary, {
    DieDelay = 60*6,
    ExpirationEvent = "WaterWellDepleted"
  })
}

