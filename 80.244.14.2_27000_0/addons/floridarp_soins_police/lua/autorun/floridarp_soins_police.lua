-- oink.industries
-- lua source: addons/floridarp_soins_police/lua/autorun/floridarp_soins_police.lua
if SERVER then
    AddCSLuaFile("floridarp_soins_police/config.lua")
    AddCSLuaFile("floridarp_soins_police/shared.lua")
end
include("floridarp_soins_police/config.lua")
include("floridarp_soins_police/shared.lua")
if SERVER then include("floridarp_soins_police/server.lua") end

