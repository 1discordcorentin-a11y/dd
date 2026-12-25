-- oink.industries
-- lua source: lua/melon_commander/shared/utility/color.lua
-- Color utilities
MelonCommander.Utility.Color = {}

function MelonCommander.Utility.Color.Random()
  local hue = math.random(0, 360)
  local saturation = 1.0
  local value = 1.0

  return HSVToColor(hue, saturation, value)
end

function MelonCommander.Utility.Color.Brighten(c, by)
  return Color(c.r * by, c.g * by, c.b * by)
end
