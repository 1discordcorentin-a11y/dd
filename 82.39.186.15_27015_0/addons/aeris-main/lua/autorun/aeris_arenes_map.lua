-- oink.industries
-- lua source: addons/aeris-main/lua/autorun/aeris_arenes_map.lua
AerisArenes = AerisArenes or {}

local ROOT = "aeris_arenes/"
local GAMES = {"glace", "roche", "plante", "feu", "eau", "combat", "spectre", "fee"}

local function loadShared(path)
	if SERVER then AddCSLuaFile(path) end
	include(path)
end

local function loadClient(path)
	if SERVER then AddCSLuaFile(path) else include(path) end
end

loadShared(ROOT .. "sh_config.lua")
loadShared(ROOT .. "sh_ville.lua")
loadShared(ROOT .. "sh_ville_positions.lua")
loadShared(ROOT .. "sh_ville_grottes.lua")
loadShared(ROOT .. "sh_ville_relief.lua")
loadShared(ROOT .. "sh_carte.lua")
loadShared(ROOT .. "sh_zones.lua")
if SERVER then
	include(ROOT .. "sv_main.lua")
	include(ROOT .. "sv_lac.lua")
	include(ROOT .. "sv_salles.lua")
	include(ROOT .. "sv_ville.lua")
end
loadClient(ROOT .. "cl_panneaux.lua")
loadClient(ROOT .. "cl_portails.lua")
loadClient(ROOT .. "cl_musique.lua")
loadClient(ROOT .. "cl_lac.lua")
loadShared(ROOT .. "sh_biomes.lua")
loadClient(ROOT .. "cl_rivage.lua")
loadClient(ROOT .. "cl_halos.lua")
loadClient(ROOT .. "cl_ambiance.lua")
loadShared(ROOT .. "sh_lointain.lua")
loadClient(ROOT .. "cl_horizon.lua")
loadClient(ROOT .. "cl_lointain.lua")
loadClient(ROOT .. "cl_nuages.lua")
loadClient(ROOT .. "cl_ville.lua")
loadClient(ROOT .. "cl_ciel_nuit.lua")
loadClient(ROOT .. "cl_ciel_spectre.lua")
loadClient(ROOT .. "cl_ciel_decor.lua")
loadClient(ROOT .. "cl_mouettes.lua")

for _, name in ipairs(GAMES) do
	loadShared(ROOT .. name .. "/load.lua")
end

