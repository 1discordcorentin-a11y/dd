-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_avis.lua














KvnPolice = KvnPolice or {}
local C = KvnPolice.Config

KvnPolice.OP.AVIS_DEMANDER = 42
KvnPolice.OP.AVIS_LANCER = 43
KvnPolice.OP.AVIS_LEVER = 44
KvnPolice.OP.AVIS_LISTE = 161
KvnPolice.OP.AVIS_JOUEURS = 162
KvnPolice.OP.AVIS_RETOUR = 163

KvnPolice.Avis = KvnPolice.Avis or {}
local A = KvnPolice.Avis

A.DetailMax = 60






local FREQUENTS = { "meurtre", "tentative", "agression", "tirs", "braquage", "refus", "vehicule", "racket", "cambriolage",
	"drogue", "port" }


local COURTS = { braquage = "Braquage", drogue = "Drogue" }

A.Motifs = {}
A.MotifParId = {}

local function poser(id, frequent)
	local inf = C.InfractionParId[id]
	if not inf or A.MotifParId[id] then return end
	local m = { id = id, nom = COURTS[id] or inf.nom, frequent = frequent }
	A.Motifs[#A.Motifs + 1] = m
	A.MotifParId[id] = m
end

for _, id in ipairs(FREQUENTS) do poser(id, true) end
for _, inf in ipairs(C.Infractions) do poser(inf[1], false) end



function A.Detail(v)
	local t = KvnPolice.Texte(v, A.DetailMax)
	if not t then return nil end
	t = string.gsub(t, "%%", "")
	t = string.gsub(t, "%s+", " ")
	t = string.match(t, "^%s*(.-)%s*$")
	if t == "" then return nil end
	return t
end




function A.MotifTexte(id, detail)
	local m = A.MotifParId[id]
	if not m then return nil end
	if detail and detail ~= "" then return m.nom .. " (" .. detail .. ")" end
	return m.nom
end

