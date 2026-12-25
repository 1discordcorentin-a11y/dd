-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/locomotors/regular_air.lua
local regularAir = MelonCommander.RegisterLocomotorTemplate(
  MelonCommander.Expansions.Base.Locomotor.RegularAir
)

regularAir.MoveType = MelonCommander.LocomotorMoveType.Air
regularAir.Speed = 7
regularAir.Height = 350
regularAir.FlyCircleAround = false

