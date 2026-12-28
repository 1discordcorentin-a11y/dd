-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/glace/load.lua
if SERVER then
	AddCSLuaFile("aeris_arenes/glace/sh_epreuve.lua")
	AddCSLuaFile("aeris_arenes/glace/sh_cinematique.lua")
	AddCSLuaFile("aeris_arenes/glace/cl_cinematique.lua")
	AddCSLuaFile("aeris_arenes/glace/cl_epreuve.lua")
	AddCSLuaFile("aeris_arenes/glace/cl_transition.lua")
	include("aeris_arenes/glace/sh_cinematique.lua")
	include("aeris_arenes/glace/sv_epreuve.lua")
else
	include("aeris_arenes/glace/sh_cinematique.lua")
	include("aeris_arenes/glace/cl_cinematique.lua")
	include("aeris_arenes/glace/cl_epreuve.lua")
	include("aeris_arenes/glace/cl_transition.lua")
end

