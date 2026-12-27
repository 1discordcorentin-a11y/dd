-- oink.industries
-- lua source: addons/floridarp_uber/lua/autorun/floridarp_uber.lua
if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("floridarp_uber/sh_config.lua")
    AddCSLuaFile("floridarp_uber/cl_uber.lua")
end
FloridaRP_Uber = FloridaRP_Uber or {}
include("floridarp_uber/sh_config.lua")
if SERVER then include("floridarp_uber/sv_uber.lua")
else include("floridarp_uber/cl_uber.lua") end

