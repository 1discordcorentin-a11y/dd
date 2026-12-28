-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/eau/load.lua
if SERVER then
	AddCSLuaFile("aeris_arenes/eau/sh_epreuve.lua")
	AddCSLuaFile("aeris_arenes/eau/sh_cinematique.lua")
	AddCSLuaFile("aeris_arenes/eau/cl_cinematique.lua")
	AddCSLuaFile("aeris_arenes/eau/cl_epreuve.lua")
	AddCSLuaFile("aeris_arenes/eau/cl_transition.lua")
	include("aeris_arenes/eau/sh_cinematique.lua")
	include("aeris_arenes/eau/sv_epreuve.lua")
else
	include("aeris_arenes/eau/sh_cinematique.lua")
	include("aeris_arenes/eau/cl_cinematique.lua")
	include("aeris_arenes/eau/cl_epreuve.lua")
	include("aeris_arenes/eau/cl_transition.lua")
end

