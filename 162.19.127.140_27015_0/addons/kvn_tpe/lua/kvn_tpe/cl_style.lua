-- oink.industries
-- lua source: addons/kvn_tpe/lua/kvn_tpe/cl_style.lua






local T = KvnTPE
T.Style = T.Style or {}
local S = T.Style

S.Encre        = Color(15, 42, 51)
S.EncreVerre   = Color(15, 42, 51, 235)
S.EncreProfond = Color(10, 31, 38)
S.Piste        = Color(27, 61, 72)
S.PisteClaire  = Color(36, 78, 90)
S.Lagon        = Color(34, 201, 190)
S.Menthe       = Color(127, 232, 220)
S.Craie        = Color(244, 247, 243)
S.Craie66      = Color(244, 247, 243, 168)
S.Craie46      = Color(244, 247, 243, 117)
S.Or           = Color(255, 209, 102)
S.Corail       = Color(240, 106, 90)
S.Valide       = Color(155, 225, 93)
S.Attente      = Color(255, 159, 67)
S.Noir         = Color(6, 24, 30)
S.Ombre        = Color(6, 24, 30, 160)
S.Ecran        = Color(8, 22, 27)


function S.E(v)
	return math.floor(v * math.Clamp(ScrH() / 1080, 0.7, 2) + 0.5)
end



local POLICES = {
	{ "KvnTPE.Titre", "Kaven Titre", 21, 1.145 },
	{ "KvnTPE.Fort", "Kaven Texte Fort", 16, 1.251 },
	{ "KvnTPE.Texte", "Kaven Texte Moyen", 15, 1.251 },
	{ "KvnTPE.Petit", "Kaven Texte", 13, 1.251 },
	{ "KvnTPE.Touche", "Kaven Texte Fort", 13, 1.251 },
	{ "KvnTPE.Montant", "Kaven Titre", 40, 1.145 },
	{ "KvnTPE.MontantMoyen", "Kaven Titre", 28, 1.145 },
	{ "KvnTPE.Pave", "Kaven Titre", 22, 1.145 },
	{ "KvnTPE.EcranGros", "Kaven Titre", 54, 1.145, true },
	{ "KvnTPE.EcranTexte", "Kaven Texte Fort", 24, 1.251, true },
}

function S.Polices()
	local k = math.Clamp(ScrH() / 1080, 0.7, 2)
	for _, p in ipairs(POLICES) do
		surface.CreateFont(p[1], {
			font = p[2], size = math.floor(p[3] * p[4] * (p[5] and 1 or k) + 0.5), weight = 400, extended = true,
		})
	end
end
S.Polices()
hook.Add("OnScreenSizeChanged", "kvn_tpe_polices", function() S.Polices() end)


function S.Boite(rayon, x, y, l, h, couleur)
	draw.RoundedBox(math.floor(rayon), math.floor(x), math.floor(y), math.floor(l), math.floor(h), couleur)
end


function S.Carte(rayon, x, y, l, h, couleur)
	local Dessin = KAVEN and KAVEN.Dessin
	rayon, x, y, l, h = math.floor(rayon), math.floor(x), math.floor(y), math.floor(l), math.floor(h)
	if Dessin and Dessin.Boite and Dessin.Utilisable ~= false and l >= rayon * 2 and h >= rayon * 2
		and Dessin.Boite(x, y, l, h, rayon, couleur, couleur.a) then return end
	draw.RoundedBox(rayon, x, y, l, h, couleur)
end


function S.Texte(texte, police, x, y, couleur, ax)
	surface.SetFont(police)
	local l = surface.GetTextSize(texte)
	if ax == TEXT_ALIGN_CENTER then x = x - l / 2 elseif ax == TEXT_ALIGN_RIGHT then x = x - l end
	surface.SetTextColor(couleur.r, couleur.g, couleur.b, couleur.a)
	surface.SetTextPos(math.floor(x), math.floor(y))
	surface.DrawText(texte)
	return l
end


function S.TexteOmbre(texte, police, x, y, couleur, ax)
	S.Texte(texte, police, x + 1, y + 1, S.Ombre, ax)
	return S.Texte(texte, police, x, y, couleur, ax)
end

function S.Largeur(texte, police)
	surface.SetFont(police)
	return (surface.GetTextSize(texte))
end

function S.Hauteur(police)
	surface.SetFont(police)
	local _, h = surface.GetTextSize("Ag")
	return h
end


function S.Tronquer(texte, police, largeur)
	surface.SetFont(police)
	if surface.GetTextSize(texte) <= largeur then return texte end
	local lettres = {}
	for _, code in utf8.codes(texte) do lettres[#lettres + 1] = utf8.char(code) end
	for n = #lettres - 1, 1, -1 do
		local essai = table.concat(lettres, "", 1, n) .. "..."
		if surface.GetTextSize(essai) <= largeur then return essai end
	end
	return "..."
end


local NOMS = { MOUSE1 = "Clic G", MOUSE2 = "Clic D", MOUSE3 = "Molette", SHIFT = "Maj", ALT = "Alt", CTRL = "Ctrl", SPACE = "Espace" }


function S.NomTouche(commande, repli)
	local t = input.LookupBinding(commande, true)
	if not t or t == "" then return repli end
	t = string.upper(t)
	return NOMS[t] or t
end


function S.Touche(nom, x, y, h)
	local l = math.max(h, S.Largeur(nom, "KvnTPE.Touche") + S.E(12))
	S.Boite(S.E(5), x, y, l, h, S.Craie66)
	S.Boite(S.E(4), x + 1, y + 1, l - 2, h - 2, S.Encre)
	S.Texte(nom, "KvnTPE.Touche", x + l / 2, y + (h - S.Hauteur("KvnTPE.Touche")) / 2, S.Craie, TEXT_ALIGN_CENTER)
	return l
end


function S.Son(cle)
	local son = T.Config.Sons[cle]
	if son and IsValid(LocalPlayer()) then surface.PlaySound(son) end
end

