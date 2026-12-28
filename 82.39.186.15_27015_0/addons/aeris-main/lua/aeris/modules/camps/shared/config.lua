-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/camps/shared/config.lua
Aeris.Camps.Config = {
	MaxPokemonPerCamp = 8,
	SpawnRadius = 220,
	WanderRadius = 400,
	ZoneRadius = 600,
	ZoneHeight = 400,
	CloseFightRange = 350,

	LeashRadius = 1400,
	GiveUpTime = 5,
	SleepDistance = 2500,

	RespawnTime = 1800,
	KillsPerLevel = 90,

	WalkSpeed = 80,
	RunSpeed = 280,
	SprintSpeed = 460,
	SprintDistance = 200,

	HealthMultiplier = {min = 1, max = 4},
	Damage = {min = 8, max = 48},
	MaxTypeEffectiveness = 1.5,
	MinTypeEffectiveness = 0.5,

	LevelGap = {
		MaxLevelsAbove = 10,
		DamageReductionPerLevel = 0.035,
		MinDamageMultiplier = 0.1,
		DamageBonusPerLevel = 0.04,
		MaxDamageBonus = 2.5,
		XPBonusPerLevel = 0.02,
		MaxXPBonus = 0.5,
	},

	Attack = {
		Windup = 0.55,
		Duration = 1.1,
		Cooldown = 1.2,
		Reach = 55,
		MinDot = 0.5,
	},

	Spell = {
		FirstDelay = 3,
		Windup = 1,
		Speed = 700,
		Range = 900,
		Radius = 14,
		DamageMultiplier = 1.5,
		AimDuration = 1.5,
		ClearanceRadius = 12,
	},

	SpellAttacks = {
		neutral = {id = "lancer_oeuf", damage = 26, range = 850},
		plant = {id = "energy_ball", damage = 19, range = 900},
		fire = {id = "climatact_2", damage = 5, hits = 10, range = 700},
		water = {id = "bulles", damage = 6, hits = 5, range = 500},
		rock = {id = "lancer_de_pierres", hits = 3, range = 700},
		ice = {id = "boule_de_neige", damage = 40, range = 900},
		ground = {id = "boule_de_boue", damage = 38, range = 900},
		air = {id = "axe", damage = 54, hits = 2, range = 900},
		electrik = {id = "thunder", damage = 45, range = 900},
		dark = {id = "boule_d_ombre", damage = 30, range = 900},
		dragon = {id = "slash_draconique", damage = 30, range = 900},
		ghost = {id = "eclosion_impact", damage = 15, range = 900},
		insect = {id = "nuee_de_dards", hits = 5, range = 650},
		steel = {id = "meulage", damage = 2, hits = 20, range = 650},
		fairy = {id = "eclat_magique", damage = 30, range = 170},
		poison = {id = "crachat_de_poison", damage = 8, hits = 4, range = 400},
	},

	Charge = {
		FirstDelay = 4,
		Windup = 0.5,
		MaxDuration = 1.5,
		Speed = 1000,
		Acceleration = 6000,
		Range = 700,
		MaxHeight = 200,
		ForcedReach = 250,
		DamageMultiplier = 1.25,
	},

	Difficulties = {
		{
			name = "Facile",
			maxLevel = 20,
			color = Color(47, 191, 113),
			spell = {min = 7, max = 10},
			charge = {min = 8, max = 11},
			treasure = {
				chance = 15,
				loot = {
					{classname = "pretty_wing", rate = 45, min = 1, max = 1},
					{classname = "tiny_mushroom", rate = 45, min = 1, max = 1},
					{classname = "pearl", rate = 10, min = 1, max = 1},
				},
			},
		},
		{
			name = "Moyen",
			maxLevel = 40,
			color = Color(242, 176, 30),
			spell = {min = 6, max = 9},
			charge = {min = 7, max = 9},
			treasure = {
				chance = 12,
				loot = {
					{classname = "pretty_wing", rate = 20, min = 1, max = 1},
					{classname = "tiny_mushroom", rate = 20, min = 1, max = 1},
					{classname = "pearl", rate = 20, min = 1, max = 1},
					{classname = "shoal_shell", rate = 20, min = 1, max = 1},
					{classname = "nugget", rate = 10, min = 1, max = 1},
					{classname = "big_mushroom", rate = 10, min = 1, max = 1},
				},
			},
		},
		{
			name = "Difficile",
			maxLevel = 60,
			color = Color(229, 72, 77),
			spell = {min = 5, max = 7},
			charge = {min = 5, max = 8},
			treasure = {
				chance = 12,
				loot = {
					{classname = "pearl", rate = 25, min = 1, max = 1},
					{classname = "shoal_salt", rate = 24, min = 1, max = 1},
					{classname = "nugget", rate = 20, min = 1, max = 1},
					{classname = "stardust", rate = 20, min = 1, max = 1},
					{classname = "star_piece", rate = 5, min = 1, max = 1},
					{classname = "rare_bone", rate = 5, min = 1, max = 1},
					{classname = "big_nugget", rate = 1, min = 1, max = 1},
				},
			},
		},
		{
			name = "Extrême",
			maxLevel = 100,
			color = Color(150, 60, 210),
			spell = {min = 4, max = 6},
			charge = {min = 4, max = 6},
			treasure = {
				chance = 12,
				loot = {
					{classname = "nugget", rate = 35, min = 1, max = 1},
					{classname = "stardust", rate = 30, min = 1, max = 1},
					{classname = "star_piece", rate = 15, min = 1, max = 1},
					{classname = "rare_bone", rate = 15, min = 1, max = 1},
					{classname = "big_nugget", rate = 3, min = 1, max = 1},
					{classname = "comet_shard", rate = 2, min = 1, max = 1},
				},
			},
		},
	},

	Regeneration = {
		HealthPercent = 10,
		Delay = 0.25,
	},

	DropChance = 15,
	Loot = {
		{classname = "pokeball", rate = 30, min = 1, max = 2},
		{classname = "potion", rate = 25, min = 1, max = 2},
		{classname = "superball", rate = 12, min = 1, max = 1},
		{classname = "super-potion", rate = 12, min = 1, max = 1},
		{classname = "antidote", rate = 8, min = 1, max = 1},
		{classname = "xs", rate = 8, min = 1, max = 1},
		{classname = "s", rate = 4, min = 1, max = 1},
		{classname = "fire_stone", rate = 0.2, min = 1, max = 1},
		{classname = "water_stone", rate = 0.2, min = 1, max = 1},
		{classname = "thunder_stone", rate = 0.2, min = 1, max = 1},
		{classname = "leaf_stone", rate = 0.2, min = 1, max = 1},
		{classname = "moon_stone", rate = 0.2, min = 1, max = 1},
	},
}

