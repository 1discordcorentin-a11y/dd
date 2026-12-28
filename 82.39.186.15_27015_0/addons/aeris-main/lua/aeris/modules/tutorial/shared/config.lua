-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/tutorial/shared/config.lua
Aeris.Tutorial.ACTIONS = {
	Start = 0,
	SkipStep = 1,
	SkipAll = 2,
	Read = 3,
}

Aeris.Tutorial.STATES = {
	Todo = 0,
	Done = 1,
	Skipped = 2,
}

Aeris.Tutorial.Config = {
	NewcomerPlayTime = 3600,
	RewardPerStep = 200,
	MoveDistance = 300,
	SaveInterval = 60,

	CampLevelsAbove = 4,
	MaxCampLevel = 20,

	Balls = {"pokeball", "superball", "ultraball"},

	Commands = {
		["!tutoriel"] = true,
		["/tutoriel"] = true,
		["!tuto"] = true,
		["/tuto"] = true,
	},

	Order = {
		trainer = {"move", "map", "vendor", "ball", "capture", "healer", "bush", "phone", "missions"},
		pokemon = {"move", "map", "loadout", "fight", "dodge", "lock", "wild", "captured", "missions"},
	},

	Discoveries = {
		trainer = {
			{
				title = "Ton équipe",
				text = "Après une capture, lance et rappelle ton Pokémon avec cette touche.",
				bind = "aeris_trainer_team_use",
			},
			{
				title = "Ton groupe",
				text = "Vise un joueur de près pour l'inviter. La touche ouvre ton groupe.",
				bind = "aeris_party_menu_key",
			},
			{
				title = "Gagner de l'argent",
				text = "Pêche, mine et ouvre des coffres. Le vendeur a la canne et la pioche.",
				place = "Vendeur",
			},
			{
				title = "Arènes",
				text = "Chaque arène a son épreuve. Cherche les icônes de type sur la carte.",
				bind = "aeris_world_map_key",
			},
			{
				title = "Toutes les réponses",
				text = "Ouvre l'appli Poképédia de ton téléphone Motisma.",
				bind = "aeris_phone_key",
			},
			{
				title = "Besoin d'aide",
				text = "Écris !ticket dans le chat pour appeler le staff.",
				place = "!ticket",
			},
		},
		pokemon = {
			{
				title = "Évoluer",
				text = "Le menu montre le niveau ou l'objet qu'il te faut.",
				bind = "aeris_evolution_menu_key",
			},
			{
				title = "Tes statistiques",
				text = "Chaque niveau donne des points à répartir.",
				bind = "aeris_stats_menu_key",
			},
			{
				title = "Changer de Pokémon",
				text = "Le PC d'un Centre Pokémon débloque d'autres espèces.",
				place = "PC du Centre",
			},
			{
				title = "Ton surnom",
				text = "Choisis le nom que les autres voient au-dessus de toi.",
				place = "/surnom",
			},
			{
				title = "Ton groupe",
				text = "Vise un joueur de près pour l'inviter. La touche ouvre ton groupe.",
				bind = "aeris_party_menu_key",
			},
			{
				title = "Boss et donjons",
				text = "Une annonce prévient tout le monde quand un portail s'ouvre.",
				place = "Annonces",
			},
			{
				title = "Besoin d'aide",
				text = "Écris !ticket dans le chat pour appeler le staff.",
				place = "!ticket",
			},
		},
	},

	List = {
		move = {
			title = "Déplace-toi",
			text = "{+forward} {+moveleft} {+back} {+moveright} pour bouger, {+speed} pour courir.",
		},
		map = {
			title = "Ouvre la carte",
			text = "Appuie sur {aeris_world_map_key}. Un clic droit y pose un repère.",
		},
		vendor = {
			title = "Achète une Pokéball",
			text = "Suis le repère, puis maintiens {+use} devant le vendeur.",
			marker = "Vendeur",
			class = "ent_aeris_vendor",
		},
		ball = {
			title = "Prends ta Pokéball en main",
			text = "Appuie sur {aeris_inventory_menu_key}, clique sur la Pokéball, puis sur Utiliser.",
			weapon = "aeris_pokeball",
		},
		capture = {
			title = "Capturer un Pokémon",
			text = "Lance-la sur un Pokémon sans dresseur. C'est un vrai joueur : il accepte ou refuse.",
			read = 12,
		},
		healer = {
			title = "Parle à l'infirmière",
			text = "Suis le repère, puis maintiens {+use}. Elle soigne ton équipe gratuitement.",
			marker = "Infirmière",
			class = "ent_aeris_npc_healer",
		},
		bush = {
			title = "Fouille un buisson",
			text = "Vise-le de près, appuie sur {+use} et ne bouge plus. Ses baies calment ta faim.",
			marker = "Buisson",
		},
		phone = {
			title = "Sors ton téléphone",
			text = "Appuie sur {aeris_phone_key}. Son appli Poképédia explique tout le serveur.",
			weapon = "aeris_phone",
		},
		loadout = {
			title = "Équipe une attaque",
			text = "Appuie sur {aeris_inventory_menu_key}, onglet Attaques, choisis-en une, puis Équiper.",
		},
		fight = {
			title = "Frappe en mode combat",
			text = "Molette jusqu'à « Combat », puis clique. {aeris_attack_basic} prend l'attaque de base, {+attack} frappe.",
			weapon = "aeris_fight_base",
		},
		dodge = {
			title = "Esquive",
			text = "Appuie sur {aeris_dodge} en bougeant. Au bon moment, ce bond évite un coup.",
		},
		lock = {
			title = "Verrouille un sauvage",
			text = "Suis le repère, vise un Pokémon du camp et fais un {+attack2}. Tes attaques partent vers lui.",
			marker = "Camp",
		},
		wild = {
			title = "Bats un Pokémon sauvage",
			text = "{aeris_attack_first} choisit ton attaque, {+attack} la lance. Un K.O. te ramène soigné au Centre.",
			marker = "Camp",
		},
		captured = {
			title = "Trouve ton dresseur",
			text = "Un dresseur peut te lancer une Ball. C'est un vrai joueur : tu acceptes ou tu refuses.",
			read = 12,
		},
		missions = {
			title = "Parle à un Ranger",
			text = "Suis le repère, puis maintiens {+use}. Il donne 3 missions par jour. Suis-les avec {aeris_missions_menu_key}.",
			marker = "Ranger",
			class = Aeris.Missions.Config.NPCClass,
		},
	},
}

