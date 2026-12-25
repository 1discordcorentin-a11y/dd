-- oink.industries
-- lua source: lua/melon_commander/shared/expansions/base/locomotors/regular_ground.lua
local regularGround = MelonCommander.RegisterLocomotorTemplate(
  MelonCommander.Expansions.Base.Locomotor.RegularGround
)

regularGround.MoveType = MelonCommander.LocomotorMoveType.Ground
regularGround.Speed = 5

