-- oink.industries
-- lua source: addons/kvn_telephone/lua/kvn_tel/sh_lieux.lua








KvnTel = KvnTel or {}


KvnTel.Categories = {
	services = "Services publics", commerces = "Commerces", loisirs = "Loisirs", travail = "Travail",
	transports = "Transports",
}

KvnTel.Cartes = {
	rp_rockford_glife_new_v1b = {
		limites = { minx = -15424, miny = -14976, maxx = 14336, maxy = 14784 },

		lieux = {
			{ id = "station", nom = "Station essence", categorie = "commerces", x = 12100, y = 6495, z = 0 },
			{ id = "kappels", nom = "Kappel's", categorie = "commerces", x = 9750, y = -2716, z = 0 },
			{ id = "boite", nom = "Boîte de nuit", categorie = "loisirs", x = -7751, y = 2632, z = -216 },
			{ id = "concession", nom = "Concession auto", categorie = "commerces", x = -6600, y = 7150, z = 0 },
			{ id = "residence", nom = "Résidence Rockford", categorie = "services", x = -11500, y = 5300, z = 0 },
			{ id = "entrepot", nom = "Port / entrepôts", categorie = "travail", x = 2852, y = -3900, z = 0 },
			{ id = "mine", nom = "Mine", categorie = "travail", x = 5445, y = 11502, z = 0 },
			{ id = "centrale", nom = "Centrale nucléaire", categorie = "travail", x = -6949, y = -3210, z = 0 },
			{ id = "commissariat", nom = "Commissariat", categorie = "services", x = -9824, y = 2250, z = 8 },
			{ id = "hopital", nom = "Hôpital", categorie = "services", x = -2900, y = 1888, z = 62 },
			{ id = "mairie", nom = "Mairie", categorie = "services", x = -7008, y = 2800, z = 8 },
			{ id = "banque", nom = "Banque centrale", categorie = "services", x = -5150, y = 6050, z = 8 },
			{ id = "pompiers", nom = "Caserne des pompiers", categorie = "services", x = -7488, y = 6080, z = 8 },
			{ id = "supermarche", nom = "Supermarché", categorie = "commerces", x = 11276, y = -2200, z = 8 },
			{ id = "pizzahut", nom = "Pizza Hut", categorie = "commerces", x = -3533, y = 6740, z = 8 },
			{ id = "starducks", nom = "Starducks", categorie = "commerces", x = -5676, y = 1762, z = 8 },
			{ id = "bijouterie", nom = "Bijouterie", categorie = "commerces", x = -3991, y = 6150, z = 8 },
			{ id = "bar", nom = "Bar", categorie = "loisirs", x = -9580, y = 5850, z = 8 },
			{ id = "fontaine", nom = "Place de la fontaine", categorie = "loisirs", x = -1700, y = 5172, z = 8 },
			{ id = "fightclub", nom = "Fight club", categorie = "loisirs", x = -8234, y = 1400, z = 8 },
			{ id = "port_plaisance", nom = "Port de plaisance", categorie = "loisirs", x = 2170, y = -8600, z = 0 },
			{ id = "ile", nom = "Île", categorie = "loisirs", x = -11100, y = -11700, z = -24 },
			{ id = "garage", nom = "Garage", categorie = "travail", x = -3672, y = 4300, z = 8 },
			{ id = "chantier", nom = "Chantier", categorie = "travail", x = -2080, y = 6800, z = 8 },
			{ id = "ferme", nom = "Ferme", categorie = "travail", x = 10520, y = -7082, z = 0 },
			{ id = "casino", nom = "Casino", categorie = "loisirs", x = -9216, y = 1340, z = 8 },
			{ id = "armurerie", nom = "Armurerie", categorie = "commerces", x = -5280, y = 3540, z = 8 },
			{ id = "passage_ile", nom = "Passage vers l'île", categorie = "transports", x = 4332, y = -10300, z = -96 },
		},
	},
}



do
	local base = KvnTel.Cartes.rp_rockford_glife_new_v1b
	local lieux = {}
	for i, l in ipairs(base.lieux) do lieux[i] = l end
	for _, l in ipairs({
		{ id = "foret_bucheron", nom = "Forêt du bûcheron", categorie = "travail", x = 11900, y = 5700, z = 8 },
		{ id = "revente_bois", nom = "Revente du bois", categorie = "travail", x = -5154, y = 13435, z = 0 },
		{ id = "vignes", nom = "Vignes", categorie = "travail", x = 700, y = 10500, z = 497 },
	}) do lieux[#lieux + 1] = l end
	KvnTel.Cartes.rp_rockford_kaven = { limites = base.limites, lieux = lieux }
end

KvnTel.CarteParDefaut = { limites = { minx = -16384, miny = -16384, maxx = 16384, maxy = 16384 }, lieux = {} }

function KvnTel.CarteActuelle()
	return KvnTel.Cartes[string.lower(game.GetMap())] or KvnTel.CarteParDefaut
end


KvnTel.Lieux = KvnTel.Lieux or {}


function KvnTel.LieuPlusProche(pos, max)
	local meilleur, meilleurD
	for _, l in ipairs(KvnTel.Lieux) do
		if l.x and l.y then
			local dx, dy = l.x - pos.x, l.y - pos.y
			local d = math.sqrt(dx * dx + dy * dy)
			if (not max or d <= max) and (not meilleurD or d < meilleurD) then meilleur, meilleurD = l, d end
		end
	end
	return meilleur, meilleurD
end

