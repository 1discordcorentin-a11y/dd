-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/98c-manga.lua










KAVEN = KAVEN or {}
KAVEN.Manga = KAVEN.Manga or {}
local M = KAVEN.Manga



M.Adresse = "162.19.127.140:27016"
M.Nom = "KAVEN · Demon Slayer RP"
M.Discord = "discord.gg/kavends"
M.Kristaux = 300


M.Variantes = { "veille", "jour", "ouvert", "rappel" }
M.VarianteNum = {}
for i, v in ipairs(M.Variantes) do M.VarianteNum[v] = i end

local N = KAVEN.Net
if N and N.Declarer then

	N.Declarer("kvn.manga.annonce", { champs = {
		{ nom = "variante", type = "entier", min = 1, max = 4 },
		{ nom = "secondes", type = "entier", min = 0, max = 864000 },
	} })

	N.Declarer("kvn.manga.rejoindre", { champs = {
		{ nom = "secondes", type = "entier", min = 0, max = 864000 },
	} })
end

