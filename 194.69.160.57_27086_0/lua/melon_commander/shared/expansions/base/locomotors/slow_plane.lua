-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/locomotors/slow_plane.lua
local slowPlane = MelonCommander.RegisterLocomotorTemplate(
  MelonCommander.Expansions.Base.Locomotor.SlowPlane
)

slowPlane.MoveType = MelonCommander.LocomotorMoveType.Air
slowPlane.Speed = 3
slowPlane.Height = 450
slowPlane.FlyCircleAround = false
