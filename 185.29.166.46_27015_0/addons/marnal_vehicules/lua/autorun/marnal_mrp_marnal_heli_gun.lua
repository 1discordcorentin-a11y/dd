-- oink.industries
-- lua source: addons/marnal_vehicules/lua/autorun/marnal_mrp_marnal_heli_gun.lua
if SERVER then
	AddCSLuaFile("marnal_heli_gun/sh_effects.lua")
	AddCSLuaFile("marnal_heli_gun/sh_flares.lua")
	AddCSLuaFile("marnal_heli_gun/cl_hud.lua")
end
include("marnal_heli_gun/sh_effects.lua")
include("marnal_heli_gun/sh_flares.lua")
if CLIENT then include("marnal_heli_gun/cl_hud.lua") end

