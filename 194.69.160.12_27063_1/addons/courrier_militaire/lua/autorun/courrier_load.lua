-- oink.industries
-- lua source: addons/courrier_militaire/lua/autorun/courrier_load.lua
--[[
	COURRIER MILITAIRE
	Système de courrier réaliste (Seconde Guerre mondiale) pour serveur GMod Military RP.
	Compatible DarkRP (grades = jobs, argent, admins = officiers), fonctionne aussi en standalone.

	Auteur : généré pour ant.ibanez33
	Chargeur principal — inclut tous les fichiers dans le bon ordre.
]]

COURRIER = COURRIER or {}
COURRIER.Version = "2.7.0"

local partages = {
	"courrier_militaire/sh_config.lua",
	"courrier_militaire/sh_courrier.lua",
	"courrier_militaire/sh_menu.lua", -- page « Réglages LBDH » (LimuleLib.ServerConfig, gardée telle quelle)
}

-- Fichiers SERVEUR : jamais AddCSLuaFile'd, donc jamais envoyés aux joueurs.
-- sv_discord.lua y tient les URL de webhook : ne le déplace pas ailleurs.
local serveur = {
	"courrier_militaire/sv_discord.lua",
	"courrier_militaire/sv_discord_annuaire.lua", -- après sv_discord : réutilise son client HTTP
	"courrier_militaire/sv_courrier.lua",
	"courrier_militaire/sv_officier.lua",
}

local client = {
	"courrier_militaire/cl_ui.lua",         -- outils communs des fenêtres (LimuleLib v3) : avant les autres
	"courrier_militaire/cl_net.lua",
	"courrier_militaire/cl_lecture.lua",
	"courrier_militaire/cl_boite.lua",
	"courrier_militaire/cl_enveloppe.lua",
	"courrier_militaire/cl_officier.lua",
	"courrier_militaire/cl_etiquettes.lua", -- étiquettes 3D2D et indication de l'enveloppe en main
}

-- Fichiers partagés (serveur + client)
for _, f in ipairs(partages) do
	if SERVER then AddCSLuaFile(f) end
	include(f)
end

if SERVER then
	-- Envoi des fichiers client aux joueurs
	for _, f in ipairs(client) do AddCSLuaFile(f) end
	-- Chargement serveur
	for _, f in ipairs(serveur) do include(f) end

	MsgC(Color(120, 200, 120), "[Courrier Militaire] ", Color(220, 220, 220), "Chargé côté serveur (v" .. COURRIER.Version .. ")\n")
else
	for _, f in ipairs(client) do include(f) end
end

