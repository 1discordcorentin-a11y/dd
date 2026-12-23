-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/23-voitures-police.lua













































KAVEN = KAVEN or {}
KAVEN.VoituresPolice = KAVEN.VoituresPolice or {}
local VP = KAVEN.VoituresPolice




local BLEU = { r = 8, g = 0, b = 255, a = 0 }
local function eclat(x, y, z, decalage, largeur, hauteur)
	return { Sprite = { Color = BLEU, Width = largeur or 50, Height = hauteur or 30, Position = Vector(x, y, z),
		ActiveTime = 0.1, HiddenTime = 0.3, OffsetTime = decalage or 0 } }
end




local SANS_ECLAT = { {} }













VP.Liste = {

	kvn_police_octavia = {
		nom = "Skoda Octavia banalisée",
		modele = "models/crsk_autos/skoda/octavia_vrs_2018.mdl",
		script = "scripts/vehicles/crsk_autos/crsk_skoda_octavia_vrs_2018.txt",

		skin = 0,

		groupes = { [3] = 1, [5] = 2, [11] = 3 },
		props = {
			{ modele = "models/w4nou/french_license_plate_front.mdl", pos = Vector(0, 116, 22), ang = Angle(0, 0, 0), echelle = 0.9, matiere = "models/raytor/fq-775-lb" },
			{ modele = "models/w4nou/french_license_plate_front.mdl", pos = Vector(-0.2, -111.8, 39), ang = Angle(0, 180, 18), echelle = 0.9, matiere = "models/raytor/fq-775-lb" },
		},

		gyrophares = { eclat(-10, 114.2, 27, 0), eclat(10, 114.2, 27, 0.2), eclat(-6, 47.8, 49, 0.2, 40, 20), eclat(6, 47.8, 49, 0, 40, 20) },

		moteur = { puissance = 1.15, vitesse = 1.15 },
	},












	kvn_gn_duster = {
		nom = "Dacia Duster Gendarmerie",
		modele = "models/lonewolfie/dacia_duster.mdl",
		script = "scripts/vehicles/kaven/gn_duster_v2.txt",
		categorie = "KAVEN - Gendarmerie",
		skin = 12,
		sirene = "gendarmerie",
		contenu = true,
		gyrophares = {
			eclat(-10, -22.75, 81, 0, 46, 26), eclat(10, -22.75, 81, 0.2, 46, 26),
			eclat(-11.15, 94.5, 35.06, 0.2, 40, 24), eclat(11.15, 94.5, 35.06, 0, 40, 24),
			eclat(0, -89.03, 69.86, 0.1, 40, 20),
		},





		moteur = { puissance = 1.84, vitesse = 1.47, freins = 1.4 },
	},









	kvn_gn_kuga = {
		nom = "Ford Kuga Gendarmerie",
		modele = "models/dannio/kugaescape.mdl",
		script = "scripts/vehicles/dannio/kugaescape.txt",
		categorie = "KAVEN - Gendarmerie",
		skin = 5,
		sirene = "gendarmerie",
		contenu = true,
		gyrophares = {
			eclat(-10, -20, 84, 0, 46, 26), eclat(10, -20, 84, 0.2, 46, 26),
			eclat(-17.2, 114, 37.6, 0.2, 40, 24), eclat(17.2, 114, 37.6, 0, 40, 24),
		},
		moteur = { puissance = 1.725, vitesse = 1.4375, freins = 1.3 },
		suspension = { ressort = 2.5 },
	},















	kvn_gn_m5 = {
		nom = "BMW M5 Competition Gendarmerie",
		modele = "models/rwcars/2021_m5_competition.mdl",
		script = "scripts/vehicles/rwcars/2021_m5_competition.txt",
		categorie = "KAVEN - Gendarmerie",
		sirene = "gendarmerie",
		contenu = true,
		partage = true,
		requis = { "materials/kaven/m5gn/carrosserie.vmt", "models/kaven/psig/rampe_5008.mdl", "models/w4nou/whelen_tir3.mdl" },

		uv_temoin = { octet = 480104, u = 0.518593, v = 0.076923 },
		couleur = Color(255, 255, 255),
		groupes = { [43] = 0 },
		sousmateriaux = { skin = "kaven/m5gn/carrosserie" },









		gyrophares = SANS_ECLAT,
		feux3d = {
			modules = {
				{ type = "vega", pos = Vector(0, -9, 89.81), ang = Angle(0, 180, 3.5), echelle = 0.93 },
				{ type = "tir3", pos = Vector(-11.5, 117.3, 44.5), ang = Angle(0, 0, 0), echelle = 0.7, phase = "B" },
				{ type = "tir3", pos = Vector(11.5, 117.3, 44.5), ang = Angle(0, 0, 0), echelle = 0.7, phase = "A" },
				{ type = "tir3", pos = Vector(-11, 22, 79), ang = Angle(0, 0, 0), phase = "A" },
				{ type = "tir3", pos = Vector(11, 22, 79), ang = Angle(0, 0, 0), phase = "B" },
				{ type = "tir3", pos = Vector(-11, -61.4, 80.1), ang = Angle(0, 180, 0), phase = "A" },
				{ type = "tir3", pos = Vector(11, -61.4, 80.1), ang = Angle(0, 180, 0), phase = "B" },
			},
			lumieres = {

				{ pos = Vector(-34, -9, 100), phase = "A", taille = 800, force = 5 },
				{ pos = Vector(34, -9, 100), phase = "B", taille = 800, force = 5 },
				{ pos = Vector(0, 160, 50), taille = 600, force = 4 },
				{ pos = Vector(0, -140, 80), taille = 650, force = 4 },
			},
		},
	},






	kvn_gn_r1250rt = {
		nom = "BMW R 1250 RT PSIG",
		modele = "models/azok30/victor_moto.mdl",
		script = "scripts/vehicles/kaven/kvn_gn_r1250rt.txt",
		categorie = "KAVEN - Gendarmerie",
		skin = 0,
		couleur = Color(255, 255, 255),
		sirene = "gendarmerie",
		contenu = true,
		peinture = { cherche = "^skin$", materiau = "kaven/motards/r1250rt_livree" },
		gyrophares = {
			eclat(-7, 42, 35, 0, 26, 18), eclat(7, 42, 35, 0.2, 26, 18),
			eclat(-15, -49, 44, 0.2, 30, 20), eclat(15, -49, 44, 0, 30, 20),
		},




		camera = {
			hauteur = 44,
			distance = 160,
			plongee = 9,
			retard = 0.15,




			oeil = Vector(0, -2, 10),
		},

		svmod = {
			Seats = {
				{ Position = Vector(0, -12, 32), Angles = Angle(0, 0, 0) },
				{ Position = Vector(0, -30, 36), Angles = Angle(0, 0, 0) },
			},
			Parts = {
				{ Type = "wheel_fl", WheelID = 1, Health = 40, Position = Vector(0, 31.5, 14.5), Angles = Angle(0, -90, 90) },
				{ Type = "wheel_fr", WheelID = 2, Health = 40, Position = Vector(0, 31.5, 14.5), Angles = Angle(0, 90, -90) },
				{ Type = "wheel_rl", WheelID = 3, Health = 40, Position = Vector(0, -35.8, 14.4), Angles = Angle(0, -90, 90) },
				{ Type = "wheel_rr", WheelID = 4, Health = 40, Position = Vector(0, -35.8, 14.4), Angles = Angle(0, 90, -90) },
				{ Type = "engine", Health = 40, Position = Vector(0, 5, 18), Angles = Angle(-90, 180, 0) },
			},
			Headlights = {
				{ Sprite = { Size = 30, Width = 34, Height = 34, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(0, 34, 38) } },
			},
			Back = {
				BrakeLights = {
					{ Sprite = { Size = 30, Width = 20, Height = 20, Color = { r = 255, g = 0, b = 0, a = 255 }, Position = Vector(0, -51, 41) } },
				},
				ReversingLights = {},
			},
			Blinkers = { LeftLights = {}, RightLights = {} },
			Fuel = { Capacity = 25, Consumption = 2 },
			FlashingLights = {},
			Sounds = { Horn = "light" },
		},
	},











	kvn_psig_5008 = {
		nom = "Peugeot 5008 du PSIG",
		modele = "models/w4nou/peugeot_5008_2021.mdl",
		script = "scripts/vehicles/kaven/kvn_psig_5008.txt",
		categorie = "KAVEN - Gendarmerie",
		skin = 9,
		groupes = { [8] = 1, [9] = 1 },
		sirene = "gendarmerie",
		contenu = true,

		partage = true,
		peinture = { cherche = "plaque$", materiau = "kaven/psig/vehicules/plaque_5008" },

		props = {
			{ modele = "models/w4nou/antenne.mdl", pos = Vector(0, -60, 76), ang = Angle(0, 90, 0) },
		},
		gyrophares = SANS_ECLAT,




		feux3d = {
			modules = {
				{ type = "vega", pos = Vector(0, -10, 81), ang = Angle(0, 180, 3), echelle = 1.11 },
				{ type = "tir3", pos = Vector(-10, 118.3, 35), ang = Angle(0, 8, 0), phase = "B" },
				{ type = "tir3", pos = Vector(10, 118.3, 35), ang = Angle(0, -8, 0), phase = "A" },
			},
			lumieres = {
				{ pos = Vector(-26, -10, 96), phase = "A", taille = 850, force = 7 },
				{ pos = Vector(26, -10, 96), phase = "B", taille = 850, force = 7 },
				{ pos = Vector(0, 150, 34), taille = 600, force = 5 },
			},
		},


		svmod = {
			Seats = {
				{ Position = Vector(-19.5, -2, 31), Angles = Angle(0, 0, 0) },
				{ Position = Vector(19.5, -2, 31), Angles = Angle(0, 0, 0) },
				{ Position = Vector(-19.5, -38, 33), Angles = Angle(0, 0, 0) },
				{ Position = Vector(19.5, -38, 33), Angles = Angle(0, 0, 0) },
			},
			Parts = {
				{ Type = "wheel_fl", WheelID = 1, Health = 50, Position = Vector(-42, 74, 19), Angles = Angle(0, -90, 90) },
				{ Type = "wheel_fr", WheelID = 2, Health = 50, Position = Vector(42, 74, 19), Angles = Angle(0, 90, -90) },
				{ Type = "wheel_rl", WheelID = 3, Health = 50, Position = Vector(-42, -70, 19), Angles = Angle(0, -90, 90) },
				{ Type = "wheel_rr", WheelID = 4, Health = 50, Position = Vector(42, -70, 19), Angles = Angle(0, 90, -90) },
				{ Type = "engine", Health = 50, Position = Vector(0, 95, 38), Angles = Angle(-90, 180, 0) },
			},
			Headlights = {
				{ Sprite = { Size = 30, Width = 40, Height = 40, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(-31, 113, 44) } },
				{ Sprite = { Size = 30, Width = 40, Height = 40, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(31, 113, 44) } },
			},
			Back = {
				BrakeLights = {
					{ Sprite = { Size = 30, Width = 25, Height = 25, Color = { r = 255, g = 0, b = 0, a = 255 }, Position = Vector(-33, -106, 48) } },
					{ Sprite = { Size = 30, Width = 25, Height = 25, Color = { r = 255, g = 0, b = 0, a = 255 }, Position = Vector(33, -106, 48) } },
				},
				ReversingLights = {
					{ Sprite = { Size = 30, Width = 15, Height = 15, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(-30, -107, 44) } },
					{ Sprite = { Size = 30, Width = 15, Height = 15, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(30, -107, 44) } },
				},
			},
			Blinkers = { LeftLights = {}, RightLights = {} },
			Fuel = { Capacity = 60, Consumption = 3 },
			FlashingLights = {},
			Sounds = { Horn = "normal" },
		},
	},








	kvn_gign_f150 = {
		nom = "Ford F150 du GIGN",
		modele = "models/lb/ford/ford_f150.mdl",
		script = "scripts/vehicles/lb/2020_f150.txt",
		categorie = "KAVEN - GIGN",
		skin = 5,
		groupes = { [3] = 1 },
		contenu = true,


		partage = true,
		gyrophares = {


			eclat(-12, 20, 101, 0, 46, 26), eclat(12, 20, 101, 0.2, 46, 26),
			eclat(-21.7, 132.5, 51.55, 0.2, 40, 24), eclat(21.7, 132.5, 51.55, 0, 40, 24),
		},


		svmod = {
			Seats = {
				{ Position = Vector(-21, 16, 44), Angles = Angle(0, 0, 0) },
				{ Position = Vector(21, 16, 44), Angles = Angle(0, 0, 0) },
				{ Position = Vector(-21, -26, 46), Angles = Angle(0, 0, 0) },
				{ Position = Vector(21, -26, 46), Angles = Angle(0, 0, 0) },
			},
			Parts = {
				{ Type = "wheel_fl", WheelID = 1, Health = 50, Position = Vector(-51.7, 96.3, 24.2), Angles = Angle(0, -90, 90) },
				{ Type = "wheel_fr", WheelID = 2, Health = 50, Position = Vector(51.6, 96.3, 24.2), Angles = Angle(0, 90, -90) },
				{ Type = "wheel_rl", WheelID = 3, Health = 50, Position = Vector(-51.7, -82, 24.2), Angles = Angle(0, -90, 90) },
				{ Type = "wheel_rr", WheelID = 4, Health = 50, Position = Vector(51.6, -82, 24.2), Angles = Angle(0, 90, -90) },
				{ Type = "engine", Health = 50, Position = Vector(0, 112, 48), Angles = Angle(-90, 180, 0) },
			},
			Headlights = {
				{ Sprite = { Size = 30, Width = 40, Height = 40, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(-33, 136, 50) } },
				{ Sprite = { Size = 30, Width = 40, Height = 40, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(33, 136, 50) } },
			},
			Back = {
				BrakeLights = {
					{ Sprite = { Size = 30, Width = 25, Height = 25, Color = { r = 255, g = 0, b = 0, a = 255 }, Position = Vector(-45, -140, 52) } },
					{ Sprite = { Size = 30, Width = 25, Height = 25, Color = { r = 255, g = 0, b = 0, a = 255 }, Position = Vector(45, -140, 52) } },
				},
				ReversingLights = {
					{ Sprite = { Size = 30, Width = 15, Height = 15, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(-45, -140, 46) } },
					{ Sprite = { Size = 30, Width = 15, Height = 15, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(45, -140, 46) } },
				},
			},
			Blinkers = {},
			Horn = { Sound = "heavy" },
			Fuel = { Capacity = 80, Consumption = 4 },
			FlashingLights = {},
			Sounds = {},
		},
	},











	kvn_gign_lc200 = {
		nom = "Toyota Land Cruiser du GIGN",
		modele = "models/crsk_autos/toyota/landcruiser_200_2013_black.mdl",


		script = "scripts/vehicles/kaven/kvn_gign_lc200_origine.txt",
		categorie = "KAVEN - GIGN",
		skin = 8,
		couleur = Color(255, 255, 255),



		groupes = { [3] = 1, [4] = 2, [6] = 1, [7] = 0, [9] = 1, [11] = 2, [13] = 2, [16] = 1, [17] = 1, [18] = 2 },


		peintures = {
			{ cherche = "^steklo$", materiau = "kaven/psig/vehicules/vitre_parebrise" },
			{ cherche = "^material__50per$", materiau = "kaven/psig/vehicules/vitre_teintee" },
			{ cherche = "^material__bunker$", materiau = "kaven/psig/vehicules/vitre_noire" },
		},

		props = {
			{ modele = "models/w4nou/french_license_plate_front.mdl", pos = Vector(0, 130.6, 30.5), ang = Angle(0, 0, 0), echelle = 0.9, matiere = "kaven/psig/vehicules/plaque_gign" },
			{ modele = "models/w4nou/antenne.mdl", pos = Vector(0, -72, 92.6), ang = Angle(0, 90, 0) },
		},
		contenu = true,

		partage = true,
		gyrophares = SANS_ECLAT,





		feux3d = {
			modules = {
				{ type = "tir3", pos = Vector(-14, 123.2, 50), ang = Angle(0, 10, 0), phase = "A" },
				{ type = "tir3", pos = Vector(14, 123.2, 50), ang = Angle(0, -10, 0), phase = "B" },
				{ type = "tir3", pos = Vector(-13, 35.2, 80.8), ang = Angle(0, 0, 0), phase = "B" },
				{ type = "tir3", pos = Vector(13, 35.2, 80.8), ang = Angle(0, 0, 0), phase = "A" },
				{ type = "tir3", pos = Vector(-15, -98, 80.5), ang = Angle(0, 180, 0), phase = "A" },
				{ type = "tir3", pos = Vector(15, -98, 80.5), ang = Angle(0, 180, 0), phase = "B" },
			},
			lumieres = {
				{ pos = Vector(0, 155, 55), taille = 750, force = 7 },
				{ pos = Vector(0, -128, 84), taille = 700, force = 6 },
			},
		},

		svmod = {
			Seats = {
				{ Position = Vector(-21, 10, 46), Angles = Angle(0, 0, 0) },
				{ Position = Vector(21, 10, 46), Angles = Angle(0, 0, 0) },
				{ Position = Vector(-21, -28, 48), Angles = Angle(0, 0, 0) },
				{ Position = Vector(21, -28, 48), Angles = Angle(0, 0, 0) },
			},
			Parts = {
				{ Type = "wheel_fl", WheelID = 1, Health = 80, Position = Vector(-41, 82.5, 19.5), Angles = Angle(0, -90, 90) },
				{ Type = "wheel_fr", WheelID = 2, Health = 80, Position = Vector(41, 82.5, 19.5), Angles = Angle(0, 90, -90) },
				{ Type = "wheel_rl", WheelID = 3, Health = 80, Position = Vector(-41, -55.5, 19.5), Angles = Angle(0, -90, 90) },
				{ Type = "wheel_rr", WheelID = 4, Health = 80, Position = Vector(41, -55.5, 19.5), Angles = Angle(0, 90, -90) },
				{ Type = "engine", Health = 80, Position = Vector(0, 100, 50), Angles = Angle(-90, 180, 0) },
			},
			Headlights = {
				{ Sprite = { Size = 30, Width = 40, Height = 40, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(-35, 115, 49) } },
				{ Sprite = { Size = 30, Width = 40, Height = 40, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(35, 115, 49) } },
			},
			Back = {
				BrakeLights = {
					{ Sprite = { Size = 30, Width = 25, Height = 25, Color = { r = 255, g = 0, b = 0, a = 255 }, Position = Vector(-41, -107, 58) } },
					{ Sprite = { Size = 30, Width = 25, Height = 25, Color = { r = 255, g = 0, b = 0, a = 255 }, Position = Vector(41, -107, 58) } },
				},
				ReversingLights = {
					{ Sprite = { Size = 30, Width = 15, Height = 15, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(-41, -108, 52) } },
					{ Sprite = { Size = 30, Width = 15, Height = 15, Color = { r = 255, g = 255, b = 255, a = 255 }, Position = Vector(41, -108, 52) } },
				},
			},
			Blinkers = { LeftLights = {}, RightLights = {} },
			Fuel = { Capacity = 90, Consumption = 4 },
			FlashingLights = {},
			Sounds = { Horn = "heavy" },
		},
	},










	kvn_ambulance = {
		nom = "Ambulance du SAMU",
		modele = "models/lonewolfie/ford_f350_ambu.mdl",
		script = "scripts/vehicles/lwcars/ford_f350_ambu.txt",
		skin = 12,
		categorie = "KAVEN - Secours",
		sirene = "french_ambulance",
	},










	kvn_pompiers_fpt = {
		nom = "Fourgon pompe-tonne (FPT)",
		modele = "models/azok30/renault_midlum_fpt.mdl",
		script = "scripts/vehicles/azok30/renault_midlum_fpt.txt",
		categorie = "KAVEN - Pompiers",
		sirene = "french_firetruck",
		peinture = { cherche = "renault_midlum_rouge$", materiau = "!kvn_pompiers_rouge" },
		moteur = { vitesse = 0.55 },
	},
	kvn_pompiers_fptsr = {
		nom = "Fourgon secours routier (FPTSR)",
		modele = "models/azok30/renault_midlum_fptsr.mdl",
		script = "scripts/vehicles/azok30/renault_midlum_fptsr.txt",
		categorie = "KAVEN - Pompiers",
		sirene = "french_firetruck",
		peinture = { cherche = "renault_midlum_rouge$", materiau = "!kvn_pompiers_rouge" },
		moteur = { vitesse = 0.6 },
	},
}






local function requisPresents(v)
	for _, f in ipairs(v.requis or {}) do
		if not file.Exists(f, "GAME") then return false end
	end
	return true
end


local function uvBonnes(v)
	local t = v.uv_temoin
	if not t then return true end
	local f = file.Open((string.gsub(string.lower(v.modele), "%.mdl$", ".vvd")), "rb", "GAME")
	if not f then return false end
	f:Seek(t.octet)
	local u, w = f:ReadFloat(), f:ReadFloat()
	f:Close()
	local ok = u ~= nil and w ~= nil and math.abs(u - t.u) < 1e-4 and math.abs(w - t.v) < 1e-4
	if not ok then
		MsgC(Color(255, 209, 102), "[KAVEN] voitures de police : " .. tostring(v.nom) .. " attend le .vvd aux UV refaites (paquet a republier) : pas declaree.\n")
	end
	return ok
end

local function contenuPresent(v)
	if not (SERVER and v.contenu) then return true end
	return file.Exists(string.lower(v.modele), "GAME") and file.Exists(string.lower(v.script), "GAME")
		and requisPresents(v) and uvBonnes(v)
end



VP.ParModele = {}
for classe, v in pairs(VP.Liste) do
	v.classe = classe
	if not v.partage then VP.ParModele[string.lower(v.modele)] = v end
	if contenuPresent(v) then
		list.Set("Vehicles", classe, {
			Name = v.nom,
			Class = "prop_vehicle_jeep",
			Category = v.categorie or "KAVEN - Police",
			Author = "KAVEN",
			Model = v.modele,
			KeyValues = { vehiclescript = v.script },
		})
	else
		MsgC(Color(255, 209, 102), "[KAVEN] voitures de police : " .. classe .. " sans son contenu (kvn_gendarmerie_contenu), pas en vente.\n")
	end
end



function VP.DeVehicule(ent)
	if not IsValid(ent) then return nil end
	local c = ent:GetNW2String("kvn_vp", "")
	if c ~= "" and VP.Liste[c] then return VP.Liste[c] end
	return VP.ParModele[string.lower(ent:GetModel() or "")]
end











VP.Familles = {
	kvn_brabus_mocro = {
		nom = "Brabus de la Mocro",
		modele = "models/ctvehicles/mercedes/w213_brabus.mdl",
		script = "scripts/vehicles/ctvehicles/ctv_mercedes_w213_brabus.txt",
	},




	kvn_m5cs_marabunta = {
		nom = "BMW M5 CS de La Marabunta",
		modele = "models/rwcars/m5cs.mdl",
		script = file.Exists("scripts/vehicles/kaven/m5cs_doux.txt", "GAME") and "scripts/vehicles/kaven/m5cs_doux.txt" or "scripts/vehicles/rwcars/m5cs.txt",
		contenu = true,
	},


	kvn_g700_ladepop = {
		nom = "Brabus G700 de Ladepop",
		modele = "models/rwcars/g700.mdl",
		script = "scripts/vehicles/rwcars/g700.txt",
		contenu = true,
	},




	kvn_m750li_mache = {
		nom = "BMW M750Li de la Famille Mache",
		modele = "models/rwcars/bmw_750_li.mdl",
		script = "scripts/vehicles/rwcars/bmw_750_li.txt",
		contenu = true,
	},






	kvn_camaro_ledoux = {
		nom = "Camaro ZL1 de la Famille Ledoux",
		modele = "models/sentry/17camaro.mdl",
		script = "scripts/vehicles/ledoux/camaro_zl1_ledoux.txt",
		contenu = true,
	},




	kvn_raptor_blackmafia = {
		nom = "VelociRaptor 6x6 de la Black Mafia",
		modele = "models/rwcars/velociraptor.mdl",
		script = "scripts/vehicles/rwcars/velociraptor.txt",
		contenu = true,
	},






	kvn_ramtrx_moustacho = {
		nom = "Dodge RAM TRX de la Crimson Moustacho",
		modele = "models/green/dodge/dodge_ram_trx.mdl",
		script = file.Exists("scripts/vehicles/kaven/kvn_ramtrx_moustacho.txt", "GAME") and "scripts/vehicles/kaven/kvn_ramtrx_moustacho.txt"
			or "scripts/vehicles/green/dodge_ram_trx.txt",
		contenu = true,
	},
}
for classe, v in pairs(VP.Familles) do
	if contenuPresent(v) then list.Set("Vehicles", classe, {
		Name = v.nom,
		Class = "prop_vehicle_jeep",
		Category = "KAVEN - Familles",
		Author = "KAVEN",
		Model = v.modele,
		KeyValues = { vehiclescript = v.script },
	}) end
end
















local sireneGendarmerie
local function sirene(nom)
	if nom ~= "gendarmerie" then return nom or "french_police" end
	if sireneGendarmerie == nil then
		for _, s in ipairs({ "french_gendarmerie", "kaven_gendarmerie", "french_police" }) do
			if s == "french_police" or file.Exists("sound/svmod/siren/" .. s .. ".wav", "GAME") then sireneGendarmerie = s break end
		end
	end
	return sireneGendarmerie
end

local function completer()
	if not (SVMOD and istable(SVMOD.Data)) then return end



	for _, v in pairs(VP.Liste) do
		local modele = string.lower(v.modele)
		if v.partage and istable(v.svmod) and not istable(SVMOD.Data[modele]) then
			local d = table.Copy(v.svmod)
			d.FlashingLights = {}
			SVMOD.Data[modele] = d
		end
	end
	for modele, v in pairs(VP.ParModele) do
		local d = SVMOD.Data[modele]

		if not istable(d) and istable(v.svmod) then
			d = table.Copy(v.svmod)
			SVMOD.Data[modele] = d
		end
		if istable(d) then
			if v.gyrophares then d.FlashingLights = table.Copy(v.gyrophares) end
			d.Sounds = istable(d.Sounds) and d.Sounds or {}
			d.Sounds.Siren = sirene(v.sirene)
		end
	end
end

local function brancherSVMod()
	if not (SVMOD and isfunction(SVMOD.Data_Load)) or SVMOD.KavenPolice then return end
	SVMOD.KavenPolice = true
	local charger = SVMOD.Data_Load
	SVMOD.Data_Load = function(self, fun, ...)

		return charger(self, function(...)
			completer()
			if fun then return fun(...) end
		end, ...)
	end
	completer()
end
brancherSVMod()






local function completerVoiture(veh)
	local v = VP.DeVehicule(veh)
	if not (v and v.partage and istable(veh.SV_Data)) or veh.SV_Data.KavenPartage then return end
	if v.gyrophares then veh.SV_Data.FlashingLights = table.Copy(v.gyrophares) end
	veh.SV_Data.Sounds = istable(veh.SV_Data.Sounds) and veh.SV_Data.Sounds or {}
	veh.SV_Data.Sounds.Siren = sirene(v.sirene)
	veh.SV_Data.KavenPartage = true
	if CLIENT then
		veh.SV_IsRendered = false




		if istable(veh.SV_States) and veh.SV_States.FlashingLights and (util.NetworkStringToID("SV_GetVehicleStates") or 0) ~= 0 then
			if veh.SV_FlashingLightSound then veh.SV_FlashingLightSound:Stop() end
			net.Start("SV_GetVehicleStates")
			net.WriteEntity(veh)
			net.SendToServer()
		end
	end
end
VP.CompleterVoiture = completerVoiture
hook.Add("SV_LoadVehicle", "kaven_voitures_police_partage", function(veh) completerVoiture(veh) end)

timer.Create("kaven_voitures_police_partage", 1, 0, function()
	for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
		if veh:GetNW2String("kvn_vp", "") ~= "" then completerVoiture(veh) end
	end
end)
hook.Add("Initialize", "kaven_voitures_police", function() brancherSVMod() end)
hook.Add("InitPostEntity", "kaven_voitures_police", function() brancherSVMod() end)













if CLIENT then
	local vue = { origin = Vector(), angles = Angle(), fov = 75, drawviewer = true }
	local centre, fin = Vector(), Vector()
	local resultat = {}
	local trace = { start = centre, endpos = fin, mins = Vector(-5, -5, -5), maxs = Vector(5, 5, 5), mask = MASK_SOLID_BRUSHONLY, output = resultat }
	local suivi, capSuivi, dernier = nil, 0, 0

	hook.Add("CalcView", "kaven_voitures_police_camera", function(ply, origine, angles, fov)
		local siege = ply:GetVehicle()
		if not IsValid(siege) or ply:GetViewEntity() ~= ply then return end
		local veh = isfunction(siege.SV_GetDriverSeat) and siege:SV_GetDriverSeat() or siege
		local v = IsValid(veh) and VP.DeVehicule(veh)
		local c = v and v.camera
		if not c then return end
		vue.fov = fov
		if not siege:GetThirdPersonMode() then
			if not c.oeil or siege ~= veh then return end
			vue.origin:Set(veh:LocalToWorld(c.oeil))
			vue.origin:Sub(veh:GetPos())
			vue.origin:Add(origine)
			vue.angles:Set(angles)
			vue.drawviewer = false
			return vue
		end

		local cap = veh:GetAngles().y
		local t = RealTime()
		if suivi ~= veh or t - dernier > 0.5 then capSuivi = cap end
		capSuivi = capSuivi + math.AngleDifference(cap, capSuivi) * (1 - math.exp(-math.Clamp(t - dernier, 0, 0.1) / c.retard))
		suivi, dernier = veh, t
		vue.angles:SetUnpacked(math.Clamp(angles.p + c.plongee, -70, 85), angles.y + math.AngleDifference(capSuivi, cap), 0)


		local z = veh:GetCameraDistance()
		if z <= 0 then
			z = 0.8
			veh:SetCameraDistance(z)
		end

		local d = math.Clamp(c.distance * z / 0.8, c.distance * 0.85, c.distance * 1.4)
		centre:Set(veh:GetPos())
		centre.z = centre.z + c.hauteur
		fin:Set(vue.angles:Forward())
		fin:Mul(-d)
		fin:Add(centre)
		util.TraceHull(trace)
		vue.origin:Set(resultat.HitPos)
		vue.drawviewer = true
		return vue
	end)
end



if SERVER then




	local matieresDe = {}
	local function matieres(ent)
		local mdl = string.lower(ent:GetModel() or "")
		local liste = matieresDe[mdl]
		if liste then return liste end
		liste = {}
		local f = file.Open(mdl, "rb", "GAME")
		if f then


			f:Seek(204)
			local n, debut = f:ReadLong(), f:ReadLong()
			if n and debut and n > 0 and n <= 256 then
				for k = 0, n - 1 do
					f:Seek(debut + k * 64)
					local o = f:ReadLong()
					if not o then break end
					f:Seek(debut + k * 64 + o)
					local octets = {}
					for _ = 1, 128 do
						local c = f:ReadByte()
						if not c or c == 0 then break end
						octets[#octets + 1] = c
					end
					liste[k + 1] = string.lower(string.char(unpack(octets)))
				end
			end
			f:Close()
		end
		if #liste == 0 then liste = ent:GetMaterials() or {} end
		matieresDe[mdl] = liste
		return liste
	end



	local function habiller(ent, v)
		ent:SetSkin(v.skin or 0)
		if v.couleur then ent:SetColor(v.couleur) end
		for groupe, valeur in pairs(v.groupes or {}) do ent:SetBodygroup(groupe, valeur) end



		for _, pe in ipairs(v.peintures or { v.peinture }) do
			local motifs = istable(pe.cherche) and pe.cherche or { pe.cherche }
			for i, m in ipairs(matieres(ent)) do
				for _, motif in ipairs(motifs) do
					if string.find(string.lower(m), motif) then ent:SetSubMaterial(i - 1, pe.materiau) break end
				end
			end
		end

		if v.sousmateriaux then
			for i, m in ipairs(matieres(ent)) do
				local nom = string.match(string.lower(m), "([^/\\]+)$")
				if v.sousmateriaux[nom] then ent:SetSubMaterial(i - 1, v.sousmateriaux[nom]) end
			end
		end

		if v.partage then
			ent:SetNW2String("kvn_vp", v.classe)
			completerVoiture(ent)
		end
		if ent.KavenPoliceProps then return end
		ent.KavenPoliceProps = true
		for _, p in ipairs(v.props or {}) do
			local prop = ents.Create("prop_dynamic")
			if IsValid(prop) then
				prop:SetModel(p.modele)
				prop:SetPos(ent:LocalToWorld(p.pos))
				prop:SetAngles(ent:LocalToWorldAngles(p.ang))
				prop:Spawn()
				prop:SetParent(ent)
				prop:SetSolid(SOLID_NONE)
				if p.echelle and p.echelle ~= 1 then prop:SetModelScale(p.echelle) end
				if p.matiere then prop:SetSubMaterial(0, p.matiere) end

				if p.skin then prop:SetSkin(p.skin) end
				for groupe, valeur in pairs(p.groupes or {}) do prop:SetBodygroup(groupe, valeur) end
				for i, m in pairs(p.sousmateriaux or {}) do prop:SetSubMaterial(i, m) end
			end
		end
	end
	VP.Habiller = habiller



	function VP.Moteur(ent, m)
		if ent.KavenMoteur or not isfunction(ent.GetVehicleParams) then return end
		local ok, p = pcall(ent.GetVehicleParams, ent)
		if not (ok and istable(p) and istable(p.engine)) then return end
		ent.KavenMoteur = true
		p.engine.horsepower = p.engine.horsepower * (m.puissance or 1)
		p.engine.maxSpeed = p.engine.maxSpeed * (m.vitesse or 1)
		if p.engine.boostMaxSpeed and p.engine.boostMaxSpeed > 0 then p.engine.boostMaxSpeed = p.engine.boostMaxSpeed * (m.vitesse or 1) end
		for _, axe in ipairs(p.axles or {}) do axe.brakeFactor = axe.brakeFactor * (m.freins or 1) end
		ent:SetVehicleParams(p)
	end






	function VP.Suspension(ent, s)
		if ent.KavenSuspension or not isfunction(ent.GetVehicleParams) then return end
		local ok, p = pcall(ent.GetVehicleParams, ent)
		if not (ok and istable(p) and istable(p.axles)) then return end
		ent.KavenSuspension = true
		local k = s.ressort or 1
		local a = math.sqrt(k)
		for _, axe in ipairs(p.axles) do
			local su = axe.suspension
			if istable(su) then
				su.springConstant = (su.springConstant or 0) * k
				su.springDamping = (su.springDamping or 0) * a
				su.springDampingCompression = (su.springDampingCompression or 0) * a
			end
		end
		ent:SetVehicleParams(p)
	end

	hook.Add("OnEntityCreated", "kaven_voitures_police", function(ent)
		if not ent:IsVehicle() then return end
		timer.Simple(0.5, function()
			if not IsValid(ent) then return end

			local c = isfunction(ent.GetVehicleClass) and ent:GetVehicleClass() or ""
			local v = (VP.Liste[c] and VP.Liste[c].partage and VP.Liste[c]) or VP.ParModele[string.lower(ent:GetModel() or "")]
			if v then
				habiller(ent, v)
				if v.moteur then VP.Moteur(ent, v.moteur) end
				if v.suspension then VP.Suspension(ent, v.suspension) end
			end
		end)
	end)
end

