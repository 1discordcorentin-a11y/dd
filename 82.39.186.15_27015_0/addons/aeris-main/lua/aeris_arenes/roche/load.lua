-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/roche/load.lua
if SERVER then
	AddCSLuaFile("aeris_arenes/roche/sh_epreuve.lua")
	AddCSLuaFile("aeris_arenes/roche/sh_cinematique.lua")
	AddCSLuaFile("aeris_arenes/roche/cl_cinematique.lua")
	AddCSLuaFile("aeris_arenes/roche/cl_epreuve.lua")
	AddCSLuaFile("aeris_arenes/roche/cl_transition.lua")
	include("aeris_arenes/roche/sh_cinematique.lua")
	include("aeris_arenes/roche/sv_epreuve.lua")
else
	include("aeris_arenes/roche/sh_cinematique.lua")
	include("aeris_arenes/roche/cl_cinematique.lua")
	include("aeris_arenes/roche/cl_epreuve.lua")
	include("aeris_arenes/roche/cl_transition.lua")
end

