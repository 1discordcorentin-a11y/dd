-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/spectre/load.lua
if SERVER then
	AddCSLuaFile("aeris_arenes/spectre/sh_epreuve.lua")
	AddCSLuaFile("aeris_arenes/spectre/sh_cinematique.lua")
	AddCSLuaFile("aeris_arenes/spectre/cl_cinematique.lua")
	AddCSLuaFile("aeris_arenes/spectre/cl_epreuve.lua")
	AddCSLuaFile("aeris_arenes/spectre/cl_transition.lua")
	include("aeris_arenes/spectre/sh_cinematique.lua")
	include("aeris_arenes/spectre/sv_epreuve.lua")
else
	include("aeris_arenes/spectre/sh_cinematique.lua")
	include("aeris_arenes/spectre/cl_cinematique.lua")
	include("aeris_arenes/spectre/cl_epreuve.lua")
	include("aeris_arenes/spectre/cl_transition.lua")
end

