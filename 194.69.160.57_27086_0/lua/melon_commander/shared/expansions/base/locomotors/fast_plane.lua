-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/locomotors/fast_plane.lua
local fastPlane = MelonCommander.RegisterLocomotorTemplate(
  MelonCommander.Expansions.Base.Locomotor.FastPlane
)

fastPlane.MoveType = MelonCommander.LocomotorMoveType.Air
fastPlane.Speed = 10
fastPlane.Height = 350
fastPlane.FlyCircleAround = false
