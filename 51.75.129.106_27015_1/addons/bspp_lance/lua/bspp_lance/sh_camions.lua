-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/sh_camions.lua
local ARRIERE = Angle(0, 180, 0)

BsppLance.PointsParDefaut = {
	["models/bspp_bea/bea.mdl"] = {
		nom = "BEA",
		sorties = {
			{pos = Vector(-204.3, -21.4, -19.5), ang = ARRIERE, embout = true, cote = "Arrière G"},
			{pos = Vector(-204.3, -32.4, -19.5), ang = ARRIERE, embout = true, cote = "Arrière D"},
		},
		aspiration = {pos = Vector(-204.3, 28.8, -20), ang = ARRIERE, embout = true},
		panneau = {pos = Vector(-204.3, 0, -14), ang = ARRIERE, echelle = 0.034, boitier = true},
	},
}

BsppLance.PointsParNom = {}

