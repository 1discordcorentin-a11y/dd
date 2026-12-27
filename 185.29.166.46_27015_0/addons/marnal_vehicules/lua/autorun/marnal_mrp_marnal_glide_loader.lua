-- oink.industries
-- lua source: addons/marnal_vehicules/lua/autorun/marnal_mrp_marnal_glide_loader.lua
MarnalGlide = MarnalGlide or {}
if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("marnal_glide/cl_runtime.lua")
	AddCSLuaFile("marnal_glide/sh_vehicle.lua")
	include("marnal_glide/sv_runtime.lua")
else
	include("marnal_glide/cl_runtime.lua")
end

