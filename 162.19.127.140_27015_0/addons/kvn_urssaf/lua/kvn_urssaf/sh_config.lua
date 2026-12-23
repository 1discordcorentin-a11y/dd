-- oink.industries
-- lua source: addons/kvn_urssaf/lua/kvn_urssaf/sh_config.lua




KvnUrssaf = KvnUrssaf or {}

local C = {}
KvnUrssaf.Config = C

C.CommandeMetier = "urssaf"
C.Arme = "kvn_urssaf_bloc"



C.TauxCotisation = 10
C.TauxCotisationDictature = 20
C.TrancheLignes = 300
C.LignesMax = 200
C.Prescription = 86400
C.RetardPas = 600
C.RetardParPas = 1

C.RetardMax = 10
C.SeuilSourceInconnue = 20000
C.MouvementsGardes = 12



C.SeuilDossier = 50000
C.SeuilDore = 300000
C.Fourchettes = {


	{ min = 500000, texte = "500\194\160k$ et plus" },
	{ min = 250000, texte = "250-500\194\160k$" },
	{ min = 100000, texte = "100-250\194\160k$" },
	{ min = 50000, texte = "50-100\194\160k$" },
	{ min = 0, texte = "moins de 50\194\160k$" },
}
C.GradeMontantExact = 2
C.DistanceNom = 800

C.Paliers = { 800, 2100, 4200, 7900 }



C.DistanceControle = 150



C.DistanceDeclaration = 1600
C.DelaiEntreControles = 1200
C.SeuilNegatif = 20000
C.Indemnite = 5000
C.DureeAvis = 15
C.DistanceFuite = 1000
C.DureeEnveloppe = 10
C.RisqueInspection = 15
C.InspectionMin, C.InspectionMax = 30, 180
C.AmendeInspection = 2
C.DureeSuspension = 1800
C.MajCorruption = 10

C.TauxRedressement = 15
C.MultObstacle = 2
C.MultDictature = 1.5
C.MultRecidive = 1.5
C.DureeRecherche = 300
C.DureeReleve = 20
C.LignesReleve = 10
C.NeutresMin, C.NeutresMax = 2, 4
C.PartMaquillees = 1 / 3
C.MajParLigne = 5
C.MajControleMax = 40
C.BonusParfait = 10
C.DureeContestation = 20
C.ContestationParErreur = 35
C.ContestationMax = 90
C.PartEscorte = 5
C.DistanceEscorte = 600
C.EscortesMax = 2
C.PartDenonciateur = 10
C.DelaiDenonciation = 3600
C.DureeTampon = 3



C.DistanceScelles = 200
C.ScellesMax = 3
C.DureeScelles = 600



C.DelaiDelation = 600




C.MetierDansCarnet = "tous"




C.KCFacteurFraude = 0.4




C.Grades = {
	{ nom = "Contrôleur stagiaire", seuil = 0, commission = 15 },
	{ nom = "Contrôleur", seuil = 500000, commission = 17 },
	{ nom = "Inspecteur du recouvrement", seuil = 2000000, commission = 19 },
	{ nom = "Inspecteur principal", seuil = 6000000, commission = 21 },
	{ nom = "Inspecteur divisionnaire", seuil = 15000000, commission = 23 },
	{ nom = "Directeur régional", seuil = 40000000, commission = 25 },
}
C.GradeAlerteDore = 5
C.GradeTitreVisible = 6

C.Series = { 1.0, 1.1, 1.2, 1.3, 1.5 }

C.DelaiAnnonceService = 600

