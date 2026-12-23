-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/commun/01-charte.lua











KAVEN.Charte = KAVEN.Charte or {}

local C = KAVEN.Charte



C.Turquoise      = Color(34, 201, 190)
C.TurquoiseClair = Color(127, 232, 220)
C.Encre          = Color(15, 42, 51)
C.EncreProfond   = Color(10, 31, 38)
C.Craie          = Color(244, 247, 243)
C.Etincelle      = Color(255, 209, 102)
C.Alerte         = Color(240, 106, 90)


C.Verre          = Color(15, 42, 51, 184)
C.VerreLisere    = Color(127, 232, 220, 64)



C.CraieFaible     = Color(244, 247, 243, 158)
C.CraieTresFaible = Color(244, 247, 243, 102)



C.Familles = {
	citoyens     = { couleur = Color(34, 201, 190),  nom = "Citoyens" },
	gouvernement = { couleur = Color(91, 155, 232),  nom = "Gouvernement" },
	criminels    = { couleur = Color(240, 106, 90),  nom = "Criminels" },
	commerces    = { couleur = Color(255, 209, 102), nom = "Commerces" },
	vip          = { couleur = Color(180, 139, 232), nom = "VIP" },
}



function C.Famille(cle)
	local f = C.Familles[cle]
	return f and f.couleur or C.Turquoise
end




function C.Alpha(couleur, alpha)
	return Color(couleur.r, couleur.g, couleur.b, alpha)
end




C.Transition = 0.18





C.Polices = {
	{ nom = "Kaven.Titre",     police = "Baloo 2", taille = 30, graisse = 800 },
	{ nom = "Kaven.SousTitre", police = "Baloo 2", taille = 22, graisse = 700 },
	{ nom = "Kaven.Corps",     police = "Inter",   taille = 18, graisse = 500 },
	{ nom = "Kaven.Petit",     police = "Inter",   taille = 15, graisse = 500 },
	{ nom = "Kaven.Minuscule", police = "Inter",   taille = 13, graisse = 600 },


	{ nom = "Kaven.Chiffres",  police = "Inter",   taille = 22, graisse = 700 },
	{ nom = "Kaven.GrosChiffres", police = "Baloo 2", taille = 34, graisse = 800 },
}

