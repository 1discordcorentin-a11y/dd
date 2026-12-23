-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_exclusion.lua



















KvnPolice = KvnPolice or {}
KvnPolice.OP = KvnPolice.OP or {}
local OP = KvnPolice.OP



local CODES = {
	EXCL_DEMANDER = 45, EXCL_VOTER = 46, EXCL_INFO = 47,
	EXCL_ETAT = 250, EXCL_FIN = 251, EXCL_REPONSE = 252, EXCL_SITUATION = 253,
}
for nom, code in pairs(CODES) do
	for autre, c in pairs(OP) do
		if c == code and autre ~= nom then
			ErrorNoHalt("[Kaven Gendarmerie] exclusion : le code " .. code .. " est déjà pris par " .. autre .. "\n")
		end
	end
	OP[nom] = code
end

KvnPolice.Exclusion = KvnPolice.Exclusion or {}
local E = KvnPolice.Exclusion




KvnPolice.ExclusionConfig = {
	Chefs = { commissaire = true },
	MinService = 3,
	Duree = 60,
	MinExclure = 3,
	RaisonMin = 10,
	RaisonMax = 120,
	Exclusion = 3600,
	DelaiDemandeur = 600,
	Protection = 600,
	Resultat = 5,
	DemandeCadence = 5,
}
E.Config = KvnPolice.ExclusionConfig

local function longueur(s)
	local n = 0
	for _ in string.gmatch(s, "[%z\1-\127\194-\244][\128-\191]*") do n = n + 1 end
	return n
end
E.Longueur = longueur



function E.NettoyerRaison(v)
	local cfg = E.Config
	if type(v) ~= "string" then return nil, "La raison doit faire au moins " .. cfg.RaisonMin .. " caractères." end

	if #v > cfg.RaisonMax * 4 + 64 then return nil, "La raison fait au plus " .. cfg.RaisonMax .. " caractères." end
	v = string.gsub(v, "[%z\1-\31\127]", " ")
	v = string.gsub(v, "%s+", " ")
	v = string.match(v, "^%s*(.-)%s*$") or ""

	local propre = {}
	for c in string.gmatch(v, "[%z\1-\127\194-\244][\128-\191]*") do propre[#propre + 1] = c end
	v = table.concat(propre)
	local n = longueur(v)
	if n < cfg.RaisonMin then return nil, "La raison doit faire au moins " .. cfg.RaisonMin .. " caractères." end
	if n > cfg.RaisonMax then return nil, "La raison fait au plus " .. cfg.RaisonMax .. " caractères." end
	return v, nil
end



function E.Resultat(pour, contre)
	pour, contre = tonumber(pour) or 0, tonumber(contre) or 0
	if pour >= E.Config.MinExclure and pour > contre then return "exclu" end
	return "garde"
end

