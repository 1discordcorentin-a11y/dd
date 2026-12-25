-- oink.industries
-- lua source: lua/melon_commander/shared/utility/time.lua
-- Timing utilites
MelonCommander.Utility.Time = {}

function MelonCommander.Utility.Time.HighPrecisionMillis()
  return SysTime() / 1000.0
end

