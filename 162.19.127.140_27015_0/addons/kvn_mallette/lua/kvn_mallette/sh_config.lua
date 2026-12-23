-- oink.industries
-- lua source: addons/kvn_mallette/lua/kvn_mallette/sh_config.lua












KvnMallette = KvnMallette or {}
local M = KvnMallette

M.Version = "1.0.0"


M.FERMEE, M.OUVERTE, M.VIDE, M.REFERMEE = 0, 1, 2, 3




M.CvActif = CreateConVar("kvn_mallette_actif", "1", { FCVAR_REPLICATED, FCVAR_ARCHIVE },
	"Mallette du Vendeur d'armes : 1 = l'arme achetée arrive en mallette, 0 = au sol comme avant")
M.CvTuiles = CreateConVar("kvn_mallette_tuiles", "1", { FCVAR_REPLICATED, FCVAR_ARCHIVE },
	"Mallette longue : 1 = tuiles (mousse régulière), 0 = étirement")





M.Armes = {
	arc9_go_glock        = { format = "courte" },
	arc9_go_elite_single = { format = "courte" },
	arc9_go_deagle       = { format = "courte" },
	arc9_go_mac10        = { format = "courte" },
	arc9_go_mp7          = { format = "courte" },
	arc9_go_usp          = { format = "courte" },
	arc9_go_mp9          = { format = "courte" },
	arc9_go_sawedoff     = { format = "courte" },
	arc9_go_famas        = { format = "longue" },
	arc9_go_xm1014       = { format = "longue" },
	arc9_go_ak47         = { format = "longue" },
	arc9_go_nova         = { format = "longue" },
	arc9_go_scout        = { format = "longue", pose = { decal = Vector(0, 3, 0) } },
	arc9_go_m4a1         = { format = "longue" },
	arc9_go_awp          = { format = "longue" },
}













local STERLING = "models/sterling/ubs_briefcase.mdl"
local MATIERE = {
	nom = "coque",
	remplace = "ubs_briefcase_main",
	parametres = {
		["$basetexture"] = "sterling/ubs_briefcase_main",
		["$bumpmap"] = "sterling/ubs_briefcase_norm",
		["$color2"] = "[0.62 0.65 0.7]",
		["$phong"] = "1",
		["$phongboost"] = "0.55",
		["$phongexponent"] = "40",
		["$phongfresnelranges"] = "[0.25 0.65 1]",
		["$envmap"] = "env_cubemap",
		["$normalmapalphaenvmapmask"] = "1",
		["$envmaptint"] = "[0.035 0.035 0.04]",
		["$rimlight"] = "1",
		["$rimlightexponent"] = "10",
		["$rimlightboost"] = "0.6",
	},
}
M.Formats = {
	courte = {
		modele = STERLING,
		materiau = MATIERE,
		groupes = { [1] = 0, [2] = 0 },
		boite = { Vector(-9.7, -14.2, -3.7), Vector(10.0, 14.2, 3.7) },
		lacet = 180,
		ouverture = { type = "seq", sequence = "open" },
		arme = { pos = Vector(-0.1, 0, -1.95), ang = Angle(0, 90, 0), longueur = 25 },
		poignee = { pos = Vector(10.8, 0, 1.3), ang = Angle(0, 90, 90) },
		masse = 8,
	},
	longue = {
		modele = STERLING,
		materiau = MATIERE,
		groupes = { [1] = 0, [2] = 0 },


		allonge = { axe = "y", longueur = 30, debut = 6.34, fin = 7.43, source = { -5.2, 5.2 }, os_poignee = "ubs_handle" },
		boite = { Vector(-9.7, -29.2, -3.7), Vector(10.0, 29.2, 3.7) },
		lacet = 180,
		ouverture = { type = "seq", sequence = "open" },


		arme = { pos = Vector(-0.1, 5.5, -1.95), ang = Angle(0, 90, 0), longueur = 54 },
		poignee = { pos = Vector(10.8, 0, 1.3), ang = Angle(0, 90, 90) },
		masse = 13,
	},
}



M.Temps = {
	fermoirs = 0.34,
	ouverture = 0.49,
	prenable = 1.15,
	fermeture = 0.30,
	videAvantFermer = 1.2,
	disparition = 10,
	fondu = 1.0,
	maintien = 0.45,
}
M.Lenteur = { courte = 1, longue = 1.15 }

M.Distance = 96
M.DistanceMax = 130
M.MaxParVendeur = 8





M.Niveau = 65
M.Grave = { courte = 1, longue = 0.92 }
M.Sons = {
	ouvrir = {
		{ 0.00, "weapons/shotgun/shotgun_empty.wav", 100, 0.64 },
		{ 0.14, "weapons/shotgun/shotgun_empty.wav", 108, 0.74 },
		{ 0.23, "items/ammocrate_open.wav", 115, 0.51 },
		{ 0.36, "physics/plastic/plastic_box_scrape_smooth_loop1.wav", 140, 0.17, boucle = 0.22 },
		{ 0.64, "physics/plastic/plastic_box_impact_soft2.wav", 110, 0.24 },
	},
	prendre = {
		{ 0.00, "npc/metropolice/gear4.wav", 105, 0.41 },
		{ 0.00, "physics/cardboard/cardboard_box_impact_soft2.wav", 140, 0.32 },
		{ 0.02, "weapons/iceaxe/iceaxe_swing1.wav", 125, 0.20 },
	},
	fermer = {
		{ 0.20, "items/ammocrate_close.wav", 108, 0.69 },
		{ 0.29, "physics/plastic/plastic_box_impact_hard1.wav", 100, 0.23 },
		{ 0.48, "weapons/shotgun/shotgun_empty.wav", 92, 0.55 },
		{ 0.62, "weapons/shotgun/shotgun_empty.wav", 96, 0.56 },
	},
	porter = {
		{ 0.00, "physics/plastic/plastic_box_impact_soft1.wav", 100, 0.45 },
		{ 0.00, "npc/combine_soldier/gear5.wav", 98, 0.30 },
	},
	poser = {
		{ 0.00, "physics/plastic/plastic_box_impact_hard1.wav", 100, 0.35 },
	},
}




local function exclureDuSac()
	local ic = KvnInv and KvnInv.Config
	if ic and ic.ClassesInterdites then
		ic.ClassesInterdites["kvn_mallette"] = true
		ic.ClassesInterdites["kvn_mallette_main"] = true
	end
end
exclureDuSac()
hook.Add("InitPostEntity", "kvn_mallette_sac", function() exclureDuSac() end)

