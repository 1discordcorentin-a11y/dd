-- oink.industries
-- lua source: lua/autorun/smokesystem_load.lua
if SERVER then
	resource.AddWorkshop("847535582")
	resource.AddFile("particles/lighter.pcf")
	util.AddNetworkString("smoketray")
	util.AddNetworkString("smoketrayremove")
	util.AddNetworkString("smokesystem_updateswep")
	util.AddNetworkString("smokesystem_updatedrugs") -- Get it? Updated rugs? hehehe
	include("smokesystem_functions.lua")
end
include("smokesystem_netstuff.lua")
include("smokesystem_effects.lua")
include("smokesystem_config.lua")
include("smokesystem_darkrpstuff.lua")
AddCSLuaFile("smokesystem_netstuff.lua")
AddCSLuaFile("smokesystem_effects.lua")
AddCSLuaFile("smokesystem_config.lua")
AddCSLuaFile("smokesystem_darkrpstuff.lua")
