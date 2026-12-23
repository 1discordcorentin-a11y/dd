-- oink.industries
-- lua source: addons/kvn_graphismes/lua/autorun/kvn_graphismes.lua



if SERVER then
	AddCSLuaFile("kvn_graphismes/sh_config.lua")
	AddCSLuaFile("kvn_graphismes/sh_lut.lua")
	AddCSLuaFile("kvn_graphismes/cl_graphismes.lua")
	include("kvn_graphismes/sh_config.lua")
	include("kvn_graphismes/sh_lut.lua")
	include("kvn_graphismes/sv_graphismes.lua")
else
	include("kvn_graphismes/sh_config.lua")
	include("kvn_graphismes/sh_lut.lua")
	include("kvn_graphismes/cl_graphismes.lua")
end

