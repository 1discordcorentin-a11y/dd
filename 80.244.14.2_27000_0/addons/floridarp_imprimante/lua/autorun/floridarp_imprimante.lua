-- oink.industries
-- lua source: addons/floridarp_imprimante/lua/autorun/floridarp_imprimante.lua
if SERVER then
    for _, name in ipairs({"enamel","abs","metal","rubber","glass","paper","band"}) do
        resource.AddFile("materials/floridarp_printer/" .. name .. ".vmt")
    end
    AddCSLuaFile("floridarp_imprimante/config.lua")
    AddCSLuaFile("floridarp_imprimante/shared.lua")
    AddCSLuaFile("floridarp_imprimante/client.lua")
end

include("floridarp_imprimante/config.lua")
include("floridarp_imprimante/shared.lua")

if SERVER then
    include("floridarp_imprimante/server.lua")
else
    include("floridarp_imprimante/client.lua")
end

