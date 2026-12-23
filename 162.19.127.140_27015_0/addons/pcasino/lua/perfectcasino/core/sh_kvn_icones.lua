-- oink.industries
-- lua source: addons/pcasino/lua/perfectcasino/core/sh_kvn_icones.lua
-- KAVEN (23/09/2026) : les icones du casino, en 256 px, livrees avec le Lua.
--
-- Les originales font 1 024 a 2 048 px (25 Mo pour 22 icones). Elles etaient
-- telechargees depuis le site de l'auteur a la premiere venue, puis decodees
-- a CHAQUE connexion : 1,7 s de chargement et ~200 Mo de memoire video, pour
-- des icones affichees en 50 a 100 px sur les machines. Ici : 395 Ko en tout,
-- ecrits une seule fois dans data/kaven_pcasino/, puis charges en quelques ms.
--
-- Une icone ajoutee plus tard dans la config (AddIcon avec une adresse) garde
-- l'ancien fonctionnement : telechargement puis data/pcasino_data/ui/.
-- Chaque icone est coupee en morceaux de 30 000 caracteres (kvn_icones/<id>_<n>.lua)
-- pour rester loin de toute limite de taille des fichiers Lua envoyes aux
-- joueurs. Pour en ajouter une : ses morceaux, { id, nombre } dans IDS, et
-- VERSION a incrementer.

local IDS = { { "anything", 1 }, { "bell", 1 }, { "berry", 1 }, { "cherry", 1 }, { "clover", 2 }, { "diamond", 1 }, { "dollar", 1 }, { "melon", 1 }, { "seven", 1 }, { "gold", 1 }, { "coins", 1 }, { "emerald", 1 }, { "bag", 1 }, { "bar", 1 }, { "coin", 1 }, { "vault", 1 }, { "chest", 1 }, { "mystery_1", 2 }, { "mystery_2", 3 }, { "mystery_3", 3 }, { "dolla", 1 }, { "car", 2 } }
local VERSION = "1"
local DOSSIER = "perfectcasino/core/kvn_icones/"

if SERVER then
	for _, v in ipairs(IDS) do
		for n = 1, v[2] do AddCSLuaFile(DOSSIER .. v[1] .. "_" .. n .. ".lua") end
	end
	return
end

PerfectCasino.KvnIcones = {}
file.CreateDir("kaven_pcasino")
local aJour = file.Read("kaven_pcasino/version.txt", "DATA") == VERSION
for _, v in ipairs(IDS) do
	local id = v[1]
	local chemin = "kaven_pcasino/" .. id .. ".png"
	if not aJour or not file.Exists(chemin, "DATA") then
		local morceaux = {}
		for n = 1, v[2] do morceaux[n] = include(DOSSIER .. id .. "_" .. n .. ".lua") or "" end
		file.Write(chemin, util.Base64Decode(table.concat(morceaux)))
	end
	if file.Exists(chemin, "DATA") then PerfectCasino.KvnIcones[id] = true end
end
file.Write("kaven_pcasino/version.txt", VERSION)

