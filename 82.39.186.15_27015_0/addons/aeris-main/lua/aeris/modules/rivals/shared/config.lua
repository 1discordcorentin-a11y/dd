-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rivals/shared/config.lua
Aeris.Rivals.Config = {
	NPCClass = "ent_aeris_npc_rival",
	PokemonClass = "ent_aeris_rival_pokemon",
	Name = "Dresseur itinérant",
	Icon = "aeris/weaponselector/fight.png",

	MaxActive = 3,
	PlayersPerRival = 8,
	FirstDelay = 5 * 60,
	Interval = {min = 6 * 60, max = 12 * 60},
	Lifetime = 20 * 60,
	LeaveDelay = 8,
	MoveTimeout = 60,
	SpotNear = 4500,
	SpotHidden = 900,
	SpotMargin = 2000,
	SpotAttempts = 16,
	MoveDistance = 2500,
	NoticeDistance = 4500,

	Walk = {
		MinSteps = 50,
		MaxSteps = 140,
		ExtraSteps = 80,
		CheckSteps = 4,
		MaxTurn = 20,
		RoomSteps = 5,
		TownSize = 2800,
		TownMargin = 700,
		BuildingMargin = 900,
		NPCMargin = 600,
	},

	TalkDistance = 200,
	TeamDistance = 1000,
	ArenaRadius = 1150,
	ArenaHeight = 700,
	SendDistance = 160,

	Countdown = 5,
	Pause = 3,
	TimePerPokemon = 100,

	Teams = {
		{maxLevel = 14, count = 1, health = 1.7},
		{maxLevel = 39, count = 2, health = 1.25},
		{maxLevel = 100, count = 3, health = 1},
	},
	HealBetween = 0.25,
	DamageMultiplier = 0.6,

	WinDelay = 30 * 60,
	LossDelay = 5 * 60,
	XPLevels = 0.25,
	TrainerXPLevels = 0.12,
	Money = 300,
	TrainerMoney = 200,

	Brain = {
		Reaction = {min = 0.45, max = 0.15},
		AimError = {min = 0.45, max = 0.1},
		Pause = {min = 1.4, max = 0.4},
		DodgeChance = {min = 0.2, max = 0.55},
		DodgeCooldown = 5,
		FirstDelay = 0.8,
		RunShare = 0.85,
		CastRunShare = 0.55,
		HoldTime = 0.55,
		ThrowWindup = 0.8,
		MaxLead = 1.2,
		Distance = {min = 170, max = 520},
		RangeShare = 0.6,
		FlyHeight = 130,
		MoveInterval = 0.25,
		StrafeTime = {min = 0.9, max = 2.2},
		Unlocks = {1, 1, 12, 25},
	},

	Thrown = {
		lancer_oeuf = {range = 800, speed = 900},
		arlong_3 = {range = 900, speed = 1500},
		surf = {range = 650, speed = 430, ground = true},
		boule_de_neige = {range = 900, speed = 1500},
		boule_de_boue = {range = 900, speed = 1500},
		axe = {range = 900, speed = 1000},
		lancer_de_pierres = {range = 600, speed = 800, power = 30},
		thunder = {range = 900, speed = 1200},
	},

	Powers = {
		flammeche = 45,
		toxik = 40,
		jugement_glacial = 40,
	},

	Kits = {
		neutral = {"charge", "zone", "lancer_oeuf", "ultralaser"},
		fire = {"flammeche", "souffle_de_feu", "charge", "ultralaser"},
		water = {"bulles", "arlong_3", "surf", "laser_glace"},
		electrik = {"thunder", "eclair", "tonnerre", "fatal_foudre"},
		ice = {"boule_de_neige", "laser_glace", "charge", "jugement_glacial"},
		poison = {"toxik", "bombe_beurk", "charge", "ball_ombre"},
		air = {"lame_d_air", "axe", "charge", "tourbillon_aspirant"},
		fight = {"charge", "aurasphere", "eboulement", "ultralaser"},
		ghost = {"ball_ombre", "vibrobscur", "charge", "toxik"},
		rock = {"lancer_de_pierres", "eboulement", "lame_de_roc", "telluriforce"},
		plant = {"eco_sphere", "tranch_herbe", "charge", "bombe_beurk"},
		ground = {"boule_de_boue", "seisme", "telluriforce", "eboulement"},
		steel = {"luminocanon", "charge", "magnet_bomb", "ultralaser"},
		dark = {"vibrobscur", "charge", "blackhole", "ball_ombre"},
		fairy = {"pouvoir_lunaire", "eclat_magique", "charge", "vibrobscur"},
		insect = {"nuee_de_dards", "bourdon", "charge", "lame_d_air"},
		psychic = {"rafale_psy", "ball_ombre", "zone", "aurasphere"},
		dragon = {"geyser_draconique", "draco_griffe", "lame_d_air", "souffle_de_feu"},
	},

	Biomes = {
		plaine = {
			models = {
				"models/aeris/animateur/gamin.mdl",
				"models/aeris/animateur/gamine.mdl",
				"models/aeris/animateur/randonneuse.mdl",
				"models/aeris/animateur/eleveur.mdl",
			},
			pokemons = {
				{id = "rattata", min = 1, max = 19},
				{id = "roucool", min = 1, max = 17},
				{id = "coxy", min = 1, max = 17},
				{id = "mystherbe", min = 1, max = 20},
				{id = "evoli", min = 5, max = 29},
				{id = "lainergie", min = 15, max = 29},
				{id = "roucoups", min = 18, max = 35},
				{id = "rattatac", min = 20, max = 45},
				{id = "ortide", min = 21, max = 44},
				{id = "tauros", min = 25, max = 100},
				{id = "pharamp", min = 30, max = 100},
				{id = "nymphali", min = 30, max = 100},
				{id = "roucarnage", min = 36, max = 100},
				{id = "ronflex", min = 40, max = 100},
				{id = "florizarre", min = 45, max = 100},
			},
		},
		iles = {
			models = {
				"models/aeris/animateur/pecheuse.mdl",
				"models/aeris/animateur/concurrent_eau.mdl",
				"models/aeris/animateur/eleve_eau_fille.mdl",
			},
			pokemons = {
				{id = "carapuce", min = 1, max = 15},
				{id = "kaiminus", min = 1, max = 17},
				{id = "krabby", min = 1, max = 27},
				{id = "psykokwak", min = 1, max = 32},
				{id = "carabaffe", min = 16, max = 35},
				{id = "crocrodil", min = 18, max = 29},
				{id = "krabboss", min = 28, max = 100},
				{id = "aligatueur", min = 30, max = 100},
				{id = "aquali", min = 30, max = 100},
				{id = "akwakwak", min = 33, max = 100},
				{id = "tortank", min = 36, max = 100},
			},
		},
		glace = {
			models = {
				"models/aeris/animateur/concurrent_glace.mdl",
				"models/aeris/animateur/eleve_glace_garcon.mdl",
				"models/aeris/animateur/eleve_glace_fille.mdl",
			},
			pokemons = {
				{id = "marcacrin", min = 1, max = 32},
				{id = "farfuret", min = 1, max = 34},
				{id = "stalgamin", min = 1, max = 41},
				{id = "givrali", min = 30, max = 100},
				{id = "cochignon", min = 33, max = 49},
				{id = "dimoret", min = 35, max = 100},
				{id = "blizzaroi", min = 40, max = 100},
				{id = "mammochon", min = 50, max = 100},
			},
		},
		roche = {
			models = {
				"models/aeris/animateur/montagnard.mdl",
				"models/aeris/animateur/concurrent_roche.mdl",
				"models/aeris/animateur/karateka.mdl",
			},
			pokemons = {
				{id = "racaillou", min = 1, max = 24},
				{id = "machoc", min = 1, max = 27},
				{id = "galekid", min = 1, max = 31},
				{id = "rhinocorne", min = 1, max = 41},
				{id = "gravalanch", min = 25, max = 39},
				{id = "machopeur", min = 28, max = 45},
				{id = "lucario", min = 30, max = 100},
				{id = "grolem", min = 40, max = 100},
				{id = "galeking", min = 42, max = 100},
				{id = "rhinoferos", min = 42, max = 59},
				{id = "mackogneur", min = 46, max = 100},
				{id = "tyranocif", min = 55, max = 100},
				{id = "rhinastoc", min = 60, max = 100},
			},
		},
		volcan = {
			models = {
				"models/aeris/animateur/concurrent_feu.mdl",
				"models/aeris/animateur/eleve_feu_fille.mdl",
				"models/aeris/animateur/eleve_feu_garcon.mdl",
			},
			pokemons = {
				{id = "salameche", min = 1, max = 15},
				{id = "malosse", min = 1, max = 23},
				{id = "goupix", min = 1, max = 29},
				{id = "caninos", min = 1, max = 34},
				{id = "reptincel", min = 16, max = 35},
				{id = "demolosse", min = 24, max = 100},
				{id = "feunard", min = 30, max = 100},
				{id = "arcanin", min = 35, max = 100},
				{id = "dracaufeu", min = 36, max = 100},
				{id = "typhlosion", min = 36, max = 100},
				{id = "galopa", min = 40, max = 100},
				{id = "maganon", min = 45, max = 100},
			},
		},
		desert = {
			models = {
				"models/aeris/animateur/concurrent_sol.mdl",
				"models/aeris/animateur/montagnard_jaune.mdl",
				"models/aeris/animateur/chercheuse_fossiles.mdl",
			},
			pokemons = {
				{id = "sabelette", min = 1, max = 21},
				{id = "osselait", min = 1, max = 27},
				{id = "escroco", min = 1, max = 39},
				{id = "vibraninf", min = 10, max = 44},
				{id = "sablaireau", min = 22, max = 100},
				{id = "ossatueur", min = 28, max = 100},
				{id = "hippodocus", min = 34, max = 100},
				{id = "crocorible", min = 40, max = 100},
				{id = "libegon", min = 45, max = 100},
				{id = "carchacrok", min = 48, max = 100},
			},
		},
	},
}

local CFG = Aeris.Rivals.Config

Aeris.NPC = Aeris.NPC or {}
Aeris.NPC.Config = Aeris.NPC.Config or {}

Aeris.NPC.Config[CFG.NPCClass] = {
	name = CFG.Name,
	steps = {
		{
			texts = {
				"Hé, toi ! Nos regards se sont croisés : pas question de repartir sans un combat.",
				"Mes Pokémon se calent sur le niveau du tien, mais ils se battent pour de vrai. J'en ai trois au plus.",
				"Si tu es dresseur, garde ton Pokémon sorti près de toi. Alors, tu relèves le défi ?",
			},
			buttons = {
				{
					text = "Relever le défi !",
					callback = function(vFrame, eNPC)
						vFrame:Remove()
						Aeris.Rivals:Accept(eNPC)
					end,
				},
				{
					text = "Pas maintenant.",
					callback = function(vFrame)
						vFrame:Remove()
					end,
				},
			},
		},
	},
}

