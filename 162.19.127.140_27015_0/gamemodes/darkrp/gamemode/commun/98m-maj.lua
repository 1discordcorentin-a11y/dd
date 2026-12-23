-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/98m-maj.lua











KAVEN = KAVEN or {}
KAVEN.Maj = KAVEN.Maj or {}
local M = KAVEN.Maj


M.Heure = os.time({ year = 2026, month = 12, day = 19, hour = 17, min = 0, sec = 0 })





M.Variantes = { "annonce", "bientot", "la" }
M.VarianteNum = {}
for i, v in ipairs(M.Variantes) do M.VarianteNum[v] = i end

local N = KAVEN.Net
if N and N.Declarer then

	N.Declarer("kvn.maj.annonce", { champs = {
		{ nom = "variante", type = "entier", min = 1, max = 3 },
		{ nom = "secondes", type = "entier", min = 0, max = 864000 },
	} })
end

