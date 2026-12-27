-- oink.industries
-- lua source: addons/floridarp_receleur/lua/autorun/floridarp_receleur.lua
if SERVER then
    AddCSLuaFile("floridarp_receleur/config.lua")
    AddCSLuaFile("floridarp_receleur/client.lua")
end

include("floridarp_receleur/config.lua")

if SERVER then
    include("floridarp_receleur/server.lua")
else
    include("floridarp_receleur/client.lua")
end

