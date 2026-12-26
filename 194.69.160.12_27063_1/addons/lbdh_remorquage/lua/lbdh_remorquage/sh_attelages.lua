-- oink.industries
-- lua source: addons/lbdh_remorquage/lua/lbdh_remorquage/sh_attelages.lua
-- LBDH Remorquage : attelages d'époque (qui tire quoi) et crochets des véhicules Panpito.      [SHARED]
-- GÉNÉRÉ par Desktop/Claude code/remorquage/attelages_epoque.py (page REMORQUAGE-EPOQUE.html) : modifier le script.
-- Crochets Panpito = os « link2 » du modèle d'origine (même repère que le modèle GMod, vérifié sur les phares).

LBDH_Remorquage = LBDH_Remorquage or {}
local R = LBDH_Remorquage

-- familles de tracteurs : nom affiché, capacité de traction (kg), noms simfphys (GetSpawn_List)
R.Familles = {
	kettenkrad = { nom = "Kettenkrad (Sd.Kfz. 2)", capacite = 550, "panpito_kettenkrad" },
	kubel = { nom = "Kübelwagen", capacite = 450, "codww2kubel", "codww2kubel2", "lbdh_kubel82_mg34", "codww2fiat_orpo" },
	krupp = { nom = "Krupp Protze (Kfz. 70)", capacite = 1000, "panpito_kfz70" },
	sdkfz250 = { nom = "Sd.Kfz. 250/1", capacite = 1000, "panpito_sdkfz250a_1" },
	sdkfz10 = { nom = "Sd.Kfz. 10 (1 t)", capacite = 1500, "panpito_sdkfz10", "codww2sdkfz10" },
	sdkfz251 = { nom = "Sd.Kfz. 251 de transport", capacite = 2000, "panpito_sdkfz251b", "panpito_sdkfz251c", "panpito_sdkfz251d_1", "sdkfz", "sdkfz2", "ps_sdkfz_251_armed" },
	blitz = { nom = "Opel Blitz", capacite = 2500, "panpito_blitz3_6", "panpito_blitz3_6_art_ammo", "sim_fphy_codww2opel", "codww2peugeottruck" },
	maultier = { nom = "Opel Maultier", capacite = 2500, "panpito_opel_maultier" },
	sdkfz6 = { nom = "Sd.Kfz. 6 (5 t)", capacite = 5000, "panpito_sdkfz6_cargo" },
	sdkfz7 = { nom = "Sd.Kfz. 7 (8 t)", capacite = 8000, "panpito_sdkfz7" },
	jeep = { nom = "Jeep Willys MB", capacite = 1000, "panpito_willys_mb", "panpito_willys_mb_30cal", "panpito_willys_mb_50cal", "sim_fphys_jeep_uscod", "lbdh_willys_cod_m1919" },
	dodge = { nom = "Dodge WC ¾ t", capacite = 1300, "panpito_wc51", "panpito_wc52_50cal", "lbdh_dodge_wc51" },
	scoutcar = { nom = "M3A1 Scout Car", capacite = 1500, "panpito_m3a1_scout", "panpito_m3a1_commander", "panpito_m3a1_transport" },
	cckw = { nom = "GMC CCKW 2½ t", capacite = 3000, "panpito_cckw", "panpito_cckw_art_ammo", "panpito_cckw_redball", "simfphys_cbww2_cckw6x6" },
	m2ht = { nom = "Half-track M2", capacite = 3000, "panpito_m2_halftrack" },
	m3ht = { nom = "Half-track M3 / M3A1", capacite = 3000, "panpito_m3_halftrack", "panpito_m3a1_halftrack" },
	m5hst = { nom = "Tracteur M5 (13 t)", capacite = 14000, "panpito_m5_hst" },
}

-- pièce -> familles qui la tiraient pendant la guerre (faute de mieux dans le pack : leur remplaçant).
-- Une pièce absente de la table garde la règle du 09/10 : tout tracteur.
R.PiecesTracteurs = {
	gred_emp_panpito_pak36_37 = { "kettenkrad", "krupp", "sdkfz10", "sdkfz251" }, -- 3,7 cm PaK 36, 432 kg
	gred_emp_panpito_pak38_50 = { "sdkfz10", "sdkfz251", "blitz" }, -- 5 cm PaK 38, 830 kg
	gred_emp_panpito_pak40_75 = { "blitz", "maultier", "sdkfz251", "sdkfz6", "sdkfz10" }, -- 7,5 cm PaK 40, 1,43 t
	gred_emp_panpito_pak9738_75 = { "blitz", "sdkfz10", "sdkfz251" }, -- 7,5 cm PaK 97/38, 1,19 t
	gred_emp_panpito_pak43_88 = { "sdkfz7", "sdkfz6" }, -- 8,8 cm PaK 43/41, 4,38 t
	gred_emp_panpito_lefh18_105 = { "sdkfz6", "blitz", "maultier" }, -- 10,5 cm leFH 18, 1,99 t
	gred_emp_panpito_lefh18_40_105 = { "sdkfz6", "blitz", "maultier" }, -- 10,5 cm leFH 18/40, 1,96 t
	gred_emp_panpito_sk18_105 = { "sdkfz7" }, -- 10 cm sK 18, 5,64 t
	gred_emp_panpito_sfh18_150 = { "sdkfz7" }, -- 15 cm sFH 18, 5,50 t
	gred_emp_panpito_sig33_150 = { "sdkfz6", "blitz" }, -- 15 cm sIG 33, 1,69 t
	gred_emp_panpito_nbw41_150 = { "blitz", "maultier", "sdkfz10" }, -- 15 cm Nebelwerfer 41, 540 kg
	gred_emp_panpito_nbw42_210 = { "blitz", "maultier", "sdkfz10" }, -- 21 cm Nebelwerfer 42, 550 kg
	gred_emp_panpito_nbw42_300 = { "blitz", "maultier" }, -- 30 cm Nebelwerfer 42, 1,10 t
	gred_emp_panpito_m3_37 = { "jeep", "dodge", "m2ht" }, -- 37 mm Gun M3, 414 kg
	gred_emp_panpito_m1_57 = { "m2ht", "m3ht" }, -- 57 mm Gun M1, 1,23 t
	gred_emp_panpito_m5_m1_76 = { "m3ht", "m5hst" }, -- 3-inch Gun M5 (affût M1), 2,21 t
	gred_emp_panpito_m5_m6_76 = { "m3ht", "m5hst" }, -- 3-inch Gun M5 (affût M6), 2,21 t
	gred_emp_panpito_m3a3_75 = { "jeep", "dodge", "cckw" }, -- 75 mm Howitzer M3A3, 1,01 t
	gred_emp_panpito_m3_105 = { "dodge", "cckw" }, -- 105 mm Howitzer M3, 1,13 t
	gred_emp_panpito_m1897_75 = { "cckw", "m2ht" }, -- 75 mm M1897A4, 1,50 t
	gred_emp_panpito_m2a1_105 = { "cckw", "m2ht", "m5hst" }, -- 105 mm Howitzer M2A1, 2,26 t
	gred_emp_panpito_m1_114 = { "m5hst" }, -- 4,5-inch Gun M1, 5,60 t
	gred_emp_panpito_m1_155 = { "m5hst" }, -- 155 mm Howitzer M1, 5,60 t
	gred_emp_lbdh_long_tom_155 = { "m5hst" }, -- 155 mm Gun M1A1 « Long Tom », 13,90 t
	gred_emp_panpito_gpf_us_155 = { "m5hst" }, -- 155 mm Gun M1918 GPF, 11,00 t
}

-- masse réelle (kg) : un tracteur hors liste la tire si sa capacité la couvre (même gabarit)
R.MassesPieces = {
	gred_emp_panpito_pak36_37 = 432,
	gred_emp_panpito_pak38_50 = 830,
	gred_emp_panpito_pak40_75 = 1425,
	gred_emp_panpito_pak9738_75 = 1190,
	gred_emp_panpito_pak43_88 = 4380,
	gred_emp_panpito_lefh18_105 = 1985,
	gred_emp_panpito_lefh18_40_105 = 1955,
	gred_emp_panpito_sk18_105 = 5642,
	gred_emp_panpito_sfh18_150 = 5500,
	gred_emp_panpito_sig33_150 = 1688,
	gred_emp_panpito_nbw41_150 = 540,
	gred_emp_panpito_nbw42_210 = 550,
	gred_emp_panpito_nbw42_300 = 1100,
	gred_emp_panpito_m3_37 = 414,
	gred_emp_panpito_m1_57 = 1230,
	gred_emp_panpito_m5_m1_76 = 2210,
	gred_emp_panpito_m5_m6_76 = 2210,
	gred_emp_panpito_m3a3_75 = 1009,
	gred_emp_panpito_m3_105 = 1130,
	gred_emp_panpito_m1897_75 = 1500,
	gred_emp_panpito_m2a1_105 = 2260,
	gred_emp_panpito_m1_114 = 5600,
	gred_emp_panpito_m1_155 = 5600,
	gred_emp_lbdh_long_tom_155 = 13900,
	gred_emp_panpito_gpf_us_155 = 11000,
}

-- pièces de plus de 1,5 t : vitesse attelée plus basse
R.PiecesLourdes = {
	gred_emp_panpito_pak43_88 = true,
	gred_emp_panpito_lefh18_105 = true,
	gred_emp_panpito_lefh18_40_105 = true,
	gred_emp_panpito_sk18_105 = true,
	gred_emp_panpito_sfh18_150 = true,
	gred_emp_panpito_sig33_150 = true,
	gred_emp_panpito_m5_m1_76 = true,
	gred_emp_panpito_m5_m6_76 = true,
	gred_emp_panpito_m2a1_105 = true,
	gred_emp_panpito_m1_114 = true,
	gred_emp_panpito_m1_155 = true,
	gred_emp_lbdh_long_tom_155 = true,
	gred_emp_panpito_gpf_us_155 = true,
}

-- crochet de chaque véhicule Panpito des familles (repère local du véhicule)
R.CrochetsPanpito = {
	panpito_kettenkrad = Vector(-72.7, -0.0, 20.9),
	panpito_kfz70 = Vector(-111.6, -0.0, 23.7),
	panpito_sdkfz250a_1 = Vector(-106.7, 0.1, 26.2),
	panpito_sdkfz10 = Vector(-90.3, -0.0, 27.2),
	panpito_sdkfz251b = Vector(-116.6, 0.0, 28.8),
	panpito_sdkfz251c = Vector(-108.2, -0.0, 25.7),
	panpito_sdkfz251d_1 = Vector(-111.1, -0.0, 25.7),
	panpito_blitz3_6 = Vector(-110.5, -0.6, 31.6),
	panpito_blitz3_6_art_ammo = Vector(-110.5, -1.0, 31.6),
	panpito_opel_maultier = Vector(-106.2, 0.1, 34.0),
	panpito_sdkfz6_cargo = Vector(-148.6, 0.1, 28.8),
	panpito_sdkfz7 = Vector(-147.3, 0.1, 29.4),
	panpito_willys_mb = Vector(-66.6, 0.1, 24.4),
	panpito_willys_mb_30cal = Vector(-66.6, 0.1, 24.4),
	panpito_willys_mb_50cal = Vector(-66.6, 0.1, 24.4),
	panpito_wc51 = Vector(-95.0, 0.1, 23.7),
	panpito_wc52_50cal = Vector(-95.0, 0.1, 23.7),
	panpito_m3a1_scout = Vector(-119.3, -0.0, 30.7),
	panpito_m3a1_commander = Vector(-119.3, -0.0, 30.7),
	panpito_m3a1_transport = Vector(-119.3, -0.0, 30.7),
	panpito_cckw = Vector(-135.5, 0.0, 32.4),
	panpito_cckw_art_ammo = Vector(-135.5, 0.0, 32.4),
	panpito_cckw_redball = Vector(-135.5, 0.0, 32.4),
	panpito_m2_halftrack = Vector(-117.1, -0.0, 31.2),
	panpito_m3_halftrack = Vector(-117.1, -0.0, 31.2),
	panpito_m3a1_halftrack = Vector(-117.1, -0.0, 31.2),
	panpito_m5_hst = Vector(-109.6, -0.1, 33.1),
}

R.FamilleDe = {}
for cle, f in pairs(R.Familles) do
	for _, nom in ipairs(f) do R.FamilleDe[nom] = cle end
end

local function Tonnes(kg)
	return kg >= 1000 and (string.gsub(string.format("%.2f t", kg / 1000), "%.", ",")) or (kg .. " kg")
end

-- Le tracteur (nom simfphys) peut-il tirer cette pièce ? -> ok, texte des tracteurs possibles.
-- Oui pour ses tracteurs d'époque, et pour tout tracteur assez fort pour sa masse (même gabarit, tout camp).
function R.Compatible(classePiece, nomTracteur)
	local familles = R.PiecesTracteurs[classePiece]
	if not familles then return true end

	local famille = R.FamilleDe[nomTracteur or ""]
	local masse = R.MassesPieces[classePiece]
	local ok = famille ~= nil and masse ~= nil and R.Familles[famille].capacite >= masse

	local noms = {}
	for _, f in ipairs(familles) do
		if famille == f then ok = true end
		noms[#noms + 1] = R.Familles[f] and R.Familles[f].nom or f
	end

	local texte = table.concat(noms, ", ")
	if masse then texte = texte .. " (ou un véhicule capable de tirer " .. Tonnes(masse) .. ")" end

	return ok, texte
end

