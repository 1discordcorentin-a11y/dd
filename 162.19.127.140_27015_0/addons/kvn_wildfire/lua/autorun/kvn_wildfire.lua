-- oink.industries
-- lua source: addons/kvn_wildfire/lua/autorun/kvn_wildfire.lua



KvnWildfire = KvnWildfire or {}

local PARTAGES = { "kvn_wildfire/sh_config.lua", "kvn_wildfire/sh_wildfire.lua" }
local SERVEUR = { "kvn_wildfire/sv_journal.lua", "kvn_wildfire/sv_wildfire.lua", "kvn_wildfire/sv_combat.lua", "kvn_wildfire/sv_cadre.lua", "kvn_wildfire/sv_arene.lua",
	"kvn_wildfire/sv_finale.lua", "kvn_wildfire/sv_largages.lua", "kvn_wildfire/sv_ac.lua" }
local CLIENT = { "kvn_wildfire/cl_images.lua", "kvn_wildfire/cl_wildfire.lua", "kvn_wildfire/cl_ambiance.lua", "kvn_wildfire/cl_son.lua", "kvn_wildfire/cl_base2.lua", "kvn_wildfire/cl_ecrans.lua", "kvn_wildfire/cl_couleurs.lua" }

if SERVER then
	for _, f in ipairs(PARTAGES) do AddCSLuaFile(f) end
	for _, f in ipairs(CLIENT) do AddCSLuaFile(f) end
	for _, f in ipairs(file.Find("kvn_wildfire/cl_*.lua", "LUA")) do AddCSLuaFile("kvn_wildfire/" .. f) end
end

for _, f in ipairs(PARTAGES) do include(f) end

if SERVER then
	for _, f in ipairs(SERVEUR) do include(f) end

	if file.Exists("kvn_wildfire/sv_essai.lua", "LUA") then include("kvn_wildfire/sv_essai.lua") end
else

	for _, f in ipairs(file.Find("kvn_wildfire/cl_sons_*.lua", "LUA")) do include("kvn_wildfire/" .. f) end
	for _, f in ipairs(file.Find("kvn_wildfire/cl_images_*.lua", "LUA")) do include("kvn_wildfire/" .. f) end
	for _, f in ipairs(CLIENT) do include(f) end
end

