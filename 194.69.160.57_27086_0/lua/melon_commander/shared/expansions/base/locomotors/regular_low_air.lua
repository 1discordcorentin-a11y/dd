-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/locomotors/regular_low_air.lua
local regularLowAir = MelonCommander.RegisterLocomotorTemplate(
  MelonCommander.Expansions.Base.Locomotor.RegularLowAir
)

regularLowAir.MoveType = MelonCommander.LocomotorMoveType.Air
regularLowAir.Speed = 5
regularLowAir.Height = 150

