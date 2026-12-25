-- oink.industries
-- lua source: lua/melon_commander/shared/utility/space.lua
-- World space utilities
MelonCommander.Utility.Space = {}

function MelonCommander.Utility.Space.GetGroundPos(start)
  local down = Vector(0, 0, -1)
  local up = Vector(0, 0, 1)

  local startPos = start + (up * 100.0)
  local endPos = startPos + (down * 99999.0)

  local tr = util.TraceLine({
    start = startPos,
    endpos = endPos,
    filter = { "ent_melon_commander_unit" },
    collisiongroup = COLLISION_GROUP_DEBRIS
  })

  return tr.HitPos
end
