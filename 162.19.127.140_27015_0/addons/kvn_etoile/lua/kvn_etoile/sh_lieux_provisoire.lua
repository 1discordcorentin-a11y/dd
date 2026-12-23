-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/sh_lieux_provisoire.lua

















local carte = KvnEtoile.Lieux


local revision = game.GetMapVersion and game.GetMapVersion() or nil
if carte and not carte.provisoire then
	local ok = game.GetMap() == carte.carte and (revision == nil or revision >= (carte.revision or 0))
	local socle = carte.coffre and carte.coffre.socle
	if ok and socle then
		ok = bit.band(util.PointContents(socle.pos + Vector(0, 0, 40)), CONTENTS_SOLID) == 0
	end
	if ok then
		MsgN("[KAVEN] Étoile : lieux de la carte (sous-sol, révision " .. tostring(revision or "?") .. ")")
		return
	end
	MsgN("[KAVEN] Étoile : la carte n'a pas le sous-sol du casse (révision " .. tostring(revision or "?")
		.. ") : chambre forte provisoire dans la salle")
	KvnEtoile.LieuxCarte = carte
	KvnEtoile.Lieux = nil
end
if KvnEtoile.Lieux then return end

local function P(x, y, z, lacet) return { pos = Vector(x, y, z), ang = Angle(0, lacet or 0, 0) } end

KvnEtoile.Lieux = {
	provisoire = true,
	carte = "rp_rockford_kaven",

	cerveau = P(-8560, 880, 8, 180),
	camionnette = P(-8470, 960, 8, 90),
	planque = P(9240, -6420, 72, 180),
	liberation = P(-10176, 1620, 8, 90),

	casino = {
		salle = { min = Vector(-11568, 712, 0), max = Vector(-8784, 1416, 376) },
		porte = "casino_entree",
		caisse = "casino_caisse",
		porte_caisse = Vector(-8884, 1306, 70),
		piece_caisse = { min = Vector(-8980, 1060, 0), max = Vector(-8784, 1302, 160) },
		etoile = "casino_etoile",
		centre = Vector(-10176, 1060, 120),
	},


	rideaux = {
		{ nom = "ouest",  min = Vector(-11568, 1450, 16), max = Vector(-10752, 1458, 376) },
		{ nom = "milieu", min = Vector(-10720, 1450, 16), max = Vector(-9632, 1458, 520) },
		{ nom = "est",    min = Vector(-9600, 1450, 16),  max = Vector(-8784, 1458, 376) },
	},

	ascenseur = {
		casino = { porte = P(-8788, 1190, 16, 180), zone = { min = Vector(-8980, 1060, 0), max = Vector(-8784, 1302, 160) },
			arrivee = { P(-8840, 1150, 17, 180), P(-8840, 1210, 17, 180), P(-8900, 1150, 17, 180), P(-8900, 1210, 17, 180),
				P(-8960, 1150, 17, 180), P(-8960, 1210, 17, 180) } },
		cabine = { zone = { min = Vector(-11000, 1280, 0), max = Vector(-10860, 1400, 160) },
			places = { P(-10960, 1310, 17, 0), P(-10960, 1370, 17, 0), P(-10900, 1310, 17, 0), P(-10900, 1370, 17, 0),
				P(-10930, 1340, 17, 0), P(-10875, 1340, 17, 0) },
			porte = P(-10862, 1340, 16, 0) },
		sous_sol = { porte = P(-11000, 1250, 16, 270), zone = { min = Vector(-11100, 1150, 0), max = Vector(-10900, 1270, 160) },
			arrivee = { P(-11040, 1200, 17, 270), P(-10980, 1200, 17, 270), P(-10920, 1200, 17, 270),
				P(-11040, 1160, 17, 270), P(-10980, 1160, 17, 270), P(-10920, 1160, 17, 270) } },
	},

	coffre = {
		porte = {
			cadre = P(-11540, 1000, 16, 0),
			battant = { pos = Vector(-11536, 1000, 16), ang = Angle(0, 0, 0), charniere = Vector(-11536, 940, 16) },
			volant = P(-11530, 1000, 80, 0),
			verrous = {},
		},
		lance = P(-11528, 1000, 70, 0),
		interieur = { min = Vector(-11568, 760, 0), max = Vector(-11250, 1240, 200) },
		pieces = {},
		socle = P(-11420, 1000, 16, 0),
	},

	escalier = { bas = P(-11520, 760, 16, 90), haut = P(-9560, 780, 761, 0) },

	toit = {
		porte = P(-9580, 760, 760, 0),
		arrivee = { P(-9540, 800, 761, 0), P(-9540, 860, 761, 0), P(-9480, 800, 761, 0), P(-9480, 860, 761, 0) },
		zone = { min = Vector(-9616, 712, 740), max = Vector(-8784, 1448, 900) },
		aire = P(-9200, 1080, 760, 180),
		police = { porte = P(-8770, 900, 8, 0),
			arrivee = { P(-8840, 1390, 761, 180), P(-8900, 1390, 761, 180), P(-8840, 1330, 761, 180) } },
	},

	helico = {
		approche = { Vector(-5200, -2600, 2600), Vector(-7400, -800, 1900), Vector(-8700, 600, 1250), Vector(-9200, 1080, 940) },
		depart = { Vector(-9200, 1080, 940), Vector(-9000, 900, 1300), Vector(-6500, -1800, 2200), Vector(-1500, -6000, 2800) },
	},

	cameras = {
		{ nom = "Salle, ouest", pos = Vector(-11540, 735, 340), ang = Angle(25, 35, 0) },
		{ nom = "Salle, est",   pos = Vector(-8810, 735, 340),  ang = Angle(25, 145, 0) },
		{ nom = "Caisse",       pos = Vector(-8800, 1075, 150), ang = Angle(30, 135, 0) },
		{ nom = "Toit",         pos = Vector(-8800, 730, 880),  ang = Angle(25, 135, 0) },
	},

	ecrans = {
		facade = { pos = Vector(-10176, 1470, 330), ang = Angle(0, 180, 90), l = 420, h = 200 },
	},

	alarmes = { Vector(-10900, 1060, 300), Vector(-10176, 1060, 440), Vector(-9400, 1060, 300) },
}


do
	local pieces = KvnEtoile.Lieux.coffre.pieces
	for i = 0, 5 do
		for j = 0, 3 do
			pieces[#pieces + 1] = { pos = Vector(-11500 + i * 40, 800 + j * 18, 52), ang = Angle(0, 90, 0),
				genre = (j % 2 == 0) and "lingot" or "liasse" }
			pieces[#pieces + 1] = { pos = Vector(-11500 + i * 40, 1200 - j * 18, 52), ang = Angle(0, 270, 0),
				genre = (j % 2 == 0) and "liasse" or "lingot" }
		end
	end
end

