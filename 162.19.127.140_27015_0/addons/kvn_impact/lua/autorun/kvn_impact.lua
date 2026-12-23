-- oink.industries
-- lua source: addons/kvn_impact/lua/autorun/kvn_impact.lua










KvnImpact = KvnImpact or {}

local D = "kvn_impact/"
local PARTAGES = { "sh_config.lua" }
local SERVEUR = { "sv_impact.lua", "sv_arc9.lua" }

local CLIENT = { "cl_reglages.lua", "cl_sons.lua", "cl_dessin.lua", "cl_reticule.lua", "cl_touches.lua", "cl_recu.lua",
	"cl_mix.lua", "cl_menu.lua", "cl_arc9.lua" }

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(D .. f) end
	for _, f in ipairs(CLIENT) do AddCSLuaFile(D .. f) end


	for _, f in ipairs(file.Find("arc9/common/localization/zz_kvn*_fr.lua", "LUA")) do
		AddCSLuaFile("arc9/common/localization/" .. f)
	end
end

for _, f in ipairs(PARTAGES) do include(D .. f) end

if SERVER then
	for _, f in ipairs(SERVEUR) do include(D .. f) end
else
	for _, f in ipairs(CLIENT) do include(D .. f) end
end

