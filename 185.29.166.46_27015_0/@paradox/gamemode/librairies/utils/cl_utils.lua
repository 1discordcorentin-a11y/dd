-- oink.industries
-- lua source: @paradox/gamemode/librairies/utils/cl_utils.lua
function Paradox.Utils.ValidSteam64(s64)
local num = tonumber(s64)
return num and 0x0110000100000001 < num and num < 0x01100001FFFFFFFF
end
