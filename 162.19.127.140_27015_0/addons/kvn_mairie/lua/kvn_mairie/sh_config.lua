-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/sh_config.lua



KvnMairie = KvnMairie or {}

local C = {}
KvnMairie.Config = C


C.CommandeMaire = "maire"
C.CommandeGarde = "garde"





C.Exoneres = { "maire", "garde", "casino" }



C.Caution = 10000
C.DureeCandidatures = 300
C.CandidatsMax = 3
C.DelaiCandidatsMax = 10
C.DureeVote = 45
C.DelaiReelection = 600
C.Grace = 90





C.Recandidature = "pas_d_affilee"









C.PlafondDemocratie = 5
C.PlafondDictature = 25
C.DelaiRegime = 600


C.DictatureApres = 1200



C.PeriodeVersement = 900
C.Dotation = 20000
C.BonusDictature = 1.5
C.CoffreMax = 2000000
C.DelaiOuverture = 3600

C.VitesseSac = 0.85
C.SacAbandon = 900
C.RayonPresenceSac = 250
C.RumeurSac = true
C.DelaiRumeur = 20



C.AnnonceSac = true




C.ConvoiCategories = { "Criminels", "Famille", "Farm illégal" }
C.ConvoiPeriode = 0.5
C.DistanceGuichet = 150




C.ZoneMairie = {
	rp_rockford_glife_new_v1b = { Vector(-7900, 2900, -100), Vector(-6100, 4300, 1000) },
}

C.PrimePoliceMax = 100000
C.PrimePoliceMin = 1000
C.DelaiPrimePolice = 600



C.PoliceMin = 3
C.BraquageMinimum = 20000
C.MaintienBraquage = 3
C.DureePercage = 90
C.RayonBraquage = 300
C.DelaiBraquage = 3600
C.DureeRecherche = 600
C.PorteForcee = 300









C.OrigineBanque = 3







C.Receleur = {
	rp_rockford_glife_new_v1b = { pos = Vector(4616, -3135, 8.5), ang = Angle(0, 270, 0) },
}

C.ModeleReceleur = "models/player/suits/group2/male_08_open.mdl"



C.ArmeDemocratie = "arc9_go_usp"
C.ArmeDictature = "arc9_go_m4a1"
C.ChargeursGarde = 3
C.GiletDemocratie = 50
C.GiletDictature = 100
C.GardesDemocratie = 2
C.GardesDictature = 3
C.PrimeEscorte = 25
C.RayonEscorte = 700
C.AlerteIntervalle = 3



C.DistanceOrdinateur = 150
C.LoiMax = 120
C.AnnonceMax = 200
C.MotifAvisMax = 60




KvnMairie.Modeles = KvnMairie.Modeles or {}
local M = KvnMairie.Modeles
M.Coffre = M.Coffre or "models/props_wasteland/controlroom_storagecloset001a.mdl"
M.Ordinateur = M.Ordinateur or "models/props_lab/monitor01a.mdl"
M.Guichet = M.Guichet or "models/breen.mdl"
M.Sac = M.Sac or "models/props_c17/suitcase001a.mdl"


C.BoiteGuichet = { Vector(-14, -14, 0), Vector(14, 14, 74) }



C.ZoneMairie.rp_rockford_kaven = C.ZoneMairie.rp_rockford_glife_new_v1b
C.Receleur.rp_rockford_kaven = C.Receleur.rp_rockford_glife_new_v1b




C.ReceleurEntreprises = { pos = Vector(6853, -4170, 8.5), ang = Angle(0, 180, 0) }



function KvnMairie.PlaceReceleur(carte)
	carte = string.lower(tostring(carte or ""))
	if carte == "rp_rockford_kaven" then
		local CA = KAVEN and KAVEN.Cartes
		if CA and isfunction(CA.Entreprises) and CA.Entreprises() == true then return C.ReceleurEntreprises end
	end
	return C.Receleur and C.Receleur[carte]
end
C.SequenceGuichet = "idle_subtle"

