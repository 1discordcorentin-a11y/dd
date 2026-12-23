-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_medailles.lua
























KvnPolice = KvnPolice or {}
KvnPolice.OP = KvnPolice.OP or {}
KvnPolice.OP.MEDAILLE = 200

local H = 3600

KvnPolice.Medailles = {
	{ id = "arrestation_1", nom = "Première arrestation", texte = "Ton premier suspect remis au geôlier.",
		famille = "arrestation", metal = "bronze", stat = "arrestations", seuil = 1 },
	{ id = "arrestation_10", nom = "10 arrestations", texte = "Dix suspects remis au geôlier.",
		famille = "arrestation", metal = "bronze", stat = "arrestations", seuil = 10 },
	{ id = "arrestation_50", nom = "50 arrestations", texte = "Cinquante suspects remis au geôlier.",
		famille = "arrestation", metal = "argent", stat = "arrestations", seuil = 50 },
	{ id = "arrestation_100", nom = "100 arrestations", texte = "Cent suspects remis au geôlier.",
		famille = "arrestation", metal = "or", stat = "arrestations", seuil = 100 },
	{ id = "braquage_1", nom = "Premier braquage déjoué", texte = "Tu étais sur place quand le braquage est tombé.",
		famille = "braquage", metal = "bronze", stat = "braquages", seuil = 1 },
	{ id = "braquage_10", nom = "10 braquages déjoués", texte = "Dix braquages arrêtés avec toi sur place.",
		famille = "braquage", metal = "or", stat = "braquages", seuil = 10 },
	{ id = "appel_25", nom = "25 appels au 17", texte = "Vingt-cinq appels pris, et tu es arrivé à chaque fois.",
		famille = "appel", metal = "argent", stat = "appels", seuil = 25 },
	{ id = "amende_50", nom = "50 amendes", texte = "Cinquante amendes dressées.",
		famille = "amende", metal = "argent", stat = "amendes", seuil = 50 },
	{ id = "service_100", nom = "100 h de service", texte = "Cent heures sur le terrain.",
		famille = "service", metal = "argent", stat = "secondes", seuil = 100 * H },
	{ id = "service_300", nom = "300 h de service", texte = "Trois cents heures sur le terrain.",
		famille = "service", metal = "or", stat = "secondes", seuil = 300 * H },
	{ id = "ceremonie_1", nom = "Première cérémonie", texte = "Présent à ta première cérémonie.",
		famille = "ceremonie", metal = "bronze", stat = "ceremonies", seuil = 1 },

	{ id = "medaille_gendarmerie", nom = "Médaille de la Gendarmerie", texte = "Remise par le commissaire, en cérémonie.",
		famille = "honneur", metal = "argent", main = true },
	{ id = "citation", nom = "Citation à l'ordre", texte = "Ton nom cité devant toute la gendarmerie.",
		famille = "honneur", metal = "or", main = true },
}

KvnPolice.MedailleParId = {}
for i, m in ipairs(KvnPolice.Medailles) do
	m.ordre = i
	m.image = m.image or m.id
	KvnPolice.MedailleParId[m.id] = m
end



KvnPolice.MedaillesParStat = {}
for _, m in ipairs(KvnPolice.Medailles) do
	if m.stat then
		local l = KvnPolice.MedaillesParStat[m.stat] or {}
		KvnPolice.MedaillesParStat[m.stat] = l
		l[#l + 1] = m
	end
end
for _, l in pairs(KvnPolice.MedaillesParStat) do
	table.sort(l, function(a, b) return a.seuil < b.seuil end)
end

if CLIENT then
	KvnPolice.Recevoir = KvnPolice.Recevoir or {}
	KvnPolice.Recevoir[KvnPolice.OP.MEDAILLE] = function(t)
		if type(t) ~= "table" or type(t.id) ~= "string" then return end
		local m = KvnPolice.MedailleParId[t.id]
		if m then
			for _, k in ipairs({ "nom", "texte", "image", "famille", "metal" }) do
				if t[k] == nil then t[k] = m[k] end
			end
		end
		hook.Run("KvnPolice_Medaille", t)
	end
end

