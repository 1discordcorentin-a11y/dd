-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/autorun/marnal_mrp_marnal_scorpion.lua
if SERVER then
	AddCSLuaFile("systeme_scorpion/config/sh_config.lua")
	AddCSLuaFile("systeme_scorpion/sh_core.lua")
	AddCSLuaFile("systeme_scorpion/cl_hud.lua")
end
include("systeme_scorpion/config/sh_config.lua")
include("systeme_scorpion/sh_core.lua")
if SERVER then include("systeme_scorpion/sv_network.lua") else include("systeme_scorpion/cl_hud.lua") end

