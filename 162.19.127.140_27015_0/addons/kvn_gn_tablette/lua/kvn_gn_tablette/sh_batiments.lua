-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/sh_batiments.lua




KvnGnTab = KvnGnTab or {}
KvnGnTab.Bat = KvnGnTab.Bat or {}
KvnGnTab.Bat.Revision = 5100
KvnGnTab.Bat.Index = {
	{ id = "banque", nom = "Banque centrale", quartier = "Centre", centre = Vector(-5870, 5280, 192), rayon = 1169, mins = Vector(-6640, 4460, -24), maxs = Vector(-5100, 6100, 1172),
	  emprise = { { -6640, 4460, -5100, 6100 } },
	  octets = 100660, empreinte = "1920336473", triangles = 16031,
	  etages = { { nom = "Rez-de-chaussée", z = 32, coupe = 124 }, { nom = "1er étage", z = 192, coupe = 284 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-5245.1, 5946.9, 32.2), cap = 45, largeur = 96, genre = "double", etage = 1, dehors = true, file = { -0.707, 0.707 } },
		{ id = "B", nom = "Garage B", pos = Vector(-6464, 6077, 0), cap = 90, largeur = 192, genre = "garage", etage = 1, dehors = true, file = { 1.000, 0.000 } },
	  } },
	{ id = "boutique_3", nom = "Boutique 3", quartier = "Centre", centre = Vector(-5892, 3924, 124), rayon = 440, mins = Vector(-6160, 3584, 36), maxs = Vector(-5624, 4264, 196),
	  emprise = { { -6160, 3584, -5624, 4264 } },
	  octets = 4172, empreinte = "3635985290", triangles = 735,
	  etages = { { nom = "Rez-de-chaussée", z = 52, coupe = 144 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-5984, 3569, 64), cap = -90, largeur = 92, genre = "double", etage = 1, dehors = true, file = { -1.000, 0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(-6054, 3823.5, 64), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(-5721.9, 3823.5, 64), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
	  } },
	{ id = "boite_de_nuit", nom = "Boîte de nuit", quartier = "Centre", centre = Vector(-7308, 3012, -264), rayon = 1808, mins = Vector(-8704, 1904, -548), maxs = Vector(-5912, 4120, 60),
	  emprise = { { -8704, 1904, -5912, 4120 } },
	  octets = 58836, empreinte = "376336247", triangles = 12916,
	  etages = { { nom = "Sous-sol 2 (salle)", z = -472, coupe = -380 }, { nom = "Sous-sol 1 (accès)", z = -216, coupe = -124 } },
	  entrees = {
		{ id = "A", nom = "Portes du club", pos = Vector(-7907, 2686, -472), cap = 180, largeur = 96, genre = "double", etage = 1, dehors = true, file = { -0.000, -1.000 } },
		{ id = "B", nom = "Portes du couloir (fight club)", pos = Vector(-8191, 2686, -472), cap = 0, largeur = 96, genre = "double", etage = 1, dehors = true, file = { -0.000, 1.000 } },
	  } },
	{ id = "mairie", nom = "Mairie", quartier = "Centre", centre = Vector(-7015, 3535, 466), rayon = 1242, mins = Vector(-7890, 2780, -40), maxs = Vector(-6140, 4290, 868),
	  emprise = { { -7890, 2780, -6140, 4290 } },
	  octets = 140617, empreinte = "3480003073", triangles = 16901,
	  etages = { { nom = "Rez-de-chaussée", z = 64, coupe = 156 }, { nom = "Étage", z = 720, coupe = 812 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-7008, 3057, 64), cap = -90, largeur = 92, genre = "double", etage = 1, dehors = true, file = { 1.000, 0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(-7584, 3057, 64), cap = -90, largeur = 92, genre = "double", etage = 1, dehors = true, file = { 1.000, 0.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(-6432, 3057, 64), cap = -90, largeur = 92, genre = "double", etage = 1, dehors = true, file = { -1.000, -0.000 } },
	  } },
	{ id = "residence_moderne", nom = "Résidence moderne", quartier = "Centre", centre = Vector(-5940, 1248, 196), rayon = 946, mins = Vector(-6760, 824, -16), maxs = Vector(-5120, 1672, 396),
	  emprise = { { -6760, 824, -5120, 1672 } },
	  octets = 39179, empreinte = "2144706923", triangles = 8527,
	  etages = { { nom = "Rez-de-chaussée", z = 8, coupe = 100 }, { nom = "1er étage", z = 224, coupe = 316 } },
	  entrees = {
		{ id = "A", nom = "Appartement 1", pos = Vector(-6612, 1660, 8), cap = 90, largeur = 112, genre = "double", etage = 1, dehors = true, file = { -1.000, -0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(-5939, 1659, 8), cap = 90, largeur = 62, genre = "porte", etage = 1, dehors = true, file = { -1.000, -0.000 } },
		{ id = "C", nom = "Appartement 2", pos = Vector(-5271, 1660, 8), cap = 90, largeur = 112, genre = "double", etage = 1, dehors = true, file = { -1.000, -0.000 } },
		{ id = "D", nom = "Appartement 2", pos = Vector(-5785, 834, 8), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, -0.000 } },
		{ id = "E", nom = "Appartement 1", pos = Vector(-6138, 834, 8), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, -0.000 } },
		{ id = "F", nom = "Appartement de l'étage 1", pos = Vector(-6126, 1520, 224), cap = 90, largeur = 76, genre = "porte", etage = 2, dehors = false, file = { -1.000, -0.000 } },
		{ id = "G", nom = "Appartement de l'étage 2", pos = Vector(-5757, 1520, 224), cap = 90, largeur = 76, genre = "porte", etage = 2, dehors = false, file = { 1.000, 0.000 } },
		{ id = "H", nom = "Appartement de l'étage 2", pos = Vector(-5872, 981, 224), cap = 180, largeur = 48, genre = "porte", etage = 2, dehors = false, file = { 0.000, 1.000 } },
		{ id = "I", nom = "Appartement de l'étage 1", pos = Vector(-6011, 981, 224), cap = 0, largeur = 48, genre = "porte", etage = 2, dehors = false, file = { 0.000, 1.000 } },
	  } },
	{ id = "bar", nom = "Bar", quartier = "Ouest", centre = Vector(-9996, 5580, 128), rayon = 537, mins = Vector(-10268, 5188, -24), maxs = Vector(-9724, 5972, 580),
	  emprise = { { -10268, 5188, -9724, 5972 } },
	  octets = 21483, empreinte = "4196705122", triangles = 3375,
	  etages = { { nom = "Rez-de-chaussée", z = 48, coupe = 140 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-9807.8, 5896.2, 47.8), cap = 45, largeur = 113, genre = "double", etage = 1, dehors = true, file = { -0.707, 0.707 } },
	  } },
	{ id = "commissariat", nom = "Commissariat", quartier = "Ouest", centre = Vector(-10370, 3130, 64), rayon = 1235, mins = Vector(-11270, 2350, -252), maxs = Vector(-9470, 3910, 400),
	  emprise = { { -11270, 2350, -9470, 3910 } },
	  octets = 191989, empreinte = "4193626940", triangles = 46632,
	  etages = { { nom = "Sous-sol (geôles)", z = -200, coupe = -108 }, { nom = "Rez-de-chaussée", z = 8, coupe = 100 }, { nom = "1er étage", z = 168, coupe = 260 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-9501.9, 3044, 8.2), cap = 0, largeur = 120, genre = "double", etage = 2, dehors = true, file = { -0.000, -1.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(-10431.5, 2859, 8), cap = 180, largeur = 48, genre = "porte", etage = 2, dehors = true, file = { -0.000, -1.000 } },
		{ id = "C", nom = "Garage C", pos = Vector(-10872, 2364.5, 2), cap = -90, largeur = 256, genre = "garage", etage = 2, dehors = true, file = { -1.000, -0.000 } },
		{ id = "D", nom = "Entrée D", pos = Vector(-11039, 3216.5, 8), cap = -90, largeur = 48, genre = "porte", etage = 2, dehors = true, file = { 1.000, -0.000 } },
	  } },
	{ id = "chalet_1", nom = "Chalet 1", quartier = "Nord", centre = Vector(-8016, 12516, 608), rayon = 390, mins = Vector(-8300, 12292, 473), maxs = Vector(-7732, 12740, 764),
	  emprise = { { -8300, 12292, -7732, 12740 } },
	  octets = 9287, empreinte = "1686269485", triangles = 1679,
	  etages = { { nom = "Rez-de-chaussée", z = 528, coupe = 620 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-7753.5, 12514, 527), cap = 0, largeur = 96, genre = "double", etage = 1, dehors = true, file = { -0.000, -1.000 } },
	  } },
	{ id = "chalet_2", nom = "Chalet 2", quartier = "Nord", centre = Vector(-4212, 9984, 608), rayon = 390, mins = Vector(-4436, 9700, 473), maxs = Vector(-3988, 10268, 764),
	  emprise = { { -4436, 9700, -3988, 10268 } },
	  octets = 10478, empreinte = "3098109223", triangles = 1799,
	  etages = { { nom = "Rez-de-chaussée", z = 528, coupe = 620 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-4218, 10238.5, 527), cap = 90, largeur = 96, genre = "double", etage = 1, dehors = true, file = { -1.000, 0.000 } },
	  } },
	{ id = "chalet_3", nom = "Chalet 3", quartier = "Nord", centre = Vector(2592, 9984, 608), rayon = 383, mins = Vector(2380, 9700, 473), maxs = Vector(2804, 10268, 764),
	  emprise = { { 2380, 9700, 2804, 10268 } },
	  octets = 9388, empreinte = "1218423112", triangles = 1683,
	  etages = { { nom = "Rez-de-chaussée", z = 528, coupe = 620 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(2592, 10238.5, 527), cap = 90, largeur = 96, genre = "double", etage = 1, dehors = true, file = { 1.000, -0.000 } },
	  } },
	{ id = "maison_7", nom = "Maison 7", quartier = "Nord", centre = Vector(-7572, 10320, 616), rayon = 665, mins = Vector(-8060, 9964, 400), maxs = Vector(-7084, 10676, 1004),
	  emprise = { { -8060, 9964, -7084, 10676 } },
	  octets = 21505, empreinte = "244935342", triangles = 3696,
	  etages = { { nom = "Rez-de-chaussée", z = 536, coupe = 628 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-8022.5, 10230, 520), cap = 180, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -0.000, -1.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(-7241.5, 10294, 536), cap = 0, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -0.000, -1.000 } },
	  } },
	{ id = "hlm", nom = "Résidence Rockford (HLM)", quartier = "Nord", centre = Vector(-1700, 5205, 296), rayon = 960, mins = Vector(-2140, 4400, -16), maxs = Vector(-1260, 6010, 547),
	  emprise = { { -2140, 4400, -1260, 6010 } },
	  octets = 29978, empreinte = "3680153005", triangles = 7724,
	  etages = { { nom = "Rez-de-chaussée", z = 80, coupe = 172 }, { nom = "1er étage", z = 216, coupe = 308 }, { nom = "2e étage", z = 352, coupe = 444 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-1894.5, 5171.7, 81.9), cap = 180, largeur = 56, genre = "porte", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "B", nom = "Appartement 2", pos = Vector(-1798, 5291.5, 80), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = false, file = { 1.000, -0.000 } },
		{ id = "C", nom = "Appartement 1", pos = Vector(-1798, 5052.5, 80), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = false, file = { 1.000, -0.000 } },
		{ id = "D", nom = "Appartement 4", pos = Vector(-1798, 5291.5, 216), cap = -90, largeur = 48, genre = "porte", etage = 2, dehors = false, file = { 1.000, -0.000 } },
		{ id = "E", nom = "Appartement 3", pos = Vector(-1798, 5052.5, 216), cap = 90, largeur = 48, genre = "porte", etage = 2, dehors = false, file = { 1.000, -0.000 } },
		{ id = "F", nom = "Appartement 6", pos = Vector(-1798, 5291.5, 352), cap = -90, largeur = 48, genre = "porte", etage = 3, dehors = false, file = { 1.000, -0.000 } },
		{ id = "G", nom = "Appartement 5", pos = Vector(-1798, 5052.5, 352), cap = 90, largeur = 48, genre = "porte", etage = 3, dehors = false, file = { 1.000, -0.000 } },
	  } },
	{ id = "maison_1", nom = "Maison 1", quartier = "Quartier riche", centre = Vector(6072, 5448, 88), rayon = 370, mins = Vector(5884, 5164, -24), maxs = Vector(6260, 5732, 267),
	  emprise = { { 5884, 5164, 6260, 5732 } },
	  octets = 3579, empreinte = "3783236545", triangles = 621,
	  etages = { { nom = "Rez-de-chaussée", z = 8, coupe = 100 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(6068, 5707.5, 8), cap = 90, largeur = 160, genre = "double", etage = 1, dehors = true, file = { 1.000, 0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(6230.5, 5614, 11), cap = 0, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -0.000, -1.000 } },
	  } },
	{ id = "maison_2", nom = "Maison 2", quartier = "Quartier riche", centre = Vector(6528, 5448, 88), rayon = 370, mins = Vector(6340, 5164, -24), maxs = Vector(6716, 5732, 267),
	  emprise = { { 6340, 5164, 6716, 5732 } },
	  octets = 2822, empreinte = "3491378356", triangles = 497,
	  etages = { { nom = "Rez-de-chaussée", z = 8, coupe = 100 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(6524, 5707.5, 8), cap = 90, largeur = 160, genre = "double", etage = 1, dehors = true, file = { -1.000, -0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(6686.5, 5614, 11), cap = 0, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -0.000, -1.000 } },
	  } },
	{ id = "maison_3", nom = "Maison 3", quartier = "Quartier riche", centre = Vector(7128, 5640, 112), rayon = 525, mins = Vector(6844, 5236, -24), maxs = Vector(7412, 6044, 331),
	  emprise = { { 6844, 5236, 7412, 6044 } },
	  octets = 11616, empreinte = "1109112071", triangles = 2026,
	  etages = { { nom = "Rez-de-chaussée", z = 32, coupe = 124 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(7030, 5902.5, 31), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(7094, 5249.5, 31), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
	  } },
	{ id = "maison_4", nom = "Maison 4", quartier = "Quartier riche", centre = Vector(3132, 5316, 108), rayon = 764, mins = Vector(2500, 4924, -24), maxs = Vector(3764, 5708, 327),
	  emprise = { { 2500, 4924, 3764, 5708 } },
	  octets = 13341, empreinte = "3472998038", triangles = 2367,
	  etages = { { nom = "Rez-de-chaussée", z = 28, coupe = 120 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(2684, 5666.5, 3.3), cap = 90, largeur = 160, genre = "double", etage = 1, dehors = true, file = { -1.000, -0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(3288, 5348.5, 27.3), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(3278, 4951.5, 27.3), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
	  } },
	{ id = "maison_5", nom = "Maison 5", quartier = "Quartier riche", centre = Vector(5472, 5208, 112), rayon = 453, mins = Vector(5188, 4924, -24), maxs = Vector(5756, 5492, 395),
	  emprise = { { 5188, 4924, 5756, 5492 } },
	  octets = 10369, empreinte = "3817418986", triangles = 1796,
	  etages = { { nom = "Rez-de-chaussée", z = 32, coupe = 124 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(5440, 4950.5, 32), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(5444, 5475.5, 32), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
	  } },
	{ id = "villa_2", nom = "Villa 2", quartier = "Quartier riche", centre = Vector(2856, 7560, 100), rayon = 923, mins = Vector(2212, 7012, -152), maxs = Vector(3500, 8108, 792),
	  emprise = { { 2212, 7012, 3500, 8108 } },
	  octets = 90778, empreinte = "4151882918", triangles = 9070,
	  etages = { { nom = "Sous-sol", z = -128, coupe = -36 }, { nom = "Rez-de-chaussée", z = 32, coupe = 124 }, { nom = "1er étage", z = 168, coupe = 260 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(3213, 7053, 8), cap = -90, largeur = 376, genre = "double", etage = 2, dehors = true, file = { -1.000, -0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(2787.1, 7240.5, 32), cap = -90, largeur = 48, genre = "porte", etage = 2, dehors = true, file = { 1.000, -0.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(2923, 7891, 34), cap = 90, largeur = 60, genre = "porte", etage = 2, dehors = true, file = { -1.000, -0.000 } },
	  } },
	{ id = "villa_3", nom = "Villa 3", quartier = "Quartier riche", centre = Vector(5940, 7500, 180), rayon = 970, mins = Vector(5236, 6892, -24), maxs = Vector(6644, 8108, 524),
	  emprise = { { 5236, 6892, 6644, 8108 } },
	  octets = 26433, empreinte = "3458857994", triangles = 4973,
	  etages = { { nom = "Rez-de-chaussée", z = 32, coupe = 124 }, { nom = "1er étage", z = 168, coupe = 260 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(5260, 7184, 8), cap = 180, largeur = 376, genre = "double", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(5383.5, 7546, 32), cap = 180, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(6552.5, 7350, 32), cap = 0, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -0.000, -1.000 } },
	  } },
	{ id = "motel", nom = "Motel", quartier = "Est", centre = Vector(10010, -1835, 88), rayon = 1182, mins = Vector(8930, -2230, -120), maxs = Vector(11090, -1440, 455),
	  emprise = { { 8930, -1990, 10600, -1440 }, { 10660, -2230, 11090, -1440 } },
	  octets = 51750, empreinte = "3787545190", triangles = 9660,
	  etages = { { nom = "Rez-de-chaussée", z = 8, coupe = 100 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(9454.5, -1904, 8), cap = 0, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(9544, -1862.5, 8), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, 0.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(10973, -1494, 8), cap = 180, largeur = 32, genre = "porte", etage = 1, dehors = true, file = { -0.000, -1.000 } },
		{ id = "D", nom = "Entrée D", pos = Vector(10973, -1586, 8), cap = 180, largeur = 32, genre = "porte", etage = 1, dehors = true, file = { -0.000, -1.000 } },
		{ id = "E", nom = "Entrée E", pos = Vector(10312, -1862.5, 8), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, 0.000 } },
		{ id = "F", nom = "Entrée F", pos = Vector(10120, -1862.5, 8), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
		{ id = "G", nom = "Entrée G", pos = Vector(10973, -2126, 8), cap = 180, largeur = 32, genre = "porte", etage = 1, dehors = true, file = { -0.000, -1.000 } },
		{ id = "H", nom = "Entrée H", pos = Vector(10973, -2218, 8), cap = 180, largeur = 32, genre = "porte", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "I", nom = "Entrée I", pos = Vector(9193, -1987.5, 8), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, 0.000 } },
	  } },
	{ id = "villa_1", nom = "Villa 1", quartier = "Est", centre = Vector(11424, 3000, 88), rayon = 711, mins = Vector(10876, 2596, -80), maxs = Vector(11972, 3404, 332),
	  emprise = { { 10876, 2596, 11972, 3404 } },
	  octets = 18345, empreinte = "3146049613", triangles = 3482,
	  etages = { { nom = "Sous-sol", z = -56, coupe = -2 }, { nom = "Rez-de-chaussée", z = 8, coupe = 62 }, { nom = "1er étage", z = 72, coupe = 164 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(11933, 2808, 8), cap = 0, largeur = 248, genre = "double", etage = 2, dehors = true, file = { 0.000, 1.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(11420.5, 3064, 8), cap = 0, largeur = 48, genre = "porte", etage = 2, dehors = true, file = { 0.000, 1.000 } },
	  } },
	{ id = "villa_4", nom = "Villa 4", quartier = "Est", centre = Vector(11460, 924, 152), rayon = 545, mins = Vector(11164, 508, -16), maxs = Vector(11756, 1340, 364),
	  emprise = { { 11164, 508, 11756, 1340 } },
	  octets = 17980, empreinte = "2697210059", triangles = 3268,
	  etages = { { nom = "Rez-de-chaussée", z = 8, coupe = 100 }, { nom = "1er étage", z = 136, coupe = 228 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(11708, 1180, 8), cap = 0, largeur = 180, genre = "double", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(11707.5, 960, 72), cap = 0, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(11188.5, 1090, 8), cap = 180, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 0.000, 1.000 } },
	  } },
	{ id = "usine", nom = "Centrale", quartier = "Zone industrielle", centre = Vector(-5140, -3245, 272), rayon = 1960, mins = Vector(-6820, -4200, -20), maxs = Vector(-3460, -2290, 640),
	  emprise = { { -6820, -4200, -3460, -2290 } },
	  octets = 287097, empreinte = "2374152181", triangles = 52970,
	  etages = { { nom = "Rez-de-chaussée", z = 24, coupe = 116 }, { nom = "1er étage", z = 184, coupe = 276 }, { nom = "2e étage", z = 360, coupe = 452 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-6794, -2864, 10), cap = 180, largeur = 258, genre = "double", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(-6124, -2654.5, 26.3), cap = -90, largeur = 116, genre = "double", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(-4768, -2318, 10), cap = 90, largeur = 254, genre = "double", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "D", nom = "Entrée D", pos = Vector(-4573, -2336.5, 16.5), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "E", nom = "Entrée E", pos = Vector(-5100.5, -3251, 8.5), cap = 0, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "F", nom = "Garage F", pos = Vector(-5100.5, -3536, 48), cap = 0, largeur = 128, genre = "garage", etage = 1, dehors = true, file = { -0.000, -1.000 } },
		{ id = "G", nom = "Entrée G", pos = Vector(-5031, -4171.5, 8.5), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "H", nom = "Garage H", pos = Vector(-5100.5, -3792, 48), cap = 0, largeur = 128, genre = "garage", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "I", nom = "Entrée I", pos = Vector(-6459, -3156.5, 8.5), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
		{ id = "J", nom = "Entrée J", pos = Vector(-5944, -3151.4, 9), cap = 90, largeur = 190, genre = "double", etage = 1, dehors = true, file = { -1.000, 0.000 } },
	  } },
	{ id = "entrepot_1", nom = "Entrepôt 1", quartier = "Zone industrielle", centre = Vector(-2148, -3216, 88), rayon = 1149, mins = Vector(-2780, -4148, -24), maxs = Vector(-1516, -2284, 459),
	  emprise = { { -2780, -4148, -1516, -2284 } },
	  octets = 12944, empreinte = "3249041372", triangles = 2936,
	  etages = { { nom = "Rez-de-chaussée", z = 8, coupe = 100 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-2252, -3216, 0), cap = 180, largeur = 256, genre = "double", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(-2339, -3597.2, 8), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
	  } },
	{ id = "entrepot_2", nom = "Entrepôt 2", quartier = "Zone industrielle", centre = Vector(-8268, -3252, 88), rayon = 1388, mins = Vector(-9068, -4364, -24), maxs = Vector(-7468, -2140, 592),
	  emprise = { { -9068, -4364, -7468, -2140 } },
	  octets = 7349, empreinte = "3329490156", triangles = 1599,
	  etages = { { nom = "Rez-de-chaussée", z = 8, coupe = 100 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-8237, -3190, 8), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(-7507.5, -2251, 8), cap = 0, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -0.000, -1.000 } },
	  } },
	{ id = "entrepot_3", nom = "Entrepôt 3", quartier = "Port", centre = Vector(2220, -3444, 84), rayon = 699, mins = Vector(1684, -3836, -28), maxs = Vector(2756, -3052, 408),
	  emprise = { { 1684, -3836, 2756, -3052 } },
	  octets = 22121, empreinte = "3590888624", triangles = 3630,
	  etages = { { nom = "Rez-de-chaussée", z = 4, coupe = 96 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(1920, -3794, 3.6), cap = -90, largeur = 256, genre = "double", etage = 1, dehors = true, file = { -1.000, -0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(2521, -3792, 64.3), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(2264, -3794, 3.6), cap = -90, largeur = 256, genre = "double", etage = 1, dehors = true, file = { -1.000, -0.000 } },
	  } },
	{ id = "entrepot_4", nom = "Entrepôt 4", quartier = "Port", centre = Vector(3744, -3444, 84), rayon = 708, mins = Vector(3196, -3836, -28), maxs = Vector(4292, -3052, 408),
	  emprise = { { 3196, -3836, 4292, -3052 } },
	  octets = 45327, empreinte = "1515808481", triangles = 11380,
	  etages = { { nom = "Rez-de-chaussée", z = 4, coupe = 96 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(3440, -3794, 3.6), cap = -90, largeur = 256, genre = "double", etage = 1, dehors = true, file = { -1.000, -0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(4041, -3792, 64), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(3784, -3794, 3.6), cap = -90, largeur = 256, genre = "double", etage = 1, dehors = true, file = { -1.000, -0.000 } },
	  } },
	{ id = "local_4", nom = "Port, local 4", quartier = "Port", centre = Vector(3720, -1824, 73.5), rayon = 201, mins = Vector(3580, -1940, -24), maxs = Vector(3860, -1708, 147),
	  emprise = { { 3580, -1940, 3860, -1708 } },
	  octets = 8298, empreinte = "2905351895", triangles = 1726,
	  etages = { { nom = "Rez-de-chaussée", z = 0, coupe = 92 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(3781.1, -1740.5, 0.2), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
	  } },
	{ id = "local_5", nom = "Port, local 5", quartier = "Port", centre = Vector(4080, -2112, 73.5), rayon = 201, mins = Vector(3940, -2228, -24), maxs = Vector(4220, -1996, 147),
	  emprise = { { 3940, -2228, 4220, -1996 } },
	  octets = 8162, empreinte = "2127439528", triangles = 1710,
	  etages = { { nom = "Rez-de-chaussée", z = 0, coupe = 92 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(4026.9, -2195.5, 0.2), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
	  } },
	{ id = "bijouterie", nom = "Bijouterie Maison Saleya", quartier = "Bord de mer", centre = Vector(11975, -6775, 156), rayon = 403, mins = Vector(11700, -7040, 56), maxs = Vector(12250, -6510, 316),
	  emprise = { { 11700, -7040, 12250, -6510 } },
	  octets = 33048, empreinte = "3511160313", triangles = 5421,
	  etages = { { nom = "Rez-de-chaussée", z = 76, coupe = 168 } },
	  entrees = {
		{ id = "A", nom = "Entrée des clients", pos = Vector(11778, -7006.6, 76), cap = -90, largeur = 54, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "B", nom = "Porte de service", pos = Vector(12126, -6524.5, 76), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
	  } },
	{ id = "castelmar", nom = "Hôtel Castelmar", quartier = "Bord de mer", centre = Vector(7605, -6790, 672), rayon = 921, mins = Vector(7150, -7110, 47), maxs = Vector(8060, -6470, 1832),
	  emprise = { { 7150, -7110, 8060, -6470 } },
	  octets = 451439, empreinte = "3930454213", triangles = 56444,
	  etages = { { nom = "Rez-de-chaussée", z = 88, coupe = 180 }, { nom = "1er étage", z = 344, coupe = 436 }, { nom = "2e étage", z = 552, coupe = 644 }, { nom = "3e étage", z = 744, coupe = 836 }, { nom = "4e étage", z = 920, coupe = 1012 }, { nom = "5e étage", z = 1096, coupe = 1188 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(7600, -6993.7, 88.3), cap = -90, largeur = 92, genre = "double", etage = 1, dehors = true, file = { 1.000, 0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(8027.5, -6571, 88.3), cap = 0, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -0.000, -1.000 } },
	  } },
	{ id = "bellevue", nom = "Palais Bellevue", quartier = "Bord de mer", centre = Vector(9350, -6765, 572), rayon = 860, mins = Vector(8800, -7010, 44), maxs = Vector(9900, -6520, 1273),
	  emprise = { { 8800, -7010, 9900, -6520 } },
	  octets = 336043, empreinte = "2032930972", triangles = 52813,
	  etages = { { nom = "Rez-de-chaussée", z = 72, coupe = 164 }, { nom = "1er étage", z = 328, coupe = 420 }, { nom = "2e étage", z = 536, coupe = 628 }, { nom = "3e étage", z = 728, coupe = 820 }, { nom = "4e étage", z = 912, coupe = 1004 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(9065.1, -6849.9, 73.3), cap = -90, largeur = 54, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(9041, -6524.5, 73.2), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(9163, -6524.5, 73.2), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
		{ id = "D", nom = "Entrée D", pos = Vector(9509, -6524.5, 73.2), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "E", nom = "Entrée E", pos = Vector(9801, -6524.5, 73.2), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
		{ id = "F", nom = "Entrée F", pos = Vector(9902.2, -6682.1, 73.3), cap = 0, largeur = 54, genre = "porte", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "G", nom = "Entrée G", pos = Vector(9642.9, -6850.2, 73.3), cap = -90, largeur = 54, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "H", nom = "Entrée H", pos = Vector(9533.1, -6849.9, 73.3), cap = -90, largeur = 54, genre = "porte", etage = 1, dehors = true, file = { -1.000, 0.000 } },
		{ id = "I", nom = "Entrée I", pos = Vector(9164, -6848.5, 74.7), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
	  } },
	{ id = "floreal", nom = "Palais Floréal", quartier = "Bord de mer", centre = Vector(11615, -6790, 640), rayon = 913, mins = Vector(10980, -7070, 48), maxs = Vector(12250, -6510, 1233),
	  emprise = { { 10980, -7070, 12250, -6510 } },
	  octets = 227541, empreinte = "3479479226", triangles = 56731,
	  etages = { { nom = "Rez-de-chaussée", z = 76, coupe = 168 }, { nom = "1er étage", z = 340, coupe = 432 }, { nom = "2e étage", z = 516, coupe = 608 }, { nom = "3e étage", z = 692, coupe = 784 }, { nom = "4e étage", z = 868, coupe = 960 }, { nom = "5e étage", z = 1044, coupe = 1136 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(11616, -7007.1, 76), cap = -90, largeur = 108, genre = "double", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(11466, -7006.6, 76), cap = -90, largeur = 54, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(11246, -7006.6, 76), cap = -90, largeur = 54, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "D", nom = "Entrée D", pos = Vector(10997.4, -6850, 76), cap = 180, largeur = 54, genre = "porte", etage = 1, dehors = true, file = { 0.000, 1.000 } },
		{ id = "E", nom = "Entrée E", pos = Vector(11206, -6524.5, 76), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "F", nom = "Entrée F", pos = Vector(11406, -6524.5, 76), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "G", nom = "Entrée G", pos = Vector(12126, -6524.5, 76), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "H", nom = "Entrée H", pos = Vector(11778, -7006.6, 76), cap = -90, largeur = 54, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
	  } },
	{ id = "pavillon_jetee", nom = "Pavillon de la Jetée", quartier = "Bord de mer", centre = Vector(10450, -10567, 152), rayon = 587, mins = Vector(10225, -10824, -462), maxs = Vector(10675, -10310, 596),
	  emprise = { { 10225, -10824, 10675, -10310 } },
	  octets = 135651, empreinte = "1991976995", triangles = 22588,
	  etages = { { nom = "Rez-de-chaussée", z = 72, coupe = 164 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(10450, -10334.9, 73), cap = 90, largeur = 123, genre = "double", etage = 1, dehors = true, file = { -1.000, 0.000 } },
	  } },
	{ id = "ponchettes", nom = "Ponchettes", quartier = "Bord de mer", centre = Vector(13450, -6890, 242), rayon = 571, mins = Vector(12980, -7110, 47), maxs = Vector(13920, -6670, 524),
	  emprise = { { 12980, -7110, 13920, -6670 } },
	  octets = 164608, empreinte = "4284670692", triangles = 32368,
	  etages = { { nom = "Rez-de-chaussée", z = 72, coupe = 164 }, { nom = "1er étage", z = 252, coupe = 344 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(13079.5, -7005.6, 76), cap = -90, largeur = 61, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(13156.7, -6706.5, 76.2), cap = 90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "C", nom = "Entrée C", pos = Vector(13539.5, -7005.6, 76), cap = -90, largeur = 61, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
		{ id = "D", nom = "Entrée D", pos = Vector(13300.5, -6754.2, 253.6), cap = 0, largeur = 48, genre = "porte", etage = 2, dehors = true, file = { 0.000, 1.000 } },
		{ id = "E", nom = "Entrée E", pos = Vector(13459.5, -6754.2, 253.6), cap = 180, largeur = 48, genre = "porte", etage = 2, dehors = true, file = { -0.000, -1.000 } },
	  } },
	{ id = "villa_agaves", nom = "Villa Les Agaves", quartier = "Bord de mer", centre = Vector(13496.5, -5944, 488), rayon = 757, mins = Vector(12976, -6376, -10), maxs = Vector(14017, -5512, 671),
	  emprise = { { 12976, -6376, 14017, -5512 } },
	  octets = 294812, empreinte = "127640063", triangles = 29676,
	  etages = { { nom = "Rez-de-chaussée", z = 408, coupe = 500 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(13632, -5780.5, 416.2), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
	  } },
	{ id = "villa_cypres", nom = "Villa Les Cyprès", quartier = "Bord de mer", centre = Vector(10450, -5736, 588), rayon = 747, mins = Vector(9818, -5960, 206), maxs = Vector(11082, -5512, 863),
	  emprise = { { 9818, -5960, 11082, -5512 } },
	  octets = 239286, empreinte = "3715484562", triangles = 30148,
	  etages = { { nom = "Rez-de-chaussée", z = 408, coupe = 500 }, { nom = "1er étage", z = 608, coupe = 700 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(10450, -5810.5, 416.2), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
	  } },
	{ id = "villa_oliviers", nom = "Villa Les Oliviers", quartier = "Bord de mer", centre = Vector(9451, -5944, 404), rayon = 859, mins = Vector(8784, -6376, -10), maxs = Vector(10118, -5512, 641),
	  emprise = { { 8784, -6376, 10118, -5512 } },
	  octets = 351451, empreinte = "2930481783", triangles = 39254,
	  etages = { { nom = "Rez-de-chaussée", z = 232, coupe = 324 }, { nom = "1er étage", z = 416, coupe = 508 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(9506, -6196.5, 240.2), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
	  } },
	{ id = "villa_marguerite", nom = "Villa Marguerite", quartier = "Bord de mer", centre = Vector(7478.5, -5944, 580), rayon = 980, mins = Vector(6893, -6376, -496), maxs = Vector(8064, -5512, 817),
	  emprise = { { 6893, -6376, 8064, -5512 } },
	  octets = 350105, empreinte = "1873707778", triangles = 36327,
	  etages = { { nom = "Rez-de-chaussée", z = 408, coupe = 500 }, { nom = "1er étage", z = 592, coupe = 684 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(7664, -6135.5, 216), cap = -90, largeur = 95, genre = "double", etage = 1, dehors = true, file = { -1.000, -0.000 } },
	  } },
	{ id = "villa_sienne", nom = "Villa Sienne", quartier = "Bord de mer", centre = Vector(11519, -5944, 404), rayon = 915, mins = Vector(10782, -6376, -10), maxs = Vector(12256, -5512, 647),
	  emprise = { { 10782, -6376, 12256, -5512 } },
	  octets = 377776, empreinte = "1101532875", triangles = 41326,
	  etages = { { nom = "Rez-de-chaussée", z = 232, coupe = 324 }, { nom = "1er étage", z = 416, coupe = 508 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(11586, -6196.5, 240.2), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
	  } },
	{ id = "villa_5", nom = "Villa 5 (île)", quartier = "Île", centre = Vector(-10836, -13272, 368), rayon = 646, mins = Vector(-11252, -13556, -233), maxs = Vector(-10420, -12988, 577),
	  emprise = { { -11252, -13556, -10420, -12988 } },
	  octets = 48684, empreinte = "730890931", triangles = 7912,
	  etages = { { nom = "Rez-de-chaussée", z = 216, coupe = 308 }, { nom = "1er étage", z = 360, coupe = 452 } },
	  entrees = {
		{ id = "A", nom = "Entrée principale", pos = Vector(-11077, -13008.5, 216.5), cap = 90, largeur = 94, genre = "double", etage = 1, dehors = true, file = { -1.000, 0.000 } },
		{ id = "B", nom = "Entrée B", pos = Vector(-10835, -13543.5, 215.8), cap = -90, largeur = 48, genre = "porte", etage = 1, dehors = true, file = { 1.000, -0.000 } },
	  } },
}

KvnGnTab.Bat.Par = {}
for _, b in ipairs(KvnGnTab.Bat.Index) do KvnGnTab.Bat.Par[b.id] = b end

local Bat = KvnGnTab.Bat


function Bat.Distance(fiche, pos)
	local meilleur = math.huge
	local px, py, pz = pos.x, pos.y, pos.z
	local boites = fiche.emprise
	if not boites or #boites == 0 then boites = { { fiche.mins.x, fiche.mins.y, fiche.maxs.x, fiche.maxs.y } } end
	for _, b in ipairs(boites) do
		local dx = math.max(b[1] - px, 0, px - b[3])
		local dy = math.max(b[2] - py, 0, py - b[4])
		local d = math.sqrt(dx * dx + dy * dy)
		if d < meilleur then meilleur = d end
	end
	local dz = math.max(fiche.mins.z - 96 - pz, 0, pz - (fiche.maxs.z + 96))
	if dz > 0 then meilleur = math.sqrt(meilleur * meilleur + dz * dz) end
	return meilleur
end



function Bat.Proches(pos, distance)
	local res = {}
	distance = tonumber(distance) or 1500
	for _, fiche in ipairs(Bat.Index) do
		local d = Bat.Distance(fiche, pos)
		if d <= distance then res[#res + 1] = { bat = fiche, distance = d, nom = fiche.nom, id = fiche.id } end
	end
	table.sort(res, function(a, b) return a.distance < b.distance end)
	return res
end


function Bat.DansCommissariat(pos)
	local fiche = Bat.Par.commissariat
	if not fiche then return false end
	return pos.x >= fiche.mins.x - 32 and pos.x <= fiche.maxs.x + 32 and pos.y >= fiche.mins.y - 32 and pos.y <= fiche.maxs.y + 32
		and pos.z >= fiche.mins.z - 64 and pos.z <= fiche.maxs.z + 64
end

