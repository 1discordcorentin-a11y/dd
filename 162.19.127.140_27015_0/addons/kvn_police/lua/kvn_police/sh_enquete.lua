-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/sh_enquete.lua





















KvnPolice = KvnPolice or {}
KvnPolice.OP = KvnPolice.OP or {}
local OP = KvnPolice.OP

local CODES = {
	ENQ_DOSSIER_DEMANDER = 95, ENQ_ANALYSER = 96, ENQ_AVIS = 97,
	ENQ_INDICES = 245, ENQ_DOSSIER = 246,
}
for nom, code in pairs(CODES) do
	for autre, c in pairs(OP) do
		if c == code and autre ~= nom then
			ErrorNoHalt("[Kaven Gendarmerie] enquête : le code " .. code .. " est déjà pris par " .. autre .. "\n")
		end
	end
	OP[nom] = code
end

KvnPolice.Enquete = KvnPolice.Enquete or {}
local E = KvnPolice.Enquete

E.Kit = "kvn_enquete_kit"
E.ClasseRubalise = "kvn_enquete_rubalise"
E.ClassePlot = "kvn_enquete_plot"
E.ClasseGants = "kvn_enquete_gants"

E.Config = {

	Duree = { douille = 600, sang = 480, contact = 420, empreinte = 900 },
	MaxIndices = 300,
	DelaiDouille = 0.35,
	DouillesParMinute = 14,
	DelaiSang = 1.5,
	ChanceEmpreinteDouille = 0.4,
	DelaiEmpreinte = 5,
	EmpreintesParObjet = 3,


	PeriodeEnvoi = 1.5,
	RayonVue = 900,
	VueMax = 60,
	RayonEmpreintes = 350,
	EmpreintesMax = 20,


	DistancePrelever = 110,
	RayonVise = 34,
	DureePrelever = 1.6,
	PocheMax = 12,
	PlotsMax = 12, RubalisesMax = 4,
	DureePose = 20 * 60,
	RubaliseMax = 900,
	RubaliseMin = 24,


	Analyse = 150,
	AnalyseParScelle = 8,
	DossiersMax = 30,
	SeuilPartielle = 0.55,
	SeuilSuspect = 60,
	DelaiAvis = 10,


	DureeGants = 20 * 60,


	IgnorerPolice = true,
}



E.Calibres = {
	pistol = { "9 mm", 1 }, smg1 = { "9 mm", 1 }, ["357"] = { ".357 Magnum", 1 }, alyxgun = { "5,7 mm", 1 },
	ar2 = { "5,56 mm", 2 }, sniperround = { "7,62 mm", 2 }, sniperpenetratedround = { ".338 Lapua", 2 },
	buckshot = { "calibre 12", 3 },
}
E.Douilles = { "models/weapons/shell.mdl", "models/weapons/rifleshell.mdl", "models/weapons/shotgun_shell.mdl" }

E.NomsGenres = {
	douille = "Douille", sang = "Trace de sang", contact = "ADN de contact", empreinte = "Empreinte",
}

E.CodeGenre = { douille = 1, sang = 2, contact = 3 }
E.GenreCode = { "douille", "sang", "contact" }

E.Modes = { "prelever", "plot", "rubalise" }
E.NomsModes = { prelever = "Prélever", plot = "Plot numéroté", rubalise = "Rubalise" }


function E.PeutEnqueter(ply)
	if not IsValid(ply) then return false end
	if SERVER then
		local s = ply.KvnPolService
		return s ~= nil and s.metier ~= "bac" and ply:Alive()
	end
	return KvnPolice.EstEquipePolice and KvnPolice.EstEquipePolice(ply) or false
end

