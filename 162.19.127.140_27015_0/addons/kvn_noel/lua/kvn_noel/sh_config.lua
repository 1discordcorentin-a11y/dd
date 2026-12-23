-- oink.industries
-- lua source: addons/kvn_noel/lua/kvn_noel/sh_config.lua


KVN_NOEL = KVN_NOEL or {}
local N = KVN_NOEL

N.Carte = "rp_rockford_kaven"
N.CielCarte = "kaven_jour"
N.Ciel = "kaven/noel/ciel/hiver"
N.Normale = "kaven/noel/neige_n"





N.Neige = {
	neige_toit  = { tex = "kaven/noel/neige_toit",    n = "kaven/noel/neige_n", repet = 512 },
	neige_sol   = { tex = "kaven/noel/neige_sol",     n = "kaven/noel/neige_n", repet = 512 },
	neige_herbe = { tex = "kaven/noel/neige_herbe",   n = "kaven/noel/neige_n", repet = 512 },
	neige_terre = { tex = "kaven/noel/neige_terre",   n = "kaven/noel/neige_n", repet = 512 },
	bord        = { tex = "kaven/noel/neige_sale",    n = "kaven/noel/neige_n", repet = 512 },
	falaise     = { tex = "kaven/noel/neige_falaise", n = "kaven/noel/neige_falaise_n", repet = 512 },
}


N.NeigeMatieres = { ["blend_conf_cliffgrass"] = "falaise" }




N.Brouillard = { r = 206, g = 220, b = 236, debut = 600, fin = 21000, densite = 0.5 }





N.Etalonnage = {
	["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0.003, ["$pp_colour_addb"] = 0.016,
	["$pp_colour_brightness"] = -0.006, ["$pp_colour_contrast"] = 1.04, ["$pp_colour_colour"] = 1.06,
	["$pp_colour_mulr"] = 0, ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}



N.CV = CreateConVar("kvn_noel", "0", FCVAR_REPLICATED, "Noël : 1 = neige, ciel et brume d'hiver ; 0 = la ville normale", 0, 1)


function N.CarteOk()
	local m = string.lower(game.GetMap())
	return m == N.Carte or string.sub(m, 1, 9) == "kvn_essai"
end

