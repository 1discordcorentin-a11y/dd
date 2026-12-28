-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/casino/shared/config.lua
local MAX_ON_NUMBER = 1000
local MAX_ON_TABLE = 5000
local TURN_TIME = 30

Aeris.Casino.Config = {
	Reach = 110,
	MaxDistance = 140,
	SeatRadius = 90,
	CheckInterval = 0.5,
	IdleTime = 90,
	DrawDistance = 900,
	ChipStep = 100,
	Chips = {
		{value = 100, color = Color(47, 125, 225)},
		{value = 500, color = Color(214, 48, 56)},
		{value = 1000, color = Color(34, 34, 40)},
		{value = 5000, color = Color(126, 62, 196)}
	},

	Models = {
		["models/aeris/ville/lieux/casino_machine.mdl"] = {
			kind = "slots",
			mins = Vector(-17, -20, 0),
			maxs = Vector(22, 25, 98),
			camera = Vector(74, 0, 68),
			look = Vector(8, 0, 58)
		},
		["models/aeris/ville/lieux/casino_table_roulette.mdl"] = {
			kind = "roulette",
			mins = Vector(-66, -34, 0),
			maxs = Vector(66, 34, 46),
			camera = Vector(-8, -62, 140),
			look = Vector(-8, -9, 34)
		},
		["models/aeris/ville/lieux/casino_table_cartes.mdl"] = {
			kind = "blackjack",
			mins = Vector(-34, -58, 0),
			maxs = Vector(32, 58, 40),
			camera = Vector(47, 0, 84),
			look = Vector(3, 0, 34)
		}
	},

	Slots = {
		title = "Machine à sous",
		action = "Jouer à la machine à sous",
		Bets = {100, 200, 500, 1000, 2000},
		StopTimes = {1.3, 2, 2.7},
		PayDelay = 3,
		Symbols = {
			{name = "7", three = 50},
			{name = "Étoile", three = 20},
			{name = "Poké Ball", three = 10},
			{name = "Cerise", three = 3, two = 1}
		},
		Strip = {4, 3, 4, 2, 4, 1, 3, 4, 2, 4, 3, 4, 1, 2, 4, 3},
		Rules = {
			"Trois symboles identiques sur la ligne rouge multiplient la mise.",
			"Deux cerises : mise rendue."
		}
	},

	Roulette = {
		title = "Roulette",
		action = "Jouer à la roulette",
		MaxNumber = MAX_ON_NUMBER,
		MaxTotal = MAX_ON_TABLE,
		MaxCells = 20,
		BetTime = 20,
		ReadyTime = 3,
		SpinTime = 8,
		ResultTime = 6,
		HistorySize = 8,
		Wheel = {
			0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22,
			18, 29, 7, 28, 12, 35, 3, 26
		},
		Rules = {
			"Choisissez un jeton, cliquez sur le tapis, puis misez.",
			"Clic droit : retirer un jeton.",
			"Numéro : gain × 36",
			"Douzaine : gain × 3",
			"Couleur, parité, moitié : gain × 2",
			"Le zéro fait perdre les autres mises.",
			string.format(
				"%s Coins au plus par numéro, %s en tout.",
				string.Comma(MAX_ON_NUMBER, "."),
				string.Comma(MAX_ON_TABLE, ".")
			)
		}
	},

	Blackjack = {
		title = "Blackjack",
		action = "Jouer au blackjack",
		MinBet = 100,
		MaxBet = 5000,
		Decks = 6,
		DealerStands = 17,
		TurnTime = TURN_TIME,
		CardTime = 0.45,
		PayDelay = 0.8,
		Rules = {
			"Approchez-vous de 21 sans dépasser.",
			"Figures : 10. As : 1 ou 11.",
			"Le croupier tire jusqu'à 17.",
			"Main gagnante : gain × 2",
			"As + 10 d'entrée : gain × 2,5",
			"Égalité : mise rendue.",
			"Doubler : mise × 2 et une seule carte.",
			string.format("Sans choix pendant %d s, vous restez.", TURN_TIME)
		}
	},

	Sounds = {
		chip = "aeris/ui_v2/common_item_count.ogg",
		card = "aeris/ui_v2/page_scroll.ogg",
		tick = "aeris/ui/case_tick.mp3",
		stop = "aeris/ui_v2/common_decide.ogg",
		win = "aeris/ui/case_reward.mp3",
		lose = "aeris/ui_v2/common_cancel.ogg"
	}
}

