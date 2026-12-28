-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/fee/load.lua
if SERVER then
	AddCSLuaFile("aeris_arenes/fee/sh_epreuve.lua")
	AddCSLuaFile("aeris_arenes/fee/sh_cinematique.lua")
	AddCSLuaFile("aeris_arenes/fee/cl_cinematique.lua")
	AddCSLuaFile("aeris_arenes/fee/cl_epreuve.lua")
	AddCSLuaFile("aeris_arenes/fee/cl_lumieres.lua")
	AddCSLuaFile("aeris_arenes/fee/cl_transition.lua")
	include("aeris_arenes/fee/sh_cinematique.lua")
	include("aeris_arenes/fee/sv_epreuve.lua")
else
	include("aeris_arenes/fee/sh_cinematique.lua")
	include("aeris_arenes/fee/cl_cinematique.lua")
	include("aeris_arenes/fee/cl_epreuve.lua")
	include("aeris_arenes/fee/cl_lumieres.lua")
	include("aeris_arenes/fee/cl_transition.lua")
end

