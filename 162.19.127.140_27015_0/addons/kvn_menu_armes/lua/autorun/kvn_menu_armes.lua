-- oink.industries
-- lua source: addons/kvn_menu_armes/lua/autorun/kvn_menu_armes.lua







local DOSSIER = "kvn_menu_armes/"

local donnees = {}
for _, f in ipairs((file.Find(DOSSIER .. "cl_donnees_*.lua", "LUA"))) do donnees[#donnees + 1] = f end
table.sort(donnees)

local CLIENT_FICHIERS = { "cl_bornes.lua", "cl_dessin.lua", "cl_vignettes.lua", "cl_arme.lua", "cl_menu.lua", "cl_pilote.lua" }

if SERVER then
	AddCSLuaFile()
	AddCSLuaFile(DOSSIER .. "sh_table.lua")
	AddCSLuaFile(DOSSIER .. "sh_max.lua")
	for _, f in ipairs(donnees) do AddCSLuaFile(DOSSIER .. f) end
	for _, f in ipairs(CLIENT_FICHIERS) do AddCSLuaFile(DOSSIER .. f) end
	include(DOSSIER .. "sh_table.lua")
	include(DOSSIER .. "sh_max.lua")
	return
end

include(DOSSIER .. "sh_table.lua")
include(DOSSIER .. "sh_max.lua")
for _, f in ipairs(donnees) do include(DOSSIER .. f) end
for _, f in ipairs(CLIENT_FICHIERS) do include(DOSSIER .. f) end

