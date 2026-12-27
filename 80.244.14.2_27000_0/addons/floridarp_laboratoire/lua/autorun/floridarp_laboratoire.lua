-- oink.industries
-- lua source: addons/floridarp_laboratoire/lua/autorun/floridarp_laboratoire.lua
if SERVER then
    AddCSLuaFile("floridarp_laboratoire/config.lua")
    AddCSLuaFile("floridarp_laboratoire/shared.lua")
    AddCSLuaFile("floridarp_laboratoire/client.lua")
end
include("floridarp_laboratoire/config.lua")
include("floridarp_laboratoire/shared.lua")
if SERVER then
    include("floridarp_laboratoire/server.lua")
else
    include("floridarp_laboratoire/client.lua")
end

