-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/locomotors/slow_ground.lua
local slowGround = MelonCommander.RegisterLocomotorTemplate(
  MelonCommander.Expansions.Base.Locomotor.SlowGround
)

slowGround.MoveType = MelonCommander.LocomotorMoveType.Ground
slowGround.Speed = 3

