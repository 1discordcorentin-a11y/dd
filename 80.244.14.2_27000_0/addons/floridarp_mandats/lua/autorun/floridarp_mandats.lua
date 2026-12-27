-- oink.industries
-- lua source: addons/floridarp_mandats/lua/autorun/floridarp_mandats.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("floridarp_mandats/cl_mandats.lua")
    include("floridarp_mandats/sh_config.lua")
    include("floridarp_mandats/sv_mandats.lua")
else
    include("floridarp_mandats/cl_mandats.lua")
end

