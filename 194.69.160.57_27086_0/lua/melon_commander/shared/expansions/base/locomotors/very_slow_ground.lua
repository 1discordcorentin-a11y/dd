-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/locomotors/very_slow_ground.lua
local verySlowGround = MelonCommander.RegisterLocomotorTemplate(
  MelonCommander.Expansions.Base.Locomotor.VerySlowGround
)

verySlowGround.MoveType = MelonCommander.LocomotorMoveType.Ground
verySlowGround.Speed = 1.5

