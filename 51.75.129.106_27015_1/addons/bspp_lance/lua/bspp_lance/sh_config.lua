-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/sh_config.lua
BsppLance.Config = {
	MotsMetiers = {"pompier", "bspp", "sapeur"},
	ToutLeMonde = false,
	SuperAdmins = true,

	GroupesOutil = {["superadmin"] = true},

	DistanceUtilisation = 110,

	ToucheMenu = IN_WALK,
	DistanceMenu = 190,

	LongueurLance = 3200,
	LongueurAlimentation = 3200,

	CouleursLignes = {
		Color(214, 32, 28),
		Color(214, 32, 28),
		Color(214, 32, 28),
		Color(214, 32, 28),
	},
	CouleurAlimentation = Color(248, 196, 22),

	CapaciteEau = 0,
	CapaciteMousse = 120,
	RegimeRalenti = 700,
	RegimeMax = 2200,
	PressionMaxPompe = 27,
	MultiplicateurConso = 1,
	DosageMousse = 0.03,
	RechargeMousse = 20,
	DebitRemplissage = 1500,
	ManosSurCamion = true,

	PressionBorne = 4.5,
	DebitBorne = 2000,

	ModelesBornes = {
		["models/john/borne_incendie.mdl"] = true,
	},

	PressionDanger = 11,
	DelaiArrachement = 2.5,
	PressionEclatement = 23,
	DelaiEclatement = 6,
	Surchauffe = true,

	PuissanceExtinction = 1,
	RalentissementJet = 0.45,
	PousserJoueurs = false,
	PousserProps = true,

	Sons = {
		moteur = {fichier = "ambient/machines/diesel_engine_idle1.wav", volume = 0.9, niveau = 82},
		grave = {fichier = "vehicles/diesel_loop2.wav", volume = 0.7, niveau = 80},
		pompe = {fichier = "ambient/machines/pump_loop_1.wav", volume = 0.5, niveau = 75},
		jet = {fichier = "bspp_lance/jet.wav", volume = 0.35, niveau = 72},
		souffle = {fichier = "ambient/levels/canals/dam_water_loop2.wav", volume = 0.15, niveau = 70},
		impact = {fichier = "ambient/levels/canals/dam_water_loop2.wav", volume = 0.25, niveau = 70},
		poudre = {fichier = "ambient/gas/cannister_loop.wav", volume = 0.6, niveau = 75},
	},

	Extincteurs = {
		{
			id = "eau",
			nom = "Extincteur à eau",
			court = "Eau",
			agent = "eau",
			dotation = 1,
			duree = 50,
			puissance = 0.7,
			portee = 560,
		},
		{
			id = "poudre",
			nom = "Extincteur à poudre",
			court = "Poudre ABC",
			agent = "poudre",
			dotation = 2,
			duree = 20,
			puissance = 1.6,
			portee = 270,
		},
	},
	ExtincteurPourTous = true,

	EchelleLance = 0.86,

	VueLance = Vector(0, 0, 0),
	MainLance = Vector(0.9, 0, 4.1),
	MainRaccord = Vector(5, 0, 1.5),
	SortieJetVue = Vector(32, 8, -8),
}

BsppLance.Modes = {
	{nom = "Jet droit", cone = 0, portee = 1, debit = 1},
	{nom = "Jet diffusé d'attaque", cone = 11, portee = 0.62, debit = 1.1},
	{nom = "Jet diffusé de protection", cone = 32, portee = 0.3, debit = 1.2},
}

local PSI_PAR_BAR = 14.5038
local LITRES_PAR_GALLON = 3.78541

for _, cle in ipairs({"PressionMaxPompe", "PressionBorne", "PressionDanger", "PressionEclatement"}) do
	BsppLance.Config[cle] = BsppLance.Config[cle] * PSI_PAR_BAR
end

for _, cle in ipairs({"CapaciteEau", "CapaciteMousse", "RechargeMousse", "DebitRemplissage", "DebitBorne"}) do
	BsppLance.Config[cle] = BsppLance.Config[cle] / LITRES_PAR_GALLON
end

function BsppLance.Bars(psi)
	return psi / PSI_PAR_BAR
end

function BsppLance.TexteBars(bars)
	return (string.gsub(string.format("%.1f", math.max(bars, 0)), "%.", ","))
end

function BsppLance.Litres(gallons)
	return math.Round(gallons * LITRES_PAR_GALLON)
end

