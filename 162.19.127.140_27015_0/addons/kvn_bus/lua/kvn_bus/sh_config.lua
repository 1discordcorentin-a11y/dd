-- oink.industries
-- lua source: addons/kvn_bus/lua/kvn_bus/sh_config.lua


KvnBus.Config = {

	Metier = function() return TEAM_BUS end,


	Classes = { bustdm = true },





	Tournee = {
		arretsMin = 9, arretsMax = 12,
		tirages = 40,
		ecartMin = 2500,
		longueurCible = 125000,
		lignes = 24,
		pauseFin = 8,
	},


	Arret = {
		duree = 3,
		vitesseMax = 40,
		demiLongueur = 340,
		margeLaterale = 60,
		hauteur = 220,
		recul = 80,
		dureeGare = 2,
	},




	Paie = {
		parHeure = 60000,
		partArrets = 0.8,
		partPrime = 0.2,
		bonusHeure = 0.25,
		seuilDegats = 0.5,
		malusDegats = 0.5,
		vitesse = 650,
		margeArret = 14,
		vitesseMaxCredible = 1500,
	},


	Absence = 120,


	Couleurs = {
		vert = Color(62, 207, 110),
		vertClair = Color(143, 240, 169),
		vertPale = Color(210, 250, 220),
		vertFonce = Color(23, 110, 58),
		ambre = Color(255, 176, 46),
	},


	Trace = {
		pas = 40,
		largeur = 64,
		voieMax = 110,
		longueurMax = 9000,
		recalcul = 0.35,
		ecartRecalcul = 200,
	},



	Abribus = {
		modele = "models/kaven/bus/abribus.mdl",
		repli = "models/props_c17/signpole001.mdl",
		dims = { long = 200, prof = 94, haut = 123 },


		affiche = "kaven/bus/arrets/%s.jpg",

		bandeau = { pos = Vector(47.1, 0, 117.4), ang = Angle(0, 90, 90), echelle = 0.05, w = 3960, h = 200 },
		distanceDessin = 2600,
	},


	Girouette = {
		distance = 2500,


		pos = Vector(0, 266, 151), ang = Angle(0, 180, 90),
		echelle = 0.1, largeur = 1000, hauteur = 140,
	},
}

local C = KvnBus.Config


function KvnBus.EstChauffeur(ply)
	local t = C.Metier()
	return IsValid(ply) and t ~= nil and ply:Team() == t
end


function KvnBus.Argent(n)
	n = math.floor(tonumber(n) or 0)
	local s = tostring(math.abs(n))
	local r = s:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	r = string.Trim(r)
	return (n < 0 and "-" or "") .. r .. " $"
end


function KvnBus.Distance(u)
	local m = (tonumber(u) or 0) * 0.01905
	if m < 950 then return tostring(math.max(10, math.floor(m / 10 + 0.5) * 10)) .. " m" end
	local km = math.floor(m / 100 + 0.5) / 10
	return (string.gsub(string.format("%.1f", km), "%.", ",")) .. " km"
end


function KvnBus.Chrono(s)
	s = math.max(0, math.floor(tonumber(s) or 0))
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end


local ACCENTS = { ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë", ["à"] = "À", ["â"] = "Â", ["ô"] = "Ô", ["î"] = "Î",
	["ï"] = "Ï", ["ù"] = "Ù", ["û"] = "Û", ["ç"] = "Ç" }
function KvnBus.Majuscules(s)
	s = string.upper(s or "")
	for min, maj in pairs(ACCENTS) do s = string.gsub(s, min, maj) end
	return s
end

