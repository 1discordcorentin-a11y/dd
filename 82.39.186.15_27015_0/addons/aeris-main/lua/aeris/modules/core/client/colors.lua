-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/client/colors.lua

local tCachedColors = {}

function Aeris:Color(r,g,b,a)
    a = a or 255
    local sKey = "Aeris:Color:"..r..g..b..a
    if tCachedColors[sKey] then return tCachedColors[sKey] end
    local cColor = Color(r,g,b,a)
    tCachedColors[sKey] = cColor
    return cColor
end
