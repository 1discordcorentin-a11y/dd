-- oink.industries
-- lua source: addons/kvn_armes_visibles/lua/autorun/kvn_armes_visibles.lua


















KvnArmesVisibles = KvnArmesVisibles or {}

AddCSLuaFile("kvn_armes_visibles/sh_config.lua")
AddCSLuaFile("kvn_armes_visibles/sh_choix.lua")
AddCSLuaFile("kvn_armes_visibles/cl_armes.lua")

include("kvn_armes_visibles/sh_config.lua")
include("kvn_armes_visibles/sh_choix.lua")

if SERVER then
	include("kvn_armes_visibles/sv_armes.lua")
else
	include("kvn_armes_visibles/cl_armes.lua")
end

