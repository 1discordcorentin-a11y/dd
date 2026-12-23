-- oink.industries
-- lua source: addons/kvn_etoile/lua/kvn_etoile/sh_config.lua










KvnEtoile = KvnEtoile or {}
local C = {}
KvnEtoile.Config = C

C.Cartes = { rp_rockford_kaven = true }
C.Provisoire = false



C.EquipeMin = 3
C.EquipeMax = 6
C.PoliceMin = 3
C.Delai = 30 * 60
C.DelaiDemarrage = 20 * 60



C.Equipe = 120
C.Approche = 90
C.Alerte = 4.5
C.Bouclage = 40
C.Assaut = 45


C.BonusOtage = 30
C.OtagesMax = 3
C.TenirCaisse = 4
C.Ascenseur = 6
C.Lance = 75
C.Surchauffes = 2
C.TenirLance = 3
C.TenirRelance = 1.5
C.Ouverture = 7
C.TenirPiece = 1.2
C.TenirEtoile = 3
C.TenirSac = 1
C.TenirSaisie = 1.5
C.HelicoApres = 75
C.ToucheHelico = KEY_H or 18
C.NomToucheHelico = "H"
C.HelicoApproche = 14

C.HelicoAttente = 90
C.Vol = 12
C.TenirCharge = 3
C.Meche = 5
C.TenirReddition = 2
C.Reouverture = 30
C.SacOublie = 600



C.Plancher = 1000000
C.Plafond = 1000000
C.PartEtoile = 0.20
C.PoidsLingot = 1.5




C.PiecesMax = 16
C.Ralenti = 0.025
C.VitesseEtoile = 0.6



C.PrimeSaisie = 0.10
C.PrimeDejoue = 25000
C.PresenceEcran = 500

C.Presence = 2500

C.Recherche = 600
C.Saisie = 0.5
C.PeineCasse = 300
C.PeineRendu = 120
C.RenduMax = 120






C.Masques = {
	{ id = "pique",   nom = "As de pique",      couleur = Color(30, 34, 44) },
	{ id = "coeur",   nom = "Roi de cœur",      couleur = Color(214, 59, 72) },
	{ id = "carreau", nom = "Dame de carreau",  couleur = Color(240, 106, 90) },
	{ id = "trefle",  nom = "Valet de trèfle",  couleur = Color(34, 201, 120) },
	{ id = "joker",   nom = "Joker",            couleur = Color(183, 140, 242) },
	{ id = "de",      nom = "Le Dé",            couleur = Color(255, 209, 102) },
}
for i, m in ipairs(C.Masques) do m.n = i end



local M = "models/kaven/etoile/"







C.HelicoReperes = {
	["models/gta5/vehicles/swift/swift_body.mdl"] = {
		rotor = "models/gta5/vehicles/swift/swift_rmain_fast.mdl", posRotor = Vector(13, 0, 100),
		queue = "models/gta5/vehicles/swift/swift_rrear_fast.mdl", posQueue = Vector(-336, 14, 61),
		hauteur = 36, couleur = Color(34, 36, 42), echelle = 0.68,
	},
}

C.Modeles = {
	porte_cadre   = { M .. "porte_cadre.mdl" },
	porte_battant = { M .. "porte_battant.mdl", "models/props_lab/blastdoor001c.mdl" },
	porte_volant  = { M .. "porte_volant.mdl" },
	porte_verrou  = { M .. "porte_verrou.mdl" },
	lance         = { M .. "lance.mdl", "models/props_c17/canister01a.mdl" },
	liasse        = { M .. "liasse.mdl", "models/props/cs_assault/money.mdl" },
	lingot        = { M .. "lingot.mdl", "models/props/cs_assault/money.mdl" },

	or_croise_4   = { M .. "or_croise_4.mdl", M .. "lingot.mdl" },
	or_croise_3   = { M .. "or_croise_3.mdl", M .. "lingot.mdl" },
	or_colonne_4  = { M .. "or_colonne_4.mdl", M .. "lingot.mdl" },
	or_colonne_3  = { M .. "or_colonne_3.mdl", M .. "lingot.mdl" },
	liasses_4     = { M .. "liasses_4.mdl", M .. "liasse.mdl" },
	liasses_3     = { M .. "liasses_3.mdl", M .. "liasse.mdl" },
	etoile        = { M .. "etoile.mdl", "models/props_phx/misc/egg.mdl" },
	socle         = { M .. "socle.mdl" },
	sac_1         = { M .. "sac_petit.mdl", "models/player/spike/bag.mdl" },
	sac_2         = { M .. "sac_moyen.mdl", "models/player/spike/bag.mdl" },
	sac_3         = { M .. "sac_gros.mdl", "models/player/spike/bag.mdl" },
	sac_sol       = { M .. "sac_moyen.mdl", "models/player/spike/bag.mdl" },
	rideau        = { M .. "rideau.mdl" },
	porte_asc     = { M .. "porte_ascenseur.mdl", "models/props_lab/elevatordoor.mdl" },
	porte_asc_cabine = { M .. "porte_ascenseur_cabine.mdl", "models/props_lab/elevatordoor.mdl" },
	porte_service = { M .. "porte_service.mdl" },
	edicule       = { M .. "edicule.mdl" },
	aire          = { M .. "aire_helico.mdl" },
	garde_corps   = { M .. "garde_corps.mdl" },



	helico        = { "models/gta5/vehicles/swift/swift_body.mdl", M .. "helico_corps.mdl", "models/combine_helicopter.mdl" },
	helico_rotor  = { M .. "helico_rotor.mdl" },
	helico_queue  = { M .. "helico_queue.mdl" },
	camera        = { M .. "camera.mdl", "models/props/cs_assault/camera.mdl" },
	gyrophare     = { M .. "gyrophare.mdl" },


	camionnette   = { "models/lonewolfie/merc_sprinter_lwb.mdl", M .. "camionnette.mdl", "models/props_vehicles/van001a_physics.mdl" },
	cerveau       = { "models/player/gman_high.mdl", "models/player/kleiner.mdl" },
	charge        = { "models/weapons/w_c4_planted.mdl", "models/props_junk/cardboard_box004a.mdl" },
}
for i = 1, #C.Masques do
	C.Modeles["masque_" .. C.Masques[i].id] = { M .. "masque_" .. C.Masques[i].id .. ".mdl" }
end


function KvnEtoile.EstOr(genre)
	genre = tostring(genre or "")
	return genre == "lingot" or string.sub(genre, 1, 3) == "or_"
end

local valides = {}

function KvnEtoile.Modele(cle)
	local v = valides[cle]
	if v ~= nil then return v or nil end
	local liste = C.Modeles[cle]
	if not liste then return nil end
	for _, chemin in ipairs(liste) do

		if file.Exists(chemin, "GAME") then
			valides[cle] = chemin
			return chemin
		end
	end
	valides[cle] = false
	return nil
end



C.Motifs = {
	etoile_butin    = { sens = "+", texte = "part du casse de L'Étoile" },
	etoile_prime    = { sens = "+", texte = "prime de la police (casse de L'Étoile)" },
	etoile_saisie   = { sens = "-", texte = "butin du casse de L'Étoile saisi par la police" },
}

