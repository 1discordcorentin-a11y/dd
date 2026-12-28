-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/feu/load.lua
if SERVER then
	AddCSLuaFile("aeris_arenes/feu/sh_epreuve.lua")
	AddCSLuaFile("aeris_arenes/feu/sh_cinematique.lua")
	AddCSLuaFile("aeris_arenes/feu/cl_cinematique.lua")
	AddCSLuaFile("aeris_arenes/feu/cl_epreuve.lua")
	AddCSLuaFile("aeris_arenes/feu/cl_transition.lua")
	include("aeris_arenes/feu/sh_cinematique.lua")
	include("aeris_arenes/feu/sv_epreuve.lua")
else
	include("aeris_arenes/feu/sh_cinematique.lua")
	include("aeris_arenes/feu/cl_cinematique.lua")
	include("aeris_arenes/feu/cl_epreuve.lua")
	include("aeris_arenes/feu/cl_transition.lua")
end

