-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/sh_lieux.lua










KvnPompiers = KvnPompiers or {}

local LIEUX = {
	rp_rockford_glife_new_v1b = {


		{ id = "pizzahut", nom = "Pizza Hut", type = "Feu de restaurant", repere = Vector(-3533, 6774, 108),
			foyers = { { Vector(-3485, 7036, 8), "grand" }, { Vector(-3581, 7036, 8), "petit" }, { Vector(-3437, 6972, 8), "petit" }, { Vector(-3629, 6972, 8), "moyen" }, { Vector(-3533, 6972, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "bar", nom = "Le Bar", type = "Feu de restaurant", repere = Vector(-9724, 5870, 148),
			foyers = { { Vector(-9970, 5694, 48), "grand" }, { Vector(-9986, 5902, 48), "petit" }, { Vector(-9922, 5774, 48), "petit" }, { Vector(-9922, 5870, 48), "moyen" }, { Vector(-9858, 5822, 48), "moyen" } },
			depart = { 1, 2 } },
		{ id = "boutique5", nom = "Boutique 5 · près du casino", type = "Feu de commerce", repere = Vector(-10021, 1353, 108),
			foyers = { { Vector(-10072, 1092, 8), "grand" }, { Vector(-9927, 1155, 8), "petit" }, { Vector(-10119, 1156, 8), "petit" }, { Vector(-10023, 1156, 8), "moyen" }, { Vector(-10071, 1220, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "boutique1", nom = "Boutique 1 · place de la fontaine", type = "Feu de commerce", repere = Vector(-1938, 5390, 108),
			foyers = { { Vector(-1890, 5652, 8), "grand" }, { Vector(-1986, 5652, 8), "petit" }, { Vector(-1842, 5588, 8), "petit" }, { Vector(-2034, 5588, 8), "moyen" }, { Vector(-1938, 5588, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "boutique2", nom = "Boutique 2 · place de la fontaine", type = "Feu de commerce", repere = Vector(-1938, 4954, 108),
			foyers = { { Vector(-1986, 4692, 8), "grand" }, { Vector(-1890, 4692, 8), "petit" }, { Vector(-2034, 4756, 8), "petit" }, { Vector(-1842, 4756, 8), "moyen" }, { Vector(-1938, 4756, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "boutique3", nom = "Boutique 3 · près de l'armurerie", type = "Feu de commerce", repere = Vector(-5984, 3510, 164),
			foyers = { { Vector(-5936, 3772, 64), "grand" }, { Vector(-6032, 3772, 64), "petit" }, { Vector(-5888, 3708, 64), "petit" }, { Vector(-6080, 3708, 64), "moyen" }, { Vector(-5984, 3708, 64), "moyen" } },
			depart = { 1, 2 } },
		{ id = "appartement1", nom = "Appartement 1 · près du Starducks", type = "Feu d'habitation", repere = Vector(-6138, 771, 108),
			foyers = { { Vector(-6058, 1017, 8), "grand" }, { Vector(-6186, 1033, 8), "petit" }, { Vector(-6058, 921, 8), "petit" }, { Vector(-6138, 969, 8), "moyen" }, { Vector(-6186, 905, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "appartement2", nom = "Appartement 2 · près du Starducks", type = "Feu d'habitation", repere = Vector(-5785, 771, 108),
			foyers = { { Vector(-5737, 1033, 8), "grand" }, { Vector(-5817, 1033, 8), "petit" }, { Vector(-5689, 969, 8), "petit" }, { Vector(-5785, 969, 8), "moyen" }, { Vector(-5737, 905, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "garage", nom = "Garage du dépanneur", type = "Feu de garage", repere = Vector(-3032, 4322, 108),
			foyers = { { Vector(-3080, 4060, 8), "grand" }, { Vector(-2984, 4060, 8), "petit" }, { Vector(-3128, 4124, 8), "petit" }, { Vector(-2936, 4124, 8), "moyen" }, { Vector(-3032, 4124, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "residence", nom = "Hall de la résidence Rockford", type = "Feu d'habitation", repere = Vector(-11274, 5296, 110),
			foyers = { { Vector(-11012, 5248, 51), "grand" }, { Vector(-11012, 5344, 51), "petit" }, { Vector(-11076, 5200, 51), "petit" }, { Vector(-11076, 5392, 51), "moyen" }, { Vector(-11076, 5296, 51), "moyen" } },
			depart = { 1, 2 } },
		{ id = "maison1", nom = "Maison 1", type = "Feu d'habitation", repere = Vector(6290, 5614, 108),
			foyers = { { Vector(6028, 5566, 8), "grand" }, { Vector(6028, 5662, 8), "petit" }, { Vector(6092, 5518, 8), "petit" }, { Vector(6092, 5614, 8), "moyen" }, { Vector(6156, 5566, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "maison2", nom = "Maison 2", type = "Feu d'habitation", repere = Vector(6746, 5614, 108),
			foyers = { { Vector(6484, 5566, 8), "grand" }, { Vector(6484, 5662, 8), "petit" }, { Vector(6548, 5518, 8), "petit" }, { Vector(6548, 5614, 8), "moyen" }, { Vector(6612, 5566, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "maison3", nom = "Maison 3", type = "Feu d'habitation", repere = Vector(7030, 5962, 131),
			foyers = { { Vector(7030, 5592, 31), "grand" }, { Vector(6982, 5700, 31), "petit" }, { Vector(6934, 5764, 31), "petit" }, { Vector(7030, 5764, 31), "moyen" }, { Vector(6982, 5828, 31), "moyen" } },
			depart = { 1, 2 } },
		{ id = "maison4", nom = "Maison 4", type = "Feu d'habitation", repere = Vector(3278, 4892, 119),
			foyers = { { Vector(3326, 5154, 27), "grand" }, { Vector(3230, 5154, 27), "petit" }, { Vector(3374, 5090, 27), "petit" }, { Vector(3182, 5090, 27), "moyen" }, { Vector(3278, 5090, 27), "moyen" } },
			depart = { 1, 2 } },
		{ id = "maison5", nom = "Maison 5", type = "Feu d'habitation", repere = Vector(5440, 4891, 124),
			foyers = { { Vector(5376, 5153, 32), "grand" }, { Vector(5504, 5137, 32), "petit" }, { Vector(5520, 5041, 32), "petit" }, { Vector(5376, 5025, 32), "moyen" }, { Vector(5440, 5089, 32), "moyen" } },
			depart = { 1, 2 } },
		{ id = "villa2", nom = "Villa 2", type = "Feu d'habitation", repere = Vector(2923, 7953, 132),
			foyers = { { Vector(2875, 7691, 32), "grand" }, { Vector(2971, 7691, 32), "petit" }, { Vector(2827, 7755, 32), "petit" }, { Vector(3019, 7755, 32), "moyen" }, { Vector(2923, 7755, 32), "moyen" } },
			depart = { 1, 2 } },
		{ id = "villa3", nom = "Villa 3", type = "Feu d'habitation", repere = Vector(6612, 7350, 132),
			foyers = { { Vector(6350, 7398, 32), "grand" }, { Vector(6350, 7302, 32), "petit" }, { Vector(6414, 7446, 32), "petit" }, { Vector(6414, 7254, 32), "moyen" }, { Vector(6414, 7350, 32), "moyen" } },
			depart = { 1, 2 } },
		{ id = "superette", nom = "Supérette de la station", type = "Feu de commerce", repere = Vector(11910, 7469, 108),
			foyers = { { Vector(12210, 7341, 56), "grand" }, { Vector(12172, 7421, 16), "petit" }, { Vector(12108, 7373, 56), "moyen" }, { Vector(12044, 7517, 16), "moyen" } },
			depart = { 1, 2 } },
		{ id = "supermarche", nom = "Supermarché du centre commercial", type = "Feu de commerce", repere = Vector(11276, -2178, 108),
			foyers = { { Vector(11452, -2044, 8), "grand" }, { Vector(11276, -1878, 40), "petit" }, { Vector(11372, -1996, 8), "petit" }, { Vector(11276, -1948, 40), "moyen" }, { Vector(11212, -2044, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "kappels", nom = "Kappel's", type = "Feu de commerce", repere = Vector(9764, -2178, 108),
			foyers = { { Vector(9924, -1916, 8), "grand" }, { Vector(9812, -1916, 8), "petit" }, { Vector(9860, -1980, 8), "petit" }, { Vector(9668, -1980, 8), "moyen" }, { Vector(9764, -1980, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "entrepot1", nom = "Entrepôt de la zone industrielle", type = "Feu d'entrepôt", repere = Vector(-2338, -3535, 100),
			foyers = { { Vector(-2386, -3797, 8), "grand" }, { Vector(-2290, -3797, 8), "petit" }, { Vector(-2434, -3733, 8), "petit" }, { Vector(-2242, -3733, 8), "moyen" }, { Vector(-2338, -3733, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "entrepot2", nom = "Entrepôt de la centrale", type = "Feu d'entrepôt", repere = Vector(-8238, -3252, 108),
			foyers = { { Vector(-8190, -2990, 8), "grand" }, { Vector(-8286, -2990, 8), "petit" }, { Vector(-8142, -3054, 8), "petit" }, { Vector(-8334, -3054, 8), "moyen" }, { Vector(-8238, -3054, 8), "moyen" } },
			depart = { 1, 2 } },
		{ id = "entrepot3", nom = "Entrepôt du port", type = "Feu d'entrepôt", repere = Vector(2264, -3856, 100),
			foyers = { { Vector(2312, -3594, 4), "grand" }, { Vector(2216, -3594, 4), "petit" }, { Vector(2360, -3658, 4), "petit" }, { Vector(2168, -3658, 4), "moyen" }, { Vector(2264, -3658, 4), "moyen" } },
			depart = { 1, 2 } },
		{ id = "entrepot4", nom = "Hangar du port", type = "Feu d'entrepôt", repere = Vector(3440, -3856, 100),
			foyers = { { Vector(3488, -3594, 4), "grand" }, { Vector(3392, -3594, 4), "petit" }, { Vector(3536, -3658, 4), "petit" }, { Vector(3344, -3658, 4), "moyen" }, { Vector(3440, -3658, 4), "moyen" } },
			depart = { 1, 2 } },
	},
}



do
	local t = {}
	for _, l in ipairs(LIEUX.rp_rockford_glife_new_v1b) do
		if l.id ~= "supermarche" and l.id ~= "kappels" then t[#t + 1] = l end
	end
	LIEUX.rp_rockford_kaven = t
end

local parCarte = {}




function KvnPompiers.LieuxCarte()
	local carte = string.lower(game.GetMap())
	local r = parCarte[carte]
	if r then return r end
	r = { liste = {}, parId = {} }
	for _, l in ipairs(LIEUX[carte] or {}) do
		local foyers = {}
		local centre = Vector(0, 0, 0)
		for i, f in ipairs(l.foyers) do
			foyers[i] = { pos = f[1], taille = f[2] or "moyen" }
			centre:Add(f[1])
		end
		if #foyers > 0 then
			centre:Div(#foyers)
			local rayon = 0
			for i, f in ipairs(foyers) do
				rayon = math.max(rayon, centre:Distance(f.pos))
				local v = {}
				for j, g in ipairs(foyers) do
					if j ~= i then v[#v + 1] = { j = j, d = f.pos:Distance(g.pos) } end
				end
				table.sort(v, function(a, b) return a.d < b.d end)
				f.voisins = v
			end
			local lieu = { id = l.id, nom = l.nom, type = l.type, repere = l.repere or centre, foyers = foyers,
				depart = l.depart or { 1 }, centre = centre, rayon = rayon }
			r.liste[#r.liste + 1] = lieu
			r.parId[l.id] = lieu
		end
	end
	parCarte[carte] = r
	return r
end

