-- oink.industries
-- lua source: addons/kvn_combat/lua/kvn_combat/sh_ring.lua








KvnCombat = KvnCombat or {}

local RINGS = {
	rp_rockford_glife_new_v1b = {
		centre = Vector(-8447, 3868, -440),

		plateau = { Vector(-8543, 3772, -441), Vector(-8351, 3964, -296) },

		interieur = { Vector(-8535, 3780, -440), Vector(-8359, 3956, -296) },
		coins = {
			rouge = { pos = Vector(-8511, 3804, -440), lacet = 45 },
			bleu = { pos = Vector(-8383, 3932, -440), lacet = 225 },
		},

		murs = {
			{ Vector(-8543, 3772, -440), Vector(-8535, 3964, -296) },
			{ Vector(-8359, 3772, -440), Vector(-8351, 3964, -296) },
			{ Vector(-8535, 3772, -440), Vector(-8359, 3780, -296) },
			{ Vector(-8535, 3956, -440), Vector(-8359, 3964, -296) },
		},

		sorties = {
			Vector(-8300, 3800, -472), Vector(-8300, 3840, -472), Vector(-8300, 3880, -472), Vector(-8260, 3800, -472),
			Vector(-8260, 3840, -472), Vector(-8260, 3880, -472), Vector(-8447, 3720, -472), Vector(-8490, 3720, -472),
			Vector(-8404, 3720, -472), Vector(-8447, 3676, -472), Vector(-8300, 3720, -472), Vector(-8260, 3720, -472),
		},
		salle = { Vector(-8693, 3582, -480), Vector(-8217, 4114, -290) },

		apparition = { centre = Vector(-8284, 3760, -472), dx = 36, dy = 150, lacet = 150 },
		pvs = Vector(-8447, 3868, -380),

		camera = { Vector(-8680, 3596, -392), Vector(-8230, 4100, -318) },


		panneaux = {

			{ pos = Vector(-8219.5, 3880, -325), ang = Angle(0, 270, 90), l = 160, h = 72 },

			{ pos = Vector(-8220, 3584.5, -325), ang = Angle(0, 180, 90), l = 160, h = 72 },
		},
		gps = "fightclub",
	},
}

RINGS.rp_rockford_kaven = RINGS.rp_rockford_glife_new_v1b

function KvnCombat.Ring()
	return RINGS[string.lower(game.GetMap())]
end


function KvnCombat.DansBoite(pos, boite)
	return boite ~= nil and pos:WithinAABox(boite[1], boite[2])
end

