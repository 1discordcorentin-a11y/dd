-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_config.lua







KvnPolice = KvnPolice or {}

local C = {}
KvnPolice.Config = C










C.Metiers = { policier = "gendarme", gipn = "raid", bac = "bac", commissaire = "commissaire", colonel = "colonelgign",
	psig = "psig" }
C.CommandesMetiers = {
	policier = { "gendarme", "policier" }, gipn = { "raid", "gipn" }, bac = { "bac" }, commissaire = { "commissaire" },
	colonel = { "colonelgign" }, psig = { "psig" },
}
C.OrdreMetiers = { "policier", "gipn", "bac", "commissaire", "colonel", "psig" }
C.NomsMetiers = { policier = "Gendarme", gipn = "GIGN", bac = "BAC", commissaire = "Commissaire",
	colonel = "Commandant du GIGN", psig = "PSIG" }

C.Themes = { policier = "gendarmerie", gipn = "raid", bac = "bac", commissaire = "commissaire", colonel = "raid",
	psig = "psig" }
C.NomInstitution = "Gendarmerie"

















C.GradesAvant0511 = {
	{ id = 1,  nom = "Gendarme adjoint",         court = "GA",  seuil = 0,              heure = 70000 },
	{ id = 2,  nom = "Brigadier",                court = "BRG", seuil = 2 * 3600,       heure = 73000 },
	{ id = 3,  nom = "Maréchal des logis",       court = "MDL", seuil = 5 * 3600,       heure = 76000 },
	{ id = 4,  nom = "Major",                    court = "MAJ", seuil = 10 * 3600,      heure = 79000 },
	{ id = 5,  nom = "Aspirant",                 court = "ASP", seuil = 15 * 3600,      heure = 82000 },
	{ id = 6,  nom = "Lieutenant",               court = "LTN", seuil = 30 * 3600,      heure = 85000 },
	{ id = 7,  nom = "Commandant",               court = "CMD", seuil = 40 * 3600,      heure = 88000, nomination = true },
	{ id = 8,  nom = "Colonel",                  court = "COL", seuil = 50 * 3600,      heure = 91000, nomination = true },
	{ id = 9,  nom = "Général de brigade",       court = "GBR", seuil = 60 * 3600,      heure = 94000, nomination = true },
	{ id = 10, nom = "Général de corps d'armée", court = "GCA", seuil = 80 * 3600,      heure = 97000, nomination = true },
}




















local H = 3600
local VARIANTES = {

	A = { grades = {
		{ "Gendarme adjoint volontaire", "GAV", 0 },
		{ "Gendarme",                    "GND", 2 * H },
		{ "Maréchal des logis-chef",     "MDC", 5 * H },
		{ "Major",                       "MAJ", 10 * H },
		{ "Aspirant",                    "ASP", 15 * H },
		{ "Lieutenant",                  "LTN", 30 * H },

		{ "Capitaine",                   "CNE", 35 * H, true, 20 * H },
		{ "Commandant",                  "CDT", 40 * H, true, 30 * H },
		{ "Lieutenant-colonel",          "LCL", 45 * H, true, 40 * H },
		{ "Colonel",                     "COL", 50 * H, true, 50 * H },
		{ "Général",                     "GAL", 55 * H, true, 60 * H },
	}, commissaire = "Commandant de la Gendarmerie", colonel = "Commandant du GIGN" },

	C = { base = "A", commissaire = "Commissaire", colonel = "Commandant du GIGN" },
}
C.Variante = "A"






local V = VARIANTES[C.Variante] or VARIANTES.A
local VG = V.grades or VARIANTES[V.base or "A"].grades





local SALAIRES = { 97000, 100000, 103000, 106000, 109000, 112000, 113500, 115000, 116500, 118000, 119500 }




C.GradeCeremonie = 8
C.Grades = {}
for i, g in ipairs(VG) do
	C.Grades[i] = { id = i, nom = g[1], court = g[2], seuil = g[3], heure = SALAIRES[i] or (97000 + 2500 * (i - 1)),
		nomination = g[4] or nil, palier = g[5] or nil, ceremonie = (g[4] and i >= C.GradeCeremonie) or nil }
end
C.NomsMetiers.commissaire = V.commissaire or C.NomsMetiers.commissaire
C.NomsMetiers.colonel = V.colonel or C.NomsMetiers.colonel




C.Correspondance0511 = { 1, 2, 3, 4, 5, 6, 8, 10, 10, 10 }


C.Matin0611 = { correspondance = { 1, 2, 3, 6, 7, 9, 11, 12, 12, 12 },
	seuils = { 0, 2 * H, 5 * H, 7 * H, 8.5 * H, 10 * H, 15 * H, 22 * H, 30 * H },
	noms = { "Gendarme adjoint volontaire", "Gendarme", "Maréchal des logis-chef", "Adjudant", "Adjudant-chef", "Major",
		"Aspirant", "Sous-lieutenant", "Lieutenant", "Capitaine", "Commandant", "Lieutenant-colonel" } }





C.Insignes = { "grade_2", "grade_1", "insigne_3", "insigne_6", "grade_5", "grade_6", "insigne_10", "grade_7",
	"insigne_12", "grade_8", "grade_9" }

C.GradesAvant1810 = { 0, 5400, 16200, 9 * 3600, 15 * 3600, 30 * 3600, 60 * 3600, 110 * 3600, 180 * 3600, 300 * 3600 }



C.GradeRAID, C.GradeBAC = 6, 5
C.GradeRAIDAvant = 4
C.GradeGIPN = C.GradeRAID


C.GradeCommissaire = #C.Grades + 1


C.GradeOrdinateur = 8

C.BonusUnite = 4000
C.SalaireCommissaire = 127000



C.PaieDefaut = 160






C.PromotionDelai = 7 * 86400
C.PromotionCeremonie = true


C.WarnsListe = 3
C.BonusMax = 2 * 3600
C.BonusFenetre = 24 * 3600
C.MotifMin = 3








C.AccesOrdinateur = {}











C.KevlarPaliers = { { 2, 250 }, { 3, 250 }, { 4, 250 }, { 5, 225 }, { 7, 200 }, { 9, 175 }, { math.huge, 150 } }
C.KevlarBonusRAID = 25
C.KevlarMin, C.KevlarMax = 150, 250



C.KevlarMaxRAID = 150




C.KevlarGIGN = 250
C.KevlarMaxRAID = C.KevlarGIGN





C.Emplacements = { "poing", "pm", "fusil" }
C.NomsEmplacements = { poing = "Arme de poing", pm = "PM ou fusil à pompe", fusil = "Fusil" }












C.ArmesGN = {
	{ classe = "arc9_go_usp",       emplacement = "poing", grade = 1 },
	{ classe = "arc9_go_ump",       emplacement = "pm",    grade = 2 },
	{ classe = "arc9_go_mp5sd",     emplacement = "pm",    grade = 3 },
	{ classe = "arc9_go_nova",      emplacement = "pm",    grade = 4 },
	{ classe = "arc9_go_famas",     emplacement = "fusil", grade = 5 },
	{ classe = "arc9_go_m4a4",      emplacement = "fusil", grade = 6 },
	{ classe = "arc9_go_fiveseven", emplacement = "poing", grade = 8 },


	{ classe = "arc9_go_aug",       emplacement = "fusil", grade = 9 },
	{ classe = "arc9_go_deagle",    emplacement = "poing", grade = 9 },
	{ classe = "arc9_go_m4a1",      emplacement = "fusil", grade = 10 },
}


C.Remplacees = { arc9_go_p2000 = "arc9_go_usp" }


C.Replis = { arc9_go_sg556 = "arc9_go_m4a1", arc9_go_p2000 = "arc9_go_usp" }


C.EmplacementDe = {
	arc9_go_usp = "poing", arc9_go_fiveseven = "poing", arc9_go_deagle = "poing",
	arc9_go_ump = "pm", arc9_go_mp5sd = "pm", arc9_go_nova = "pm", arc9_go_m3 = "pm", arc9_go_xm1014 = "pm",
	arc9_go_famas = "fusil", arc9_go_m4a4 = "fusil", arc9_go_m4a1 = "fusil", arc9_go_aug = "fusil", arc9_go_sg556 = "fusil",
	arc9_go_awp = "fusil",
}









C.Branches = {
	assaut = { nom = "Assaut", places = 2, ordre = 1,
		grenades = { arc9_go_nade_flashbang = 2, arc9_go_nade_smoke = 2 }, kit = {

		{ classe = "arc9_go_m4a1", max = 5 }, { classe = "arc9_go_m4a4", min = 6 },
		{ classe = "arc9_go_usp", max = 7 }, { classe = "arc9_go_fiveseven", min = 8 },
	} },
	tireur = { nom = "Tireur d'élite", places = 1, ordre = 2,
		grenades = { arc9_go_nade_smoke = 2 }, kit = {
		{ classe = "arc9_go_awp" }, { classe = "arc9_go_fiveseven" },
		{ classe = "kvn_grappin", outil = true },
	} },
	brecheur = { nom = "Brécheur", places = 1, ordre = 3,
		grenades = { arc9_go_nade_flashbang = 3 }, kit = {
		{ classe = "arc9_go_m3", max = 5 }, { classe = "arc9_go_xm1014", min = 6 }, { classe = "arc9_go_usp" },
		{ classe = "kvn_police_bouclier", outil = true },
	} },
	medecin = { nom = "Médecin", places = 1, ordre = 4, medecin = true,
		grenades = { arc9_go_nade_smoke = 2 }, kit = {
		{ classe = "arc9_go_mp5sd" }, { classe = "arc9_go_usp" },
		{ classe = "dsr_medkit", outil = true },
		{ classe = "kvn_defibrillateur", outil = true },
	} },
}
C.OrdreBranches = { "assaut", "tireur", "brecheur", "medecin" }




C.Branches.commandement = { nom = "Commandement", places = 1, ordre = 5, chef = true,
	grenades = { arc9_go_nade_flashbang = 2, arc9_go_nade_smoke = 2 }, kit = {
	{ classe = "arc9_go_m4a1" }, { classe = "arc9_go_fiveseven" },
} }

local function kitBranche(b, grade)
	grade = math.floor(tonumber(grade) or C.GradeRAID)
	local l = {}
	for _, e in ipairs(b.kit) do
		if grade >= (e.min or 1) and grade <= (e.max or #C.Grades) then l[#l + 1] = e.classe end
	end
	return l
end
for id, b in pairs(C.Branches) do
	b.id = id
	b.armes = setmetatable(kitBranche(b, C.GradeRAID), { __call = function(_, grade) return kitBranche(b, grade) end })
	b.nbGrenades = 0
	for _, n in pairs(b.grenades or {}) do b.nbGrenades = b.nbGrenades + n end
end


C.ArmesBAC = { emplacement = "poing", defaut = "arc9_go_usp" }





C.ArmesGrenades = { "arc9_go_nade_flashbang", "arc9_go_nade_smoke" }
C.Grenades = { arc9_go_nade_flashbang = true, arc9_go_nade_smoke = true }
C.NomsGrenades = { arc9_go_nade_flashbang = { "flash", "flashs" }, arc9_go_nade_smoke = { "fumigène", "fumigènes" } }

C.MunitionGrenades = "grenade"





C.Munitions = {
	arc9_go_usp = { "pistol", 104 }, arc9_go_fiveseven = { "pistol", 120 },
	arc9_go_deagle = { "357", 56 },
	arc9_go_ump = { "SMG1", 200 }, arc9_go_mp5sd = { "SMG1", 240 }, arc9_go_aug = { "SMG1", 240 },
	arc9_go_sg556 = { "SMG1", 240 },
	arc9_go_famas = { "ar2", 200 }, arc9_go_m4a4 = { "ar2", 240 }, arc9_go_m4a1 = { "ar2", 200 },
	arc9_go_nova = { "buckshot", 64 }, arc9_go_m3 = { "buckshot", 60 }, arc9_go_xm1014 = { "buckshot", 64 },
	arc9_go_awp = { "sniperPenetratedRound", 45 },
}







C.OutilsCommuns = { "dsr_taser", "dsr_battering_ram" }



C.OutilsKit = {
	{ "kvn_menottes" },
	{ "kvn_carnet" },
	{ "kvn_police_radar" },
}


C.ArmeRepli = "arc9_go_usp"
C.ArmesRepli = { arc9_go_usp = true }


C.MunitionsOutils = { stungun = 6, pistol = 52 }


C.NomsArmes = {
	arc9_go_usp = "USP-S", arc9_go_ump = "UMP-45", arc9_go_mp5sd = "MP5-SD", arc9_go_nova = "Nova",
	arc9_go_famas = "FAMAS", arc9_go_m4a4 = "M4A4", arc9_go_aug = "AUG", arc9_go_deagle = "Desert Eagle",
	arc9_go_sg556 = "SG 553", arc9_go_m4a1 = "M4A1-S", arc9_go_awp = "AWP", arc9_go_fiveseven = "Five-seveN",
	arc9_go_m3 = "M3", arc9_go_xm1014 = "XM1014",
	arc9_go_nade_flashbang = "Grenade flash", arc9_go_nade_smoke = "Fumigène",
	dsr_battering_ram = "Bélier", kvn_menottes = "Menottes", dsr_taser = "Taser",
	weaponchecker = "Détecteur d'armes", badge_police_nationale = "Badge", dsr_megaphone = "Mégaphone",
	stunstick = "Matraque", kvn_carnet = "Carnet d'amendes", kvn_police_radar = "Radar",
	kvn_police_bouclier = "Bouclier", kvn_police_bouclier_leger = "Bouclier léger", dsr_medkit = "Trousse de soins",
	kvn_defibrillateur = "Défibrillateur", kvn_grappin = "Grappin",
	kvn_jumelles = "Jumelles", kvn_drone_tablette = "Tablette du drone", kvn_police_herse = "Herse", kvn_enquete_kit = "Mallette PTS",
}



C.CaseOutils = 4
C.OutilsCase = { "kvn_menottes", "dsr_taser", "weaponchecker", "badge_police_nationale",
	"dsr_megaphone", "stunstick", "kvn_carnet", "kvn_police_radar", "kvn_jumelles",
	"kvn_drone_tablette", "kvn_police_herse", "kvn_enquete_kit" }








C.OutilsUnites = {
	policier = { "kvn_jumelles", "kvn_enquete_kit" },
	gipn = { "kvn_jumelles", "kvn_drone_tablette", "kvn_enquete_kit" },
	commissaire = { "kvn_jumelles", "kvn_enquete_kit" },
}

C.OutilsBranches = {
	policier = { psig = { "kvn_drone_tablette" } },
}



C.TenueOfficier = nil





C.Test = {
	questions = 10, reussite = 8, attente = 15 * 60,
	parQuestion = 3,
	dureeMax = 15 * 60,
}



C.PlacesBAC = 2
C.TenueBAC = "kvn_police_bac"

C.DureeCouvertureBAC = 86400
C.ChoixBACLibre = 300

C.ChoixGIPNLibre = 300
C.AgeBAC = { 25, 45 }
C.LongueurNom = { 2, 16 }
C.NomCompletMax = 30




C.ModelesBAC = {
	"models/smalls_civilians/pack2/male/baseballtee/male_01_baseballtee_pm.mdl", "models/smalls_civilians/pack2/male/hoodie_jeans/male_07_hoodiejeans_pm.mdl",
	"models/smalls_civilians/pack2/male/jacket_open/male_07_jacketopen_pm.mdl", "models/smalls_civilians/pack2/male/jacketvneck_sweatpants/male_09_jacketvneck_sweatpants_pm.mdl",
	"models/smalls_civilians/pack2/male/leatherjacket/male_06_leather_jacket_pm.mdl",
	"models/humans/mafia/male_02.mdl", "models/humans/mafia/male_04.mdl", "models/humans/mafia/male_06.mdl",
	"models/humans/mafia/male_07.mdl", "models/humans/mafia/male_08.mdl", "models/humans/mafia/male_09.mdl",
	"models/player/tuxmale_01player.mdl",
	"models/player/voikanaa/kazuma_kiryu.mdl",
	"models/player/cripz/slow_1.mdl", "models/player/cripz/slow_2.mdl", "models/player/cripz/slow_3.mdl",
	"models/player/bloodz/slow_1.mdl", "models/player/bloodz/slow_2.mdl", "models/player/bloodz/slow_3.mdl",
}

C.ModelesHexedHommes = {}
if KvnPerso and KvnPerso.Config and KvnPerso.Config.Modeles then
	for _, m in ipairs(KvnPerso.Config.Modeles.M or {}) do C.ModelesHexedHommes[#C.ModelesHexedHommes + 1] = m.modele end
end
if #C.ModelesHexedHommes == 0 then
	for _, m in ipairs(C.ModelesBAC) do C.ModelesHexedHommes[#C.ModelesHexedHommes + 1] = m end
end


C.PrenomsBAC = {
	"Julien", "Antoine", "Thomas", "Nicolas", "Maxime", "Alexandre", "Romain", "Guillaume", "Mathieu", "Sébastien",
	"Olivier", "Vincent", "Jérôme", "Benoît", "Damien", "Florian", "Kévin", "Anthony", "Cédric", "Yannick",
	"Loïc", "Hugo", "Quentin", "Adrien", "Rémi", "Franck", "Pascal", "Fabien", "Karim", "Mehdi", "Yacine",
	"Sofiane", "Nabil", "Samir", "Moussa", "Mamadou", "Luca", "Marco", "Pedro", "Rui", "Javier", "Diego",
}
C.NomsBAC = {
	"Martin", "Bernard", "Dubois", "Durand", "Lefebvre", "Moreau", "Laurent", "Simon", "Michel", "Garnier",
	"Faure", "Rousseau", "Blanc", "Guérin", "Muller", "Henry", "Roussel", "Perrin", "Morin", "Mathieu",
	"Gauthier", "Dumont", "Fontaine", "Chevalier", "Robin", "Masson", "Lambert", "Bonnet", "Girard", "Mercier",
	"Benali", "Haddad", "Mansouri", "Diallo", "Traoré", "Diop", "Moretti", "Russo", "Silva", "Santos", "Garcia",
}
C.VillesBAC = {
	"Kaven", "Paris", "Marseille", "Lyon", "Toulouse", "Nice", "Nantes", "Strasbourg", "Montpellier", "Bordeaux",
	"Lille", "Rennes", "Reims", "Le Havre", "Grenoble", "Dijon", "Angers", "Nîmes", "Brest", "Tours", "Limoges",
	"Metz", "Rouen", "Caen", "Nancy", "Bruxelles", "Genève", "Casablanca", "Alger", "Tunis", "Dakar", "Lisbonne",
}





C.PrimeParMinute = 150
C.PrimeMemeSuspect = 30 * 60
C.PrimeAppel = 1000
C.PrimeBraquage = 5000

C.PrimeBraquageRayon = 1500
C.PrimeBraquageDelai = 15 * 60



C.ToucheRadio = KEY_B or 12



C.ToucheSirene = KEY_H or 18
C.NomToucheSirene = "H"



C.ToucheYelp = KEY_Y or 35
C.NomToucheYelp = "Y"
C.YelpAppuiLong = 0.3
C.ConvarRadio = "kvn_police_radio"
C.RadioMax = 60
C.Appel = { longueurMin = 6, longueurMax = 140, delaiEntreAppels = 120, expiration = 300, rayonArrivee = 150,
	positionToutesLes = 1 }
C.Appel.expirationPris = 600
C.Appel.dureeArrive = 20
C.Appel.distanceMinPrime = 500
C.Appel.delaiPrimeMemeAppelant = 600
C.Alertes = { visiblesMax = 3, dureeInfo = 5, dureePrioritaire = 20 }
C.Convocation = { delais = { 60, 120, 300 }, rayonPresence = 600 }
C.Lieux = {


	briefing = { nom = "Salle de briefing", sous = "commissariat, 1er étage", pos = Vector(-9650, 3350, 174) },
	hall     = { nom = "Hall d'accueil",    sous = "commissariat",            pos = Vector(-9824, 2600, 8) },
	parking  = { nom = "Parking",           sous = "commissariat",            pos = Vector(-10800, 2900, 8) },
}
C.OrdreLieux = { "briefing", "hall", "parking" }
C.NoteMax = 300
C.MotifMax = 120



C.FiltreNotifPolice = { "^Braquage en cours" }



C.Tick = 15
C.RenvoiMinutes = 30
C.AvertissementsSuspension, C.SuspensionHeures = 3, 24



C.Blacklist = { 900, 1800, 3600, 6 * 3600, 86400, 3 * 86400, 5 * 86400, 10 * 86400 }
C.BlacklistMax = 10 * 86400
C.BlacklistPerte = 86400
C.BlacklistAnciennes = 5 * 86400
C.InfirmierDelai = 60



C.PortesCellules = { rp_rockford_glife_new_v1b = { 3638, 3641 } }
C.GeolierRayonSuspect = 200
C.GeolierRayonAgent = 150
C.DistancePNJ = 250
C.DistanceOrdinateur = 150
C.Commissariat = { rp_rockford_glife_new_v1b = Vector(-9824, 2600, 8) }
C.RayonCommissariat = 800
C.CategorieVehiculesGIGN = "KAVEN - GIGN"
C.RayonVehiculeGIGN = 220




C.ZoneCommissariat = { rp_rockford_glife_new_v1b = { Vector(-11090, 2290, -40), Vector(-9640, 3900, 330) } }



C.PeineMax = 5 * 60
C.Categories = {
	{ id = "ordre",    nom = "Ordre public" },
	{ id = "autorite", nom = "Contre l'autorité" },
	{ id = "vols",     nom = "Vols et trafics" },
	{ id = "armes",    nom = "Armes et violences" },
	{ id = "grand",    nom = "Grand banditisme" },
}





C.Infractions = {
	{ "outrage", "ordre", "Outrage à un agent", 20 }, { "trouble", "ordre", "Trouble à l'ordre public", 20 },
	{ "conduite", "ordre", "Conduite dangereuse", 20 }, { "couvrefeu", "ordre", "Non-respect du couvre-feu", 20 },
	{ "fausse_alerte", "ordre", "Fausse alerte au 17", 20 }, { "degradation", "ordre", "Dégradation de biens", 20 },
	{ "intrusion", "ordre", "Intrusion dans un lieu interdit", 30 },
	{ "refus", "autorite", "Refus d'obtempérer ou fuite", 40 }, { "corruption", "autorite", "Tentative de corruption", 40 },
	{ "urssaf", "autorite", "Obstacle à un contrôle URSSAF", 40 },
	{ "rebellion", "autorite", "Rébellion lors de l'interpellation", 40 },
	{ "faux_papiers", "autorite", "Faux papiers ou usurpation d'identité", 40 },
	{ "evasion", "autorite", "Évasion ou aide à l'évasion", 60 },


	{ "dictature", "autorite", "Dictature (maire)", 120 },
	{ "usurpation", "autorite", "Usurpation de la fonction de gendarme", 60 },
	{ "tire", "vols", "Vol à la tire", 20 }, { "vehicule", "vols", "Vol de véhicule", 40 },
	{ "imprimante", "vols", "Imprimante à billets", 40 }, { "alcool", "vols", "Alcool de contrebande", 40 },
	{ "piratage", "vols", "Piratage", 40 }, { "recel", "vols", "Recel", 40 }, { "racket", "vols", "Racket", 60 },
	{ "cambriolage", "vols", "Cambriolage", 60 }, { "drogue", "vols", "Drogue, fabrication ou vente", 60 },
	{ "blanchiment", "vols", "Blanchiment d'argent", 60 },
	{ "vol_gendarmerie", "vols", "Vol d'un véhicule de la gendarmerie", 60 }, { "trafic_armes", "vols", "Trafic d'armes", 90 },
	{ "menace", "armes", "Arme sortie ou menace", 20 }, { "menace_mort", "armes", "Menaces de mort", 30 },
	{ "port", "armes", "Port d'arme illégale", 40 }, { "tirs", "armes", "Tirs en ville", 40 }, { "agression", "armes", "Agression", 40 },
	{ "agression_secours", "armes", "Agression d'un pompier ou d'un médecin", 60 },
	{ "tentative", "armes", "Tentative de meurtre", 90 }, { "incendie", "armes", "Incendie volontaire", 90 },
	{ "meurtre", "armes", "Meurtre", 120 },
	{ "superette", "grand", "Braquage de supérette ou de fourgon", 90 }, { "complicite", "grand", "Complicité de braquage", 90 },
	{ "otage", "grand", "Prise d'otage ou enlèvement", 120 }, { "sequestration", "grand", "Séquestration", 120 },
	{ "braquage", "grand", "Braquage : banque, bijouterie, casino, mairie", 150 },
	{ "meurtre_agent", "grand", "Meurtre d'un gendarme ou du maire", 150 }, { "assaut", "grand", "Assaut du commissariat", 180 },
}



C.RecidiveSeuil = 2
C.RecidiveBonus = 0.5
C.CooperationRemise = 0.25
C.Suggestions = {
	["Braquage de la banque"] = "braquage", ["Braquage des coffres de dépôt"] = "braquage",
	["Braquage du coffre de la mairie"] = "braquage", ["Obstacle à un contrôle URSSAF"] = "urssaf",
	["Braquage de la bijouterie"] = "braquage",
}




C.SuggestionsMotifs = {
	{ "dictat", "dictature" },
	{ "complic.*braquage", "complicite" }, { "s[ée]+questr", "sequestration" }, { "trafic d'arme", "trafic_armes" },
	{ "recel", "recel" }, { "blanchi", "blanchiment" }, { "incendi", "incendie" }, { "fausse alerte", "fausse_alerte" },
	{ "faux gendarme", "usurpation" }, { "usurpation de.*fonction", "usurpation" }, { "faux papier", "faux_papiers" },
	{ "fausse identit", "faux_papiers" }, { "usurpation d'identit", "faux_papiers" }, { "r[ée]+bellion", "rebellion" },
	{ "menaces? de mort", "menace_mort" }, { "d[ée]+gradation", "degradation" }, { "agression.*pompier", "agression_secours" },
	{ "agression.*m[ée]+decin", "agression_secours" }, { "vol.*v[ée]+hicule.*gendarm", "vol_gendarmerie" },
	{ "vol.*voiture.*gendarm", "vol_gendarmerie" },
	{ "braquage", "braquage" }, { "bijouterie", "braquage" }, { "fourgon", "superette" }, { "convoi", "superette" },
	{ "sup[ée]rette", "superette" }, { "otage", "otage" }, { "enl[èe]vement", "otage" }, { "urssaf", "urssaf" },
	{ "meth", "drogue" }, { "drogue", "drogue" }, { "cocaïne", "drogue" }, { "weed", "drogue" },
	{ "cambriol", "cambriolage" }, { "racket", "racket" }, { "imprimante", "imprimante" }, { "pirat", "piratage" },
	{ "alcool", "alcool" }, { "vol de v[ée]hicule", "vehicule" }, { "voiture vol", "vehicule" }, { "vol", "tire" },
	{ "meurtre", "meurtre" }, { "tentative", "tentative" }, { "agression", "agression" }, { "tir", "tirs" },
	{ "arme", "port" }, { "fuite", "refus" }, { "refus", "refus" }, { "outrage", "outrage" }, { "[ée]vasion", "evasion" },
	{ "couvre", "couvrefeu" }, { "corruption", "corruption" }, { "commissariat", "assaut" },
}
C.SuggestionsDelai = 15 * 60



C.InfractionParId = {}
for i, inf in ipairs(C.Infractions) do
	C.InfractionParId[inf[1]] = { id = inf[1], categorie = inf[2], nom = inf[3], secondes = inf[4], minutes = inf[4] / 60, ordre = i }
end



C.Positions = {
	rp_rockford_glife_new_v1b = {
		geolier    = { pos = Vector(-10290, 3610, 8),  ang = Angle(0, 0, 0) },
		infirmier  = { pos = Vector(-9870, 2770, 8),   ang = Angle(0, 270, 0) },
		bureau     = { pos = Vector(-9640, 2560, 152), ang = Angle(0, 90, 0), modele = "models/props_combine/breendesk.mdl" },
		chaise     = { pos = Vector(-9640, 2505, 152), ang = Angle(0, 90, 0), modele = "models/props_combine/breenchair.mdl" },
		ordinateur = { pos = Vector(-9640, 2572, 182), ang = Angle(0, 270, 0) },
	},
}

C.OrdreObjets = { "bureau", "chaise", "ordinateur", "ordinateur_gign", "geolier", "infirmier" }




C.PortesCellules.rp_rockford_kaven = { 3509, 3512 }
C.Commissariat.rp_rockford_kaven = C.Commissariat.rp_rockford_glife_new_v1b
C.ZoneCommissariat.rp_rockford_kaven = C.ZoneCommissariat.rp_rockford_glife_new_v1b
C.Positions.rp_rockford_kaven = C.Positions.rp_rockford_glife_new_v1b


C.Modeles = {



	geolier = { "models/player/eliot/gendmod_01.mdl", "models/player/barney.mdl" },
	infirmier = { "models/sentry/gtav/service/vnursebpm.mdl", "models/player/group03m/female_01.mdl", "models/player/mossman.mdl" },
	ordinateur = { "models/hunter/blocks/cube025x025x025.mdl" },
}



C.TenuesPNJ = {
	geolier = { motif = "eliot/gendmod", skin = 5,
		groupes = { ["Couleur Polo"] = 0, ["Ecusson"] = 0, ["Gilet par Balle"] = 2, ["Chapeau"] = 2 } },
}

C.Boites = {
	pnj = { Vector(-14, -14, 0), Vector(14, 14, 74) },
	ordinateur = { Vector(-5, -15.7, 0), Vector(5.4, 16.6, 26.3) },
}
C.SequencesPNJ = { "idle_all_01", "idle_subtle", "idle_all_02", "idle_passive", "idle" }
C.RechercheBureau = 60







C.Colonel = {
	salaire = 127000,
	insigne = "grade_8",
}





C.NomCode = {
	min = 3, max = 14,
	delai = 10 * 60,

	interdits = { "admin", "staff", "fondateur", "modo", "pute", "pd", "nazi", "hitler", "connard", "salope", "encule",
		"nique", "fdp", "ntm", "negr", "bougnoul", "youpin", "fuck", "shit", "bite", "couille", "kkk", "isis", "daech" },
}










C.PSIG = {
	grade = 5,
	gradeAvant = 3,
	places = 3,
	bonus = 2000,
	kevlar = 200,

	armes = { { classe = "arc9_go_m4a4", emplacement = "fusil", grade = 1 } },


	outils = { "kvn_police_bouclier_leger", "kvn_police_herse" },

	demande = { motifMin = 4, motifMax = 80, delai = 180 },








	herse = {
		duree = 180,
		delai = 5,
		garde = 2500,
		longueurMax = 380,
		longueurMin = 110,
		degonflage = 4,
		plafonds = { 90, 60, 40, 40 },
		gaz = { 0.6, 0.45, 0.3, 0.3 },
		tire = 220,
	},


	plots = { nombre = 5, ecart = 64, duree = 300, delai = 5 },
}






C.Instructeur = {
	nom = "Officier instructeur", court = "Instructeur",
	places = 3,
	entrainementDelai = 10 * 60,
	propositionDelai = 5 * 60,
}

