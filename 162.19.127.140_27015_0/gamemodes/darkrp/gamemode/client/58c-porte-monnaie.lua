-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/58c-porte-monnaie.lua















local K = KAVEN.Credits
local N = KAVEN.Net
local CH = KAVEN.Charte

K.Etat = K.Etat or nil

local ENCRE = Color(7, 17, 27)
local HAUT, BAS = Color(20, 56, 67), Color(15, 42, 51)
local LAGON, OR, CRAIE, FAIBLE = CH.Turquoise, CH.Etincelle, CH.Craie, CH.CraieFaible
local ROUGE = Color(240, 106, 90)
local VERT = Color(155, 225, 93)

local function eclaircir(c, k) k = k or 22 return Color(math.min(255, c.r + k), math.min(255, c.g + k), math.min(255, c.b + k), c.a) end





local FACETTES = {
	{ { 100, 8 }, { 40, 62 }, { 78, 74 }, Color(182, 247, 239) },
	{ { 100, 8 }, { 78, 74 }, { 122, 74 }, Color(116, 236, 225) },
	{ { 100, 8 }, { 122, 74 }, { 160, 62 }, Color(51, 191, 180) },
	{ { 40, 62 }, { 78, 74 }, { 78, 166 }, { 40, 178 }, Color(95, 230, 217) },
	{ { 78, 74 }, { 122, 74 }, { 122, 166 }, { 78, 166 }, Color(46, 208, 195) },
	{ { 122, 74 }, { 160, 62 }, { 160, 178 }, { 122, 166 }, Color(21, 156, 147) },
	{ { 100, 232 }, { 40, 178 }, { 78, 166 }, Color(52, 205, 193) },
	{ { 100, 232 }, { 78, 166 }, { 122, 166 }, Color(26, 168, 158) },
	{ { 100, 232 }, { 122, 166 }, { 160, 178 }, Color(14, 127, 120) },
}
local CONTOUR = { { 100, 8 }, { 160, 62 }, { 160, 178 }, { 100, 232 }, { 40, 178 }, { 40, 62 } }
local COS, SIN = math.cos(math.rad(9)), math.sin(math.rad(9))



local function points(liste, x, y, h, gonfle)
	local s = h / 240
	local pts = {}
	for _, p in ipairs(liste) do
		if isnumber(p[1]) then
			local px, py = p[1] - 100, p[2] - 120
			if gonfle then
				local d = math.sqrt(px * px + py * py)
				if d > 0 then px, py = px * (d + gonfle) / d, py * (d + gonfle) / d end
			end
			pts[#pts + 1] = { x = x + (100 + px * COS - py * SIN) * s, y = y + (120 + px * SIN + py * COS) * s }
		end
	end
	local aire = 0
	for i = 1, #pts do
		local a, b = pts[i], pts[i % #pts + 1]
		aire = aire + (a.x * b.y - b.x * a.y)
	end
	if aire < 0 then
		local r = {}
		for i = #pts, 1, -1 do r[#r + 1] = pts[i] end
		pts = r
	end
	return pts
end

local function cercle(cx, cy, r, couleur)
	local pts = {}
	for i = 0, 23 do
		local a = math.rad(i * 15)
		pts[#pts + 1] = { x = cx + math.cos(a) * r, y = cy + math.sin(a) * r }
	end
	surface.SetDrawColor(couleur)
	surface.DrawPoly(pts)
end


function K.Kristal(x, y, h)
	draw.NoTexture()
	surface.SetDrawColor(ENCRE)
	surface.DrawPoly(points(CONTOUR, x, y, h, 9))
	for _, f in ipairs(FACETTES) do
		surface.SetDrawColor(f[#f])
		surface.DrawPoly(points(f, x, y, h))
	end
	local s = h / 240
	local cx, cy = x + 100 * s, y + 120 * s
	cercle(cx, cy, 44 * s, ENCRE)
	cercle(cx, cy, 39 * s, Color(255, 209, 102))
	cercle(cx - 6 * s, cy - 6 * s, 22 * s, Color(255, 236, 170))

	if h >= 96 then
		cercle(cx, cy, 27 * s, Color(34, 201, 190))
		draw.SimpleText("K", h >= 160 and "F4.Ti19" or "F4.Ti12", cx, cy, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end


local function montant(x, y, n, police, couleur, h)
	h = h or 24
	K.Kristal(x, y, h)
	local w = math.floor(h * 200 / 240)
	draw.SimpleText(K.Nombre(n), police or "F4.Ti19", x + w + 6, y + h / 2, couleur or OR, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	surface.SetFont(police or "F4.Ti19")
	return w + 6 + surface.GetTextSize(K.Nombre(n))
end




local function bouton(parent, x, y, w, h, texte, fond, encre, clic, police)
	local b = vgui.Create("DButton", parent)
	b:SetPos(x, y)
	b:SetSize(w, h)
	b:SetText("")
	b.Texte = texte
	b.Paint = function(s, bw, bh)
		local actif = s:IsEnabled()
		local dy = (actif and s:IsDown()) and 3 or 0
		draw.RoundedBox(12, 0, 4, bw, bh - 4, ENCRE)
		draw.RoundedBox(12, 0, dy, bw, bh - 4, ENCRE)
		local c = actif and (s:IsHovered() and eclaircir(fond) or fond) or Color(fond.r, fond.g, fond.b, 90)
		draw.RoundedBox(10, 2, dy + 2, bw - 4, bh - 8, c)
		draw.SimpleText(s.Texte, police or "F4.Ti19", bw / 2, dy + (bh - 4) / 2, actif and encre or Color(encre.r, encre.g, encre.b, 140), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	b.DoClick = function() surface.PlaySound("garrysmod/ui_click.wav") clic() end
	return b
end


local function lien(parent, x, y, w, texte, clic)
	local b = vgui.Create("DButton", parent)
	b:SetPos(x, y)
	b:SetSize(w, 22)
	b:SetText("")
	b.Paint = function(s, bw, bh)
		local c = s:IsHovered() and CRAIE or FAIBLE
		draw.SimpleText(texte, "F4.F14", bw / 2, bh / 2, c, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		if s:IsHovered() then
			surface.SetFont("F4.F14")
			local tw = surface.GetTextSize(texte)
			surface.SetDrawColor(c)
			surface.DrawRect(bw / 2 - tw / 2, bh - 3, tw, 1)
		end
	end
	b.DoClick = function() surface.PlaySound("garrysmod/ui_click.wav") clic() end
	return b
end

local function texte(parent, x, y, w, t, police, couleur, centre)
	local l = vgui.Create("DLabel", parent)
	l:SetPos(x, y)
	l:SetSize(w, 24)
	l:SetFont(police or "F4.F15")
	l:SetTextColor(couleur or CRAIE)
	l:SetText(t)
	l:SetWrap(true)
	l:SetAutoStretchVertical(true)
	if centre then l:SetContentAlignment(8) end
	return l
end


local function dessin(parent, x, y, w, h, peindre)
	local p = vgui.Create("DPanel", parent)
	p:SetPos(x, y)
	p:SetSize(w, h)
	p:SetMouseInputEnabled(false)
	p.Paint = function(_, pw, ph) peindre(pw, ph) end
	return p
end



local fenetre
local demande
local apres



local function versSite(modules, source)
	local B = KAVEN.Boutique
	if B and B.Ouvrir then B.Ouvrir(modules or {}, source) end
	if IsValid(fenetre) then fenetre:Remove() end
end


function K.Recu(p, e)
	e = e or K.Etat or {}
	local offerts = 0
	if e.bienvenue then offerts = offerts + math.min(p.kristaux, e.bienvenueMax or K.BienvenueMax) end
	if (e.bonusCarte or 0) > 0 then offerts = offerts + math.floor(p.kristaux * e.bonusCarte / 100 + 0.5) end
	return p.kristaux + offerts, offerts + (p.bonus or 0)
end


local function enUnClic(p, e)
	return e and e.carte and p.prix <= (e.max or 0) and p.prix <= (e.reste or 0)
end


local function packUnClic(manque, e)
	for _, p in ipairs(K.Packs) do
		if enUnClic(p, e) and K.Recu(p, e) >= manque then return p end
	end
	return nil
end

local remplir

local function fermer() if IsValid(fenetre) then fenetre:Remove() end end

local function cadre(h)
	if IsValid(fenetre) then fenetre:Remove() end
	local f = vgui.Create("DFrame")
	f:SetSize(560, h)
	f:Center()
	f:SetTitle("")
	f:ShowCloseButton(false)
	f:SetDraggable(false)
	f:MakePopup()
	f:SetKeyboardInputEnabled(false)
	f.Paint = function(_, w, fh)
		draw.RoundedBox(18, 0, 7, w, fh - 7, ENCRE)
		draw.RoundedBox(18, 0, 0, w, fh - 7, ENCRE)
		draw.RoundedBoxEx(16, 3, 3, w - 6, (fh - 13) / 2, HAUT, true, true, false, false)
		draw.RoundedBoxEx(16, 3, 3 + (fh - 13) / 2, w - 6, (fh - 13) / 2, BAS, false, false, true, true)
	end
	local x = vgui.Create("DButton", f)
	x:SetPos(560 - 46, 12)
	x:SetSize(32, 32)
	x:SetText("")
	x.Paint = function(s, w, bh)
		draw.RoundedBox(10, 0, 0, w, bh, s:IsHovered() and ROUGE or Color(240, 106, 90, 60))

		surface.SetDrawColor(CRAIE)
		for i = -1, 1 do
			surface.DrawLine(10 + i, 10, w - 10 + i, bh - 10)
			surface.DrawLine(w - 10 + i, 10, 10 + i, bh - 10)
		end
	end
	x.DoClick = fermer
	fenetre = f
	return f
end


local function ligneRecharge(f, y, p, e, unclic)
	local recu, offerts = K.Recu(p, e)
	local pct = p.bonus > 0 and math.floor(p.bonus * 100 / (p.kristaux - p.bonus) + 0.5) or 0
	dessin(f, 26, y, 320, 50, function()
		local w = montant(0, 3, recu, "F4.Ti19", OR, 26)
		if pct > 0 then
			surface.SetFont("F4.F13")
			local tw = surface.GetTextSize("+" .. pct .. " %")
			draw.RoundedBox(6, w + 10, 6, tw + 12, 20, VERT)
			draw.SimpleText("+" .. pct .. " %", "F4.F13", w + 16, 16, ENCRE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end
		if offerts > 0 then draw.SimpleText("dont " .. K.Nombre(offerts) .. " offerts", "F4.F13", 0, 40, VERT, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
	end)
	local t = string.gsub(K.Euros(p.prix), ",00", "") .. (unclic and " · un clic" or "")
	bouton(f, 340, y, 194, 48, t, p.id == "c250" and OR or LAGON, ENCRE, function()
		if unclic then
			apres = { etat = "attente", titre = "Recharge en cours…", ligne = e.carte .. " · " .. K.Euros(p.prix) }
			N.Envoyer("kvn.credits.recharger", { pack = p.id })
			remplir()
		else
			versSite({}, "credits")
		end
	end, "F4.G15")
end


remplir = function()
	local e = K.Etat
	local f = cadre(demande and 320 or 500)
	texte(f, 26, 18, 480, demande and "ACHETER EN KRISTAUX" or "TES KRISTAUX", "F4.Ti16", OR)

	if apres then

		local ok = apres.etat == "paye"
		texte(f, 26, 58, 508, apres.titre, "F4.Ti26", ok and VERT or CRAIE)
		texte(f, 26, 104, 508, apres.ligne or "", "F4.F16", FAIBLE)
		bouton(f, 26, f:GetTall() - 86, 508, 58, apres.bouton or "Fermer", ok and LAGON or HAUT, ok and ENCRE or CRAIE, function()
			local suite = apres.suite
			apres = nil
			if suite then suite() else fermer() end
		end)
		return
	end
	if not e or e.indisponible then
		texte(f, 26, 70, 508, e and "Le porte-monnaie ne répond pas. Réessaie dans un instant." or "Un instant…", "F4.F16", FAIBLE)
		return
	end

	local solde = e.solde or 0
	if not demande then

		dessin(f, 26, 50, 508, 44, function() montant(0, 0, solde, "F4.Ti26", solde < 0 and ROUGE or OR, 40) end)
		texte(f, 26, 100, 508, "Ils servent à tout : cartes, armes, voitures, clés, familles. Plus tu recharges, plus on t'en offre.", "F4.F14", FAIBLE)
		local y = 146
		if e.bienvenue then
			texte(f, 26, y, 508, "Ta première recharge est doublée : jusqu'à " .. K.Texte(e.bienvenueMax or K.BienvenueMax) .. " offerts.", "F4.G15", VERT)
			y = y + 30
		end
		for _, p in ipairs(K.Packs) do
			ligneRecharge(f, y, p, e, enUnClic(p, e))
			y = y + 56
		end
		texte(f, 26, y + 2, 508, e.carte and ("En un clic : " .. e.carte .. ". Au-delà de " .. string.gsub(K.Euros(e.max or 0), ",00", "") .. ", la page de la boutique.")
			or "Paiement sur la boutique, sécurisé : tes Kristaux arrivent ici dans la minute.", "F4.F13", FAIBLE)
		f:SetTall(math.max(f:GetTall(), y + 44))
		f:Center()
		return
	end


	local d = e.devis
	if not d then
		texte(f, 26, 70, 508, "Un instant…", "F4.F16", FAIBLE)
		return
	end
	if d.raison then
		texte(f, 26, 56, 508, d.raison, "F4.F16", ROUGE)
		bouton(f, 26, f:GetTall() - 86, 508, 58, "Voir sur la boutique", HAUT, CRAIE, function() versSite(demande.modules, demande.source) end)
		return
	end
	texte(f, 26, 50, 508, d.quoi ~= "" and d.quoi or (demande.titre or ""), "F4.Ti23", CRAIE)
	dessin(f, 26, 84, 508, 30, function() montant(0, 1, d.cout, "F4.Ti19", OR, 28) end)
	texte(f, 26, 120, 508, "Ton solde : " .. K.Texte(solde), "F4.F15", FAIBLE)
	if d.possible then
		texte(f, 26, 146, 508, "Il t'en restera " .. K.Texte(solde - d.cout) .. ".", "F4.F14", FAIBLE)
		bouton(f, 26, f:GetTall() - 104, 508, 62, "ACHETER · " .. string.upper(K.Texte(d.cout)), LAGON, ENCRE, function()
			apres = { etat = "attente", titre = "Achat en cours…", ligne = d.quoi }
			N.Envoyer("kvn.credits.acheter", { genre = demande.genre, quoi = demande.quoi, source = demande.source or "", majeur = demande.majeur == true })
			remplir()
		end)
		lien(f, 26, f:GetTall() - 36, 508, "Voir sur la boutique", function() versSite(demande.modules, demande.source) end)
		return
	end
	local manque = d.cout - solde
	texte(f, 26, 146, 508, "Il te manque " .. K.Texte(manque) .. ".", "F4.G15", ROUGE)
	local p = packUnClic(manque, e)
	if p then
		local recu = K.Recu(p, e)
		bouton(f, 26, f:GetTall() - 132, 508, 58, "RECHARGER " .. string.gsub(K.Euros(p.prix), ",00", "") .. " EN UN CLIC", OR, ENCRE, function()
			apres = { etat = "attente", titre = "Recharge en cours…", ligne = e.carte .. " · +" .. K.Texte(recu) }
			N.Envoyer("kvn.credits.recharger", { pack = p.id })
			remplir()
		end)
		texte(f, 26, f:GetTall() - 70, 508, e.carte .. " · +" .. K.Texte(recu) .. ", puis tu l'achètes d'un appui.", "F4.F14", FAIBLE, true)
	else

		bouton(f, 26, f:GetTall() - 132, 508, 58, "RECHARGER SUR LA BOUTIQUE", OR, ENCRE, function() versSite(demande.modules, demande.source) end)
		texte(f, 26, f:GetTall() - 70, 508, "Tu recharges, et c'est à toi tout de suite.", "F4.F14", FAIBLE, true)
	end
	lien(f, 26, f:GetTall() - 40, 508, "Voir sur la boutique", function() versSite(demande.modules, demande.source) end)
end




function K.Ouvrir(achat)
	demande, apres = achat, nil
	if K.Etat then K.Etat.devis = nil end
	remplir()
	N.Envoyer("kvn.credits.demander", { genre = achat and achat.genre or "", quoi = achat and achat.quoi or "frais" })
	N.Envoyer("kvn.boutique.vue", { source = "credits_fenetre:" .. string.sub(achat and (achat.source or achat.genre) or "porte-monnaie", 1, 22) })
end



function K.PourF7(modules)
	if not (istable(modules) and #modules > 0 and #modules <= 3) then return false end
	local e = K.Etat
	if not (e and not e.indisponible and ((e.solde or 0) > 0 or e.carte)) then return false end
	local V = KAVEN.VIP
	for _, id in ipairs(modules) do
		if not (V and V.AVie and V.AVie[id]) or (V.A and V.A(LocalPlayer(), id)) then return false end
	end
	return true
end



N.Recevoir("kvn.credits.etat", function(d)
	local e = util.JSONToTable(d.json or "", false, true)
	if not e then return end


	if e.indisponible and istable(K.Etat) and not K.Etat.indisponible and K.Etat.solde then return end

	if not e.devis and demande and K.Etat and K.Etat.devis then
		e.devis = K.Etat.devis
		if not e.devis.raison then e.devis.possible = (e.solde or 0) >= (e.devis.cout or 0) end
	end
	K.Etat = e
	if IsValid(fenetre) and not (apres and apres.etat == "attente") then remplir() end
	hook.Run("KavenCreditsEtat", e)
end)

N.Recevoir("kvn.credits.resultat", function(d)
	local r = util.JSONToTable(d.json or "", false, true)
	if not r then return end
	hook.Run("KavenCreditsResultat", r)


	if r.source == "caisses" or (r.source == "caisses_recharge" and r.etat == "paye" and not r.recharge) then
		if K.Etat and r.solde then K.Etat.solde = tonumber(r.solde) or K.Etat.solde end
		if r.source == "caisses_recharge" then fermer() end
		return
	end
	if r.recharge then
		if r.etat == "paye" then
			surface.PlaySound("ambient/levels/labs/coinslot1.wav")

			local avant = K.Etat and tonumber(K.Etat.solde)
			local gagne = avant and tonumber(r.solde) and (tonumber(r.solde) - avant) or tonumber(r.credits) or 0
			if K.Etat then
				K.Etat.solde = tonumber(r.solde) or K.Etat.solde
				K.Etat.bienvenue = false
			end
			apres = { etat = "paye", titre = "+" .. K.Texte(gagne), ligne = "Ton solde : " .. K.Texte(r.solde),
				bouton = demande and "Continuer" or "Fermer",
				suite = demande and function() K.Ouvrir(demande) end or nil }
		elseif r.etat == "valider" then
			if isstring(r.url) and string.StartWith(r.url, "https://") then gui.OpenURL(r.url) end
			apres = { etat = "valider", titre = "Valide chez ta banque", ligne = "La page de ta banque s'est ouverte. Tes Kristaux arrivent dès que c'est validé." }
		elseif r.etat == "page" or r.etat == "aucune" then
			versSite({}, "credits")
			return
		else
			apres = { etat = "refuse", titre = "Recharge refusée", ligne = r.raison or "Ta banque a refusé le paiement." }
		end
	else
		if r.etat == "paye" then
			surface.PlaySound("garrysmod/save_load4.wav")
			if K.Etat then K.Etat.solde = tonumber(r.solde) or K.Etat.solde end
			local ligne = r.genre == "cles" and "Tes clés arrivent : F9 pour ouvrir." or "C'est sur toi dans quelques secondes, pour toujours."
			apres = { etat = "paye", titre = "C'est à toi !", ligne = ligne .. " Il te reste " .. K.Texte(r.solde) .. "." }
		elseif r.etat == "manque" then
			if K.Etat then K.Etat.solde = tonumber(r.solde) or K.Etat.solde end
			apres = nil
			if demande then K.Ouvrir(demande) end
			return
		else
			apres = { etat = "refuse", titre = "Pas passé", ligne = r.raison or "Cet achat n'est pas passé : rien n'a été pris." }
		end
	end
	if IsValid(fenetre) or apres then remplir() end
end)

N.Recevoir("kvn.credits.ouvrir", function() K.Ouvrir(nil) end)

