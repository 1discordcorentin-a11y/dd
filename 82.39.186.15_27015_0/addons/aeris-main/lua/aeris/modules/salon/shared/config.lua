-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/salon/shared/config.lua
local HAIRDRESSER = "ent_aeris_npc_hairdresser"
local TATTOOIST = "ent_aeris_npc_tattoo"

local HAIR_WORK = {forward = -16, side = 5}

Aeris.Salon.STATE = {IDLE = 0, WALK = 1, WORK = 2, WORK_SEATED = 3}
Aeris.Salon.STOOL_SEQUENCE = "za_sit1"

Aeris.Salon.Config = {
	WalkSpeed = 85,
	TurnSpeed = 360,
	StartDelay = 1.4,
	WaitDistance = 190,
	LostDistance = 700,
	SeatReach = 110,
	WaitTime = 20,
	ReturnMargin = 6,
	RequestDistance = 200,

	SearchRadius = 750,
	AnySeatRadius = 350,
	MaxTries = 3,
	RetryDelay = 300,

	Services = {
		[HAIRDRESSER] = {
			module = "Hairdresser",
			gesture = "hair",
			follow = "Suivez-moi jusqu'au fauteuil !",
			camera = Vector(68, 10, 18)
		},
		[TATTOOIST] = {
			module = "Tattoo",
			gesture = "ink",
			follow = "Suis-moi, on va s'installer !",
			camera = Vector(34, 70, 22)
		}
	},

	Furniture = {
		["models/aeris/ville/coiffeur_meubles.mdl"] = {
			class = HAIRDRESSER,
			yaw = -90,
			depth = 23,
			seats = {
				Vector(-255, -295, 25),
				Vector(-165, -295, 25),
				Vector(-75, -295, 25),
				Vector(15, -295, 25),
				Vector(105, -295, 25),
				Vector(195, -295, 25)
			},
			work = HAIR_WORK
		},
		["models/aeris/boutique/boutique_meubles_coiffeur.mdl"] = {
			class = HAIRDRESSER,
			yaw = 90,
			depth = 23,
			seats = {
				Vector(-292, 119, 31),
				Vector(-212, 119, 31)
			},
			work = HAIR_WORK
		},
		["models/aeris/ville/tatoueur_meubles.mdl"] = {
			class = TATTOOIST,
			yaw = 90,
			depth = 33,
			pose = 5,
			seats = {
				Vector(-170, -263, 28),
				Vector(90, -263, 28)
			},
			work = {forward = 7, side = -46, stool = 23}
		}
	}
}

