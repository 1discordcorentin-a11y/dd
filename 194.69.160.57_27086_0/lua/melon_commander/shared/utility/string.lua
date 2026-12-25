-- oink.industries
-- lua source: lua/melon_commander/shared/utility/string.lua
-- String utilities
MelonCommander.Utility.String = {}

function MelonCommander.Utility.String.Decorate(s)
  local decorationPrefix = "melon_commander"
  return decorationPrefix.."_"..s
end

function MelonCommander.Utility.String.Namespaced(n, s)
  return n..":"..s
end

