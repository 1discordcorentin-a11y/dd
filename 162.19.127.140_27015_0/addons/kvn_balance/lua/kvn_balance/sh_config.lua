-- oink.industries
-- lua source: addons/kvn_balance/lua/kvn_balance/sh_config.lua



KvnBalance = KvnBalance or {}
KvnBalance.Version = "1.0.0"

local C = {}
KvnBalance.Config = C





C.Bonus = 0.20



C.Nom = "La Balance"
C.SousNom = "Il a un truc pour toi"


C.Modele = "models/player/suits/group1/male_05_open_tie.mdl"
C.ModelesRepli = { "models/player/suits/group3/male_06_shirt_tie.mdl", "models/player/group03/male_07.mdl" }
C.Cagoule = { modele = "models/sal/halloween/ninja.mdl", skin = 0, os = "ValveBiped.Bip01_Head1",
	pos = Vector(-0.3, 0.8, 0.1), ang = Angle(180, 110, 90) }

C.LieuPnj = "Le port"
C.Parler = 160
C.PageMax = 300





C.Positions = {
	rp_rockford_glife_new_v1b = { pos = Vector(-10760, 4630, 8), ang = Angle(0, -90, 0) },
}
C.Positions.rp_rockford_kaven = C.Positions.rp_rockford_glife_new_v1b



C.Autres = 2
C.Equipe = {
	max = 3,
	attente = 15,
	rayon = 700,
}



C.Gangs = {
	{ id = "mafieux", equipe = "TEAM_MAFIEUX", nom = "Mafieux" },
	{ id = "yakuza", equipe = "TEAM_YAKUZA", nom = "Yakuza" },
	{ id = "bloodz", equipe = "TEAM_BLOODZ", nom = "Bloodz" },
	{ id = "cripz", equipe = "TEAM_CRIPZ", nom = "Cripz" },
}









C.Missions = {

	racket = {
		titre = "Le racket", image = "racket", taille = { 1, 1 }, metier = "illegal", police = 1, duree = 600,
		libelle = "TA PAIE", arme = true, poids = 3,
		texte = "%s se balade %s avec %s sur lui. Tu le trouves, tu le rackettes.",
		replique = "Y'a un gars bourré de cash qui traîne pas loin.",
	},
	imprimantes = {
		titre = "Les imprimantes", image = "imprimantes", taille = { 1, 2 }, metier = "illegal", police = 0, duree = 600,
		libelle = "TA PART", crochet = true, poids = 3,
		texte = "Chez %s, les imprimantes tournent à plein : %s dedans. Tu entres chez lui, tu vides, tu files.",
		replique = "Je connais une planque qui imprime toute la journée.",
	},
	piratage = {
		titre = "Le piratage", image = "hacker", taille = { 1, 1 }, metier = "hacker", police = 0, duree = 600,
		base = 50000, libelle = "TA PAIE", poids = 4,
		texte = "Le téléphone de %s est une passoire. Il traîne %s. Approche, pirate, disparais.",
		replique = "J'ai un téléphone facile pour toi.",
	},


	vol = {
		titre = "Le vol de voiture", image = "voiture_volee", taille = { 1, 2 }, metier = "illegal", police = 1, duree = 780,
		libelle = "TA PRIME", poids = 4,
		texte = "Mon client veut la voiture de %s : %s. Tu la trouves, tu forces la portière, tu sèmes les flics, tu la livres au broyeur du port.",
		replique = "Mon client cherche une caisse bien précise.",
	},



	coffres = {
		cible = "Les coffres de dépôt de la banque", titre = "Les coffres de dépôt", image = "coffres", taille = { 2, 3 }, metier = "gang", police = 3, duree = 720,
		base = 40000, libelle = "TA PART", arme = true, poids = 2,
		texte = "Les coffres de dépôt de la banque sont pleins. Tu perces, tu ramasses, tu files.",
		replique = "La banque a des coffres qui dorment.",
	},
	bijouterie = {
		cible = "Les vitrines de la bijouterie", titre = "La bijouterie", image = "bijouterie", taille = { 2, 3 }, metier = "illegal", police = 2, duree = 900,
		base = 400000, libelle = "TA PART", arme = true, poids = 3,



		materiel = {
			{ arme = "advancedrobbery_robbery_bag", sol = "jewelryrobbery_bag_1", nom = "un sac", dossier = "Un sac de braqueur" },
			{ arme = "advancedrobbery_cellphone", nom = "le téléphone", dossier = "Le téléphone du receleur" },
		},
		texte = "Vitrines à casser, sacs à remplir, puis le receleur. Les flics arrivent vite.",
		replique = "À deux, je vous sors un vrai coup.",
	},
	brinks = {
		cible = "Un fourgon blindé en livraison", titre = "Le fourgon", image = "brinks", taille = { 2, 3 }, metier = "gang", police = 2, duree = 900,
		libelle = "TA PART", arme = true, poids = 3,
		texte = "Un fourgon blindé roule %s avec %s dans la mallette. Vous le coincez, vous forcez la porte, vous filez.",
		replique = "Un fourgon part avec du liquide. À deux, c'est jouable.",
	},

	armurerie = {
		cible = "L'armoire du commissariat", titre = "L'armurerie de la police", image = "armurerie", taille = { 2, 3 }, metier = "gang", police = 2, duree = 600,
		base = 60000, libelle = "TA PRIME", arme = true, poids = 2,
		texte = "L'armoire des flics, au commissariat. Une minute à tenir, trois armes à sortir, et ma prime en plus.",
		replique = "Les flics ont une armoire mal gardée.",
	},
	mairie = {
		cible = "Le coffre de la mairie", titre = "Le coffre du maire", image = "mairie", taille = { 2, 3 }, metier = "gang", police = 3, duree = 900,
		libelle = "TA PART", poids = 3,
		texte = "Le coffre de la mairie déborde : %s. Vous percez 90 secondes et vous repartez avec le sac.",
		replique = "Le maire se gave. On va le soulager.",
	},
	banque = {
		cible = "Le gros coffre de la banque", titre = "La banque", image = "banque", taille = { 3, 3 }, metier = "gang", police = 3, duree = 1080,
		base = 400000, libelle = "TA PART", arme = true, poids = 4,
		texte = "Le coffre de la banque. Trois devant la porte, et vous tenez jusqu'au bout.",
		replique = "À trois, on peut viser le gros coffre.",
	},
	casse = {
		cible = "La zone du casse", titre = "Le casse de famille", image = "casse", taille = { 1, 3 }, metier = "famille", police = 0, duree = 1200,
		libelle = "TA PART", arme = true, poids = 6,
		texte = "Le casse commence %s. Les autres familles y vont aussi : tenez la zone cinq minutes.",
		replique = "Ta famille a un casse sur le feu.",
	},

	braquage = {
		cible = "Les braqueurs, sur place", titre = "Un braquage en cours", image = "gendarme", taille = { 1, 3 }, metier = "police", police = 0, duree = 600,
		base = 10000, libelle = "PRIME", poids = 5,
		texte = "Ça braque %s en ce moment. Fonce : négocie, ou fais-le échouer.",
		replique = "Ça braque en ce moment, chef.",
	},
	recherche = {
		titre = "Un recherché", image = "recherche", taille = { 1, 2 }, metier = "police", police = 0, duree = 600,
		base = 10000, libelle = "PRIME", poids = 3,
		texte = "%s est recherché pour %s. Il traîne %s. Arrête-le.",
		replique = "J'ai un tuyau pour la maison, chef.",
	},
	voiture = {
		cible = "Le voleur et la voiture", titre = "Une voiture volée", image = "voiture_volee", taille = { 1, 2 }, metier = "police", police = 0, duree = 600,
		base = 10000, libelle = "PRIME", poids = 3,
		texte = "Une %s vient d'être volée %s. Son traceur parle encore. Arrête le voleur.",
		replique = "Une caisse vient de disparaître, je sais où.",
	},
}

C.Ordre = { "racket", "imprimantes", "piratage", "vol", "coffres", "bijouterie", "brinks", "armurerie", "mairie", "banque", "casse",
	"braquage", "recherche", "voiture" }

C.Racket = { minimum = 8000, maximum = 25000 }
C.Imprimantes = { minimum = 20000 }
C.FenetreGains = 60
C.Crochet = { classe = "dsr_lockpick", majoration = 1.25 }

C.Recherche = { zone = 900, periode = 15 }


C.SacBanque = { zone = 1400, periode = 20, proche = 800 }



C.Repliques = {
	reussie = { "Propre. Repasse me voir.", "Du beau travail. J'en aurai d'autres.", "Ça, c'est fait. À la prochaine." },
	ratee = "Repasse me voir quand tu veux.",
	refusCiv = "Pas en citoyen. Prends un gang et on y va.",
	rien = "Calme plat en ce moment. Repasse dans un moment.",
	policeManque = "Pas assez de flics en ville pour un coup. Repasse plus tard.",
	enCours = "T'es déjà sur un coup.",
}

C.Raisons = {
	temps = "Trop tard.",
	mort = "Tu es tombé.",
	arrete = "Les flics t'ont eu.",
	metier = "Tu as changé de métier.",
	abandon = "Tu as laissé tomber.",
	rate = "Le coup a raté.",
	colis = "Le colis est perdu.",
	cible = "Ta cible a filé.",
	equipe = "L'équipe s'est séparée.",
}

