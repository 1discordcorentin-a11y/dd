-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/sh_config.lua



KvnTueur = KvnTueur or {}
local C = {}
KvnTueur.Config = C



C.Commande = "tueur"


C.MiseMin = 10000
C.MiseMax = 1000000000
C.BonusMax = 1000000000
C.Delais = { 1, 3, 24 }
C.ExpirationOuvert = 2 * 3600
C.ProtectionCible = 30 * 60
C.OuvertsParClient = 3
C.AcceptesParTueur = 2
C.DelaiCommande = 30


C.GraceAbsence = 5 * 60
C.NiveauCibleMin = 3
C.MetiersProteges = { staff = true, afk = true }

C.Textes = {
	description = 600, raison = 300, infos = 600, message = 140, chat = 240, code = 18, note = 400,
}


C.CodeMin = 3


C.ConditionsMax = 2
C.Conditions = {
	{ id = "blanche",  nom = "À l'arme blanche", aide = "Lame, mise à mort ou poison." },
	{ id = "discret",  nom = "Sans témoin",      aide = "Personne d'autre à moins de 15 m." },
	{ id = "public",   nom = "En public",        aide = "Au moins trois personnes à moins de 20 m." },
	{ id = "distance", nom = "De loin",          aide = "Un tir à plus de 100 m." },
}
C.ConditionParId = {}
for _, c in ipairs(C.Conditions) do C.ConditionParId[c.id] = c end
C.RayonDiscret = 15 / 0.01905
C.RayonPublic = 20 / 0.01905
C.TemoinsPublic = 3
C.DistanceLoin = 100 / 0.01905


C.ArmesBlanches = {
	kvn_tueur_garrot = true, kvn_tueur_poison = true,
}



C.Grades = {
	{ min = 0,  nom = "Inconnu" },
	{ min = 3,  nom = "Ombre" },
	{ min = 8,  nom = "Lame" },
	{ min = 15, nom = "Spectre" },
	{ min = 30, nom = "Fantôme" },
	{ min = 60, nom = "Légende" },
}
C.PoidsPNJ = 0.25

C.CodesDefaut = {
	"Corbeau", "Silence", "Sépia", "Nocturne", "Ardoise", "Vesper", "Orage", "Charbon", "Minuit", "Brume",
	"Givre", "Carmin", "Onyx", "Basalte", "Mistral", "Cendre", "Graphite", "Éclipse", "Obsidienne", "Tourmente",
}


C.PrixRenseignement = 5000
C.DureeRenseignement = 120


C.PNJ = {
	Actif = true,
	AttenteAvant = 90,
	EntreDeux = 4 * 60,
	Duree = 20 * 60,
	PrixMin = 15000, PrixMax = 35000,
	Vie = 100,
	DistanceMinTueur = 1500,
	Modeles = {
		"models/player/group01/male_01.mdl", "models/player/group01/male_02.mdl", "models/player/group01/male_03.mdl",
		"models/player/group01/male_04.mdl", "models/player/group01/male_06.mdl", "models/player/group01/male_07.mdl",
		"models/player/group01/male_08.mdl", "models/player/group01/male_09.mdl",
		"models/player/group03/male_02.mdl", "models/player/group03/male_05.mdl",
	},
	Prenoms = { "Marc", "Julien", "Thomas", "Hugo", "Nicolas", "Sébastien", "Antoine", "Damien", "Olivier", "Kevin",
		"Romain", "Bastien", "Florent", "Yann", "Cédric", "Ludovic" },
	Noms = { "Ferrand", "Lacombe", "Morel", "Guérin", "Vasseur", "Rolland", "Perrin", "Brunet", "Caron", "Leclerc",
		"Marchal", "Delmas", "Fabre", "Giraud", "Joubert", "Renaud" },
	Motifs = {
		"Il a vu quelque chose qu'il n'aurait pas dû voir. Il doit témoigner demain.",
		"Comptable d'une société écran. Il a commencé à parler à la gendarmerie.",
		"Il doit de l'argent à des gens qui ne prêtent pas deux fois.",
		"Ancien associé devenu trop bavard. Il attend quelqu'un, seul.",
		"Il a photographié une plaque qu'il ne fallait pas photographier.",
		"Il fait chanter un client. Le client a payé une dernière fois : nous.",
		"Il a reconnu un visage au mauvais endroit. Il en parle trop.",
		"Indicateur repéré. Ses rendez-vous se font toujours au même endroit.",
	},
}


C.Armes = {
	"kvn_tueur_tablette", "kvn_tueur_jumelles", "kvn_tueur_mallette", "kvn_tueur_garrot",
	"kvn_tueur_poison", "kvn_tueur_balise", "kvn_tueur_micro", "kvn_grappin",
}
C.Pistolet = "arc9_go_usp"
C.AWP = "arc9_go_awp"
C.MunitionsAWP = 20
C.TempsMontage = 5
C.TempsDemontage = 3


C.PorteeGarrot = 60
C.PorteePoison = 70
C.PorteeBalise = 90
C.PorteeMicro = 90
C.PorteeRetirer = 110
C.DureeEtranglement = 2

C.Balises = 3
C.DureeBalise = 10 * 60
C.Micros = 2
C.DureeMicro = 15 * 60
C.RayonMicro = 400
C.Poisons = 2
C.DelaiPoison = 30
C.TenueDuree = 10 * 60
C.TenueAttente = 20 * 60
C.Tenues = {
	livreur = { nom = "Livreur", modele = "models/player/group01/male_07.mdl" },
	entretien = { nom = "Agent d'entretien", modele = "models/player/group03/male_04.mdl" },
}


C.Jumelles = {
	Zooms = { 4, 8 },
	FovBase = 75,
	PorteeContour = 12000,
	CouleurContour = Color(255, 51, 88),
}



function KvnTueur.EstTueur(ply)
	if not (IsValid(ply) and ply:IsPlayer()) then return false end
	local job = ply.getJobTable and ply:getJobTable()
	return istable(job) and job.command == C.Commande
end


function KvnTueur.Grade(total)
	total = tonumber(total) or 0
	local idx = 1
	for i, g in ipairs(C.Grades) do
		if total >= g.min then idx = i end
	end
	return idx, C.Grades[idx], C.Grades[idx + 1]
end



local INSECABLE = "\194\160"


function KvnTueur.Dollars(n)
	n = math.floor(math.abs(tonumber(n) or 0))


	local s = tostring(n):reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
	return (s:gsub(" ", INSECABLE)) .. INSECABLE .. "$"
end




local MOTIFS_JOURNAL = {
	{ cle = "contrat", nom = "Contrat (tueur à gages)", sens = "=" },
	{ cle = "contrat_pnj", nom = "Contrat sur un témoin", sens = "+" },
}
local function motifsJournal()
	local J = KAVEN and KAVEN.Journal
	if not (istable(J) and istable(J.Motifs)) then return end
	for _, m in ipairs(MOTIFS_JOURNAL) do
		if not J.Motifs[m.cle] then
			J.Motifs[m.cle] = { nom = m.nom, sens = m.sens }
			if istable(J.OrdreMotifs) then J.OrdreMotifs[#J.OrdreMotifs + 1] = m.cle end
		end
	end
end
hook.Add("PostGamemodeLoaded", "KvnTueur_Journal", function() motifsJournal() end)
if GAMEMODE then motifsJournal() end

