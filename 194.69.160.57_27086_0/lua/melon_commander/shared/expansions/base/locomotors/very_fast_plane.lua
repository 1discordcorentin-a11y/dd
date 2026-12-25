-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/locomotors/very_fast_plane.lua
local veryFastPlane = MelonCommander.RegisterLocomotorTemplate(
  MelonCommander.Expansions.Base.Locomotor.VeryFastPlane
)

veryFastPlane.MoveType = MelonCommander.LocomotorMoveType.Air
veryFastPlane.Speed = 20
veryFastPlane.Height = 350
veryFastPlane.FlyCircleAround = false
