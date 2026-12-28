-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/missions/shared/config.lua
Aeris.Missions.Config = {
	GroupChance = 0.25,
	SaveInterval = 60,

	NPCClass = "ent_aeris_npc_missions",
	NPCModel = "models/aeris/pnj/intendant/intendant.mdl",
	MaxDistance = 200,
	Blip = "aeris/minimap/blips/missions.png",
	Positions = {
		["rp_aeris_v1"] = {
			{pos = Vector(-8090, -2440, -8020), ang = Angle(0, 250, 0)},
			{pos = Vector(210, 8660, -7670), ang = Angle(0, 250, 0)},
			{pos = Vector(8510, -3740, -7719), ang = Angle(0, 250, 0)},
			{pos = Vector(-8090, -2840, -2896), ang = Angle(0, 250, 0)},
			{pos = Vector(-2390, 6260, -2526), ang = Angle(0, 250, 0)},
			{pos = Vector(8210, -3440, -2676), ang = Angle(0, 250, 0)},
		},
		["rp_aeris_v2"] = {
			{pos = Vector(998, 1300, 6402), ang = Angle(0, 226, 0)},
			{pos = Vector(-8090, -2440, -8020), ang = Angle(0, 250, 0)},
			{pos = Vector(210, 8660, -7670), ang = Angle(0, 250, 0)},
			{pos = Vector(8510, -3740, -7719), ang = Angle(0, 250, 0)},
			{pos = Vector(-8090, -2840, -2896), ang = Angle(0, 250, 0)},
			{pos = Vector(-2390, 6260, -2526), ang = Angle(0, 250, 0)},
			{pos = Vector(8210, -3440, -2676), ang = Angle(0, 250, 0)},
		},
	},

	Rarities = {
		{
			name = "Commune",
			style = 1,
			xpLevels = 0.25,
			MinXP = 200,
			MaxLevelMoney = 400,
			items = {
				trainer = {pokeball = 2, potion = 3},
				pokemon = {["berry-juice"] = 2, sitrus = 4},
			},
		},
		{
			name = "Rare",
			style = 3,
			xpLevels = 0.4,
			MinXP = 300,
			MaxLevelMoney = 800,
			items = {
				trainer = {superball = 2, ["hyper-potion"] = 2, bait_rare = 5},
				pokemon = {fire_stone = 1, water_stone = 1, thunder_stone = 1, leaf_stone = 1},
			},
		},
		{
			name = "Épique",
			style = 4,
			xpLevels = 0.65,
			MinXP = 400,
			MaxLevelMoney = 1200,
			items = {
				trainer = {ultraball = 2, ["max-potion"] = 2, ["full-restore"] = 1},
				pokemon = {moon_stone = 1, sun_stone = 1, shiny_stone = 1, dusk_stone = 1, dawn_stone = 1},
			},
		},
	},

	Commands = {
		["!missions"] = true,
		["/missions"] = true,
		["!mission"] = true,
		["/mission"] = true,
	},

	List = {
		fish = {
			text = "Pêche %d Pokémon aquatiques",
			event = "fish",
			goals = {10, 60, 140},
			trainer = true,
		},
		rare_fish = {
			text = "Pêche %d Pokémon aquatiques rares ou mieux",
			event = "rareFish",
			goals = {3, 18, 40},
			trainer = true,
		},
		mine = {
			text = "Casse %d rochers à la pioche",
			event = "rock",
			goals = {5, 70, 160},
			trainer = true,
		},
		chest = {
			text = "Ouvre %d coffres",
			event = "chest",
			goals = {3, 15, 35},
			trainer = true,
			pokemon = true,
		},
		bush = {
			text = "Fouille %d buissons",
			event = "bush",
			goals = {8},
			trainer = true,
			pokemon = true,
		},
		wild = {
			text = "Bats %d Pokémon sauvages",
			event = "wild",
			goals = {12, 20, 40},
			pokemon = true,
		},
		species = {
			text = "Bats %d espèces sauvages différentes",
			event = "wild",
			goals = {4},
			unique = true,
			pokemon = true,
		},
		streak = {
			text = "Bats %d Pokémon sauvages sans tomber K.O.",
			event = "wild",
			goals = {[2] = 15, [3] = 30},
			endsOnFaint = true,
			pokemon = true,
		},
		capture = {
			text = "Capture %d Pokémon",
			event = "capture",
			goals = {[2] = 1},
			minOnline = 6,
			trainer = true,
		},
		duel = {
			text = "Termine un duel contre %d adversaires différents",
			event = "duel",
			goals = {[2] = 2},
			unique = true,
			minOnline = 6,
			trainer = true,
			pokemon = true,
		},
		boss = {
			text = "Participe à la victoire contre %d boss",
			event = "boss",
			goals = {[3] = 1},
			minOnline = 10,
			trainer = true,
			pokemon = true,
		},
	},
}

Aeris.Missions.Config.Count = #Aeris.Missions.Config.Rarities

Aeris.NPC = Aeris.NPC or {}
Aeris.NPC.Config = Aeris.NPC.Config or {}

Aeris.NPC.Config[Aeris.Missions.Config.NPCClass] = {
	name = "Ranger",
	steps = {
		{
			texts = {
				"Salut ! Les Rangers veillent sur les biomes d'Aeris, et on a toujours besoin d'un coup de main.",
				"Chaque jour, j'ai trois missions pour toi : une commune, une rare et une épique, la mieux payée.",
				"Une fois le travail fini, reviens me voir, moi ou un autre Ranger, pour ta récompense.",
			},
			buttons = {
				{
					text = "Voir les missions.",
					callback = function(vFrame, eNPC)
						vFrame:Remove()
						timer.Simple(1.5, function()
							Aeris.Missions:RequestMenu(eNPC)
						end)
					end,
				},
				{
					text = "Quitter",
					callback = function(vFrame)
						vFrame:Remove()
					end,
				},
			},
		},
	},
}

