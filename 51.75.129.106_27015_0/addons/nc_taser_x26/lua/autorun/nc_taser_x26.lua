-- oink.industries
-- lua source: addons/nc_taser_x26/lua/autorun/nc_taser_x26.lua
-- Taser X26 : reprise de « The Ultimate Taser » (Sgt.Val, Workshop 1729622779) — modèles et textures
-- d'origine, arme réécrite (sondes et fils, laser, lampe LED, cycle de 5 s, cartouches, écran CID).
NcTaser = NcTaser or {}

local DOSSIER = "nc_taser_x26/"

local function partage(nom)
	AddCSLuaFile(DOSSIER .. nom)
	include(DOSSIER .. nom)
end

local function client(nom)
	if SERVER then
		AddCSLuaFile(DOSSIER .. nom)
	else
		include(DOSSIER .. nom)
	end
end

partage("sh_config.lua")
partage("sh_taser.lua")
client("cl_taser.lua")

if SERVER then
	include(DOSSIER .. "sv_telechargement.lua")
	include(DOSSIER .. "sv_taser.lua")
end

