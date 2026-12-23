-- oink.industries
-- lua source: addons/kvn_wildfire/lua/kvn_wildfire/sh_config.lua























KvnWildfire = KvnWildfire or {}
local W = KvnWildfire
W.Config = W.Config or {}
local C = W.Config


C.Bots = false

C.Carte = "rp_rockford_kaven"



C.Auto = true
C.Jour = { year = 2026, month = 11, day = 27 }
C.Heures = {
	approche = 16 * 3600,
	ciel = 17 * 3600,
	cendres = 17 * 3600 + 30 * 60,
	preparation = 17 * 3600 + 45 * 60,
	feu = 18 * 3600,
}
C.NomFin = 19 * 3600 + 30 * 60


C.Preparation = 15 * 60
C.Feu = 40 * 60
C.Qualif = 22
C.Transport = 3
C.Finale = 10 * 60
C.Resultats = 60


C.Retour = 5
C.Protection = 10



C.Centre = Vector(-6905, 2600, 8)
C.Cercle = { { 0, 26000 }, { 3, 26000 }, { 11, 17000 }, { 19, 12000 }, { 27, 8000 }, { 34, 5500 }, { 40, 4000 } }
C.FeuDegats = 3
C.FeuDegatsLoin = 1500


C.ParKill = 10000
C.KillsParVictime = 2
C.KristauxParKill = 10
C.KristauxMax = 150
C.PrimeRoi = 25000


C.Finalistes = 20



C.Arene = { centre = Vector(4080, -6940, 400), demi = 1707, rayon = 2480, rayonFin = 600, attente = 180 }
C.Kit = { "arc9_go_ak47", "arc9_go_deagle" }
C.KitChargeurs = 4
C.KitGilet = 50
C.AFKFinale = 90
C.AbsentPrep = 5 * 60
C.AbsentFeu = 3 * 60


C.JaugeParJoueur = 16
C.JaugeMin = 600
C.Caisse = "black_friday"
C.ActifMin = 10 * 60


C.LargageToutes = 4 * 60
C.LargageChute = 45
C.LargageOuverture = 5
C.LargageArmes = 4
C.ArmesLargage = { "arc9_go_ak47", "arc9_go_m4a1", "arc9_go_m4a4", "arc9_go_famas", "arc9_go_scout", "arc9_go_xm1014" }
C.AWP = "arc9_go_awp"
C.ChanceAWP = 0.5

C.Largages = {
	{ nom = "devant la mairie", p = { -6905, 2600, 8 } },
	{ nom = "au milieu du quartier des maisons", p = { 4576, 6624, 0 } },
	{ nom = "au milieu de la plage", p = { 10548, -8600, -69 } },
	{ nom = "au port", p = { 6200, -700, 8 } },
}


C.NomAvant = "[FR/QC] Kaven Roleplay | !! WILDFIRE 18H : 80 € À GAGNER !!"
C.NomEnCours = "[FR/QC] Kaven Roleplay | !! WILDFIRE EN COURS !! | 80 € CASH"


function W.PeutPiloter(ply)
	if not IsValid(ply) then return true end
	local F = KAVEN and KAVEN.Protection
	if F and F.EstFondateur and F.EstFondateur(ply) then return true end
	local V = KAVEN and KAVEN.VIP
	local g = (V and V.GroupeReel and V.GroupeReel(ply)) or ply:GetUserGroup()
	local PR = KAVEN and KAVEN.Protections
	for _, n in ipairs(PR and PR.Fondateurs or { "superadmin", "fondateur" }) do
		if g == n then return true end
	end
	return false
end

