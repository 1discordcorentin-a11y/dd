-- oink.industries
-- lua source: addons/kvn_entreprises/lua/kvn_entreprises/sh_config_tenues.lua































KvnEntreprises = KvnEntreprises or {}
local E = KvnEntreprises
E.Config = E.Config or {}
local C = E.Config

local MAT = "kaven/entreprises/tenues/"
local HL2_OUVRIER = "models/player/group03/male_07.mdl"
local HL2_COSTUME = "models/player/breen.mdl"


local function es(chemin) return "models/player/suits/" .. chemin .. ".mdl" end
local function srh(chemin) return "models/sentry/suanro/" .. chemin .. "pm.mdl" end
local function w2(chemin) return "models/worker2/" .. chemin .. ".mdl" end


local ES = {
	[0] = { "Noir", "#1d1f22" }, [1] = { "Taupe", "#6b6258" }, [2] = { "Bleu marine", "#27324a" },
	[3] = { "Crème, chemise noire", "#d6d2c4" }, [4] = { "Gris", "#5d6064" }, [5] = { "Vert sapin", "#26362b" },
	[6] = { "Brun", "#4a3222" }, [7] = { "Bordeaux", "#6e1a1f" }, [8] = { "Bleu ciel", "#8394a6" },
	[9] = { "Bleu roi rayé", "#2a4fb0" }, [10] = { "Gris rayé", "#4c4f55" }, [11] = { "Anthracite, chemise noire", "#3a3b3d" },
	[12] = { "Veste noire, pantalon beige", "#b9a98a" }, [13] = { "Veste grise, pantalon noir", "#77787a" },
}

local SRH_GILET = {
	[0] = { "Noir", "#1c1d20" }, [1] = { "Brun", "#3d2b20" }, [2] = { "Bleu marine", "#1f2a40" }, [3] = { "Crème", "#d8d4c6" },
	[4] = { "Gris", "#6a6c70" }, [5] = { "Vert sapin", "#24342a" }, [6] = { "Bleu ciel, chemise rouge", "#93a6bf" },
	[7] = { "Anthracite, chemise noire", "#3c3d40" }, [8] = { "Beige", "#a99c86" }, [9] = { "Gris perle", "#9a9ea3" },
	[11] = { "Tout noir", "#121214" }, [12] = { "Noir, chemise bleue", "#1a1c22" }, [13] = { "Noir, chemise rouge", "#2a1214" },
}
local SRH_MANTEAU = {
	[0] = { "Pardessus noir", "#1b1c1f" }, [1] = { "Pardessus brun", "#3b2418" }, [2] = { "Caban bleu marine", "#1c2438" },
	[4] = { "Pardessus noir, costume gris", "#6f7073" }, [6] = { "Caban marine, costume bleu ciel", "#8fa3bd" },
	[8] = { "Pardessus brun, costume beige", "#c2b59b" },
}

local TUX = {
	[0] = { "Nœud gris", "#c9c9c9" }, [1] = { "Ceinture rouge", "#9c1c22" }, [2] = { "Ceinture noire", "#202020" },
	[3] = { "Nœud noir", "#2b2b2b" }, [4] = { "Nœud noir, ceinture rayée", "#5a5a5a" }, [5] = { "Nœud rouge", "#a3262a" },
	[6] = { "Nœud rouge, ceinture rayée", "#7d3a3c" }, [7] = { "Nœud noir, ceinture rouge", "#7a1a1e" },
}

local function skins(tab, liste, extra)
	local out = {}
	for i, s in ipairs(liste) do
		local d = tab[s]
		out[i] = { id = "s" .. s, nom = d[1], teinte = d[2], skin = s }
	end
	for _, v in ipairs(extra or {}) do out[#out + 1] = v end
	return out
end
local function bg(id, nom, teinte, bodygroups, plus)
	local v = { id = id, nom = nom, teinte = teinte, bodygroups = bodygroups }
	for k, x in pairs(plus or {}) do v[k] = x end
	return v
end
local function sm(id, nom, teinte, sousmateriaux) return { id = id, nom = nom, teinte = teinte, sousmateriaux = sousmateriaux } end
local function dore(sousmateriaux) return { id = "or", nom = "Dorée (prestige V)", teinte = "#d4a640", prestige = 5, sousmateriaux = sousmateriaux } end



local CASQUE_W2 = { groupe = 2, valeur = 2, texture = "hat_1_1", blanc = MAT .. "casque_blanc", or_ = MAT .. "casque_or" }
local CASQUE_W2C = { groupe = 1, valeur = 2, texture = "hat_1_1", blanc = MAT .. "casque_blanc_2", or_ = MAT .. "casque_or_2" }

C.TenuesEntreprise = {

	logistique = {
		{ palier = 1, niveau = 1, nom = "Manutentionnaire", desc = "Gilet orange, sweat, gants de manutention",
			modeles = {
				{ modele = w2("dock_worker_01"), bodygroups = "0200001" },
				{ modele = "models/worker/garbage_01.mdl" },
				{ modele = HL2_OUVRIER },
			},
			casque = CASQUE_W2,
			variantes = {
				bg("v1", "Gilet jaune fluo", "#c9d62c", "0100001"),
				bg("v2", "Sweat gris", "#4b4642", "0200101"),
				bg("v3", "Chemise à carreaux rouge", "#8b2128", "0200301"),
				bg("v4", "Jean brut", "#2f3036", "0200011"),
				bg("v5", "Gants noirs", "#2a2522", "0200002"),
			} },
		{ palier = 2, niveau = 10, nom = "Chef d'équipe", desc = "Gilet jaune, chemise de travail, ceinture",
			modeles = {
				{ modele = w2("dock_worker_05"), bodygroups = "0101411" },
				{ modele = "models/worker/garbage_05.mdl" },
				{ modele = "models/player/group03/male_04.mdl" },
			},
			casque = CASQUE_W2,
			variantes = {
				bg("v1", "Gilet orange", "#e2622a", "0201411"),
				bg("v2", "Chemise rouge", "#8b2128", "0101311"),
				bg("v3", "Chemise verte", "#3f4a37", "0101511"),
				bg("v4", "Jean clair", "#8c8a86", "0101401"),
				bg("v5", "Gants noirs", "#2a2522", "0101412"),
			} },
		{ palier = 3, niveau = 20, nom = "Chef de quai", desc = "Casque blanc, gilet orange, ceinture d'outils",
			modeles = {
				{ modele = w2("dock_worker_08"), bodygroups = "0221210" },
				{ modele = "models/worker/garbage_08.mdl" },
				{ modele = "models/player/group03/male_02.mdl" },
			},
			sousmateriaux = { hat_1_1 = MAT .. "casque_blanc" },
			casque = CASQUE_W2,
			variantes = {
				bg("v1", "Gilet jaune fluo", "#c9d62c", "0121210"),
				bg("v2", "Chemise rouge", "#8b2128", "0221310"),
				bg("v3", "Sweat noir", "#1d1c1d", "0221010"),
				bg("v4", "Jean clair", "#8c8a86", "0221200"),
				bg("v5", "Casque jaune", "#e0b31c", "0211210"),
			} },
		{ palier = 4, niveau = 30, nom = "Directeur", desc = "Costume gris, veste ouverte",
			modeles = {
				{ modele = es("group2/male_08_open"), skin = 4 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(ES, { 0, 2, 1, 6, 13 }) },
		{ palier = 5, niveau = 40, nom = "Armateur", desc = "Caban bleu marine, costume, casquette",
			modeles = {
				{ modele = srh("male_09_closed_coat_tie"), skin = 2, bodygroups = "0003" },
				{ modele = es("group1/male_07_open_tie"), skin = 2 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(SRH_MANTEAU, { 0, 1, 4, 6, 8 }, { dore({ suit_sheet3 = MAT .. "or_srh_suit_sheet3", coat_blue = MAT .. "or_srh_coat_blue" }) }) },
	},

	btp = {
		{ palier = 1, niveau = 1, nom = "Manœuvre", desc = "Gilet orange, casque jaune, t-shirt",
			modeles = {
				{ modele = w2("construction_worker_1_01"), bodygroups = "0211001" },
				{ modele = "models/worker/garbage_02.mdl", desc = "Gilet orange à bandes, tenue de travail verte" },
				{ modele = HL2_OUVRIER, desc = "Veste de travail, t-shirt" },
			},
			casque = CASQUE_W2,
			variantes = {
				bg("v1", "Gilet jaune fluo", "#c9d62c", "0111001"),
				bg("v2", "T-shirt bordeaux", "#6b2424", "0211301"),
				bg("v3", "Pantalon sombre", "#322f30", "0211011"),
				bg("v4", "Gants noirs", "#2a2522", "0211002"),
				bg("v5", "Casque ocre", "#a58e41", "0221001"),
			} },
		{ palier = 2, niveau = 10, nom = "Compagnon", desc = "Combinaison orange à bandes, harnais, ceinture d'outils",
			modeles = {
				{ modele = w2("construction_worker_2_05"), bodygroups = "011101" },
				{ modele = "models/worker/garbage_11.mdl" },
				{ modele = "models/player/group03/male_04.mdl" },
			},
			casque = CASQUE_W2C,
			variantes = {
				bg("v1", "Combinaison marine", "#262a38", "011111"),
				bg("v2", "Harnais brun", "#4a2f1c", "012101"),
				bg("v3", "Casque ocre", "#a58e41", "021101"),
				bg("v4", "Sans harnais", "#c25414", "010101"),
				bg("v5", "Gants bruns", "#502d1f", "011102"),
			} },
		{ palier = 3, niveau = 20, nom = "Chef de chantier", desc = "Casque blanc, gilet jaune, chemise sombre",
			modeles = {
				{ modele = w2("construction_worker_1_04"), bodygroups = "0121611" },
				{ modele = "models/worker/garbage_04.mdl" },
				{ modele = "models/player/group03/male_02.mdl" },
			},
			sousmateriaux = { hat_1_1 = MAT .. "casque_blanc" },
			casque = CASQUE_W2,
			variantes = {
				bg("v1", "Gilet orange", "#e2622a", "0221611"),
				bg("v2", "Chemise noire", "#222420", "0121711"),
				bg("v3", "Chemise bordeaux", "#452625", "0121411"),
				bg("v4", "Pantalon gris", "#3b3938", "0121621"),
				bg("v5", "Casque jaune", "#e0b31c", "0111611"),
			} },
		{ palier = 4, niveau = 30, nom = "Conducteur de travaux", desc = "Chemise blanche, gilet jaune, casque blanc",
			modeles = {
				{ modele = w2("construction_worker_1_09"), bodygroups = "0120820" },
				{ modele = "models/worker/garbage_06.mdl" },
				{ modele = "models/player/group03/male_09.mdl" },
			},
			sousmateriaux = { hat_1_1 = MAT .. "casque_blanc" },
			casque = CASQUE_W2,
			variantes = {
				bg("v1", "Gilet orange", "#e2622a", "0220820"),
				bg("v2", "Chemise grise", "#88796a", "0120520"),
				bg("v3", "Pantalon brun", "#442823", "0120800"),
				bg("v4", "Jean", "#5a524b", "0120830"),
				bg("v5", "Pantalon noir", "#322f30", "0120840"),
			} },
		{ palier = 5, niveau = 40, nom = "Patron du BTP", desc = "Costume taupe, cravate, casque blanc",
			modeles = {
				{ modele = es("group1/male_04_open_tie"), skin = 1 },
				{ modele = HL2_COSTUME },
			},
			attaches = { { modele = "models/kaven/entreprises/casque_chantier.mdl", os = "ValveBiped.Bip01_Head1", casque = true } },
			variantes = skins(ES, { 0, 2, 4, 10, 12 }, { dore({ suit_sheet2 = MAT .. "or_es_suit_sheet2" }) }) },
	},

	boite = {
		{ palier = 1, niveau = 1, nom = "Barman", desc = "Chemise blanche, gilet noir, cravate",
			modeles = {
				{ modele = "models/valet/valet_07.mdl", bodygroups = "0100" },
				{ modele = "models/player/tuxmale_07player.mdl", skin = 2, desc = "Smoking crème, nœud papillon, ceinture de smoking noire" },
				{ modele = HL2_COSTUME, desc = "Costume gris" },
			},
			sousmateriaux = { top_2 = MAT .. "valet_gilet_noir" },
			variantes = {
				sm("v1", "Gilet bordeaux", "#5e1a20", { top_2 = MAT .. "valet_gilet_bordeaux" }),
				sm("v2", "Gilet prune", "#4a2342", { top_2 = MAT .. "valet_gilet_prune" }),
				sm("v3", "Gilet bleu marine", "#1f2a44", { top_2 = MAT .. "valet_gilet_marine" }),
				sm("v4", "Gilet vert", "#1f4a33", { top_2 = MAT .. "valet_gilet_vert" }),
				sm("v5", "Gilet rouge", "#83211f", { top_2 = false }),
			} },
		{ palier = 2, niveau = 10, nom = "Gérant", desc = "Chemise noire, veste anthracite",
			modeles = {
				{ modele = es("group3/male_03_open"), skin = 11 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(ES, { 3, 0, 2, 5, 12 }) },
		{ palier = 3, niveau = 20, nom = "Patron en tenue de soirée", desc = "Veste de soirée blanche, nœud papillon noir",
			modeles = {
				{ modele = "models/player/tuxmale_02player.mdl", skin = 3 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(TUX, { 5, 2, 1, 7, 0 }) },
		{ palier = 4, niveau = 30, nom = "Costume premium", desc = "Costume bordeaux, cravate",
			modeles = {
				{ modele = es("group2/male_02_open_tie"), skin = 7 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(ES, { 0, 9, 5, 2, 3 }) },
		{ palier = 5, niveau = 40, nom = "Tenue de légende", desc = "Trois-pièces noir, chemise rouge, chapeau",
			modeles = {
				{ modele = srh("male_07_open_waistcoat"), skin = 13, bodygroups = "0001" },
				{ modele = es("group2/male_02_open_tie"), skin = 0 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(SRH_GILET, { 6, 3, 11, 5, 8 }, { dore({ suit_sheet16 = MAT .. "or_srh_suit_sheet16" }) }) },
	},

	immo = {
		{ palier = 1, niveau = 1, nom = "Agent junior", desc = "Chemise blanche, pantalon de ville",
			modeles = {
				{ modele = es("group1/male_07_shirt"), skin = 0 },
				{ modele = "models/player/group01/male_07.mdl" },
			},
			variantes = skins(ES, { 2, 8, 12, 9, 1 }) },
		{ palier = 2, niveau = 10, nom = "Agent", desc = "Costume clair, cravate",
			modeles = {
				{ modele = es("group1/male_01_open_tie"), skin = 8 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(ES, { 3, 4, 1, 10, 13 }) },
		{ palier = 3, niveau = 20, nom = "Chef d'agence", desc = "Costume bleu marine, veste ouverte",
			modeles = {
				{ modele = es("group1/male_01_open"), skin = 2 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(ES, { 0, 6, 5, 11, 13 }) },
		{ palier = 4, niveau = 30, nom = "Directeur", desc = "Costume gris rayé, cravate",
			modeles = {
				{ modele = es("group3/male_09_open_tie"), skin = 10 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(ES, { 0, 2, 4, 9, 12 }) },
		{ palier = 5, niveau = 40, nom = "Magnat", desc = "Costume trois-pièces bleu marine",
			modeles = {
				{ modele = srh("male_09_open_waistcoat"), skin = 2, bodygroups = "0000" },
				{ modele = es("group3/male_09_open_tie"), skin = 2 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(SRH_GILET, { 0, 1, 4, 8, 9 }, { dore({ suit_sheet3 = MAT .. "or_srh_suit_sheet3" }) }) },
	},

	hotel = {
		{ palier = 1, niveau = 1, nom = "Groom", desc = "Veste rouge à boutons, cravate",
			modeles = {
				{ modele = "models/valet/valet_11.mdl", bodygroups = "0000" },
				{ modele = "models/player/tuxmale_03player.mdl", skin = 5 },
				{ modele = HL2_COSTUME },
			},
			variantes = {
				sm("v1", "Veste bordeaux", "#5e1a20", { top_1 = MAT .. "valet_veste_bordeaux" }),
				sm("v2", "Veste bleu marine", "#1f2a44", { top_1 = MAT .. "valet_veste_marine" }),
				sm("v3", "Veste noire", "#1a1a1a", { top_1 = MAT .. "valet_veste_noire" }),
				sm("v4", "Veste verte", "#1f4a33", { top_1 = MAT .. "valet_veste_verte" }),
				sm("v5", "Veste or", "#b8902e", { top_1 = MAT .. "valet_veste_or" }),
			} },
		{ palier = 2, niveau = 10, nom = "Réceptionniste", desc = "Chemise blanche, gilet bleu marine aux couleurs de l'hôtel",
			modeles = {
				{ modele = "models/valet/valet_10.mdl", bodygroups = "0100" },
				{ modele = "models/player/tuxmale_04player.mdl", skin = 3 },
				{ modele = HL2_COSTUME },
			},
			sousmateriaux = { top_2 = MAT .. "valet_gilet_marine" },
			variantes = {
				sm("v1", "Gilet noir", "#1a1a1a", { top_2 = MAT .. "valet_gilet_noir" }),
				sm("v2", "Gilet bordeaux", "#5e1a20", { top_2 = MAT .. "valet_gilet_bordeaux" }),
				sm("v3", "Gilet gris", "#8a8c90", { top_2 = MAT .. "valet_gilet_gris" }),
				sm("v4", "Gilet vert", "#1f4a33", { top_2 = MAT .. "valet_gilet_vert" }),
				sm("v5", "Gilet rouge", "#83211f", { top_2 = false }),
			} },
		{ palier = 3, niveau = 20, nom = "Maître d'hôtel", desc = "Costume noir fermé, cravate",
			modeles = {
				{ modele = srh("male_01_closed_tie"), skin = 0, bodygroups = "0000" },
				{ modele = "models/player/tuxmale_01player.mdl", skin = 3 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(SRH_GILET, { 2, 4, 7, 11, 13 }) },
		{ palier = 4, niveau = 30, nom = "Directeur", desc = "Costume noir, cravate",
			modeles = {
				{ modele = es("group2/male_06_open_tie"), skin = 0 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(ES, { 2, 4, 5, 7, 13 }) },
		{ palier = 5, niveau = 40, nom = "Propriétaire", desc = "Costume crème, chemise noire",
			modeles = {
				{ modele = es("group3/male_09_open_tie"), skin = 3 },
				{ modele = "models/player/tuxmale_09player.mdl", skin = 3 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(ES, { 8, 1, 4, 0, 12 }, { dore({ suit_sheet4 = MAT .. "or_es_suit_sheet4" }) }) },
	},

	auto = {
		{ palier = 1, niveau = 1, nom = "Bleu de travail", desc = "Chemise de travail bleue, jean",
			modeles = {
				{ modele = w2("mechanic_02"), bodygroups = "000000" },
				{ modele = "models/worker/garbage_10.mdl" },
				{ modele = HL2_OUVRIER },
			},
			variantes = {
				bg("v1", "Chemise à carreaux rouge", "#8b2128", "000100"),
				bg("v2", "Chemise à carreaux brune", "#5e4a35", "000200"),
				bg("v3", "Pantalon gris", "#3b3a42", "000010"),
				bg("v4", "Pantalon noir", "#242225", "000020"),
				bg("v5", "Sacoche d'outils", "#5e4131", "010000"),
			} },
		{ palier = 2, niveau = 10, nom = "Mécano confirmé", desc = "Combinaison d'atelier à écusson",
			modeles = {
				{ modele = "models/player/mechanic.mdl" },
				{ modele = "models/player/group03/male_04.mdl" },
			},
			variantes = {
				sm("v1", "Combinaison bleue", "#2c4a8a", { tex_0448_0 = MAT .. "meca_bleu" }),
				sm("v2", "Combinaison noire", "#1a1c1c", { tex_0448_0 = MAT .. "meca_noir" }),
				sm("v3", "Combinaison rouge", "#8a2420", { tex_0448_0 = MAT .. "meca_rouge" }),
				sm("v4", "Combinaison grise", "#6c7074", { tex_0448_0 = MAT .. "meca_gris" }),
				sm("v5", "Combinaison sable", "#a08a5a", { tex_0448_0 = MAT .. "meca_sable" }),
			} },
		{ palier = 3, niveau = 20, nom = "Préparateur", desc = "Combinaison bleu nuit, gants noirs",
			modeles = {
				{ modele = w2("construction_worker_2_07"), bodygroups = "000012" },
				{ modele = "models/player/mechanic.mdl" },
				{ modele = "models/player/group03/male_02.mdl" },
			},
			casque = CASQUE_W2C,
			variantes = {
				bg("v1", "Ceinture d'outils", "#161413", "000112"),
				bg("v2", "Harnais noir", "#1c1c1c", "001012"),
				bg("v3", "Gants bruns", "#502d1f", "000011"),
				bg("v4", "Mains nues", "#2c2b33", "000010"),
				bg("v5", "Combinaison orange", "#c25414", "000002"),
			} },
		{ palier = 4, niveau = 30, nom = "Vendeur en costume", desc = "Veste grise, pantalon noir, cravate",
			modeles = {
				{ modele = es("group1/male_04_open_tie"), skin = 13 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(ES, { 0, 2, 5, 9, 11 }) },
		{ palier = 5, niveau = 40, nom = "Patron de marque", desc = "Costume bleu roi rayé, veste ouverte",
			modeles = {
				{ modele = es("group3/male_03_open"), skin = 9 },
				{ modele = HL2_COSTUME },
			},
			variantes = skins(ES, { 0, 3, 7, 12, 10 }, { dore({ suit_sheet10 = MAT .. "or_es_suit_sheet10" }) }) },
	},
}





C.TenuesAccessoires = {
	{ id = "lunettes", nom = "Lunettes", quoi = "tenue_accessoire_1",
		modele = "models/modified/glasses01.mdl", skin = 0, os = "ValveBiped.Bip01_Head1",
		pos = Vector(2, -0.1, 0.05), ang = Angle(180, 110, 90) },

	{ id = "montre", nom = "Montre", quoi = "tenue_accessoire_1",
		modele = "models/kaven/entreprises/montre.mdl", os = "ValveBiped.Bip01_L_Hand" },
	{ id = "casque_dore", nom = "Casque doré", quoi = "tenue_accessoire_2", casque = true },
}



C.TenuesLogo = { quoi = "tenue_logo_brode", os = "ValveBiped.Bip01_Spine2", avant = 7.2, cote = -3.6, haut = 3.5, taille = 3.4, distance = 900 }


C.TenuesPackQuoi = "tenue_pack_legende"
C.TenuesCouleurQuoi = "tenue_couleur"
C.TenuesAccessoiresDistance = 1200

