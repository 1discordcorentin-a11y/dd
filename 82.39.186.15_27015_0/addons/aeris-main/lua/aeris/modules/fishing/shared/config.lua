-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fishing/shared/config.lua
Aeris.Fishing.Config = Aeris.Fishing.Config or {}

Aeris.Fishing.Config.Baits = {
    ["bait_common"] = {
        multiplier = 1.15,
        order = 1,
    },
    ["bait_classic"] = {
        multiplier = 1.30,
        order = 2,
    },
    ["bait_rare"] = {
        multiplier = 1.5,
        order = 3,
    },
}

Aeris.Fishing.Config.Rods = {
    ["fishing_rod_common"] = {
        luck_multiplier = 1,
    },
    ["fishing_rod_classic"] = {
        luck_multiplier = 1.5,
    },
    ["fishing_rod_rare"] = {
        luck_multiplier = 2,
    },
}

Aeris.Fishing.Config.Fishs = {
    ["rare"] = {
        name = "Rare",
        probability = 22.795,
        time = 5,
        fishs = {}
    },
    ["epic"] = {
        name = "Épique",
        probability = 4.45,
        time = 7,
        fishs = {}
    },
    ["legendary"] = {
        name = "Légendaire",
        probability = 1.78,
        time = 10,
        fishs = {}
    },
    ["common"] = {
        name = "Commun",
        probability = 70.975,
        time = 3,
        fishs = {}
    },
}





Aeris.Fishing.Config.Fishs.common.fishs = {
    ["espadon"] = {
        name = "Magicarpe",
        pokemon = "magicarpe",
        probability = 100,
    },
    ["murene"] = {
        name = "Barpau",
        pokemon = "barpau",
        probability = 100,
    },
    ["poisson_globe_fugu"] = {
        name = "Ptitard",
        pokemon = "ptitard",
        probability = 100,
    },
    ["poisson_archer"] = {
        name = "Tentacool",
        pokemon = "tentacool",
        probability = 100,
    },
    ["poisson_perroquet"] = {
        name = "Froussardine",
        pokemon = "froussardine",
        probability = 100,
    },
    ["poisson_feu"] = {
        name = "Écayon",
        pokemon = "ecayon",
        probability = 100,
    },
}

Aeris.Fishing.Config.Fishs.rare.fishs = {
    ["anguille_electrique"] = {
        name = "Loupio",
        pokemon = "loupio",
        probability = 100,
    }, 
    ["poisson_tambour"] = {
        name = "Rémoraid",
        pokemon = "remoraid",
        probability = 100,
    },
    ["raie_manta"] = {
        name = "Barbicha",
        pokemon = "barbicha",
        probability = 100,
    },
    ["thon_rouge"] = {
        name = "Carvanha",
        pokemon = "carvanha",
        probability = 100,
    },
    ["poisson_pierre"] = {
        name = "Qwilfish",
        pokemon = "qwilfish",
        probability = 100,
    },
}

Aeris.Fishing.Config.Fishs.epic.fishs = {
    ["carpkoi"] = {
        name = "Hypocéan",
        pokemon = "hypocean",
        probability = 100,
    },
    ["poisson_cube"] = {
        name = "Relicanth",
        pokemon = "relicanth",
        probability = 100,
    },
    ["poisson_lanterne"] = {
        name = "Lanturn",
        pokemon = "lanturn",
        probability = 100,
    },
    ["poisson_ombre"] = {
        name = "Démanta",
        pokemon = "demanta",
        probability = 100,
    },
    ["poisson_requin"] = {
        name = "Sharpedo",
        pokemon = "sharpedo",
        probability = 100,
    },
}

Aeris.Fishing.Config.Fishs.legendary.fishs = {
    ["baracuda"] = {
        name = "Wailord",
        pokemon = "wailord",
        probability = 100,
    },
    ["poisson_balon_multicolore"] = {
        name = "Milobellus",
        pokemon = "milobellus",
        probability = 100,
    },
    ["poisson_dragon_asiatique"] = {
        name = "Léviator",
        pokemon = "leviator",
        probability = 100,
    },
    ["poisson_fou"] = {
        name = "Lokhlass",
        pokemon = "lokhlass",
        probability = 100,
    },
}

Aeris.Fishing.Config.ViewModel = {
	Forward = 16,
	Right = 9,
	Up = -12,
	Angle = Angle(5, 6, 0),
}

Aeris.Fishing.Config.ViewMotion = {
	Speed = 9,
	WindupTime = 0.5,
	WindupPitch = -30,
	ReleaseTime = 0.45,
	ReleasePitch = 22,
	FightPitch = 6,
	BendPitch = 12,
	PullPitch = -22,
	BiteKick = 14,
	BiteKickDecay = 5,
	Tremble = 0.8,
	SurgeYaw = 10,
	SurgePitch = 5,
}

Aeris.Fishing.Config.Effects = {
	Intensity = {
		common = 0.5,
		rare = 0.7,
		epic = 1,
		legendary = 1.4,
	},
	BiteShake = 1.6,
	SurgePull = 1.1,
	SurgeDip = 0.5,
	LeapShake = 0.15,
	CatchShake = 0.9,
	EscapeShake = 0.6,
	SurgeDelayMin = 1.1,
	SurgeDelayMax = 1.8,
	SurgeDuration = 0.8,
	SurgeDistance = 35,
	EdgeAlpha = 120,
	EdgeSize = 0.16,
	LensWarp = 0.04,
}

