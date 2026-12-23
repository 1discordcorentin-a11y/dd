-- oink.industries
-- lua source: addons/kvn_accueil/lua/autorun/kvn_accueil.lua





local IMAGES = { "cl_images_1.lua", "cl_images_2.lua", "cl_images_3.lua", "cl_images_4.lua" }

local CLIENT_FICHIERS = { "cl_fond.lua", "cl_optimisations.lua", "cl_ecran.lua", "cl_accueil.lua" }

if SERVER then
	AddCSLuaFile("kvn_accueil/sh_config.lua")
	for _, f in ipairs(IMAGES) do AddCSLuaFile("kvn_accueil/" .. f) end
	for _, f in ipairs(CLIENT_FICHIERS) do AddCSLuaFile("kvn_accueil/" .. f) end
	include("kvn_accueil/sh_config.lua")
	include("kvn_accueil/sv_accueil.lua")
else
	include("kvn_accueil/sh_config.lua")
	for _, f in ipairs(IMAGES) do include("kvn_accueil/" .. f) end
	for _, f in ipairs(CLIENT_FICHIERS) do include("kvn_accueil/" .. f) end
end

