-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/82b-sondages.lua










local S = KAVEN.Sondages
local N = KAVEN.Net
local CH = KAVEN.Charte or {}

local TURQ = CH.Turquoise or Color(34, 201, 190)
local LAGON = CH.TurquoiseClair or Color(127, 232, 220)
local ENCRE = CH.Encre or Color(15, 42, 51)
local ENCREP = CH.EncreProfond or Color(10, 31, 38)
local CRAIE = CH.Craie or Color(244, 247, 243)
local OR = CH.Etincelle or Color(255, 209, 102)
local ALERTE = CH.Alerte or Color(240, 106, 90)
local BORD = Color(7, 17, 27)
local HAUT = Color(20, 56, 67)
local FAIBLE = Color(244, 247, 243, 184)

local LIGNE = Color(31, 62, 72)
local LISERE = Color(36, 79, 86)
local SURVOL = Color(22, 78, 84)
local CHAMP = ENCREP
local BARRE = Color(34, 201, 190, 72)
local BARRE_OR = Color(255, 209, 102, 90)
local GRAD = Material("vgui/gradient-u")

local SONS = { debut = "buttons/blip1.wav", vote = "garrysmod/ui_click.wav", fin = "garrysmod/content_downloaded.wav" }

local P = { id = 0, phase = S.FINI, choix = {}, compte = {}, moi = 0, total = 0, fin = 0, duree = 0, efface = 0 }
S.Etat = P

local function s(v) return math.floor(v * ScrH() / 1080 + 0.5) end



local echelle
local function polices()
	local e = ScrH()
	if echelle == e then return end
	echelle = e
	local function f(nom, police, taille)
		surface.CreateFont(nom, { font = police, size = math.max(10, s(taille)), weight = 400, antialias = true, extended = true })
	end
	f("KvnSondage.Question", "Kaven Titre", 25)
	f("KvnSondage.Pastille", "Kaven Titre", 15)
	f("KvnSondage.Chrono", "Kaven Titre", 21)
	f("KvnSondage.Num", "Kaven Titre", 18)
	f("KvnSondage.Pc", "Kaven Titre", 20)
	f("KvnSondage.Choix", "Kaven Texte Moyen", 19)
	f("KvnSondage.ChoixFort", "Kaven Texte Fort", 21)
	f("KvnSondage.Pied", "Kaven Texte Moyen", 16)
	f("KvnSondage.PiedFort", "Kaven Texte Fort", 16)
	f("KvnSondage.Touche", "Kaven Titre", 15)
	f("KvnSondage.MenuTitre", "Kaven Titre", 32)
	f("KvnSondage.Sous", "Kaven Texte", 17)
	f("KvnSondage.Etiquette", "Kaven Titre", 16)
	f("KvnSondage.Compteur", "Kaven Texte", 15)
	f("KvnSondage.Champ", "Kaven Texte", 19)
	f("KvnSondage.Bouton", "Kaven Titre", 20)
end



local function boite(x, y, w, h, r, c) draw.RoundedBox(math.max(0, r), x, y, w, h, c) end


local function panneau(x, y, w, h, r)
	r = r or s(18)
	local e = s(3)
	boite(x, y + s(6), w, h, r, BORD)
	boite(x, y, w, h, r, BORD)
	boite(x + e, y + e, w - 2 * e, h - 2 * e, r - e, HAUT)
	boite(x + e, y + h - e - 2 * r, w - 2 * e, 2 * r, r - e, ENCRE)
	surface.SetDrawColor(ENCRE.r, ENCRE.g, ENCRE.b, 255)
	surface.SetMaterial(GRAD)
	surface.DrawTexturedRect(x + e, y + e + r, w - 2 * e, h - 2 * e - 3 * r)
end


local function cadre(x, y, w, h, r, contour, fond, ep)
	ep = ep or s(2)
	boite(x, y, w, h, r, contour)
	boite(x + ep, y + ep, w - 2 * ep, h - 2 * ep, r - ep, fond)
end

local function texte(t, police, x, y, c, ax, ay)
	draw.SimpleText(t, police, x, y, c, ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_CENTER)
end


local function couronne(cx, cy, l, c)
	draw.NoTexture()
	surface.SetDrawColor(c.r, c.g, c.b, 255)
	local h = math.floor(l * 0.6)
	surface.DrawRect(cx - l, cy + h - s(4), 2 * l, s(4))
	for _, px in ipairs({ -l, 0, l }) do
		local bx = math.Clamp(px, -l + s(4), l - s(4))
		surface.DrawPoly({ { x = cx + bx - s(4), y = cy + h - s(3) }, { x = cx + px, y = cy - h }, { x = cx + bx + s(4), y = cy + h - s(3) } })
	end
end


local function pastille(x, y, mot, couleur, avecCouronne)
	surface.SetFont("KvnSondage.Pastille")
	local tw = surface.GetTextSize(mot)
	local h = s(28)
	local w = s(12) + s(18) + s(7) + tw + s(12)
	cadre(x, y, w, h, h / 2, BORD, couleur, s(2))
	local ix, iy = x + s(12), y + h / 2
	surface.SetDrawColor(ENCRE.r, ENCRE.g, ENCRE.b, 255)
	if avecCouronne then
		couronne(ix + s(9), iy, s(9), ENCRE)
	else
		surface.DrawRect(ix + s(1), iy, s(3), s(6))
		surface.DrawRect(ix + s(7), iy - s(6), s(3), s(12))
		surface.DrawRect(ix + s(13), iy - s(2), s(3), s(8))
	end
	texte(mot, "KvnSondage.Pastille", ix + s(18) + s(7), iy, ENCRE)
	return w
end


local function chrono(x, y, r, c)
	for k = 0, 1 do surface.DrawCircle(x, y, r - k, c.r, c.g, c.b, 255) end
	surface.SetDrawColor(c.r, c.g, c.b, 255)
	surface.DrawLine(x, y, x, y - r + s(3))
	surface.DrawLine(x, y, x + r - s(4), y + s(2))
	surface.DrawRect(x - s(3), y - r - s(4), s(7), s(2))
end


local function lignes(t, police, w, max)
	surface.SetFont(police)


	t = string.gsub(t, " ([%?!:;])", "\1%1")
	local out, cur = {}, ""
	for mot in string.gmatch(t, "%S+") do
		local affiche = string.gsub(mot, "\1", " ")
		local essai = cur == "" and affiche or (cur .. " " .. affiche)
		if surface.GetTextSize(essai) <= w or cur == "" then cur = essai
		else out[#out + 1] = cur cur = affiche end
	end
	if cur ~= "" then out[#out + 1] = cur end
	if #out > max then
		out[max] = out[max] .. "…"
		for i = #out, max + 1, -1 do out[i] = nil end
	end
	return out
end

local function pourcent(i)
	if P.total <= 0 then return 0 end
	return math.floor((P.compte[i] or 0) / P.total * 100 + 0.5)
end

local function peutVoter() return P.phase == S.VOTE and P.moi == 0 and P.fin > CurTime() end

local function curseur(oui)
	oui = oui == true
	if oui == (P.curseur == true) then return end
	P.curseur = oui
	gui.EnableScreenClicker(oui)
end

local function sousSouris()
	if not (P.zones and vgui.CursorVisible()) then return nil end
	local mx, my = gui.MousePos()
	for i, z in ipairs(P.zones) do
		if mx >= z[1] and mx <= z[1] + z[3] and my >= z[2] and my <= z[2] + z[4] then return i end
	end
end

local function dessinerCarte()
	if P.phase == S.FINI or #P.choix == 0 then return end
	if P.phase == S.RESULTAT and CurTime() > P.efface then return end
	polices()
	local W, pad = s(400), s(18)
	local n = #P.choix
	local resultat = P.phase == S.RESULTAT
	local apresVote = resultat or P.moi > 0

	local gagnant
	if resultat and P.total > 0 then
		local m = -1
		for i = 1, n do
			local v = P.compte[i] or 0
			if v > m then m, gagnant = v, i elseif v == m then gagnant = nil end
		end
	end
	local q = lignes(P.question, "KvnSondage.Question", W - 2 * pad, 3)
	surface.SetFont("KvnSondage.Question")
	local _, lh = surface.GetTextSize("Ag")
	local hL, gap = s(50), s(8)
	local hLignes = 0
	for i = 1, n do hLignes = hLignes + ((resultat and i == gagnant) and s(60) or hL) + (i < n and gap or 0) end
	local H = pad + s(28) + s(12) + #q * lh + s(14) + hLignes + s(14) + s(30) + s(16)
	local x = ScrW() - s(24) - W
	local y = s(184)
	local Z = KAVEN.Zones
	if Z and Z.Sous then y = Z.Sous("kvn_sondage", x, y, W, H + s(6), 19, s(10)) end
	if Z and Z.Poser then Z.Poser("kvn_sondage", x, y, W, H + s(6), 19) end

	panneau(x, y, W, H)

	local ty = y + pad
	pastille(x + pad, ty, resultat and "RÉSULTAT" or "SONDAGE", resultat and OR or TURQ, resultat)
	if resultat then
		texte(P.total .. (P.total > 1 and " votes" or " vote"), "KvnSondage.Chrono", x + W - pad, ty + s(14), CRAIE, TEXT_ALIGN_RIGHT)
	else
		local t = S.Temps(P.fin - CurTime())
		surface.SetFont("KvnSondage.Chrono")
		local tw = surface.GetTextSize(t)
		texte(t, "KvnSondage.Chrono", x + W - pad, ty + s(14), CRAIE, TEXT_ALIGN_RIGHT)
		chrono(x + W - pad - tw - s(14), ty + s(15), s(9), CRAIE)
	end

	local qy = ty + s(28) + s(12)
	for i, l in ipairs(q) do texte(l, "KvnSondage.Question", x + pad, qy + (i - 1) * lh, CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP) end

	local ly = qy + #q * lh + s(14)
	local survol = (not apresVote) and sousSouris() or nil
	P.zones = {}
	for i = 1, n do
		local gros = resultat and i == gagnant
		local h = gros and s(60) or hL
		local moi = (not resultat) and P.moi == i
		local contour = (gros and OR) or (moi and OR) or (survol == i and TURQ) or LISERE
		local fond = (survol == i) and SURVOL or LIGNE
		local lx, lw = x + pad, W - 2 * pad
		cadre(lx, ly, lw, h, s(13), contour, fond, s(2))
		P.zones[i] = { lx, ly, lw, h }
		if apresVote then
			local pc = pourcent(i)
			local bw = math.floor((lw - s(4)) * pc / 100)
			if bw > 0 then
				render.SetScissorRect(lx + s(2), ly + s(2), lx + s(2) + bw, ly + h - s(2), true)
				boite(lx + s(2), ly + s(2), lw - s(4), h - s(4), s(11), (gros or moi) and BARRE_OR or BARRE)
				render.SetScissorRect(0, 0, 0, 0, false)
			end
		end

		local nb = gros and s(38) or s(32)
		local nx, ny = lx + s(9), ly + (h - nb) / 2
		cadre(nx, ny, nb, nb, s(9), BORD, (gros or moi) and OR or TURQ, s(2))
		texte(tostring(i), "KvnSondage.Num", nx + nb / 2, ny + nb / 2, ENCRE, TEXT_ALIGN_CENTER)

		local fin = lx + lw - s(14)
		if apresVote then
			local pc = pourcent(i) .. " %"
			surface.SetFont("KvnSondage.Pc")
			local pw = surface.GetTextSize(pc)
			texte(pc, "KvnSondage.Pc", fin, ly + h / 2, (gros or moi) and OR or CRAIE, TEXT_ALIGN_RIGHT)
			fin = fin - pw - s(10)
			if moi or gros then

				surface.SetDrawColor(OR.r, OR.g, OR.b, 255)
				local cx, cy = fin - s(9), ly + h / 2
				if gros then
					couronne(cx, cy, s(10), OR)
				else
					for k = 0, 1 do
						surface.DrawLine(cx - s(7), cy + k, cx - s(2), cy + s(5) + k)
						surface.DrawLine(cx - s(2), cy + s(5) + k, cx + s(7), cy - s(5) + k)
					end
				end
				fin = fin - s(24)
			end
		end
		local tx = nx + nb + s(12)
		render.SetScissorRect(tx, ly, fin, ly + h, true)
		texte(P.choix[i], gros and "KvnSondage.ChoixFort" or "KvnSondage.Choix", tx, ly + h / 2, CRAIE)
		render.SetScissorRect(0, 0, 0, 0, false)
		ly = ly + h + gap
	end

	local py = ly - gap + s(14) + s(15)
	if resultat then
		texte("Sondage terminé", "KvnSondage.Pied", x + pad, py, FAIBLE)
		texte("se ferme dans " .. math.max(0, math.ceil(P.efface - CurTime())) .. " s", "KvnSondage.Pied", x + W - pad, py, FAIBLE, TEXT_ALIGN_RIGHT)
	elseif P.moi > 0 then
		texte("Vote compté", "KvnSondage.PiedFort", x + pad, py, CRAIE)
		texte(P.total .. (P.total > 1 and " votes" or " vote"), "KvnSondage.Pied", x + W - pad, py, FAIBLE, TEXT_ALIGN_RIGHT)
	else
		local kx = x + pad
		if P.curseur then
			texte("Clique sur ta réponse", "KvnSondage.PiedFort", kx, py, CRAIE)
		else
			surface.SetFont("KvnSondage.Touche")
			local kw = math.max(s(42), surface.GetTextSize("F3") + s(16))
			boite(kx, py - s(16) + s(3), kw, s(32), s(8), BORD)
			cadre(kx, py - s(16), kw, s(32), s(8), BORD, CRAIE, s(2))
			texte("F3", "KvnSondage.Touche", kx + kw / 2, py, ENCRE, TEXT_ALIGN_CENTER)
			texte("puis clique", "KvnSondage.Pied", kx + kw + s(8), py, FAIBLE)
		end
		texte("ou !vote " .. (n > 2 and ("1 à " .. n) or "1 ou 2"), "KvnSondage.Pied", x + W - pad, py, FAIBLE, TEXT_ALIGN_RIGHT)
	end

	if P.phase == S.VOTE and P.duree > 0 then
		local f = math.Clamp((P.fin - CurTime()) / P.duree, 0, 1)
		local jx, jw, jy = x + pad, W - 2 * pad, y + H - s(9)
		boite(jx, jy, jw, s(6), s(3), Color(255, 255, 255, 20))
		if f > 0 then boite(jx, jy, math.max(s(6), jw * f), s(6), s(3), TURQ) end
	end
end


hook.Add("HUDPaint", "kvn_sondages", function()
	local ok, err = pcall(dessinerCarte)
	if not ok then
		P.phase = S.FINI
		ErrorNoHalt("[KAVEN] sondage, dessin : " .. tostring(err) .. "\n")
	end
end)



local function voter(i)
	if not peutVoter() or not P.choix[i] then return end
	P.moi = i
	P.compte[i] = (P.compte[i] or 0) + 1
	P.total = P.total + 1
	surface.PlaySound(SONS.vote)
	N.Envoyer("kvn.sondage.voter", { id = P.id, choix = i })
	curseur(false)
end


hook.Add("PlayerBindPress", "kvn_sondages", function(_, bind, presse)
	if not presse or not peutVoter() then return end
	if string.find(string.lower(bind), "gm_showspare1", 1, true) then
		curseur(not P.curseur)
		return true
	end
end)


hook.Add("GUIMousePressed", "kvn_sondages", function(code)
	if code ~= MOUSE_LEFT or not peutVoter() or not P.curseur then return end
	local i = sousSouris()
	if i then voter(i) end
end)

timer.Create("kvn_sondages_curseur", 0.25, 0, function()
	if P.curseur and not peutVoter() then curseur(false) end
end)



N.Recevoir("kvn.sondage.etat", function(d)
	local nouveau = d.id ~= P.id
	local ancienne = nouveau and S.FINI or P.phase
	P.id, P.phase, P.question, P.moi = d.id, d.phase, d.question, d.moi
	P.duree = d.duree
	P.fin = CurTime() + (d.reste or 0)
	P.choix, P.compte, P.total = {}, {}, 0
	for i = 1, d.n do
		P.choix[i] = d["c" .. i]
		P.compte[i] = d["v" .. i] or 0
		P.total = P.total + P.compte[i]
	end
	if P.phase == S.VOTE and nouveau then
		surface.PlaySound(SONS.debut)
		chat.AddText(OR, "★ Sondage", CRAIE, " : " .. P.question .. " ", FAIBLE, "(F3 pour voter)")
	elseif P.phase == S.RESULTAT and ancienne ~= S.RESULTAT then
		P.efface = CurTime() + S.ResultatDuree
		surface.PlaySound(SONS.fin)
		local m, g = -1, nil
		for i = 1, #P.choix do
			local v = P.compte[i] or 0
			if v > m then m, g = v, i elseif v == m then g = nil end
		end
		if P.total == 0 then
			chat.AddText(OR, "★ Sondage terminé", CRAIE, " : aucun vote.")
		elseif g then
			chat.AddText(OR, "★ Sondage terminé", CRAIE, " : « " .. P.choix[g] .. " » l'emporte avec " .. pourcent(g) .. " % (" .. P.total .. " votes).")
		else
			chat.AddText(OR, "★ Sondage terminé", CRAIE, " : égalité en tête (" .. P.total .. " votes).")
		end
	end
	if P.phase ~= S.VOTE then curseur(false) end
	if IsValid(S.Menu) and S.Menu.MajEtat then S.Menu:MajEtat() end
end)



local function fermerMenu()
	if IsValid(S.Menu) then S.Menu:Remove() end
	S.Menu = nil
end

local function bouton(parent, x, y, w, h, mot, genre, clic)
	local b = vgui.Create("DButton", parent)
	b:SetPos(x, y)
	b:SetSize(w, h)
	b:SetText("")
	b.Paint = function(self, bw, bh)
		local actif = self:IsEnabled()
		local survol = self:IsHovered() and actif
		if genre == "plein" or genre == "alerte" then
			local c = genre == "alerte" and ALERTE or TURQ
			boite(0, s(5), bw, bh - s(5), s(14), BORD)
			cadre(0, survol and s(1) or 0, bw, bh - s(5), s(14), BORD, actif and c or LISERE, s(3))
			texte(mot, "KvnSondage.Bouton", bw / 2, (bh - s(5)) / 2 + (survol and s(1) or 0), genre == "alerte" and CRAIE or ENCRE, TEXT_ALIGN_CENTER)
		else
			cadre(0, 0, bw, bh - s(5), s(14), survol and TURQ or LISERE, HAUT, s(3))
			texte(mot, "KvnSondage.Bouton", bw / 2, (bh - s(5)) / 2, CRAIE, TEXT_ALIGN_CENTER)
		end
		return true
	end
	b.DoClick = function() if b:IsEnabled() then clic() end end
	return b
end


local function couper(t, max)
	if utf8.len(t) and utf8.len(t) > max then return string.sub(t, 1, (utf8.offset(t, max + 1) or (#t + 1)) - 1) end
	return t
end



local function champ(parent, x, y, w, h, valeur, max, auChangement, retrait)
	retrait = retrait or s(14)
	local c = vgui.Create("EditablePanel", parent)
	c:SetPos(x, y)
	c:SetSize(w, h)
	local e = vgui.Create("DTextEntry", c)
	e:SetPos(retrait, 0)
	e:SetSize(w - retrait - s(52), h)
	e:SetFont("KvnSondage.Champ")
	e:SetText(valeur or "")
	e:SetUpdateOnType(true)
	e:SetDrawLanguageID(false)
	c.Entree = e
	c.Paint = function(self, cw, ch)
		cadre(0, 0, cw, ch, s(13), e:HasFocus() and TURQ or LISERE, CHAMP, s(2))
		if self.Badge then
			cadre(s(12), (ch - s(30)) / 2, s(30), s(30), s(8), BORD, TURQ, s(2))
			texte(self.Badge, "KvnSondage.Num", s(12) + s(15), ch / 2, ENCRE, TEXT_ALIGN_CENTER)
		end
	end
	e.Paint = function(self, ew, eh)
		if self:GetText() == "" and c.Indice then texte(c.Indice, "KvnSondage.Champ", s(2), eh / 2, Color(244, 247, 243, 90)) end
		self:DrawTextEntryText(CRAIE, TURQ, CRAIE)
	end
	e.OnValueChange = function(self, v)
		local cu = couper(v, max)
		if cu ~= v then self:SetText(cu) self:SetCaretPos(#cu) end
		auChangement(cu)
	end
	c.OnMousePressed = function() e:RequestFocus() end
	return c
end

local function ouvrirMenu(actif)
	fermerMenu()
	polices()
	local M = S.Brouillon or { question = "", reponses = { "", "" }, duree = S.DureeDefaut }
	S.Brouillon = M
	local fen = vgui.Create("EditablePanel")
	S.Menu = fen
	local W, pad = s(660), s(28)
	fen:SetSize(W, s(200))
	fen:MakePopup()
	fen.Erreur = nil

	local function construire()
		fen:Clear()
		fen.Mode = P.phase == S.VOTE
		local y = s(26)
		fen.Titre = (P.phase == S.VOTE) and "Sondage en cours" or "Nouveau sondage"
		fen.SousTitre = (P.phase == S.VOTE) and "Les votes arrivent en direct." or "Tout le serveur le voit. Un vote par joueur."
		y = y + s(40) + s(28)
		local croix = vgui.Create("DButton", fen)
		croix:SetPos(W - s(18) - s(44), s(18))
		croix:SetSize(s(44), s(48))
		croix:SetText("")
		croix.Paint = function(self, cw, chh)
			boite(0, s(4), cw, cw, s(12), BORD)
			cadre(0, 0, cw, cw, s(12), BORD, ALERTE, s(3))
			surface.SetDrawColor(255, 255, 255, 255)
			local c, d = cw / 2, s(7)
			for k = -1, 1 do
				surface.DrawLine(c - d + k, c - d, c + d + k, c + d)
				surface.DrawLine(c + d + k, c - d, c - d + k, c + d)
			end
			return true
		end
		croix.DoClick = fermerMenu

		if P.phase == S.VOTE then

			fen.Lignes = {}
			fen.QuestionY = y
			y = y + s(44)
			for i = 1, #P.choix do
				fen.Lignes[i] = y
				y = y + s(58)
			end
			y = y + s(10)
			bouton(fen, W - pad - s(260), y, s(260), s(59), "Terminer maintenant", "alerte", function()
				N.Envoyer("kvn.sondage.terminer", {})
			end)
			bouton(fen, W - pad - s(260) - s(12) - s(150), y, s(150), s(59), "Fermer", "discret", fermerMenu)
			y = y + s(59) + pad
		else

			fen.EtiquetteQ = y
			y = y + s(28)
			local q = champ(fen, pad, y, W - 2 * pad, s(52), M.question, S.QuestionMax, function(v) M.question = v end)
			q.Indice = "Ta question pour la ville"
			y = y + s(52) + s(22)

			fen.EtiquetteR = y
			y = y + s(28)
			for i = 1, #M.reponses do
				local e = champ(fen, pad, y, W - 2 * pad, s(52), M.reponses[i], S.ChoixMax, function(v) M.reponses[i] = v end,
					s(12) + s(30) + s(12))
				e.Indice = "Réponse " .. i
				e.Badge = tostring(i)
				if i > S.ChoixMin then
					local moins = vgui.Create("DButton", e)
					moins:SetSize(s(36), s(36))
					moins:SetPos(W - 2 * pad - s(44), s(8))
					moins:SetText("")
					moins.Paint = function(self, mw, mh)
						local c = self:IsHovered() and ALERTE or Color(244, 247, 243, 140)
						surface.SetDrawColor(c.r, c.g, c.b, 255)
						local m, d = mw / 2, s(6)
						for k = 0, 1 do
							surface.DrawLine(m - d + k, m - d, m + d + k, m + d)
							surface.DrawLine(m + d + k, m - d, m - d + k, m + d)
						end
						return true
					end
					moins.DoClick = function() table.remove(M.reponses, i) construire() end
				end
				y = y + s(52) + s(10)
			end
			if #M.reponses < S.ChoixNb then
				local plus = vgui.Create("DButton", fen)
				plus:SetPos(pad, y)
				plus:SetSize(W - 2 * pad, s(48))
				plus:SetText("")
				plus.Paint = function(self, pw, ph)
					local c = self:IsHovered() and TURQ or LISERE

					surface.SetDrawColor(c.r, c.g, c.b, 255)
					for k = 0, pw, s(12) do surface.DrawRect(k, 0, s(6), s(2)) surface.DrawRect(k, ph - s(2), s(6), s(2)) end
					for k = 0, ph, s(12) do surface.DrawRect(0, k, s(2), s(6)) surface.DrawRect(pw - s(2), k, s(2), s(6)) end
					texte("+  Ajouter une réponse", "KvnSondage.Champ", s(16), ph / 2, LAGON)
					return true
				end
				plus.DoClick = function() M.reponses[#M.reponses + 1] = "" construire() end
				y = y + s(48) + s(18)
			else
				y = y + s(8)
			end

			fen.EtiquetteD = y
			y = y + s(28)
			local bw = math.floor((W - 2 * pad - 3 * s(10)) / 4)
			for k, d in ipairs(S.Durees) do
				local seg = vgui.Create("DButton", fen)
				seg:SetPos(pad + (k - 1) * (bw + s(10)), y)
				seg:SetSize(bw, s(50))
				seg:SetText("")
				seg.Paint = function(self, sw, sh)
					local oui = M.duree == d
					if oui then
						boite(0, s(4), sw, sh - s(4), s(12), BORD)
						cadre(0, 0, sw, sh - s(4), s(12), BORD, TURQ, s(2))
					else
						cadre(0, 0, sw, sh - s(4), s(12), self:IsHovered() and TURQ or LISERE, LIGNE, s(2))
					end
					texte(d < 60 and (d .. " s") or ((d / 60) .. " min"), "KvnSondage.Bouton", sw / 2, (sh - s(4)) / 2, oui and ENCRE or CRAIE, TEXT_ALIGN_CENTER)
					return true
				end
				seg.DoClick = function() M.duree = d end
			end
			y = y + s(50) + s(22)
			bouton(fen, W - pad - s(270), y, s(270), s(59), "Lancer le sondage", "plein", function()
				local donnees = { question = M.question, n = 0, duree = M.duree, c1 = "", c2 = "", c3 = "", c4 = "" }
				local k = 0
				for _, r in ipairs(M.reponses) do
					if string.Trim(r) ~= "" then k = k + 1 donnees["c" .. k] = r end
				end
				donnees.n = math.max(k, S.ChoixMin)
				if string.Trim(M.question) == "" then fen.Erreur = "Écris une question." return end
				if k < S.ChoixMin then fen.Erreur = "Il faut au moins deux réponses." return end
				fen.Erreur = nil
				N.Envoyer("kvn.sondage.lancer", donnees)
			end)
			bouton(fen, W - pad - s(270) - s(12) - s(150), y, s(150), s(59), "Annuler", "discret", fermerMenu)
			y = y + s(59) + pad
		end
		fen:SetSize(W, y)
		fen:Center()
	end

	fen.Paint = function(self, w, h)
		panneau(0, 0, w, h - s(6))
		texte(self.Titre or "", "KvnSondage.MenuTitre", pad, s(26) + s(20), CRAIE)
		texte(self.SousTitre or "", "KvnSondage.Sous", pad, s(26) + s(52), FAIBLE)
		if P.phase == S.VOTE and self.Lignes then
			texte(P.question, "KvnSondage.Question", pad, self.QuestionY + s(16), CRAIE)
			for i, ly in ipairs(self.Lignes) do
				local pc = pourcent(i)
				cadre(pad, ly, w - 2 * pad, s(48), s(13), LISERE, LIGNE, s(2))
				local bw = math.floor((w - 2 * pad - s(4)) * pc / 100)
				if bw > 0 then
					local gx, gy = self:LocalToScreen(pad + s(2), ly + s(2))
					render.SetScissorRect(gx, gy, gx + bw, gy + s(44), true)
					boite(pad + s(2), ly + s(2), w - 2 * pad - s(4), s(44), s(11), BARRE)
					render.SetScissorRect(0, 0, 0, 0, false)
				end
				cadre(pad + s(9), ly + s(9), s(30), s(30), s(8), BORD, TURQ, s(2))
				texte(tostring(i), "KvnSondage.Num", pad + s(24), ly + s(24), ENCRE, TEXT_ALIGN_CENTER)
				texte(P.choix[i] or "", "KvnSondage.Choix", pad + s(52), ly + s(24), CRAIE)
				texte((P.compte[i] or 0) .. "  ·  " .. pc .. " %", "KvnSondage.Pc", w - pad - s(14), ly + s(24), CRAIE, TEXT_ALIGN_RIGHT)
			end
			local t = "Il reste " .. S.Temps(P.fin - CurTime()) .. "  ·  " .. P.total .. (P.total > 1 and " votes" or " vote")
			texte(t, "KvnSondage.Pied", pad, h - s(6) - pad - s(30), FAIBLE)
		else
			texte("Ta question", "KvnSondage.Etiquette", pad, (self.EtiquetteQ or 0) + s(10), LAGON)
			texte(utf8.len(M.question or "") .. " / " .. S.QuestionMax, "KvnSondage.Compteur", w - pad, (self.EtiquetteQ or 0) + s(10), FAIBLE, TEXT_ALIGN_RIGHT)
			texte("Les réponses", "KvnSondage.Etiquette", pad, (self.EtiquetteR or 0) + s(10), LAGON)
			texte("2 à 4", "KvnSondage.Compteur", w - pad, (self.EtiquetteR or 0) + s(10), FAIBLE, TEXT_ALIGN_RIGHT)
			texte("Durée", "KvnSondage.Etiquette", pad, (self.EtiquetteD or 0) + s(10), LAGON)
			if self.Erreur then texte(self.Erreur, "KvnSondage.Sous", pad, h - s(6) - pad - s(30), ALERTE) end
		end
	end
	fen.MajEtat = function() if fen.Mode ~= (P.phase == S.VOTE) then construire() end end
	fen.OnKeyCodePressed = function(_, code) if code == KEY_ESCAPE then fermerMenu() end end
	construire()
end

N.Recevoir("kvn.sondage.menu", function() ouvrirMenu() end)

N.Recevoir("kvn.sondage.reponse", function(d)
	if d.ok then
		fermerMenu()
		if d.texte == "Sondage lancé." then S.Brouillon = nil end
		notification.AddLegacy(d.texte, NOTIFY_GENERIC, 4)
	elseif IsValid(S.Menu) then
		S.Menu.Erreur = d.texte
	else
		notification.AddLegacy(d.texte, NOTIFY_ERROR, 5)
	end
end)

concommand.Add("kaven_sondage", function() N.Envoyer("kvn.sondage.ouvrir", {}) end)

