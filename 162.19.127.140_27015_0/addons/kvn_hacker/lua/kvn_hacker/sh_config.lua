-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/sh_config.lua





KvnHacker = KvnHacker or {}
KvnHacker.Version = "1.0.0"

local C = {}
KvnHacker.Config = C






C.CvActif = CreateConVar("kvn_hacker_actif", "1", { FCVAR_REPLICATED, FCVAR_ARCHIVE },
	"Hacker : 1 = piratage ouvert, 0 = coupé (sans redémarrage)")
function KvnHacker.Actif() return C.CvActif:GetBool() end



C.Metier = "hacker"
C.Arme = "kvn_hacker_pc"
C.Module = "hacker"



C.RayonScan = 1050
C.RayonSignal = 1312
C.GraceSignal = 3
C.DelaiHacker = 10 * 60


C.DelaiEchec = 3 * 60
C.Immunite = 30 * 60
C.ScanPeriode = 1
C.ScanMax = 12
C.MonteeVPN = 1



C.Gain = 50000
C.PartBanque = 0.10
C.PerteMax = 15000
C.Motif = "piratage"



C.AlerteNiveau = 3
C.Trace = 60
C.TraceHz = 3
C.AvisDuree = 10 * 60
C.AvisMotif = "Piratage informatique"



C.PrixRachat = 25000
C.RetourSaisie = 15 * 60



C.VibrationRayon = 450











C.BF = {
	Colonnes = 8,
	Boucle = 14,



	Vitesses = { 2.0, 2.05, 2.1, 2.15, 2.2, 2.25, 3.8, 8.5 },
	Viseur = 0.288,
	PremierMin = 2.2,
	PremierMax = 3.4,
	Pause = 0.4,







	VPN = 64,
	Penalite = 5,
	Annonce = 0.45,
}

C.Vibration = 0.5









C.TickAvanceMax = 4
C.TickMarge = 6
C.TickRetardMin = 8
C.TickRetardMax = 40
C.DelaiCiblePartie = 2 * 60

