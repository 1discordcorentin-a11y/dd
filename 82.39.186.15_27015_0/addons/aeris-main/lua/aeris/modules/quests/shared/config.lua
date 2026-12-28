-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/quests/shared/config.lua
Aeris.Quests.Config = {
	Enabled = true,
	Tool = "aeris_quest_tool",
	NPCPrefix = "ent_aeris_npc_quest_",
	MaxDistance = 200,
	ThinkInterval = 0.1,
	StrikeDelay = 0.6,
	FailDelay = 120,
	LeaveRadius = 5500,
	MinXP = 150,
	MaxLevelMoney = 400,
	Blip = "aeris/minimap/blips/quetes.png",

	Order = {"mer", "desert", "neiges", "roche"},

	List = {
		mer = {
			title = "Le Magicarpe chromatique",
			npc = "Maëlle",
			model = "models/aeris/animateur/pecheuse.mdl",
			color = Color(255, 190, 50),
			icon = "aeris/pokemons/magicarpe.png",
			duration = 180,
			goal = 3,
			xpLevels = 0.2,
			money = 100,
			reward = "surfboard_magicarpe",
			loan = "une planche de surf et une épuisette",
			hold = "melee2",
			marker = "Magicarpe",
			steps = "Fatigue Magicarpe avec l'épuisette",
			back = "Ramène Magicarpe à Maëlle",
			keys = {{"Clic gauche", "Épuisette"}, {"Clic droit", "Planche"}},

			Board = "surfboard_vague",
			Reach = 75,
			CatchRadius = 105,
			CatchHeight = 130,

			offer = {
				"Oh non, oh non… Mon Magicarpe chromatique a sauté dans la mer ! Il brille comme de l'or.",
				"Je te prête ma planche et mon épuisette. Il se fatigue vite : trois bons coups et il est à toi.",
				"Tu as {temps} avant qu'il parte au large. Ramène-le et je t'offre une planche introuvable ailleurs !",
			},
			again = {
				"Tu ne vas pas me croire : Magicarpe a encore sauté à l'eau. Tu m'aides à le rattraper ?",
			},
			ready = {"Magicarpe ! Te voilà enfin, petit coquin ! Tu es incroyable sur une planche, merci !"},
		},

		desert = {
			title = "Les os oubliés",
			npc = "Ambre",
			model = "models/aeris/animateur/chercheuse_fossiles.mdl",
			color = Color(236, 158, 70),
			icon = "aeris/pokemons/kabuto.png",
			duration = 150,
			goal = 4,
			xpLevels = 0.2,
			money = 100,
			reward = "doll_hericendre",
			loan = "un détecteur de fossiles",
			hold = "slam",
			steps = "Suis le détecteur et creuse",
			back = "Rapporte les os à Ambre",
			keys = {{"Clic gauche", "Creuser"}},

			Range = 750,
			DigRadius = 75,
			DigDelay = 1.2,

			offer = {
				"Bienvenue aux Fouilles d'Ambre ! Quatre os très anciens dorment encore sous le sable, tout près d'ici.",
				"Prends mon détecteur. Plus il sonne vite, plus tu es près. Quand il s'affole, creuse !",
				"Une tempête arrive dans {temps} : tout sera recouvert. Ma récompense ne se vend nulle part.",
			},
			again = {"Le vent a découvert une nouvelle couche de sable, et mon détecteur sonne déjà. On remet ça ?"},
			ready = {"Quatre os, et pas une fissure ! Le musée va adorer. Tu as l'œil d'un vrai archéologue."},
		},

		neiges = {
			title = "La flamme du refuge",
			npc = "Yann",
			model = "models/aeris/animateur/montagnard.mdl",
			color = Color(255, 138, 44),
			icon = "aeris/pokemons/salameche.png",
			duration = 150,
			goal = 5,
			xpLevels = 0.2,
			money = 100,
			reward = "doll_ronflex",
			loan = "une torche",
			hold = "slam",
			marker = "Brasero éteint",
			steps = "Allume les braseros du sentier",
			back = "Retourne te réchauffer près de Yann",
			keys = {{"Clic gauche", "Allumer"}, {"Clic droit", "Protéger du vent"}},

			FlameLife = 18,
			GustLife = 3,
			GustWarning = 1.3,
			GustTime = 2.6,
			GustDelay = {min = 7, max = 11},
			RefillTime = 0.7,
			FireRadius = 170,
			LightRadius = 130,
			ShelterSpeed = 110,

			offer = {
				"Brrr… Le vent a soufflé les cinq braseros du sentier. Les voyageurs vont se perdre dans la neige.",
				"Prends cette torche. Sa flamme baisse vite, chaque feu la ranime. Et protège-la des rafales !",
				"Tu as {temps}. Allume-les tous et je te donne un vieil ami du refuge, introuvable ailleurs.",
			},
			again = {"Encore une nuit de vent, et encore cinq braseros éteints. La torche est chaude, tu y retournes ?"},
			ready = {"Regarde ce sentier, on le voit depuis la vallée ! Grâce à toi, tout le monde rentrera ce soir."},
		},

		roche = {
			title = "L'écho des cristaux",
			npc = "Théo",
			model = "models/aeris/animateur/za_mineur.mdl",
			color = Color(118, 206, 255),
			icon = "aeris/pokemons/tenefix.png",
			duration = 150,
			goal = 4,
			xpLevels = 0.2,
			money = 100,
			reward = "doll_rondoudou",
			loan = "un maillet",
			hold = "melee",
			steps = "Rejoue la mélodie des cristaux",
			back = "Retourne voir Théo",
			keys = {{"Clic gauche", "Frapper"}},

			FirstLength = 3,
			NoteTime = 0.62,
			RoundDelay = 1.4,
			StrikeRadius = 85,

			offer = {
				"Chut… Tu entends ? Ces cinq cristaux chantent. Si on leur répond juste, ils se réveillent.",
				"Écoute, puis frappe les mêmes cristaux dans le même ordre avec mon maillet. Ça s'allonge à chaque fois.",
				"Quatre mélodies en {temps}, et ma trouvaille est à toi. Aucune boutique n'en vend.",
			},
			again = {"Les cristaux ont une nouvelle chanson. Mon maillet est là si tu veux leur répondre."},
			ready = {"Magnifique ! J'en ai des frissons. Personne n'avait réveillé les cristaux depuis des années."},
		},
	},

	Places = {
		rp_aeris_v1 = {
			mer = {
				pos = Vector(-3432, -4860, -2930),
				ang = Angle(0, -70, 0),
				Center = Vector(-4300, -2350, -3008),
				Leash = 1650,
				Start = Vector(-3850, -3500, -3008),
			},
			desert = {
				pos = Vector(3800, -6210, -2648),
				ang = Angle(0, 200, 0),
				Spots = {
					Vector(3350, -6560, -2648),
					Vector(3168, -6960, -2648),
					Vector(3420, -6110, -2648),
					Vector(2990, -7060, -2648),
					Vector(3400, -6950, -2648),
					Vector(3424, -6390, -2648),
					Vector(3424, -5760, -2648),
					Vector(3552, -6800, -2648),
					Vector(3300, -5540, -2646),
					Vector(4064, -5940, -2648),
					Vector(4192, -6270, -2648),
					Vector(4192, -5700, -2648),
					Vector(4064, -6844, -2649),
					Vector(4330, -6760, -2648),
					Vector(3640, -6400, -2648),
					Vector(4450, -5800, -2649),
				},
			},
			neiges = {
				pos = Vector(3330, 11235, -7606),
				ang = Angle(0, 200, 0),
				Fire = Vector(3240, 11410, -7609),
				Braziers = {
					Vector(2548, 11984, -7591),
					Vector(1396, 11088, -7602),
					Vector(628, 10960, -7631),
					Vector(628, 9808, -7673),
					Vector(2292, 10704, -7606),
				},
			},
			roche = {
				pos = Vector(3520, -6250, -7721),
				ang = Angle(0, 190, 0),
				Center = Vector(3230, -6310, -7719),
				Radius = 185,
			},
		},
		rp_aeris_v2 = {
			mer = {
				pos = Vector(-3432, -4860, -2933),
				ang = Angle(0, -70, 0),
				Center = Vector(-4300, -2350, -3008),
				Leash = 1650,
				Start = Vector(-3850, -3500, -3008),
			},
			desert = {
				pos = Vector(3800, -6210, -2646),
				ang = Angle(0, 200, 0),
				Spots = {
					Vector(3350, -6560, -2668),
					Vector(3168, -6960, -2648),
					Vector(3420, -6110, -2642),
					Vector(2990, -7060, -2648),
					Vector(3400, -6950, -2688),
					Vector(3424, -6390, -2683),
					Vector(3424, -5760, -2600),
					Vector(3552, -6800, -2660),
					Vector(3300, -5540, -2580),
					Vector(4064, -5940, -2656),
					Vector(4192, -6270, -2649),
					Vector(4192, -5700, -2631),
					Vector(4064, -6844, -2648),
					Vector(4330, -6760, -2643),
					Vector(3640, -6400, -2648),
					Vector(4450, -5800, -2650),
				},
			},
			neiges = {
				pos = Vector(3330, 11235, -7609),
				ang = Angle(0, 200, 0),
				Fire = Vector(3240, 11410, -7590),
				Braziers = {
					Vector(2313, 11107, -7566),
					Vector(1396, 11088, -7659),
					Vector(628, 10960, -7633),
					Vector(628, 9808, -7629),
					Vector(2292, 10704, -7578),
				},
			},
			roche = {
				pos = Vector(3520, -6250, -7733),
				ang = Angle(0, 190, 0),
				Center = Vector(3230, -6310, -7735),
				Radius = 185,
			},
		},
	},
}

local CFG = Aeris.Quests.Config

CFG.Places.rp_aeris_test = CFG.Places.rp_aeris_v1

for sId, tQuest in pairs(CFG.List) do
	tQuest.id = sId
end

