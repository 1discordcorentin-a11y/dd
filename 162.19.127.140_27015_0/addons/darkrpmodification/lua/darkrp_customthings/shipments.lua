-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/shipments.lua























































local PRIX_ARMURIER = 2
local REMISE_ARMES = 0.8

local FUSILS = { ["Fusils d'assaut"] = 1.5, ["Fusils de précision"] = 1.5 }






local function arme(nom, entite, modele, prix, categorie)
	prix = math.Round(prix * PRIX_ARMURIER * REMISE_ARMES * (FUSILS[categorie] or 1) / 1000) * 1000
	DarkRP.createShipment(nom, {
		model = modele,
		entity = entite,
		price = prix,
		amount = 1,

		separate = true,
		pricesep = prix,
		noship = true,
		allowed = { TEAM_GUN },


		customCheck = function(ply) return ply:Team() == TEAM_GUN end,
		CustomCheckFailMsg = "Seul le Vendeur d'armes achète des armes.",
		canSee = function(ply) return ply:Team() == TEAM_GUN end,
		category = categorie,
	})
end



arme("Beretta",      "arc9_go_elite_single", "models/weapons/w_pist_elite.mdl",       25000,  "Pistolets")
arme("Glock-18",     "arc9_go_glock",        "models/weapons/w_pist_usp.mdl",         30000,  "Pistolets")
arme("USP-S",        "arc9_go_usp",          "models/weapons/w_pist_usp.mdl",         32000,  "Pistolets")


arme("Desert Eagle", "arc9_go_deagle",       "models/weapons/w_pist_deagle.mdl",      60000, "Pistolets")

arme("Sawed-Off",    "arc9_go_sawedoff",     "models/weapons/w_shot_m3super90.mdl",   50000, "Fusils à pompe")
arme("Nova",         "arc9_go_nova",         "models/weapons/w_shot_m3super90.mdl",   60000, "Fusils à pompe")
arme("XM1014",       "arc9_go_xm1014",       "models/weapons/w_shot_m3super90.mdl",   80000, "Fusils à pompe")

arme("MAC-10",       "arc9_go_mac10",        "models/weapons/w_smg_mac10.mdl",        55000, "Mitraillettes")
arme("MP9",          "arc9_go_mp9",          "models/weapons/w_smg_tmp.mdl",          65000, "Mitraillettes")
arme("MP7",          "arc9_go_mp7",          "models/weapons/w_smg_tmp.mdl",          75000, "Mitraillettes")

arme("FAMAS",        "arc9_go_famas",        "models/weapons/w_rif_famas.mdl",        90000, "Fusils d'assaut")
arme("AK-47",        "arc9_go_ak47",         "models/weapons/w_rif_ak47.mdl",         100000, "Fusils d'assaut")
arme("M4A1-S",       "arc9_go_m4a1",         "models/weapons/w_rif_m4a1.mdl",         110000, "Fusils d'assaut")


arme("M4A4",         "arc9_go_m4a4",         "models/weapons/w_rif_m4a1.mdl",         110000, "Fusils d'assaut")

arme("Scout",        "arc9_go_scout",        "models/weapons/w_snip_scout.mdl",       140000, "Fusils de précision")
arme("AWP",          "arc9_go_awp",          "models/weapons/w_snip_awp.mdl",         200000, "Fusils de précision")











local function armurier(ply) return ply:Team() == TEAM_GUN end
local function outil(nom, entite, modele, prix)
	prix = prix * PRIX_ARMURIER
	DarkRP.createShipment(nom, {
		model = modele,
		entity = entite,
		price = prix,
		amount = 1,
		separate = true,
		pricesep = prix,
		noship = true,
		allowed = { TEAM_GUN },
		customCheck = armurier,
		CustomCheckFailMsg = "Seul le Vendeur d'armes achète ça.",
		canSee = armurier,
		category = "Braquage",
	})
end

outil("Marteau de braqueur",   "jewelry_robbery_hammer",    "models/sterling/ajr_hammer_w.mdl", 5000)
outil("Téléphone du receleur", "advancedrobbery_cellphone", "models/sterling/ajr_phone_w.mdl",  2000)
outil("Crochet",               "dsr_lockpick",              "models/weapons/w_crowbar.mdl",     8000)
outil("Keypad Cracker",        "keypad_cracker",            "models/weapons/w_c4.mdl",          12000)












local function serflex(ply) return ply:Team() == TEAM_GUN or (KvnSerflex and KvnSerflex.PeutLier(ply)) == true end
DarkRP.createShipment("Serflex", {
	model = "models/kaven/serflex/serflex_sol.mdl",
	entity = "kvn_serflex",
	price = 8000 * PRIX_ARMURIER,
	amount = 1,
	separate = true,
	pricesep = 8000 * PRIX_ARMURIER,
	noship = true,
	allowed = { TEAM_GUN },
	customCheck = serflex,
	CustomCheckFailMsg = "Réservé aux métiers illégaux.",
	canSee = serflex,
	category = "Braquage",
})






local function hackerSansPC(ply) return ply:Team() == TEAM_HACKER and not ply:HasWeapon("kvn_hacker_pc") end
DarkRP.createShipment("PC portable", {
	model = "models/props_lab/clipboard.mdl",
	entity = "kvn_hacker_pc",
	price = 25000,
	amount = 1,
	separate = true,
	pricesep = 25000,
	noship = true,
	allowed = { TEAM_HACKER },
	customCheck = hackerSansPC,
	CustomCheckFailMsg = "Ton PC est déjà dans ton sac.",
	canSee = function(ply) return ply:Team() == TEAM_HACKER end,
	category = "Braquage",
})

