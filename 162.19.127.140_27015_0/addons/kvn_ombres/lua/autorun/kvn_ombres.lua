-- oink.industries
-- lua source: addons/kvn_ombres/lua/autorun/kvn_ombres.lua
























AddCSLuaFile("kvn_ombres/sh_config.lua")
AddCSLuaFile("kvn_ombres/cl_ombres.lua")

include("kvn_ombres/sh_config.lua")
if SERVER then
	include("kvn_ombres/sv_ombres.lua")
else
	include("kvn_ombres/cl_ombres.lua")
end

