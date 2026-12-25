-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/locomotors/fast_ground.lua
local fastGround = MelonCommander.RegisterLocomotorTemplate(
  MelonCommander.Expansions.Base.Locomotor.FastGround
)

fastGround.MoveType = MelonCommander.LocomotorMoveType.Ground
fastGround.Speed = 7

