-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/sh_config.lua











KvnGangs = KvnGangs or {}
KvnGangs.Config = KvnGangs.Config or {}
local C = KvnGangs.Config






C.Gangs = {
	{ id = "mafia", nom = "Mafia", chef = "parrain", membres = { "mafieux" } },
	{ id = "yakuza", nom = "Yakuza", chef = "chefyakuza", membres = { "yakuza" } },
	{ id = "bloodz", nom = "Bloodz", chef = "chefbloodz", membres = { "bloodz" } },
	{ id = "cripz", nom = "Cripz", chef = "chefcripz", membres = { "cripz" } },
}
C.CategorieFamilles = "Famille"



C.Sigles = { mafia = "M", yakuza = "Y", bloodz = "B", cripz = "C", vendetta = "V" }



C.Guerre = {
	Duree = 30 * 60,
	Delai = 60 * 60,
	PresentsMin = 3,
	Reponse = 90,
	RefusRepos = 10 * 60,
	RaisonMin = 10,
	RaisonMax = 200,
	PaixReponse = 60,
	Historique = 12,
}



C.Casse = {
	Intervalle = 30 * 60,
	PremierApres = 20 * 60,
	OrgasMin = 2,
	PresentsMin = 2,
	AcceptesMin = 2,
	Reponse = 90,
	Tenir = 5 * 60,
	DureeMax = 20 * 60,
	Perte = 10,
	Reprise = 3,
	Verifier = 60,


	Butin = 480000,
	ChanceArmes = 0.5,
	RayonPartage = 1.5,
	Silence = { 5 * 60 + 45, 6 * 60 + 20 },
	RayonDefaut = 600,
	RayonMin = 250,
	RayonMax = 1500,
	HauteurZone = 220,
	MallettesVie = 10 * 60,
	Historique = 12,
}






C.Butin = {
	Fusils = {
		{ classe = "arc9_go_ak47", nom = "AK-47" },
		{ classe = "arc9_go_m4a1", nom = "M4A1-S" },
		{ classe = "arc9_go_m4a4", nom = "M4A4" },
		{ classe = "arc9_go_famas", nom = "FAMAS" },
	},
	NbFusils = 1,
	Petits = {
		{ classe = "arc9_go_elite_single", nom = "Beretta" },
		{ classe = "arc9_go_glock", nom = "Glock-18" },
		{ classe = "arc9_go_usp", nom = "USP-S" },
		{ classe = "arc9_go_deagle", nom = "Desert Eagle" },
	},
	NbPetits = 2,
}


function C.ButinArmes()
	local b = C.Butin
	local n = b.NbFusils + b.NbPetits
	return n .. " armes (" .. b.NbFusils .. " fusil" .. (b.NbFusils > 1 and "s" or "") .. " d'assaut, " .. b.NbPetits
		.. " pistolet" .. (b.NbPetits > 1 and "s" or "") .. ")"
end


function C.ButinTexte(genre)
	if genre == "armes" then return C.ButinArmes() end
	return KvnGangs.Argent and KvnGangs.Argent(C.Casse.Butin) or (C.Casse.Butin .. " $")
end





C.Scenarios = {
	remorque = {
		ordre = 1, nom = "La remorque", lieu = "Entrepôt",
		accroche = "Un semi attend sur place, la remorque pleine.",
		action = "Tire dans le cadenas de la remorque",
		pendant = "Les caisses sortent de la remorque",
	},
	coffre = {
		ordre = 2, nom = "Le coffre", lieu = "Motel",
		accroche = "Un coffre-fort dort dans une chambre du motel.",
		action = "Pose la perceuse sur le coffre (E)",
		pendant = "La perceuse attaque le coffre",
		bloque = "La perceuse a calé : E pour la relancer",
	},
	largage = {
		ordre = 3, nom = "Le largage", lieu = "Île",
		accroche = "Une caisse va tomber du ciel.",
		action = "Force la caisse (E)",
		pendant = "La caisse est ouverte : on remplit les sacs",
		attente = "La caisse descend : le fumigène marque l'endroit",
	},
	planque = {
		ordre = 4, nom = "La planque", lieu = "Planque",
		accroche = "Une planque à billets, cachée derrière une étagère.",
		action = "Pousse l'étagère (E), puis ouvre la trappe",
		pendant = "Les sacs se remplissent",
	},
}
C.OrdreScenarios = { "remorque", "coffre", "largage", "planque" }





C.GradesLieux = { superadmin = true, fondateur = true, gerant = true, responsable = true, sadmin = true }

function C.PeutPoserLieux(ply)
	if not IsValid(ply) then return false end
	local g = ply.GetUserGroup and ply:GetUserGroup() or "user"
	return C.GradesLieux[g] == true
end

function C.PeutSuperviser(ply)
	return IsValid(ply) and (ply:IsAdmin() or C.PeutPoserLieux(ply))
end



C.Hud = {
	Guerre = { x = 40, y = 256, l = 404, h = 54 },
	Casse = { l = 440, h = 62, bas = 170 },
	Mallette = { l = 440, h = 62, bas = 244 },
	RangZone = 13,
	RangMallette = 13.5,
}
















C.Mallette = {
	Intervalle = { 25 * 60, 35 * 60 },
	PremierApres = 10 * 60,
	OrgasMin = 2,
	PresentsMin = 2,
	Verifier = 60,
	DureeMax = 15 * 60,
	Somme = 500000,
	RayonPartage = 1200,
	Receleur = "kvn_mairie_receleur",
	PrimePolice = 20000,
	Silence = { 5 * 60 + 40, 6 * 60 + 20 },




	LieuxHorsCentre = { "station", "kappels", "supermarche", "entrepot", "mine", "centrale", "ferme", "port_plaisance",
		"passage_ile" },
	LieuxCentre = { "boite", "concession", "residence", "banque", "pompiers", "pizzahut", "starducks", "bijouterie",
		"bar", "fontaine", "fightclub", "garage", "chantier", "casino", "armurerie" },
	PartHorsCentre = 0.8,
	RayonChute = { 200, 900 },
	RayonChuteHors = { 300, 1600 },
	EcartReceleur = 4000,
	EviterDerniers = 3,


	RayonZone = 1100,
	PorteeFaisceau = 2600,
	Repos = 3,
	EcartAnnonces = 8,
	Modele = "models/props_c17/briefcase001a.mdl",
	Arme = "kvn_gangs_mallette_main",
}
C.PresDe = {
	station = "près de la", kappels = "près de", boite = "près de la", concession = "près de la",
	residence = "près de la", entrepot = "près du", mine = "près de la", centrale = "près de la",
	commissariat = "près du", hopital = "près de l'", mairie = "près de la", banque = "près de la",
	pompiers = "près de la", supermarche = "près du", pizzahut = "près du", starducks = "près du",
	bijouterie = "près de la", bar = "près du", fontaine = "près de la", fightclub = "près du",
	port_plaisance = "près du", ile = "près de l'", garage = "près du", chantier = "près du", ferme = "près de la",
	passage_ile = "près du", casino = "près du", armurerie = "près de l'",

	foret_bucheron = "près de la", revente_bois = "près de la", vignes = "près des",
}


