-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/shared/za_config.lua
Aeris.ZA = Aeris.ZA or {}
Aeris.ZA.PATH = "aeris/createur_za/"
Aeris.ZA.MODELS = "models/aeris/createur_za/"
Aeris.ZA.METER = 35.986

Aeris.ZA.CM_PER_SCALE = 157

Aeris.ZA.Config = {
	MaxTattoos = 6,
	HeightMin = 1,
	HeightMax = 1.14,
	HeightDefault = 1.07,
	PreviewSlots = 4,
	SkinSlots = 8,
	SkinDistance = 900,
	SmallSkinSlots = 24,
	SmallSkinDistance = 2500,
	Scenes = {
		rp_aeris_v1 = {pos = Vector(-8900, -3800, -2898), yaw = 225},
		rp_aeris_v2 = {pos = Vector(-8900, -3800, -2898), yaw = 225}
	}
}

Aeris.ZA.SHAPES = {
	{key = "machoire", name = "Largeur de la mâchoire", group = "Contour"},
	{key = "joues", name = "Joues", group = "Contour"},
	{key = "menton_long", name = "Longueur du menton", group = "Contour"},
	{key = "menton_avance", name = "Avancée du menton", group = "Contour"},
	{key = "oreilles", name = "Oreilles", group = "Contour"},
	{key = "nez_taille", name = "Taille du nez", group = "Nez"},
	{key = "nez_large", name = "Largeur du nez", group = "Nez"},
	{key = "nez_long", name = "Longueur du nez", group = "Nez"},
	{key = "levres_epais", name = "Épaisseur des lèvres", group = "Bouche"},
	{key = "levres_large", name = "Largeur de la bouche", group = "Bouche"},
	{key = "yeux_taille", name = "Taille des yeux", group = "Yeux"},
	{key = "yeux_ecart", name = "Écart des yeux", group = "Yeux"},
	{key = "yeux_haut", name = "Hauteur des yeux", group = "Yeux"},
	{key = "yeux_incline", name = "Inclinaison des yeux", group = "Yeux"},
	{key = "sourcils_haut", name = "Hauteur des sourcils", group = "Yeux"}
}

Aeris.ZA.EXPRESSIONS = {
	{key = "sourire", name = "Sourire"},
	{key = "rire", name = "Rire"},
	{key = "surprise", name = "Surprise"},
	{key = "triste", name = "Tristesse"},
	{key = "cri", name = "Cri"},
	{key = "cligne", name = "Yeux fermés"}
}

Aeris.ZA.ANIMATIONS = {
	{key = "za_idle", name = "Repos"},
	{key = "za_walk", name = "Marche", move = true},
	{key = "za_run", name = "Course", move = true},
	{key = "za_roll", name = "Roulade", once = true},
	{key = "za_ball_throw", name = "Lancer", once = true},
	{key = "za_btl_win", name = "Victoire", once = true},
	{key = "za_sit1", name = "Assis"}
}

Aeris.ZA.EYE_SHAPES = {"Ronds", "En amande", "Perçants", "Tombants"}
Aeris.ZA.IRIS = {"Naturel", "Étoile", "Cœur", "Flamme", "Cyborg", "Poké Ball"}
Aeris.ZA.BROWS = {"Épais", "Moyens", "Fins"}
Aeris.ZA.LASHES = {"Naturels", "Courts", "Longs", "Fournis"}
Aeris.ZA.FRECKLES = {"Aucune", "Légères", "Moyennes", "Nombreuses"}
Aeris.ZA.BANGS = {"Aucune", "Mèches", "Droite", "Longue", "Balayée"}

Aeris.ZA.MOLES = {
	{0.62, 0.60}, {0.38, 0.60}, {0.57, 0.665}, {0.43, 0.665}, {0.655, 0.545}, {0.345, 0.545}, {0.55, 0.60}, {0.47, 0.715}
}

local WOMAN, MAN = "f", "m"
Aeris.ZA.SEXES = {
	{key = MAN, name = "Homme", body = "p1_"},
	{key = WOMAN, name = "Femme", body = "p2_"}
}

Aeris.ZA.SLOTS = {
	haut = {name = "Haut", body = true, tab = "tenue", items = {
		{id = "upb0020_00", name = "T-shirt col V"},
		{id = "upb0000_00", name = "Blouson et T-shirt", source = "shop"},
		{id = "upb0003_00", name = "Cardigan et chemise"},
		{id = "upb0009_00", name = "Pull à fermeture éclair"},
		{id = "upb0017_00", name = "Blouson de moto"},
		{id = "upb0016_01", name = "Pull court à logo", source = "chest"},
		{id = "upb0007_00", name = "Veston à ruban", source = "shop"},
		{id = "upb0018_00", name = "Survêtement court", source = "shop"}
	}},
	bas = {name = "Bas", body = true, tab = "tenue", items = {
		{id = "lwb0000_00", name = "Pantalon skinny", hide = "ab"},
		{id = "lwb0002_00", name = "Pantalon cargo", source = "shop", hide = "ab"},
		{id = "lwb0003_00", name = "Jogging", hide = "ab"},
		{id = "lwb0006_00", name = "Short court"},
		{id = "lwb0013_00", name = "Short de sport", source = "shop"},
		{id = "lwb0008_00", name = "Jupe-short"},
		{id = "lwb0005_00", name = "Jupe-short plissée", source = "shop"}
	}},
	tenue = {name = "Tenue complète", body = true, tab = "tenue", optional = true, items = {
		{id = "drs0002_00", name = "Combinaison", source = "shop", hide = "ab"},
		{id = "drs0009_00", name = "Salopette et haut", source = "shop", hide = "ab"},
		{id = "drs0010_00", name = "Kimono et hakama", source = "chest", hide = "ab"},
		{id = "drs1000_00", name = "Survêtement de Narica", source = "chest", hide = "ab"}
	}},
	chaussures = {name = "Chaussures", tab = "tenue", items = {
		{id = "p0_ftw0000_00", name = "Baskets"},
		{id = "p0_ftw0003_00", name = "Montantes", source = "shop"},
		{id = "p0_ftw0014_00", name = "Baskets épaisses", source = "chest"},
		{id = "p0_ftw0007_00", name = "Mocassins", source = "shop"},
		{id = "p0_ftw0010_00", name = "Rangers"},
		{id = "p0_ftw0017_00", name = "Ballerines"}
	}},
	jambes = {name = "Jambes", tab = "tenue", items = {
		{id = "p0_lgw0000_00", name = "Jambes nues"},
		{id = "p0_lgw0001_00", name = "Chaussettes"},
		{id = "p0_lgw0005_00", name = "Chaussettes hautes"},
		{id = "p0_lgw0004_00", name = "Collants"}
	}},
	coiffure = {name = "Coiffure", tab = "cheveux", hair = true, items = {
		{id = "p0_hrs0001_00", name = "Côtés rasés"},
		{id = "p0_hrs0002_00", name = "Dégradé mi-long"},
		{id = "p0_hrs0003_00", name = "Gominé"},
		{id = "p0_hrs0000_00", name = "Fondu"},
		{id = "p0_hrs0005_00", name = "Demi-chignon"},
		{id = "p0_hrs1003_00", name = "Torsades", hasFront = true},
		{id = "p0_hrs1004_00", name = "Gominé à queue"},
		{id = "p0_hrs2001_00", name = "Décoiffé", hasFront = true},
		{id = "p0_hrs2002_00", name = "Pics courts", hasFront = true},
		{id = "p0_hrs2003_00", name = "Rebelle", hasFront = true},
		{id = "p0_hrs2004_00", name = "Chignon haut"},
		{id = "p0_hrs2005_00", name = "Grande mèche", hasFront = true},
		{id = "p0_hrs2006_00", name = "Crête", hasFront = true},
		{id = "p0_hrs2007_00", name = "Raie au milieu", hasFront = true},
		{id = "p0_hrs2008_00", name = "Bouclé", hasFront = true},
		{id = "p0_hrs2009_00", name = "Frisé", hasFront = true},
		{id = "p0_hrs2010_00", name = "Banane", hasFront = true},
		{id = "p0_hrs0006_00", name = "Mi-long"},
		{id = "p0_hrs0008_00", name = "Carré asymétrique"},
		{id = "p0_hrs0009_00", name = "Queue-de-cheval"},
		{id = "p0_hrs0010_00", name = "Tresses"},
		{id = "p0_hrs0011_00", name = "Long ondulé"},
		{id = "p0_hrs0013_00", name = "Couettes"},
		{id = "p0_hrs1001_00", name = "Violine"}
	}},
	chapeau = {name = "Chapeau", tab = "accessoires", optional = true, items = {
		{id = "p0_hdw0007_00", name = "Casquette"},
		{id = "p0_hdw0002_00", name = "Béret", source = "shop"},
		{id = "p0_hdw0000_00", name = "Trilby", source = "chest"},
		{id = "p0_hdw0015_00", name = "Bonnet à oreilles", source = "chest"},
		{id = "p0_hdw0004_00", name = "Casque audio", source = "chest"}
	}},
	lunettes = {name = "Lunettes", tab = "accessoires", optional = true, items = {
		{id = "p0_eyw0001_00", name = "Rondes"},
		{id = "p0_eyw0002_00", name = "Épaisses", source = "shop"},
		{id = "p0_eyw0003_00", name = "Lunettes de soleil", source = "chest"}
	}},
	boucles = {name = "Boucles d'oreilles", tab = "accessoires", optional = true, items = {
		{id = "p0_acc0000_00", name = "Perles"},
		{id = "p0_acc0003_00", name = "Anneaux", source = "shop"},
		{id = "p0_acc0005_00", name = "Fleurs", source = "chest"}
	}},
	gants = {name = "Gants", tab = "accessoires", items = {
		{id = "p0_glv0000_00", name = "Mains nues"},
		{id = "p0_glv0001_00", name = "Gants de cuir", source = "shop"},
		{id = "p0_glv0003_00", name = "Mitaines"}
	}},
	sac = {name = "Sacoche", tab = "accessoires", optional = true, items = {
		{id = "p0_bag0000_00", name = "Ronde", source = "shop"},
		{id = "p0_bag0001_00", name = "Carrée", source = "chest"}
	}}
}

Aeris.ZA.SLOT_ORDER = {
	"haut", "bas", "tenue", "chaussures", "jambes", "coiffure", "chapeau", "lunettes", "boucles", "gants", "sac"
}

Aeris.ZA.MOTIFS = {
	{key = "flamme", name = "Flamme"}, {key = "goutte", name = "Goutte"}, {key = "eclair", name = "Éclair"},
	{key = "feuille", name = "Feuille"}, {key = "flocon", name = "Flocon"}, {key = "lune", name = "Lune"},
	{key = "etoiles", name = "Étoiles"}, {key = "griffes", name = "Griffes"}, {key = "badge", name = "Badge d'arène"},
	{key = "montagne", name = "Montagne"}, {key = "vagues", name = "Vagues"}, {key = "spirale", name = "Spirale"},
	{key = "bande", name = "Bande"}, {key = "triangles", name = "Triangles"}, {key = "peinture", name = "Peinture"},
	{key = "moustaches", name = "Moustaches"}, {key = "balafre", name = "Balafre"}, {key = "couture", name = "Cicatrice"}
}

local function rgb(...)
	local list = {}
	for _, hex in ipairs({...}) do
		list[#list + 1] = Color(bit.rshift(hex, 16), bit.band(bit.rshift(hex, 8), 255), bit.band(hex, 255))
	end

	return list
end

Aeris.ZA.PALETTES = {
	peau = rgb(0xFFEBDC, 0xFCDCC6, 0xF4CDB0, 0xE8B896, 0xD8A07C, 0xC08560, 0xA06A48, 0x7E4F36, 0x5E3A28, 0x452A1E),
	cheveux = rgb(0x26232A, 0x4A342C, 0x76584C, 0xA8693C, 0xCBA45F, 0xE8D8A8, 0xD9D6D2, 0x8E959E, 0xB4503E, 0xCB6A80,
		0x8E6FB0, 0x5F6BA8, 0x46A8C2, 0x56A898, 0x8CAA50, 0x465270),
	yeux = rgb(0x5B4334, 0x8A5A32, 0xB9853B, 0x5E7F46, 0x3E8F72, 0x3D8FA8, 0x3E6FC4, 0x5B57B5, 0x8A56B0, 0xC45A84,
		0xB23B3B, 0x767C86),
	levres = rgb(0xD98C80, 0xE07A7A, 0xD8526A, 0xB3304A, 0x8C2338, 0xC96A4A, 0xA8509A, 0x6A3A72, 0x3A3444, 0x4A7AB8),
	fard = rgb(0xE58A8A, 0xD86A9A, 0xB45CB8, 0x6A6AD0, 0x3E9AC8, 0x48A878, 0xD8A03C, 0x8A5A44, 0x3A3440, 0xF0F0F4),
	encre = rgb(0x20263C, 0x1C1C20, 0x7A2A2E, 0xB8443C, 0xC8685A, 0x2F6E9A, 0x2E7A5A, 0xC89A3C, 0x7A4AA0, 0xF2F2F2),
	tissu = rgb(0xE4E1DA, 0x9A9CA2, 0x47474A, 0x26262B, 0x9E3D35, 0xD9534F, 0xD97F46, 0xD9B04A, 0x9BC646, 0x3E7A56,
		0x4FA3A0, 0x3E6FC4, 0x32356A, 0x6056C6, 0x8E4F9E, 0xD8709C)
}

Aeris.ZA.FACES = {
	{key = "naturel", name = "Naturel", shapes = {}},
	{key = "fin", name = "Fin", shapes = {
		machoire = -0.8, joues = -0.5, menton_long = 0.5, nez_large = -0.4, yeux_taille = 0.2
	}},
	{key = "rond", name = "Rond", shapes = {
		joues = 0.8, menton_long = -0.7, machoire = 0.25, yeux_taille = 0.6, nez_taille = -0.5, levres_large = -0.3
	}},
	{key = "carre", name = "Carré", shapes = {
		machoire = 0.85, menton_avance = 0.5, nez_large = 0.4, yeux_taille = -0.5, sourcils_haut = -0.6, levres_large = 0.4
	}},
	{key = "espiegle", name = "Espiègle", shapes = {
		yeux_incline = 0.7, menton_long = 0.3, nez_long = 0.5, nez_taille = -0.4, oreilles = 0.5, sourcils_haut = 0.5
	}},
	{key = "doux", name = "Doux", shapes = {
		yeux_incline = -0.6, yeux_ecart = 0.4, yeux_taille = 0.3, levres_epais = 0.5, joues = 0.3, sourcils_haut = 0.4
	}}
}

Aeris.ZA.VIEWS = {
	corps = {bone = "ValveBiped.Bip01_Spine", up = -1, distance = 142, pitch = 4},
	groupe = {up = 18, distance = 227, pitch = 3},
	tete = {bone = "ValveBiped.Bip01_Head1", up = 3.4, distance = 44, pitch = 2},
	yeux = {bone = "ValveBiped.Bip01_Head1", up = 3, distance = 32, pitch = 0},
	cheveux = {bone = "ValveBiped.Bip01_Head1", up = 3, distance = 56, pitch = 4},
	haut = {bone = "ValveBiped.Bip01_Spine4", up = -1, distance = 80, pitch = 3},
	bas = {bone = "ValveBiped.Bip01_Pelvis", up = -12, distance = 88, pitch = 6},
	pieds = {bone = "ValveBiped.Bip01_L_Foot", up = 3, distance = 56, pitch = 14},
	bras_g = {bone = "ValveBiped.Bip01_L_Hand", up = 8, distance = 36, pitch = 3, yaw = -80},
	bras_d = {bone = "ValveBiped.Bip01_R_Hand", up = 8, distance = 36, pitch = 3, yaw = 80},
	jambe_g = {bone = "ValveBiped.Bip01_L_Calf", up = 1, distance = 52, pitch = 4, yaw = -55},
	jambe_d = {bone = "ValveBiped.Bip01_R_Calf", up = 1, distance = 52, pitch = 4, yaw = 55}
}

Aeris.ZA.ANCHOR_VIEWS = {
	bras_g = "bras_g", avant_bras_g = "bras_g", main_g = "bras_g", bras_d = "bras_d", avant_bras_d = "bras_d",
	main_d = "bras_d", ventre = "haut", cou_g = "tete", cou_d = "tete", cuisse_g = "jambe_g", mollet_g = "jambe_g",
	tibia_g = "jambe_g", cuisse_d = "jambe_d", mollet_d = "jambe_d", tibia_d = "jambe_d"
}

