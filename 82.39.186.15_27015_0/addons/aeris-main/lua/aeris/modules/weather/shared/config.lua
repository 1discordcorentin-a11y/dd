-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/weather/shared/config.lua
Aeris.Weather.Config = {
	DayLength = 6000,
	StartHour = 8,
	DawnHour = 5,
	DuskHour = 22,
	TwilightHours = 1.5,
	MoonPhases = 8,
	SunYaw = 30,
	SunTilt = 0.35,
	CheckInterval = 5,
	EventDuration = 1200,
	TransitionTime = 15,
	ThunderChance = 0.25,
	DefaultBiome = "plaine",

	Lighting = {
		Enabled = true,
		DayLevel = 13,
		NightLevel = 13
	},

	Night = {
		Tint = Color(84, 96, 136),
		FogLight = 0.3,
		LowestOutdoorZ = -8800,
		HighestOutdoorZ = 10100,
		EffectDistance = 1900,
		InteriorDistance = 6000,
		InteriorMargin = 6,
		Interiors = {
			["models/aeris/ville/logement/studio.mdl"] = {
				{Vector(-164, -276, -4), Vector(164, 12, 172)}
			},
			["models/aeris/ville/logement/hauss.mdl"] = {
				{Vector(-244, -356, -4), Vector(244, 12, 188)}
			},
			["models/aeris/ville/logement/loft.mdl"] = {
				{Vector(-292, -404, -4), Vector(292, 12, 284)}
			},
			["models/aeris/props_v2/academie_aeris.mdl"] = {
				{Vector(-278, -638, 20), Vector(278, 638, 320)},
				{Vector(278, -140, 20), Vector(326, 140, 320)}
			},
			["models/aeris/pokepolice/pokepolice.mdl"] = {
				{Vector(-284, -518, 22), Vector(278, 518, 402)}
			},
			["models/aeris/pokepolice/avantposte_bois.mdl"] = {
				{Vector(-205, -279, 12), Vector(205, 279, 202)},
				{Vector(-175, 279, 12), Vector(135, 527, 182)}
			},
			["models/aeris/pokepolice/avantposte_desert.mdl"] = {
				{Vector(-205, -279, 12), Vector(205, 279, 184)},
				{Vector(-175, 279, 12), Vector(135, 527, 164)}
			},
			["models/aeris/pokepolice/avantposte_neige.mdl"] = {
				{Vector(-205, -279, 12), Vector(205, 279, 184)},
				{Vector(-175, 279, 12), Vector(135, 527, 164)}
			},
			["models/aeris/pokepolice/avantposte_pierre.mdl"] = {
				{Vector(-205, -279, 12), Vector(205, 279, 184)},
				{Vector(-175, 279, 12), Vector(135, 527, 164)}
			},
			["models/aeris/pokepolice/avantposte_volcan.mdl"] = {
				{Vector(-205, -279, 12), Vector(205, 279, 184)},
				{Vector(-175, 279, 12), Vector(135, 527, 164)}
			},
			["models/aeris/pokecentre/pokecentre_interieur.mdl"] = {
				{Vector(-410, -380, -2), Vector(-10, 380, 325)}
			},
			["models/aeris/shop/shop_salle.mdl"] = {
				{Vector(-320, -188, -3), Vector(-10, 188, 200)}
			},
			["models/aeris/boutique/boutique_int.mdl"] = {
				{Vector(-366, -305, 4), Vector(38, 305, 186)}
			},
			["models/aeris/velo_shop/velo_salle.mdl"] = {
				{Vector(-350, -242, -3), Vector(-8, 242, 192)}
			},
			["models/aeris/etage2/phare_du_port.mdl"] = {
				{Vector(-78, -78, 8), Vector(78, 78, 1195)}
			}
		},
		Waters = {
			"models/aeris/ville/eau_bassin",
			"models/aeris/ville/eau_chute",
			"aeris/biomes/riv_courant_ecume",
			"aeris/biomes/riv_courant_filets",
			"aeris/biomes/riv_courant_mailles",
			"aeris/etage2/m_ecume",
			"aeris/etage2/m_vague"
		},
		Glass = {
			["models/aeris/pokecentre/vitre"] = 0.25,
			["models/aeris/boutique/vitre"] = 0.25,
			["models/aeris/shop/shop_vitre"] = 0.25,
			["models/aeris/ville/lieux/vitre"] = 0.25,
			["models/aeris/ville/mode/b_vitre"] = 0.12
		},
		Falls = {"pic1", "pic2", "plaine", "roche"},
		FallLayers = {
			"corps", "voile", "filets", "ecume", "ecume2", "brume0", "brume1", "brume2",
			"bouillon0", "bouillon1", "bouillon2"
		}
	},

	Lights = {
		Color = Color(255, 176, 92),
		Distance = 5000,
		FadeDistance = 3500,
		BuildBudget = 0.001,
		Ground = {
			Strength = 0.65,
			Range = 260,
			MaxHeight = 220
		},
		Wall = {
			Strength = 0.45,
			Spread = 70
		},
		Panes = 0.9,
		Halo = {
			Strength = 0.35,
			LampStrength = 0.9,
			Scale = 3.2,
			Distance = 4000,
			FadeDistance = 3000,
			Max = 96
		},
		Buildings = {
			"models/aeris/import/artazon_timbered_building.mdl",
			"models/aeris/import/artazon_timbered_building_s75.mdl",
			"models/aeris/import/artazon_timbered_building_s85.mdl",
			"models/aeris/import/artazon_timbered_building_s95.mdl",
			"models/aeris/import/mossui_town_brown_roof_house_s75.mdl",
			"models/aeris/import/mossui_town_brown_roof_house_s85.mdl",
			"models/aeris/import/mossui_town_two_story_house_blue_roof_s75.mdl",
			"models/aeris/import/mossui_town_two_story_house_green_roof_s85.mdl",
			"models/aeris/import/paldea_blue_gabled_house.mdl",
			"models/aeris/import/paldea_blue_gabled_house_s85.mdl",
			"models/aeris/import/paldea_orange_roof_cottage_s75.mdl",
			"models/aeris/import/paldea_twin_orange_roof_cottages_s95.mdl",
			"models/pokemon/foret/maison_conteuse.mdl",
			"models/aeris/velo_shop/velo_vitres.mdl",
			"models/aeris/boutique/boutique_vitres_paldea.mdl",
			"models/aeris/boutique/boutique_vitres_plaine.mdl",
			"models/aeris/pokecentre/pokecentre_vitres.mdl",
			"models/aeris/shop/shop_vitres.mdl",
			"models/aeris/pokepolice/avantposte_bois.mdl",
			"models/aeris/pokepolice/avantposte_desert.mdl",
			"models/aeris/pokepolice/avantposte_neige.mdl",
			"models/aeris/pokepolice/avantposte_pierre.mdl",
			"models/aeris/pokepolice/pokepolice.mdl",
			"models/aeris/props_v2/academie_aeris.mdl"
		},
		CityLamp = {offset = Vector(0, 0, 139), halo = 300, range = 300, strength = 0.9},
		LampGlass = {material = "pokemon/foret/fee_vitre_lanterne", strength = 1.6},
		Lamps = {
			["models/aeris/ville/logement/porte_rue.mdl"] = {
				offset = Vector(34, 0, 165),
				halo = 170,
				range = 240,
				strength = 0.8
			},
			["models/pokemon/foret/street_lamp_01_x15.mdl"] = {
				offset = Vector(53, 0, 139),
				halo = 340,
				range = 300,
				strength = 0.9
			},
			["models/pokemon/foret/street_lamp_01.mdl"] = {
				offset = Vector(35, 0, 93),
				halo = 230,
				range = 220,
				strength = 0.9
			},
			["models/aeris/ville/lampadaire.mdl"] = {
				offset = Vector(0, 0, 158),
				halo = 300,
				range = 320,
				strength = 0.9
			},
			["models/aeris/ville/lampadaire_double.mdl"] = {
				offset = Vector(0, 0, 168),
				halo = 380,
				range = 380,
				strength = 1
			},
			["models/aeris/import/brasero.mdl"] = {offset = Vector(0, 0, 50), range = 220, strength = 0.4}
		}
	},

	Windows = {
		{
			glow = "arche",
			strength = 1.2,
			zones = {{0, 0.09, 0.1, 0.24}, {0, 0.23, 0.42, 0.46}, {0.01, 0.48, 0.93, 1}},
			materials = {
				"models/aeris/import/artazon_timbered_building_objects_un_t04house02_glass01",
				"models/aeris/import/artazon_timbered_building_objects_un_t04house02_glass01_roche",
				"models/aeris/import/artazon_timbered_building_objects_un_t04house02_glass01_volcan",
				"models/aeris/import/paldea_blue_gabled_house_objects_un_t08house01_glass01"
			}
		},
		{
			glow = "cottage",
			strength = 1.2,
			zones = {{0.01, 0.01, 0.5, 0.2}, {0.32, 0.2, 0.5, 0.37}},
			materials = {
				"models/aeris/import/paldea_orange_roof_cottage_objects_un_t02house01_02"
			}
		},
		{
			glow = "jumeaux",
			strength = 1.2,
			zones = {{0, 0, 0.48, 0.25}, {0.81, 0.57, 0.94, 0.87}},
			materials = {
				"models/aeris/import/paldea_twin_orange_roof_cottages_objects_un_t02house03_03"
			}
		},
		{
			glow = "shoji",
			strength = 1,
			materials = {
				"models/aeris/import/mossui_town_brown_roof_house_objects_un_dlc1_t10house02_shoji01",
				"models/aeris/import/mossui_town_two_story_house_blue_roof_objects_un_dlc1_t10house02_shoji01",
				"models/aeris/import/mossui_town_two_story_house_green_roof_objects_un_dlc1_t10house02_shoji01"
			}
		},
		{
			glow = "unie",
			strength = 1,
			materials = {
				"models/aeris/import/mossui_town_brown_roof_house_objects_un_dlc1_t10house02_glass01",
				"models/aeris/import/mossui_town_two_story_house_blue_roof_objects_un_dlc1_t10house02_glass01",
				"models/aeris/import/mossui_town_two_story_house_green_roof_objects_un_dlc1_t10house02_glass01"
			}
		},
		{
			glow = "rideaux",
			strength = 1.2,
			materials = {
				"models/aeris/props_v2/glass_window",
				"models/aeris/pokepolice/glass"
			}
		},
		{
			glow = "rideaux",
			strength = 1.3,
			materials = {
				"models/aeris/props_v2/glass_t",
				"models/aeris/pokepolice/glass_t"
			}
		},
		{
			glow = "unie",
			strength = 0.6,
			isClear = true,
			materials = {
				"models/aeris/pokecentre/vitre",
				"models/aeris/boutique/vitre",
				"models/aeris/shop/shop_vitre"
			}
		},
		{
			glow = "porte",
			strength = 1,
			materials = {
				"models/aeris/boutique/porte_plaine"
			}
		}
	},

	Buoys = {
		Model = "models/aeris/etage2/peche_bouee.mdl",
		FloatingModel = "models/aeris/flottant/peche_bouee.mdl",
		Lamp = Vector(0, -7.5, 36),
		Strength = 1,
		Halo = 230,
		FarScale = 0.055,
		Distance = 11000,
		FadeDistance = 7000,
		Body = {
			Distance = 4000,
			Strength = 1.1,
			Materials = {
				["models/aeris/props_v2/c_white"] = true,
				["models/aeris/props_v2/shell_pink"] = true
			}
		},
		Reflection = {Distance = 4500, Strength = 0.3, Length = 330, Width = 110},
		MergedInMap = {
			Vector(-6873.6, -6090, -3024),
			Vector(-6864.8, -5159.2, -3024),
			Vector(-6464, -5680.6, -3024),
			Vector(-6079.5, -12737, -3024),
			Vector(-5702.8, -12455.2, -3024),
			Vector(-5446.3, -1971.4, -3024),
			Vector(-5087.7, -6986.1, -3024),
			Vector(-4348.3, -378.7, -3024),
			Vector(-4224.6, -1209.2, -3024),
			Vector(-4219.7, -7034.8, -3024),
			Vector(-4084.8, -278.8, -3024),
			Vector(-3836.9, 695.6, -3024),
			Vector(-3591.4, -338.7, -3024),
			Vector(-3569.2, 464.3, -3024),
			Vector(-3427.7, 54.4, -3024),
			Vector(-2923.9, -1111.7, -3024),
			Vector(-2640.4, -1738.5, -3024)
		}
	},

	Moon = {
		Yaw = 136,
		Tilt = 1.2,
		Size = 9,
		Halo = 76,
		HaloStrength = 0.9,
		SeaStrength = 2.5,
		HighColor = Color(255, 255, 255),
		LowColor = Color(255, 214, 150),
		HaloColor = Color(120, 160, 255),
		Light = Color(200, 220, 255),
		LightStrength = 2.5,
		FarLight = 0.4
	},

	Stars = {
		Count = 1500,
		MilkyWay = 0.4,
		Size = {0.85, 3.2},
		Faintest = 0.55,
		Strength = 0.95,
		Twinkle = 0.45,
		TwinkleSpeed = 1.6,
		HiddenByClouds = {0.2, 0.8}
	},

	ShootingStars = {
		Every = 25,
		Duration = 1.4,
		Height = {16, 48},
		Travel = 32,
		Tail = 20,
		Width = 1.9
	},

	Rays = {
		["aeris/etage2/m_rayon_chaud_a"] = Vector(1, 1, 1),
		["aeris/etage2/m_rayon_froid_a"] = Vector(1, 1, 1),
		["aeris/etage2/m_rayon_rouge_a"] = Vector(1, 1, 1),
		["aeris/etage2/m_rayon_rouge_b"] = Vector(1, 1, 1),
		["aeris/etage2/m_rayon_vert_a"] = Vector(1, 1, 1),
		["aeris/etage2/m_rayon_violet_a"] = Vector(1, 1, 1),
		["aeris/lumiere/faisceau_froid"] = Vector(0.15, 0.23, 0.32),
		["aeris/lumiere/faisceau_or"] = Vector(0.3, 0.24, 0.14),
		["aeris/lumiere/faisceau_vert"] = Vector(0.17, 0.27, 0.16)
	},

	Types = {
		clair = {name = "Ciel dégagé", icon = "icon16/weather_sun.png", clouds = 0.15, wind = 0.1, temp = 0},
		nuageux = {
			name = "Nuageux", icon = "icon16/weather_clouds.png",
			clouds = 0.7, dark = 0.15, wind = 0.3, temp = -2
		},
		bruine = {
			name = "Bruine", icon = "icon16/weather_rain.png",
			rain = 0.25, clouds = 0.8, dark = 0.25, fog = 0.1, wind = 0.2, temp = -3
		},
		pluie = {
			name = "Pluie", icon = "icon16/weather_rain.png",
			rain = 0.6, clouds = 0.95, dark = 0.4, fog = 0.15, wind = 0.4, temp = -4
		},
		orage = {
			name = "Orage", icon = "icon16/weather_lightning.png",
			rain = 1, clouds = 1, dark = 0.75, fog = 0.25, wind = 0.9, temp = -5, thunder = true
		},
		neige = {
			name = "Neige", icon = "icon16/weather_snow.png",
			snow = 0.6, clouds = 0.85, dark = 0.3, fog = 0.3, wind = 0.3, temp = -6
		},
		blizzard = {
			name = "Blizzard", icon = "icon16/weather_snow.png",
			snow = 1, clouds = 1, dark = 0.5, fog = 0.75, wind = 1, temp = -12
		},
		brouillard = {
			name = "Brouillard", icon = "icon16/weather_cloudy.png",
			fog = 1, clouds = 0.5, dark = 0.2, wind = 0.05, temp = -2
		}
	},

	BiomeNames = {
		plaine = "Plaine",
		glace = "Glace",
		roche = "Roche",
		volcan = "Volcan",
		desert = "Désert",
		iles = "Îles"
	},

	Biomes = {
		plaine = {
			events = {pluie = 35, bruine = 25, orage = 20, brouillard = 20},
			day = 22,
			night = 12
		},
		glace = {
			events = {neige = 60, blizzard = 25, brouillard = 15},
			day = -2,
			night = -10
		},
		roche = {
			events = {pluie = 30, orage = 25, brouillard = 30, bruine = 15},
			day = 15,
			night = 5
		},
		volcan = {
			events = {orage = 40, brouillard = 40, bruine = 20},
			day = 34,
			night = 24
		},
		desert = {
			events = {orage = 50, brouillard = 30, bruine = 20},
			day = 38,
			night = 15
		},
		iles = {
			events = {pluie = 35, orage = 35, bruine = 15, brouillard = 15},
			day = 27,
			night = 20
		}
	},

	Sounds = {
		Volume = 0.5,
		Rain = "aeris/weather/rain_loop.wav",
		Wind = "ambient/wind/wasteland_wind.wav",
		Night = "ambient/forest_night.wav",
		Thunder = {
			"ambient/atmosphere/thunder1.wav",
			"ambient/atmosphere/thunder2.wav",
			"ambient/atmosphere/thunder3.wav",
			"ambient/atmosphere/thunder4.wav"
		}
	}
}

local night = Aeris.Weather.Config.Night

for _, fall in ipairs(night.Falls) do
	for _, layer in ipairs(night.FallLayers) do
		night.Waters[#night.Waters + 1] = "aeris/nature/chute/" .. fall .. "_" .. layer
	end
end

for _, def in pairs(Aeris.Weather.Config.Types) do
	def.rain = def.rain or 0
	def.snow = def.snow or 0
	def.fog = def.fog or 0
	def.dark = def.dark or 0
end

if AerisArenes.CITY then
	Aeris.Weather.Config.BiomeNames.ville = AerisArenes.CITY.Name
	Aeris.Weather.Config.Biomes.ville = {
		events = {pluie = 40, bruine = 35, brouillard = 10, orage = 15},
		day = 19,
		night = 11
	}
end

