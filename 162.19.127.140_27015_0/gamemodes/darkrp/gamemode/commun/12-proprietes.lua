-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/12-proprietes.lua




































KAVEN.Proprietes = KAVEN.Proprietes or {}
local PR = KAVEN.Proprietes

PR.Carte = "rp_rockford_glife_new_v1b"
PR.Max = 2
PR.MaxVIP = 3


PR.MaxAgent = 6
PR.Remise = 0.5
PR.Rendu = 0.666

PR.Proprietes = {
	{ nom = "Appartement 1", prix = 15000, m2 = 200, portes = { 3252, 3273, 3274, 3275 } },
	{ nom = "Appartement 2", prix = 15000, m2 = 200, portes = { 1555, 1578, 3253, 3272 } },
	{ nom = "Appartement HLM 1", prix = 7000, m2 = 55, portes = { 2383, 2386, 2401 } },
	{ nom = "Appartement HLM 2", prix = 7000, m2 = 60, portes = { 2390, 2391, 2400 } },
	{ nom = "Appartement HLM 3", prix = 7000, m2 = 55, portes = { 2333, 2334, 2351 } },
	{ nom = "Appartement HLM 4", prix = 7000, m2 = 60, portes = { 2344, 2346, 2347 } },
	{ nom = "Appartement HLM 5", prix = 7000, m2 = 55, portes = { 2377, 2381, 2382 } },
	{ nom = "Appartement HLM 6", prix = 7000, m2 = 55, portes = { 2371, 2375, 2376 } },
	{ nom = "Appartement HLM 7", prix = 7000, m2 = 55, portes = { 2329, 2331, 2332 } },
	{ nom = "Appartement HLM 8", prix = 7000, m2 = 55, portes = { 2319, 2326, 2328 } },
	{ nom = "Appartement HLM 9", prix = 7000, m2 = 55, portes = { 2357, 2369, 2370 } },
	{ nom = "Appartement HLM 10", prix = 7000, m2 = 60, portes = { 2352, 2355, 2356 } },
	{ nom = "Appartement HLM 11", prix = 7000, m2 = 55, portes = { 2314, 2315, 2316 } },
	{ nom = "Appartement HLM 12", prix = 7000, m2 = 60, portes = { 2313, 2317, 2318 } },
	{ nom = "Bar", prix = 9000, m2 = 100, portes = { 1469, 1573, 2128, 2792, 3394, 3408, 3626 } },
	{ nom = "Boutique 1", prix = 17000, m2 = 235, portes = { 1341, 1343, 1346 } },
	{ nom = "Boutique 2", prix = 17000, m2 = 240, portes = { 1337, 1339, 1350 } },
	{ nom = "Boutique 3", prix = 11000, m2 = 125, portes = { 3480, 3489, 3490, 3491 } },
	{ nom = "Boutique 4", prix = 10000, m2 = 115, portes = { 2715, 3126, 3492, 3493 } },
	{ nom = "Boutique 5", prix = 11000, m2 = 135, portes = { 2445, 2452 } },
	{ nom = "Casino", prix = 12000, m2 = 155, portes = { 2453, 2455 } },
	{ nom = "Boutique du centre commercial 1", prix = 10000, m2 = 115, portes = { 1961, 1962, 1963, 1966 } },
	{ nom = "Boutique du centre commercial 2", prix = 10000, m2 = 115, portes = { 1968, 1969, 1970, 1972 } },
	{ nom = "Chalet 1", prix = 7000, m2 = 50, portes = { 2424, 2425, 2439, 2440 } },
	{ nom = "Chalet 2", prix = 7000, m2 = 55, portes = { 2393, 2394, 2395, 2407 } },
	{ nom = "Chalet 3", prix = 7000, m2 = 60, portes = { 2340, 2341, 2342, 2343 } },
	{ nom = "Chantier", prix = 50000, m2 = 895, portes = { 3071 } },
	{ nom = "Club souterrain", prix = 50000, m2 = 1240, portes = { 2712, 2959, 2973, 2995, 2996, 3432, 3433, 3435, 3436, 3439, 3451, 3452, 3453, 3545 } },
	{ nom = "Entrepôt 1", prix = 37000, m2 = 605, portes = { 1773, 2543 } },
	{ nom = "Entrepôt 2", prix = 49000, m2 = 845, portes = { 1918, 1928, 2061 } },
	{ nom = "Entrepôt 3", prix = 17000, m2 = 250, portes = { 1485, 1486, 1500, 2358 } },
	{ nom = "Entrepôt 4", prix = 17000, m2 = 250, portes = { 2476, 2589, 2592, 2593 } },
	{ nom = "Local 1", prix = 6000, m2 = 35, portes = { 1864, 1865 } },
	{ nom = "Local 2", prix = 5000, m2 = 25, portes = { 1975 } },
	{ nom = "Local 3", prix = 6000, m2 = 30, portes = { 1923, 1930 } },
	{ nom = "Local 4", prix = 5000, m2 = 10, portes = { 2120 } },
	{ nom = "Local 5", prix = 5000, m2 = 10, portes = { 2778 } },
	{ nom = "Maison 1", prix = 7000, m2 = 55, portes = { 3178, 3202 } },
	{ nom = "Maison 2", prix = 7000, m2 = 55, portes = { 2244, 3334 } },
	{ nom = "Maison 3", prix = 11000, m2 = 125, portes = { 1863, 3335, 3336, 3338, 3345 } },
	{ nom = "Maison 4", prix = 15000, m2 = 210, portes = { 2555, 2574, 2575, 2579, 3136, 3285, 3286 } },
	{ nom = "Maison 5", prix = 8000, m2 = 75, portes = { 2582, 2585, 2586, 2603, 3559 } },





	{ nom = "Ferme", prix = 26000, m2 = 410, portes = { 3473, 3474, 3518, 3309, 3310, 3311 } },
	{ nom = "Maison 7", prix = 12000, m2 = 155, portes = { 2062, 2728, 2742, 3194, 3195 } },
	{ nom = "Pizzeria", prix = 28000, m2 = 450, portes = { 2774, 3291, 3292, 3316, 3317, 3322, 3340, 3341, 3342, 3349, 3353, 3367 } },
	{ nom = "Résidence moderne, appartement 1", prix = 14000, m2 = 190, portes = { 1582, 1588, 1707, 2550 } },
	{ nom = "Résidence moderne, appartement 2", prix = 14000, m2 = 195, portes = { 2655, 2656, 2705, 2707 } },
	{ nom = "Villa 1", prix = 20000, m2 = 290, portes = { 1790, 1857, 2037, 2040, 2041, 2042, 2075, 1824 } },
	{ nom = "Villa 2", prix = 50000, m2 = 975, portes = { 1420, 2399, 2406, 3093, 3372, 3373, 3457, 3622, 3629, 3631, 3632, 3633, 3634 } },
	{ nom = "Villa 3", prix = 50000, m2 = 1420, portes = { 1681, 1712, 1722, 1725, 3077, 3377, 3387, 3393, 3396, 3398, 3405 } },
	{ nom = "Villa 4", prix = 50000, m2 = 940, portes = { 1794, 1798, 1825, 1840, 1920, 1921, 1922 } },
	{ nom = "Villa 5", prix = 20000, m2 = 300, portes = { 1267, 1268, 1269, 2943, 3306, 3389, 3819 } },





	{ nom = "Centrale électrique", prix = 28000, m2 = 440, portes = { 1322, 1324, 1326, 1327, 1329, 1330, 1331, 1332, 1533, 1536 } },
}











PR.Communes = {
	2067, 2701, 2967, 3221, 3224,
	1590, 1697, 1698, 1765, 1819, 1843, 1888, 1893, 1897, 1903, 2048, 2070, 2078, 2082, 3056, 3078, 3095, 3139, 3269, 3437, 3438, 3563, 3795, 3796,
}







if KAVEN.Cartes.EstNouvelle() then
	for _, p in ipairs(PR.Proprietes) do p.portes = KAVEN.Cartes.Liste(p.portes) end
	PR.Communes = KAVEN.Cartes.Liste(PR.Communes)







	local chambres = {
		{ 4709, 4712, 4713, 4715 }, { 4726, 4728, 4729, 4727 }, { 4747, 4749, 4750, 4751 }, { 4762, 4764, 4765, 4763 },
		{ 4792, 4794, 4795, 4793 }, { 4777, 4779, 4780, 4781 }, { 4808, 4810, 4811, 4812 }, { 4823, 4825, 4826, 4824 },
	}
	for i, portes in ipairs(chambres) do
		PR.Proprietes[#PR.Proprietes + 1] = { nom = "Motel, chambre " .. i, prix = 6000, m2 = 60, portes = KAVEN.Cartes.ListeK(portes) }
	end






	for _, id in ipairs(KAVEN.Cartes.ListeK({ 4714, 4742 })) do PR.Communes[#PR.Communes + 1] = id end



	local V2 = KAVEN.V2
	if V2 and V2.Actif() then
		local pk = V2.D("casino.portes")
		for _, p in ipairs(PR.Proprietes) do
			if p.nom == "Boutique 5" then p.portes = {} end
			if p.nom == "Casino" and istable(pk) then p.portes = table.Add(V2.Ids(pk.publiques), V2.Ids(pk.privees)) end
		end
	end








	local V3 = KAVEN.V3
	if V3 and V3.Actif() then
		local u = V3.D("usine")
		for _, p in ipairs(PR.Proprietes) do
			if p.nom == "Centrale électrique" and istable(u) then
				p.nom, p.prix, p.m2, p.portes = u.nom, u.prix, u.m2, V3.Ids(u.portes)
			end



			if p.nom == "Pizzeria" and V3.D("lieux.mcdo") then p.portes = {} end
		end





		if V3.HlmRemplace and V3.HlmRemplace() then
			for _, h in ipairs(V3.D("hlm.proprietes") or {}) do
				local p = PR.Proprietes[tonumber(h.rang) or 0]
				if p then
					p.nom, p.portes = h.nom or p.nom, V3.Ids(h.portes)
					if h.prix then p.prix, p.m2 = h.prix, h.m2 end
				end
			end
		end
		for _, p in ipairs(V3.D("proprietes") or {}) do
			if p.rang ~= #PR.Proprietes + 1 then
				MsgC(KAVEN.Charte and KAVEN.Charte.Alerte or Color(240, 106, 90), string.format(
					"[KAVEN] proprietes : « %s » attendue au rang %s, posee au rang %d (00c-carte-v3-donnees a refaire)\n",
					tostring(p.nom), tostring(p.rang), #PR.Proprietes + 1))
			end
			PR.Proprietes[#PR.Proprietes + 1] = { nom = p.nom, prix = p.prix, m2 = p.m2, portes = V3.Ids(p.portes) }
		end
		for _, id in ipairs(V3.Ids(V3.D("communes"))) do PR.Communes[#PR.Communes + 1] = id end





		local BM = KAVEN.BijouMer
		if BM and BM.Carte and BM.Carte() then
			for _, p in ipairs(PR.Proprietes) do
				if p.nom == "Restaurant Le Pointu" then
					for _, id in ipairs(p.portes) do PR.Communes[#PR.Communes + 1] = id end
					p.nom, p.portes = "Bijouterie Maison Saleya", {}
				end
			end
			local ancienne = KAVEN.Cartes.Liste({ 2067, 2701, 2967, 3221, 3224, 3056, 3139 })
			local sortir = {}
			for _, id in ipairs(ancienne) do sortir[id] = true end
			for i = #PR.Communes, 1, -1 do
				if sortir[PR.Communes[i]] then table.remove(PR.Communes, i) end
			end
			PR.Proprietes[#PR.Proprietes + 1] = { nom = "Local 6", prix = 16000, m2 = 213, portes = ancienne }
		end
	end
end


function PR.Prix(p, ply)
	local prix = p.prix
	if IsValid(ply) and TEAM_AGENTIMMO and ply:Team() == TEAM_AGENTIMMO then
		prix = math.floor(prix * PR.Remise)
	end
	return prix
end


function PR.Plafond(ply)
	if TEAM_AGENTIMMO and ply:Team() == TEAM_AGENTIMMO then return PR.MaxAgent end

	if KAVEN.VIP and KAVEN.VIP.A then
		return KAVEN.VIP.A(ply, "proprietes") and PR.MaxVIP or PR.Max
	end
	local KR = KAVEN.Roles
	local g = KR and KR.Grade and KR.Grade(ply)
	if ply:IsSuperAdmin() or (g and (g.genre == "vip" or g.genre == "staff")) then return PR.MaxVIP end
	return PR.Max
end




function PR.DeLaPorte(ent)
	local rang = IsValid(ent) and ent:GetNW2Int("kvn_propriete", 0) or 0
	return rang > 0 and PR.Proprietes[rang] or nil, rang
end

