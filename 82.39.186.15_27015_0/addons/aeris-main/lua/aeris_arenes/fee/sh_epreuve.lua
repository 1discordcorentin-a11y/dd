-- oink.industries
-- lua source: addons/aeris-main/lua/aeris_arenes/fee/sh_epreuve.lua
return {
	MAP = AerisArenes.MAP,
	SPAWN = Vector(11040.13, -3931.33, -10901.44),
	SPAWN_ANGLES = Angle(0, 180, 0),
	SPOT = Vector(10634, -3186, -11006),
	SPOT_ANGLES = Angle(0, 0, 0),
	PATH_IN = {
		Vector(11001.5, -3936.7, -10906),
		Vector(10765.2, -3936.7, -11006),
		Vector(10634.3, -3185.7, -11006),
	},
	PATH_OUT = {
		Vector(10686.8, -2482.7, -11006),
		Vector(10613.7, -2400.7, -11006),
		Vector(10383.7, -2395.7, -11006),
		Vector(9689.3, -2395.7, -10926),
	},
	WALK_SPEED = 110,
	TURN_RATE = 240,
	ROUNDS = 3,
	SCENE = {
		NONE = 0,
		WALK_IN = 1,
		QUIZ = 2,
		WALK_OUT = 3,
		HOLD = 4,
	},
	TRANSITION_TIME = 2.75,
	TRANSITION_REVEAL = 2.35,
	NOTICE = {
		FINISHED = 1,
	},
	QUESTIONS = {
		{
			text = "Contre quoi le type Fée est-il faible ?",
			answers = {"Le type Poison", "Le type Acier"},
			correct = {true, true},
			replies = {
				"Bravo !\nEn effet, le type Fée est faible face au Poison !",
				"Bravo !\nEn effet, le type Fée est faible face à l’Acier !",
			},
		},
		{
			text = "Quel est le nom de la Dresseuse d’Arène\nde tout à l’heure ?",
			answers = {"Amélie", "Améline"},
			correct = {false, true},
			replies = {
				"Quel cruel manque d’attention...\nNon, elle s’appelle Améline !",
				"Et c’est la bonne réponse !\nBravo, mon petit !",
			},
		},
		{
			text = "Qu’est-ce que je mange tous les jours\nau petit-déjeuner, d’après toi ?",
			answers = {"Du curry", "Une omelette"},
			correct = {false, true},
			replies = {
				"Oh non, voyons, je mange une omelette, le matin.\nMais comment aurais-tu pu deviner, après tout ?",
				"C’est exact !\nMon péché mignon, c’est l’omelette au fromage !",
			},
		},
	},
}

