-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/20-interface.lua














local C = KAVEN.Charte

KAVEN.Interface = KAVEN.Interface or {}
local I = KAVEN.Interface





function I.E(v)
	return math.Round(v * (ScrH() / 1080))
end







function I.Ef(v)
	return v * (ScrH() / 1080)
end







function I.Verre(x, y, l, h, rayon, alpha)
	rayon = rayon or I.E(14)
	draw.RoundedBox(rayon, x, y, l, h, Color(15, 42, 51, alpha or 184))


	surface.SetDrawColor(127, 232, 220, 46)
	surface.DrawOutlinedRect(x, y, l, h, 1)
end



function I.Pastille(x, y, l, h, couleur, alpha)
	draw.RoundedBox(h / 2, x, y, l, h,
		Color(couleur.r, couleur.g, couleur.b, alpha or 46))
end


function I.Barre(x, y, l, h, part, couleur)
	part = math.Clamp(part or 0, 0, 1)
	draw.RoundedBox(h / 2, x, y, l, h, Color(244, 247, 243, 24))
	if part <= 0 then return end

	local rempli = math.max(h, l * part)
	draw.RoundedBox(h / 2, x, y, rempli, h, couleur)


	draw.RoundedBox(h / 2, x, y, rempli, math.max(1, h / 3),
		Color(255, 255, 255, 40))
end



function I.Texte(texte, police, x, y, couleur, alignH, alignV)
	draw.SimpleText(texte, police, x, y, couleur,
		alignH or TEXT_ALIGN_LEFT, alignV or TEXT_ALIGN_TOP)
	surface.SetFont(police)
	local l = surface.GetTextSize(texte)
	return l
end













function I.LargeurEspace(texte, police, ecart)
	surface.SetFont(police)

	local total, n = 0, 0
	for _, point in utf8.codes(texte) do
		total = total + surface.GetTextSize(utf8.char(point)) + ecart
		n = n + 1
	end

	return n > 0 and (total - ecart) or 0
end







local largeurs = {}
function I.TexteEspace(texte, police, x, y, couleur, ecart, alignH)

	surface.SetFont(police)
	local total, n = 0, 0
	for _, point in utf8.codes(texte) do
		local l = surface.GetTextSize(utf8.char(point))
		n = n + 1
		largeurs[n] = l
		total = total + l + ecart
	end
	local large = n > 0 and (total - ecart) or 0

	if alignH == TEXT_ALIGN_CENTER then x = x - large / 2
	elseif alignH == TEXT_ALIGN_RIGHT then x = x - large end

	surface.SetFont(police)
	local avance, i = 0, 0
	for _, point in utf8.codes(texte) do
		local c = utf8.char(point)
		draw.SimpleText(c, police, x + avance, y, couleur,
			TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		i = i + 1
		avance = avance + largeurs[i] + ecart
	end

	return large
end














I.Ombre = Color(6, 17, 22, 70)

function I.TexteOmbre(texte, police, x, y, couleur, alignH, ecart)
	local d = I.Ef(2.4)
	local yo = y + I.Ef(2)

	for i = 0, 3 do
		local a = math.rad(i * 90 + 45)
		local ox, oy = x + math.cos(a) * d, yo + math.sin(a) * d
		if ecart then
			I.TexteEspace(texte, police, ox, oy, I.Ombre, ecart, alignH)
		else
			draw.SimpleText(texte, police, ox, oy, I.Ombre,
				alignH or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		end
	end

	if ecart then return I.TexteEspace(texte, police, x, y, couleur, ecart, alignH) end

	draw.SimpleText(texte, police, x, y, couleur,
		alignH or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	surface.SetFont(police)
	return (surface.GetTextSize(texte))
end







function I.TexteCerne(texte, police, x, y, couleur, bord, demi, alignH)
	for i = 0, 11 do
		local a = math.rad(i * 30)
		draw.SimpleText(texte, police, x + math.cos(a) * demi, y + math.sin(a) * demi,
			bord, alignH or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
	draw.SimpleText(texte, police, x, y, couleur,
		alignH or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end



function I.Centre(police, cy, hauteurLigne)
	local P = KAVEN.Polices
	local hl = hauteurLigne or P.Normale(police)
	return cy - hl / 2 + P.Decalage(police, hl)
end





function I.Tronquer(texte, police, largeur)
	surface.SetFont(police)
	if surface.GetTextSize(texte) <= largeur then return texte end

	local points = "…"
	local lPoints = surface.GetTextSize(points)
	local sortie = ""

	for _, point in utf8.codes(texte) do
		local essai = sortie .. utf8.char(point)
		if surface.GetTextSize(essai) + lPoints > largeur then break end
		sortie = essai
	end

	return sortie .. points
end



function I.Initiale(nom)
	for _, point in utf8.codes(nom) do
		local c = utf8.char(point)
		if string.find(c, "^%a$") then return string.upper(c) end
	end
	for _, point in utf8.codes(nom) do return utf8.char(point) end
	return "?"
end






function I.Propre(texte)
	texte = utf8.force(tostring(texte or ""))
	texte = string.gsub(texte, "%c", "")
	if texte == "" then texte = "?" end
	return texte
end






local roulements = {}





function I.Roule(cle, valeur, duree)
	valeur = tonumber(valeur) or 0
	duree = duree or 0.4

	local r = roulements[cle]
	if not r then
		roulements[cle] = { affiche = valeur, cible = valeur, depart = valeur, debut = 0 }
		return valeur
	end

	if r.cible ~= valeur then
		r.depart = r.affiche
		r.cible = valeur
		r.debut = SysTime()
	end

	if r.affiche == r.cible then return r.affiche end

	local part = math.Clamp((SysTime() - r.debut) / duree, 0, 1)

	part = 1 - math.pow(1 - part, 3)
	r.affiche = math.Round(Lerp(part, r.depart, r.cible))

	return r.affiche
end



function I.Montant(n)
	local texte = tostring(math.floor(tonumber(n) or 0))
	local signe = ""
	if string.sub(texte, 1, 1) == "-" then signe = "-"; texte = string.sub(texte, 2) end

	local sortie = ""
	local compte = 0
	for i = #texte, 1, -1 do
		sortie = string.sub(texte, i, i) .. sortie
		compte = compte + 1
		if compte % 3 == 0 and i > 1 then sortie = " " .. sortie end
	end
	return signe .. sortie
end







I.SonGain = "buttons/button15.wav"


function I.Son(chemin, palier)
	palier = math.Clamp(palier or 0, 0, 12)


	local hauteur = math.Clamp(math.Round(100 * math.pow(2, palier / 12)), 0, 255)
	surface.PlaySound(chemin or I.SonGain)
	return hauteur
end





local notifs = {}
local DUREE = 6

I.Genres = {
	argent = { couleur = C.Etincelle,  pastille = C.Etincelle },
	xp     = { couleur = C.TurquoiseClair, pastille = C.Turquoise },
	info   = { couleur = C.Craie,      pastille = C.Turquoise },
	alerte = { couleur = C.Alerte,     pastille = C.Alerte },
}

function I.Notifier(texte, genre, montant)
	table.insert(notifs, 1, {
		texte = tostring(texte or ""),
		genre = I.Genres[genre] and genre or "info",
		montant = tonumber(montant) or 0,
		ne = SysTime(),
		y = nil,
	})



	while #notifs > 6 do table.remove(notifs) end
end

function I.DessinerNotifications()
	if #notifs == 0 then return end

	local maintenant = SysTime()
    local marge = I.E(24)
	local hauteur = I.E(34)
	local ecart = I.E(8)
	local droite = ScrW() - marge

	for i = #notifs, 1, -1 do
		local n = notifs[i]
		local age = maintenant - n.ne

		if age > DUREE then
			table.remove(notifs, i)
		else
			local genre = I.Genres[n.genre]



			local entree = math.Clamp(age / 0.2, 0, 1)
			entree = 1 - math.pow(1 - entree, 3)
			local sortie = math.Clamp((DUREE - age) / 0.6, 0, 1)
			local alpha = math.floor(255 * sortie)

			surface.SetFont("Kaven.Petit")
			local largeurTexte = surface.GetTextSize(n.texte)
			local largeur = largeurTexte + I.E(52)

			local cibleY = marge + (i - 1) * (hauteur + ecart)
			n.y = n.y and Lerp(FrameTime() * 12, n.y, cibleY) or cibleY

			local x = droite - largeur + (1 - entree) * largeur

			I.Verre(x, n.y, largeur, hauteur, hauteur / 2, math.floor(184 * sortie))


			local r = I.E(9)
			draw.RoundedBox(r, x + I.E(10), n.y + hauteur / 2 - r, r * 2, r * 2,
				Color(genre.pastille.r, genre.pastille.g, genre.pastille.b, alpha))

			draw.SimpleText(n.texte, "Kaven.Petit", x + I.E(34), n.y + hauteur / 2,
				Color(genre.couleur.r, genre.couleur.g, genre.couleur.b, alpha),
				TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
	end
end



KAVEN.Net.Recevoir("kvn.ui.notif", function(d)
	I.Notifier(d.texte, d.genre, d.montant)



	if d.genre == "argent" and d.montant > 0 then
		I.Son(I.SonGain, 0)
	end
end)



concommand.Add("kaven_essai_notif", function()
	I.Notifier("+ 250 $ recus de Kevin_du_92", "argent", 250)
	timer.Simple(0.4, function() I.Notifier("Salaire verse + 45 $", "argent", 45) end)
	timer.Simple(0.8, function() I.Notifier("Niveau 12 atteint", "xp", 0) end)
end)

