-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/units/outpost.lua
local outpost = MelonCommander.RegisterUnitTemplate(
  MelonCommander.Expansions.Base.Unit.Outpost
)

outpost.DisplayName = "Outpost"
outpost.Description = [[
  Allows you to build around it. Capturable.
]]

outpost.Flags = {
  MelonCommander.UnitFlags.Ground,
  MelonCommander.UnitFlags.Building,
  MelonCommander.UnitFlags.Outpost,
  MelonCommander.UnitFlags.PointOfInterest
}

outpost.OutpostRadius = 400.0

outpost.Targetable = false
outpost.Healable = false
outpost.Selectable = false
outpost.Sellable = false
outpost.CanBeTurret = false

outpost.Persistent = true
outpost.NeverDormant = true

outpost.Components = {
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.ModelDraw, {
    Model = "models/props_docks/dock03_pole01a_256.mdl",
    Material = "models/debug/debugwhite"
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Physics, {
    MoveType = MOVETYPE_NONE
  }),
  MelonCommander.CreateComponent(MelonCommander.Expansions.Base.Component.Capturable, {
    CaptureRadius = 400.0
  })
}


