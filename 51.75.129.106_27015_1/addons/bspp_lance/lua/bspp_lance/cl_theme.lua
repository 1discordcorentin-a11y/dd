-- oink.industries
-- lua source: addons/bspp_lance/lua/bspp_lance/cl_theme.lua
local DOSSIER_ICONES = "bspp_lance/icones/"

BsppLance.Theme = {
	Fond = Color(17, 19, 23, 248),
	FondLeger = Color(17, 19, 23, 225),
	Entete = Color(25, 28, 33),
	Liste = Color(13, 14, 17, 238),
	ListeTitre = Color(0, 0, 0, 110),
	Trait = Color(255, 255, 255, 16),
	Contour = Color(255, 255, 255, 26),
	Survol = Color(255, 255, 255, 14),
	Accent = Color(206, 44, 38),
	Texte = Color(240, 242, 245),
	Clair = Color(208, 212, 218),
	Doux = Color(150, 157, 167),
	Eteint = Color(92, 98, 107),
	Ambre = Color(234, 168, 54),
	Bleu = Color(80, 160, 228),
}

local icones = {}

local function Icone(nom)
	if not icones[nom] then
		icones[nom] = Material(DOSSIER_ICONES .. nom .. ".png", "smooth mips")
	end

	return icones[nom]
end

function BsppLance.DessinerIcone(nom, x, y, taille, couleur)
	surface.SetDrawColor(couleur)
	surface.SetMaterial(Icone(nom))
	surface.DrawTexturedRect(x, y, taille, taille)
end

function BsppLance.DessinerPlaque(x, y, w, h, rayon, couleur)
	draw.RoundedBox(rayon, x, y, w, h, BsppLance.Theme.Contour)
	draw.RoundedBox(rayon, x + 1, y + 1, w - 2, h - 2, couleur or BsppLance.Theme.Fond)
end

function BsppLance.DessinerTouche(touche, texte, x, y)
	local S, theme = BsppLance.S, BsppLance.Theme

	surface.SetFont("BsppLanceMenuPetit")
	local largeurTouche = math.max(S(24), surface.GetTextSize(touche) + S(14))
	surface.SetFont("BsppLanceMenuTexte")
	local largeur = largeurTouche + surface.GetTextSize(texte) + S(30)
	local hauteur = S(36)
	local gauche = math.Round(x - largeur / 2)

	BsppLance.DessinerPlaque(gauche, y, largeur, hauteur, S(5), theme.FondLeger)
	draw.RoundedBox(S(4), gauche + S(7), y + S(7), largeurTouche, hauteur - S(14), theme.Texte)
	draw.SimpleText(
		touche, "BsppLanceMenuPetit", gauche + S(7) + largeurTouche / 2, y + hauteur / 2,
		theme.Entete, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
	)
	draw.SimpleText(
		texte, "BsppLanceMenuTexte", gauche + largeurTouche + S(17), y + hauteur / 2,
		theme.Texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER
	)
end

