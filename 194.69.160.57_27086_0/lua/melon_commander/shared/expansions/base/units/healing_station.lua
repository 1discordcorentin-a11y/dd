-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/healing_station.lua
local healingStation = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.HealingStation
)

healingStation.DisplayName = "Healing Station"
healingStation.Description = [[
  A building that heals units around itself.
  
  Refreshing waters for your soldiers!
]]

healingStation.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building
}

healingStation.Category = MelonCommander.UnitCategory.Buildings

healingStation.Buildable = true
healingStation.BuildCost = 500
healingStation.BuildTime = 25.0

healingStation.SpawnOffset = Vector(0, 0, 0)
healingStation.SpaceRequired = 70

healingStation.Healable = false
healingStation.Selectable = false
healingStation.CanBeTurret = false

healingStation.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props/de_inferno/fountain.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Vitality, {
    MaxHealth = 120,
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
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.HealStation, {
    MaxHealingEnergy = 15,
    RegainInterval = 1,
    HealingRadius = 300.0,
    HealingAmount = 27,
    HealingInterval = 0.5,

    HorizontalRadius = true,

    HealingEffect = "StunstickImpact"
  })
}

