-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/plante/load.lua
if SERVER then
	AddCSLuaFile("aeris_arenes/plante/sh_cinematique.lua")
	AddCSLuaFile("aeris_arenes/plante/cl_zones.lua")
	AddCSLuaFile("aeris_arenes/plante/cl_anims.lua")
	AddCSLuaFile("aeris_arenes/plante/cl_cinematique.lua")
	AddCSLuaFile("aeris_arenes/plante/cl_flash.lua")
	AddCSLuaFile("aeris_arenes/plante/cl_sound.lua")
	AddCSLuaFile("aeris_arenes/plante/cl_transition.lua")
	include("aeris_arenes/plante/sh_cinematique.lua")
	include("aeris_arenes/plante/sv_cinematique.lua")
	include("aeris_arenes/plante/sv_map.lua")
	include("aeris_arenes/plante/sv_mission.lua")
else
	include("aeris_arenes/plante/sh_cinematique.lua")
	include("aeris_arenes/plante/cl_zones.lua")
	include("aeris_arenes/plante/cl_anims.lua")
	include("aeris_arenes/plante/cl_cinematique.lua")
	include("aeris_arenes/plante/cl_flash.lua")
	include("aeris_arenes/plante/cl_sound.lua")
	include("aeris_arenes/plante/cl_transition.lua")
end

