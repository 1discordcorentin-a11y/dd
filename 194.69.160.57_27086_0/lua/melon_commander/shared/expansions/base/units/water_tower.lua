-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/water_tower.lua
local waterTower = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.WaterTower
)

waterTower.DisplayName = "Water Tower"
waterTower.Description = [[
  Increases your water income per second by 24. Can be captured.
]]

waterTower.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
  MelonCommander.UnitFlags.PointOfInterest
}

waterTower.Targetable = false
waterTower.Healable = false
waterTower.Selectable = false
waterTower.Sellable = false
waterTower.CanBeTurret = false

waterTower.Persistent = true
waterTower.NeverDormant = true

waterTower.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_wasteland/buoy01.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.WaterGenerator, {
    IncomeAmount = 24.0
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Capturable, {
    CaptureRadius = 200.0
  })
}

