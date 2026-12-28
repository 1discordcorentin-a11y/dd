-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/balloon/shared/config.lua
Aeris.Balloon.Config = {
	Model = "models/aeris/ville/montgolfiere.mdl",
	SignModel = "models/aeris/ville/montgolfiere_panneau.mdl",
	BlipIcon = "aeris/minimap/blips/montgolfiere.png",

	Carrier = {
		Model = "models/aeris/swsh/corvaillus.mdl",
		PerchModel = "models/aeris/ville/corvaillus_perchoir.mdl",
		Scale = 1.35,
		PerchHeight = 186,
		FlapTime = 1.5,
		Rates = {dock = 0.75, rise = 1.15, sink = 0.85},
		TurnTime = 3,
		TurnSpeed = 1.2,
		Lean = 8,
		FullSpeed = 300,
		SoundRange = 1500,
		FlapVolume = 0.45,
		DockVolume = 0.2
	},

	BoardDelay = 12,
	FullDelay = 3,
	SkipDelay = 1,
	CallDelay = 2,
	RestDelay = 6,
	ReturnDelay = 90,
	EmptyRate = 1.6,

	CraterPath = {
		Lift = 130,
		LiftTime = 2.4,
		SlideStart = 1.4,
		SlideTime = 3.8,
		DiveStart = 4.4
	},

	StandRange = 130,
	BasketRange = 215,
	ReachHeight = 90,
	PressDelay = 0.6,

	Slots = {
		Vector(28, 0, 3),
		Vector(-28, 0, 3),
		Vector(28, 44, 3),
		Vector(-28, -44, 3),
		Vector(28, -44, 3),
		Vector(-28, 44, 3)
	},
	BasketMins = Vector(-60, -75, -8),
	BasketMaxs = Vector(60, 75, 90),
	PassengerHeight = 84,
	PassengerWidth = 46,

	FallSafeTime = 8,
	FallenClasses = {
		["aeris_dropped_item"] = true,
		["prop_physics"] = true,
		["spawned_money"] = true,
		["spawned_weapon"] = true
	},

	Maps = {
		["rp_aeris_v2"] = {
			Lines = {
				{
					{
						label = "Ville",
						pos = Vector(0, 0, 6402),
						stand = Vector(0, -235, 6403),
						transferZ = 4350,
						time = 15,
						slide = Vector(277, 481, 0),
						layerZ = 5000
					},
					{
						label = "Étage 1",
						pos = Vector(-700, -1700, -7890),
						stand = Vector(-560, -1520, -7889),
						transferZ = -4750,
						time = 15,
						drift = Vector(-500, 300, 0)
					}
				},
				{
					{
						label = "Étage 1",
						pos = Vector(0, 0, -7888),
						stand = Vector(0, -230, -7887),
						transferZ = -8690,
						time = 12,
						slide = Vector(0, 400, 0),
						layerZ = -8492
					},
					{
						label = "Étage 2",
						pos = Vector(700, -900, -2747),
						stand = Vector(560, -720, -2746),
						transferZ = 400,
						time = 15,
						drift = Vector(500, -300, 0)
					}
				}
			},
			Craters = {
				{
					center = Vector(0, 0, 6400),
					radius = 890,
					layerZ = 5000,
					cloudRadius = 900,
					catchZ = 4980,
					bottomZ = 2000,
					exit = Vector(-420, -1420, -7889),
					label = "Étage 1"
				},
				{
					center = Vector(0, 0, -7892),
					radius = 830,
					layerZ = -8492,
					cloudRadius = 740,
					catchZ = -8470,
					bottomZ = -8850,
					exit = Vector(420, -620, -2746),
					label = "Étage 2"
				}
			}
		}
	}
}

