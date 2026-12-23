-- oink.industries
-- lua source: addons/kvn_mort/lua/autorun/kvn_mort.lua




if SERVER then
	AddCSLuaFile("kvn_mort/sh_config.lua")
	AddCSLuaFile("kvn_mort/sh_mains.lua")
	AddCSLuaFile("kvn_mort/cl_images.lua")
	AddCSLuaFile("kvn_mort/cl_mort.lua")
	include("kvn_mort/sh_config.lua")
	include("kvn_mort/sh_mains.lua")
	include("kvn_mort/sv_mort.lua")
else
	include("kvn_mort/sh_config.lua")
	include("kvn_mort/sh_mains.lua")
	include("kvn_mort/cl_images.lua")
	include("kvn_mort/cl_mort.lua")
end

