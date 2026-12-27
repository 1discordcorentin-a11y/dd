-- oink.industries
-- lua source: addons/floridarp_munitions/lua/autorun/floridarp_munitions.lua
if SERVER then
    AddCSLuaFile("floridarp_munitions/config.lua")
    AddCSLuaFile("floridarp_munitions/shared.lua")
    AddCSLuaFile("floridarp_munitions/client.lua")
end
include("floridarp_munitions/config.lua")
include("floridarp_munitions/shared.lua")
if SERVER then include("floridarp_munitions/server.lua") else include("floridarp_munitions/client.lua") end

