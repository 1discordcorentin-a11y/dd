-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/locomotors/fast_plane_circling.lua
local fastPlaneCircling = MelonCommander.RegisterLocomotorTemplate(
  MelonCommander.Expansions.Base.Locomotor.FastPlaneCircling
)

fastPlaneCircling.MoveType = MelonCommander.LocomotorMoveType.Air
fastPlaneCircling.Speed = 10
fastPlaneCircling.Height = 350
fastPlaneCircling.FlyCircleAround = true
