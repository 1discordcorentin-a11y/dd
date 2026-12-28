-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/combat/load.lua
if SERVER then
	AddCSLuaFile("aeris_arenes/combat/sh_epreuve.lua")
	AddCSLuaFile("aeris_arenes/combat/sh_cinematique.lua")
	AddCSLuaFile("aeris_arenes/combat/cl_cinematique.lua")
	AddCSLuaFile("aeris_arenes/combat/cl_epreuve.lua")
	AddCSLuaFile("aeris_arenes/combat/cl_transition.lua")
	include("aeris_arenes/combat/sh_cinematique.lua")
	include("aeris_arenes/combat/sv_epreuve.lua")
else
	include("aeris_arenes/combat/sh_cinematique.lua")
	include("aeris_arenes/combat/cl_cinematique.lua")
	include("aeris_arenes/combat/cl_epreuve.lua")
	include("aeris_arenes/combat/cl_transition.lua")
end

