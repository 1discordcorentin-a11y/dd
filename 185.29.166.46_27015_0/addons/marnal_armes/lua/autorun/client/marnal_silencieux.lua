-- oink.industries
-- lua source: addons/marnal_armes/lua/autorun/client/marnal_silencieux.lua
-- Taille des silencieux, ramenée à celle des vrais modèles : environ 4 cm de large et 16 à 20 cm de long sur un fusil,
-- 3,5 cm sur un pistolet, 5 cm en gros calibre. Mesures faites sur les modèles 3D, à l'échelle de chaque arme.
-- Affichage seulement : ni la visée, ni le recul, ni les dégâts ne changent.
--
-- Une pièce en bonemerge = true ignore son champ size : elle prend l'échelle de l'os qui la porte.
--   main, monde               : échelle de cet os, A_Suppressor en vue du joueur, ATTACH_Muzzle vu par les autres
--   pieces_main, pieces_monde : champ size des pièces en bonemerge = false
-- L'os est au bout du canon : le silencieux rétrécit autour de ce point et reste en place.
--   recul                     : déplacement de A_Suppressor, pour le SV-98 dont l'os flotte 2 cm devant la bouche
-- Les valeurs sont absolues : les poser deux fois ne change rien.
local TAILLES = {
	tfa_akm_advnd = {main = 0.702, monde = 0.674, pieces_main = {suppressor_osprey = 1.15}},
	tfa_custom_aug = {main = 0.538},
	tfa_ins2_ak103 = {main = 0.681, monde = 0.654, pieces_main = {suppressor_osprey = 1.116}},
	tfa_ins2_ak12 = {pieces_monde = {suppressor = 0.86}},
	tfa_ins2_akalfa = {monde = 0.596, pieces_main = {suppressor = 0.375}},
	tfa_ins2_akz = {main = 0.529, monde = 0.61},
	tfa_ins2_barrett_m98_bravo = {pieces_main = {suppressor_osprey = 0.893}},
	tfa_ins2_cz805 = {main = 0.584, monde = 0.604},
	tfa_ins2_ddm4v5 = {monde = 0.651},
	tfa_ins2_hk416d = {main = 0.747, monde = 0.762},
	tfa_ins2_hk_mg36 = {main = 0.642, monde = 0.573, pieces_main = {suppressor_osprey = 0.755}},
	tfa_ins2_m9 = {monde = 0.923},
	tfa_ins2_mk12 = {main = 0.568},
	tfa_ins2_moe_akm = {main = 0.522, monde = 0.632},
	tfa_ins2_mosin_nagant = {main = 0.613, monde = 0.577},
	tfa_ins2_norinco_qbz97 = {monde = 0.603, pieces_main = {suppressor_osprey = 0.849}},
	tfa_ins2_remington_m870 = {main = 0.61},
	tfa_ins2_rpk_74m = {main = 0.51, monde = 0.636, pieces_main = {suppressor_osprey = 1.143}},
	tfa_ins2_sks = {main = 0.599, monde = 0.563},
	tfa_ins2_sv98 = {main = 0.563, recul = Vector(0.087, 1.15, 0.117)},
	tfa_ins2_ump45 = {main = 0.688, monde = 0.704},
	tfa_ins2_warface_cheytac_m200 = {pieces_main = {suppressor_osprey = 0.954}},
	tfa_ins2_warface_orsis_t5000 = {pieces_main = {suppressor_osprey = 1.011}},
	tfa_ins2_wpn_akms = {main = 0.434},
	tfa_inss2_hk_mp5a5 = {main = 0.916, monde = 0.604, pieces_main = {suppressor_aac = Vector(1.038, 0.94, 1.038), suppressor_osprey = 0.842}},
	tfa_inss_g36k = {main = 0.692, monde = 0.599},
	tfa_inss_wpn_m110sass = {pieces_main = {suppressor_osprey = 0.847, suppressor = 0.518, suppressor_aac = 1.086}},
	tfa_tom_fn_maximi_mk1 = {main = 0.61, monde = 0.875},
	tfa_tom_fn_minimi_mk1 = {monde = 0.9, pieces_main = {suppressor = 0.653}},
	tfa_tom_fn_minimi_mk3 = {monde = 0.909, pieces_main = {suppressor = 0.66}},
	tfa_tom_fn_scarh_pr = {monde = 0.674, pieces_main = {suppressor = 0.773}},
	tfa_tom_giat_famas_f1 = {main = 0.629, monde = 0.617},
	tfa_tom_giat_famas_felin = {main = 0.624, monde = 0.617},
	tfa_tom_giat_famas_inf = {main = 0.624, monde = 0.617},
	tfa_tom_giat_famas_valorise = {main = 0.624, monde = 0.617},
	tfa_tom_giat_frf2 = {main = 0.791, monde = 0.582},
	tfa_tom_giat_pamas_g1 = {main = 0.924, pieces_main = {suppressor_osprey = 0.916}},
	tfa_tom_glock17_gen5 = {pieces_main = {suppressor = 0.918, suppressor_osprey = 0.91}},
	tfa_tom_hk416_fc = {monde = 0.628, pieces_main = {suppressor = 0.72}},
	tfa_tom_hk416_fs = {monde = 0.625, pieces_main = {suppressor = 0.716}},
	tfa_tom_hk417_dmr = {monde = 0.583, pieces_main = {suppressor = 0.648}},
}

-- Ces canons remplacent l'échelle de A_Suppressor par la leur : ils reprennent celle de l'arme qui les porte.
local CANONS = {
	remington_870_barrel_short = "tfa_ins2_remington_m870",
	remington_870_barrel_long = "tfa_ins2_remington_m870",
	rpk74m_assault_barrel = "tfa_ins2_rpk_74m",
}

local function vecteur(v)
	return isvector(v) and Vector(v) or Vector(v, v, v)
end

local function regle_os(swep, champ, os, echelle, recul)
	if not echelle then return end

	local reglages = swep[champ] or {}
	swep[champ] = reglages

	local reglage = reglages[os] or {pos = Vector(), angle = Angle()}
	reglages[os] = reglage
	reglage.scale = vecteur(echelle)

	if recul then reglage.pos = Vector(recul) end
end

local function regle_pieces(pieces, tailles)
	if not pieces or not tailles then return end

	for nom, taille in pairs(tailles) do
		if pieces[nom] then pieces[nom].size = vecteur(taille) end
	end
end

local function applique(swep, classe)
	local t = TAILLES[classe]
	if not t then return end

	regle_os(swep, "ViewModelBoneMods", "A_Suppressor", t.main, t.recul)
	regle_os(swep, "WorldModelBoneMods", "ATTACH_Muzzle", t.monde)
	regle_pieces(swep.ViewModelElements or swep.VElements, t.pieces_main)
	regle_pieces(swep.WorldModelElements or swep.WElements, t.pieces_monde)
end

local function applique_canons()
	for id, classe in pairs(CANONS) do
		local canon = TFA and TFA.Attachments and TFA.Attachments.Atts[id]
		if canon and canon.WeaponTable then regle_os(canon.WeaponTable, "ViewModelBoneMods", "A_Suppressor", TAILLES[classe].main) end
	end
end

hook.Add("PreRegisterSWEP", "MarnalSilencieux", applique)
hook.Add("TFAAttachmentsLoaded", "MarnalSilencieux", applique_canons)

-- Les accessoires TFA peuvent être chargés avant ce fichier, et un autre addon qui rend une valeur dans PreRegisterSWEP
-- empêcherait ce réglage de passer : tout est reposé une fois le jeu prêt.
hook.Add("InitPostEntity", "MarnalSilencieux", function()
	for classe in pairs(TAILLES) do
		local swep = weapons.GetStored(classe)
		if swep then applique(swep, classe) end
	end

	applique_canons()
end)

