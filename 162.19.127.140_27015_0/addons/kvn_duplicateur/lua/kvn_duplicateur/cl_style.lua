-- oink.industries
-- lua source: addons/kvn_duplicateur/lua/kvn_duplicateur/cl_style.lua






local D = KvnDupe
D.Style = D.Style or {}
local S = D.Style

S.Encre        = Color(15, 42, 51)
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
S.Noir         = Color(6, 24, 30)


function S.E(v)
	return math.floor(v * math.Clamp(ScrH() / 1080, 0.7, 2) + 0.5)
end



local POLICES = {
	{ "KvnDupe.Titre", "Kaven Titre", 21, 1.145 },
	{ "KvnDupe.Fort", "Kaven Texte Fort", 16, 1.251 },
	{ "KvnDupe.Texte", "Kaven Texte Moyen", 15, 1.251 },
	{ "KvnDupe.Petit", "Kaven Texte", 13, 1.251 },
	{ "KvnDupe.Touche", "Kaven Texte Fort", 13, 1.251 },
	{ "KvnDupe.Ecran", "Kaven Titre", 30, 1.145, true },
	{ "KvnDupe.EcranPetit", "Kaven Texte Fort", 20, 1.251, true },
	{ "KvnDupe.EcranGros", "Kaven Titre", 76, 1.145, true },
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
hook.Add("OnScreenSizeChanged", "kvn_dupe_polices", function() S.Polices() end)


function S.Boite(rayon, x, y, l, h, couleur)
	draw.RoundedBox(math.floor(rayon), math.floor(x), math.floor(y), math.floor(l), math.floor(h), couleur)
end



function S.Carte(rayon, x, y, l, h, couleur)
	local Dessin = KAVEN and KAVEN.Dessin
	rayon, x, y, l, h = math.floor(rayon), math.floor(x), math.floor(y), math.floor(l), math.floor(h)
	if Dessin and Dessin.Boite and Dessin.Utilisable ~= false and l >= rayon * 2 and h >= rayon * 2 then
		if Dessin.Boite(x, y, l, h, rayon, couleur, couleur.a) then return end
	end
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

function S.Largeur(texte, police)
	surface.SetFont(police)
	return (surface.GetTextSize(texte))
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


function S.Envelopper(texte, police, largeur)
	surface.SetFont(police)
	local lignes, ligne = {}, ""
	for mot in string.gmatch(texte, "%S+") do
		local essai = ligne == "" and mot or (ligne .. " " .. mot)
		if ligne == "" or surface.GetTextSize(essai) <= largeur then
			ligne = essai
		else
			lignes[#lignes + 1] = ligne
			ligne = mot
		end
	end
	if ligne ~= "" then lignes[#lignes + 1] = ligne end
	return lignes
end


local NOMS = {
	MOUSE1 = "Clic gauche", MOUSE2 = "Clic droit", MOUSE3 = "Clic molette", SHIFT = "Maj", RSHIFT = "Maj",
	ALT = "Alt", RALT = "Alt", CTRL = "Ctrl", RCTRL = "Ctrl", SPACE = "Espace", MWHEELUP = "Molette", MWHEELDOWN = "Molette",
}


function S.Touche(commande, repli)
	local t = input.LookupBinding(commande, true)
	if not t or t == "" then return repli end
	t = string.upper(t)
	return NOMS[t] or t
end

