-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/locomotors/very_slow_low_air.lua
local verySlowLowAir = MelonCommander.RegisterLocomotorTemplate(
  MelonCommander.Expansions.Base.Locomotor.VerySlowLowAir
)

verySlowLowAir.MoveType = MelonCommander.LocomotorMoveType.Air
verySlowLowAir.Speed = 1.5
verySlowLowAir.Height = 50
verySlowLowAir.AlterHeight = false

