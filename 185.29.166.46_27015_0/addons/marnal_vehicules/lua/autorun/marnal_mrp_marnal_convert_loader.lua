-- oink.industries
-- lua source: addons/marnal_vehicules/lua/autorun/marnal_mrp_marnal_convert_loader.lua
MarnalConvert = MarnalConvert or {}
if SERVER then
	AddCSLuaFile()
	AddCSLuaFile("marnal_convert/cl_runtime.lua")
	AddCSLuaFile("marnal_convert/sh_vehicle.lua")
	include("marnal_convert/sv_runtime.lua")
else
	include("marnal_convert/cl_runtime.lua")
end

