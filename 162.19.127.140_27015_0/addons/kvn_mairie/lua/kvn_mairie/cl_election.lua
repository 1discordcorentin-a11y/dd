-- oink.industries
-- lua source: addons/kvn_mairie/lua/kvn_mairie/cl_election.lua










KvnMairie = KvnMairie or {}
local H = KvnMairie.HUD
local OP = KvnMairie.OP or {}
local E = { phase = nil, candidats = {}, vote = nil }
KvnMairie.Election = E

local DUREE_RESULTAT = 7
local SONS = { vote = "buttons/blip1.wav", aVote = "garrysmod/ui_click.wav", elu = "garrysmod/content_downloaded.wav" }

local function config(cle, defaut)
	local C = KvnMairie.Config
	return C and C[cle] or defaut
end



local function recevoirElection(t)
	H.Recaler(t.maintenant)
	local avant = E.phase
	E.phase = t.phase
	E.fin = tonumber(t.fin) or 0
	E.debut = tonumber(t.debut)
	E.max = tonumber(t.max) or config("CandidatsMax", 3)
	E.candidats = istable(t.candidats) and t.candidats or {}
	if t.monVote ~= nil then E.vote = t.monVote ~= "" and tostring(t.monVote) or nil end
	if E.phase ~= avant then
		E.depuis = RealTime()
		if E.phase == "vote" then
			E.vote = t.monVote and t.monVote ~= "" and tostring(t.monVote) or nil
			E.duree = math.max(1, E.fin - H.Maintenant())
			surface.PlaySound(SONS.vote)
		end
	end

	for _, c in ipairs(E.candidats) do H.Portrait(c.modele, c.skin, c.bodygroups) end
end

local function recevoirResultat(t)
	H.Recaler(t.maintenant)
	E.phase = nil
	E.resultat = t
	E.resultatDebut = RealTime()
	H.Portrait(t.modele, t.skin, t.bodygroups)
	surface.PlaySound(SONS.elu)
end

local function brancher()
	local R = KvnMairie.Recevoir
	if not R or not KvnMairie.OP then return false end
	OP = KvnMairie.OP
	R[OP.ELECTION] = recevoirElection
	R[OP.RESULTAT] = recevoirResultat
	return true
end
if not brancher() then timer.Simple(0, brancher) end



local function peutVoter()
	return E.phase == "vote" and E.vote == nil and H.Reste(E.fin) > 0 and #E.candidats > 0
end




local function curseur(oui)
	oui = oui == true
	if oui == (E.curseur == true) then return end
	E.curseur = oui
	gui.EnableScreenClicker(oui)
end

local function voter(n)
	local c = E.candidats[n]
	if not c then return end
	E.vote = tostring(c.id)
	E.voteA = RealTime()
	surface.PlaySound(SONS.aVote)
	if KvnMairie.Envoyer then KvnMairie.Envoyer(OP.VOTER, { id = tostring(c.id) }) end
	curseur(false)
end


local function carteSousSouris()
	if not (E.zones and vgui.CursorVisible()) then return nil end
	local mx, my = gui.MousePos()
	for i, z in ipairs(E.zones) do
		if mx >= z[1] and mx <= z[1] + z[3] and my >= z[2] and my <= z[2] + z[4] then return i end
	end
end


hook.Add("PlayerBindPress", "KvnMairie_Vote", function(_, bind, presse)
	if not presse or not peutVoter() then return end
	if string.find(string.lower(bind), "gm_showspare1", 1, true) then
		curseur(not E.curseur)
		return true
	end
end)


hook.Add("GUIMousePressed", "KvnMairie_Vote", function(code)
	if code ~= MOUSE_LEFT or not peutVoter() then return end
	local i = carteSousSouris()
	if i then voter(i) end
end)

timer.Create("KvnMairie_CurseurVote", 0.25, 0, function()
	if E.curseur and not peutVoter() then curseur(false) end
end)



local function pastilleCandidatures()
	local S = H.S
	local reste = H.Reste(E.fin)
	local n = #E.candidats
	local moi = LocalPlayer():SteamID64()
	local candidat = false
	for _, c in ipairs(E.candidats) do if tostring(c.id) == moi then candidat = true end end

	local morceaux = {
		{ "espace", "MAIRIE VACANTE" },
		{ "sep" },
		{ "texte", n .. (n > 1 and " candidats" or " candidat") .. " sur " .. E.max },
		{ "sep" },
		{ "faible", "Vote dans" },
		{ "chrono", H.Minuteur(reste) },
		{ "puce", candidat and "Tu es candidat" or "/candidat pour te présenter" },
	}

	local largeur = S(16) + S(18) + S(12)
	for i, m in ipairs(morceaux) do
		if m[1] == "espace" then m.l = H.LargeurEspacee(m[2], "KvnMairie.Label", S(2))
		elseif m[1] == "sep" then m.l = S(1)
		elseif m[1] == "texte" or m[1] == "faible" then m.l = H.Largeur(m[2], "KvnMairie.Moyen14")
		elseif m[1] == "chrono" then m.l = H.Largeur(m[2], "KvnMairie.Titre17")
		elseif m[1] == "puce" then m.l = H.Largeur(m[2], "KvnMairie.Fort13") + S(24) end
		largeur = largeur + m.l + (i < #morceaux and (m[1] == "faible" and S(6) or S(12)) or 0)
	end
	largeur = largeur + S(8)
	local h = S(44)
	local apparition = H.Sortie((RealTime() - (E.depuis or 0)) / 0.3)
	local x, y = math.Round(ScrW() / 2 - largeur / 2), math.Round(S(22) - (1 - apparition) * S(60))

	H.Ombre(x, y, largeur, h, h / 2, 0.8)
	H.Boite(x, y, largeur, h, h / 2, H.A(H.Encre, 230), H.A(H.Lagon, 56), S(2))
	local cx = x + S(16)
	H.Icone("g_mairie", cx, y + (h - S(18)) / 2, S(18), S(18), H.Lagon)
	cx = cx + S(18) + S(12)
	for i, m in ipairs(morceaux) do
		if m[1] == "espace" then
			H.TexteEspace(m[2], "KvnMairie.Label", cx, y + h / 2 - S(8), H.Lagon, S(2))
		elseif m[1] == "sep" then
			surface.SetDrawColor(244, 247, 243, 41)
			surface.DrawRect(cx, y + h / 2 - S(9), math.max(1, S(1)), S(18))
		elseif m[1] == "texte" then
			H.Texte(m[2], "KvnMairie.Moyen14", cx, y + h / 2 - S(9), H.Craie)
		elseif m[1] == "faible" then
			H.Texte(m[2], "KvnMairie.Moyen14", cx, y + h / 2 - S(9), H.A(H.Craie, 179))
		elseif m[1] == "chrono" then
			H.Texte(m[2], "KvnMairie.Titre17", cx, y + h / 2 - S(10), H.Craie)
		elseif m[1] == "puce" then
			local ph = S(28)
			H.Boite(cx, y + (h - ph) / 2, m.l, ph, ph / 2, candidat and H.A(H.Or, 41) or H.A(H.Sarcelle, 41))
			H.Texte(m[2], "KvnMairie.Fort13", cx + S(12), y + h / 2 - S(8), candidat and H.Or or H.Lagon)
		end
		cx = cx + m.l + (i < #morceaux and (m[1] == "faible" and S(6) or S(12)) or 0)
	end
end



local function degradeBas(x, y, l, h, alpha)
	local bandes = 12
	for i = 0, bandes - 1 do
		local a = alpha * ((i + 1) / bandes) ^ 1.6
		surface.SetDrawColor(10, 31, 38, a)
		surface.DrawRect(x, y + h * i / bandes, l, math.ceil(h / bandes))
	end
end

local function carte(c, i, x, y, choisi, eteint, survol)
	local S = H.S
	local lc, hp = S(146), S(112)
	if eteint then surface.SetAlphaMultiplier(0.45) end
	if survol and not choisi then
		draw.RoundedBox(S(17), x - S(2), y - S(2), lc + S(4), hp + S(26) + S(4), H.Lagon)
		draw.RoundedBox(S(15), x, y, lc, hp + S(26), H.Encre)
	end
	if choisi then
		draw.RoundedBox(S(21), x - S(6), y - S(6), lc + S(12), hp + S(26) + S(12), H.A(H.Sarcelle, 46))
		draw.RoundedBox(S(17), x - S(2), y - S(2), lc + S(4), hp + S(26) + S(4), H.Sarcelle)
		draw.RoundedBox(S(15), x, y, lc, hp + S(26), H.Encre)
	end
	local mat = H.Portrait(c.modele, c.skin, c.bodygroups)
	H.Masque(function() draw.RoundedBox(S(13), x, y, lc, hp, color_white) end, function()
		surface.SetDrawColor(10, 31, 38, 255)
		surface.DrawRect(x, y, lc, hp)
		if mat then
			surface.SetMaterial(mat)
			surface.SetDrawColor(255, 255, 255, 255)

			local cote = lc
			surface.DrawTexturedRect(x, y + (hp - cote) / 2 - S(4), cote, cote)
		else
			local initiale = utf8.char(utf8.codepoint(c.nom or "?", 1) or 63)
			H.Texte(string.upper(initiale), "KvnMairie.Titre48", x + lc / 2, y + hp / 2 - S(30), H.A(H.Lagon, 150), 1)
		end
		degradeBas(x, y + hp - S(46), lc, S(46), 217)
	end)
	if choisi then
		local lp = S(24) + H.Largeur("Ton vote", "KvnMairie.Label") + S(12)
		H.Boite(x + S(8), y + S(8), lp, S(24), S(12), H.Sarcelle)
		H.Icone("g_coche", x + S(12), y + S(13), S(14), S(14), H.Encre)
		H.Texte("Ton vote", "KvnMairie.Label", x + S(30), y + S(11), H.Encre)
	elseif survol then
		local lp = S(12) + H.Largeur("Voter", "KvnMairie.Label") + S(12)
		H.Boite(x + S(8), y + S(8), lp, S(24), S(12), H.Lagon)
		H.Texte("Voter", "KvnMairie.Label", x + S(20), y + S(11), H.Encre)
	end
	H.Texte(H.Couper(c.nom or "", "KvnMairie.Fort15", lc - S(4)), "KvnMairie.Fort15", x + S(2), y + hp + S(6), H.Craie)
	if eteint then surface.SetAlphaMultiplier(1) end
end

local function bandeauVote()
	local S = H.S
	local n = #E.candidats
	if n == 0 then return end
	local lc, ecart, pad = S(146), S(10), S(14)
	local l = pad * 2 + n * lc + (n - 1) * ecart
	local h = S(12) + S(20) + S(10) + S(112) + S(26) + S(10) + S(3) + S(12)
	local apparition = H.Rebond((RealTime() - (E.depuis or 0)) / 0.45)
	local x = math.Round(ScrW() / 2 - l / 2)
	local y = math.Round(S(22) - (1 - apparition) * (h + S(30)))
	local reste = H.Reste(E.fin)

	H.Ombre(x, y, l, h, S(22), 1)
	H.Boite(x, y, l, h, S(22), H.A(H.Encre, 230), H.A(H.Lagon, 56), S(2))


	local yh = y + S(12)
	local pouls = 150 + 105 * math.abs(math.sin(RealTime() * 2))
	H.Disque(x + pad + S(8), yh + S(10), S(4), H.A(H.Sarcelle, pouls))
	H.TexteEspace("ÉLECTION MUNICIPALE", "KvnMairie.Label", x + pad + S(20), yh + S(2), H.Lagon, S(2))
	H.Texte(H.Minuteur(reste), "KvnMairie.Titre19", x + l - pad - S(4), yh, H.Craie, 2)


	local yc = yh + S(20) + S(10)
	local sous = carteSousSouris()
	E.zones = {}
	for i, c in ipairs(E.candidats) do
		local choisi = E.vote ~= nil and tostring(c.id) == E.vote
		local xc = x + pad + (i - 1) * (lc + ecart)
		E.zones[i] = { xc, yc, lc, S(112) + S(26) }
		carte(c, i, xc, yc, choisi, E.vote ~= nil and not choisi, E.vote == nil and sous == i)
	end


	local yb = yc + S(112) + S(26) + S(10)
	local lb = l - pad * 2
	draw.RoundedBox(S(2), x + pad, yb, lb, S(3), H.A(H.Craie, 26))
	local f = math.Clamp(reste / (E.duree or config("DureeVote", 45)), 0, 1)
	if f > 0 then draw.RoundedBox(S(2), x + pad, yb, math.max(S(3), lb * f), S(3), H.Sarcelle) end


	local aide
	if E.vote then
		aide = "A voté. Résultat dans " .. H.Minuteur(reste)
	else
		local touche = input.LookupBinding("gm_showspare1", true)
		touche = touche and string.upper(touche) or "F3"
		aide = vgui.CursorVisible() and "Clique sur ton candidat pour voter"
			or (touche .. " pour faire apparaître la souris, puis clique sur ton candidat")
	end
	local ya = y + h + S(8)
	H.Texte(aide, "KvnMairie.Moyen13", ScrW() / 2 + 1, ya + 1, H.A(H.Contour, 200), 1)
	H.Texte(aide, "KvnMairie.Moyen13", ScrW() / 2, ya, H.A(H.Craie, 199), 1)
end



local CONFETTIS = {

	{ -168, 10, 14, 8, "Or", -24 }, { -202, 84, 9, 9, "Sarcelle", 0 }, { -140, 142, 12, 6, "Alerte", 38 },
	{ 144, 22, 12, 7, "Violet", 28 }, { 192, 102, 8, 8, "Or", 0 }, { 132, 158, 13, 6, "Lagon", -34 },
	{ -88, -26, 7, 7, "Craie", 0 }, { 80, -22, 10, 5, "Sarcelle", 14 },
}

local function resultat()
	local R = E.resultat
	local S = H.S
	local t = RealTime() - E.resultatDebut
	if t > DUREE_RESULTAT then E.resultat = nil return end
	local entree = H.Rebond(t / 0.5)
	local alpha = math.Clamp((DUREE_RESULTAT - t) / 0.5, 0, 1) * math.Clamp(t / 0.25, 0, 1)
	surface.SetAlphaMultiplier(alpha)

	local cx = ScrW() / 2
	local y = S(48) - (1 - entree) * S(40)


	for i = 1, 6 do
		draw.RoundedBox(S(150), cx - S(260) - i * S(24), y - S(40) - i * S(10), S(520) + i * S(48), S(330) + i * S(20), H.A(H.Contour, 16))
	end


	for _, c in ipairs(CONFETTIS) do
		local col = H[c[5]]
		local chute = t * S(10)
		draw.NoTexture()
		surface.SetDrawColor(col.r, col.g, col.b, 255)
		surface.DrawTexturedRectRotated(cx + S(c[1]), y + S(66) + S(c[2]) + chute, S(c[3]), S(c[4]), c[6] + t * 20)
	end


	local r = S(66)
	local py = y + r
	H.Disque(cx, py + S(8), r + S(10), H.A(H.Contour, 90))
	H.Disque(cx, py, r + S(4), H.Contour)
	H.Disque(cx, py, r, H.Sarcelle)
	local mat = H.Portrait(R.modele, R.skin, R.bodygroups)
	H.Masque(function() H.Disque(cx, py, r - S(5), color_white) end, function()
		surface.SetDrawColor(10, 31, 38, 255)
		surface.DrawRect(cx - r, py - r, 2 * r, 2 * r)
		if mat then
			surface.SetMaterial(mat)
			surface.SetDrawColor(255, 255, 255, 255)
			surface.DrawTexturedRect(cx - r + S(5), py - r + S(5), 2 * r - S(10), 2 * r - S(10))
		end
	end)
	H.Icone("c_etoile", cx + r - S(38) + S(12), y - S(8), S(50), S(50))


	local yt = y + 2 * r + S(18)
	H.TexteEspace("NOUVEAU MAIRE DE KAVEN", "KvnMairie.Label13", cx, yt + 1, H.A(H.Contour, 180), S(2.6), 1)
	H.TexteEspace("NOUVEAU MAIRE DE KAVEN", "KvnMairie.Label13", cx, yt, H.Or, S(2.6), 1)
	local yn = yt + S(18)
	local nom = H.Couper(R.nom or "", "KvnMairie.Titre48", S(900))
	H.Texte(nom, "KvnMairie.Titre48", cx, yn + S(3), H.Contour, 1)
	H.Texte(nom, "KvnMairie.Titre48", cx, yn, H.Craie, 1)


	local yp = yn + S(56) + S(10)
	local texte
	if R.seul then
		texte = { { "Seul candidat, élu sans vote", H.Craie } }
	else
		texte = { { (R.pourcentage or 0) .. " %", H.Lagon, "KvnMairie.Fort14" }, { " des voix", H.Craie },
			{ "   ·   ", H.A(H.Craie, 90) }, { (R.total or 0) .. ((R.total or 0) > 1 and " votants" or " votant"), H.Craie } }
	end
	local lp = S(28)
	for _, m in ipairs(texte) do lp = lp + H.Largeur(m[1], m[3] or "KvnMairie.Moyen14") end
	H.Boite(cx - lp / 2, yp, lp, S(32), S(16), H.A(H.Encre, 225), H.A(H.Lagon, 56), S(2))
	local xx = cx - lp / 2 + S(14)
	for _, m in ipairs(texte) do
		xx = xx + H.Texte(m[1], m[3] or "KvnMairie.Moyen14", xx, yp + S(7), m[2])
	end

	surface.SetAlphaMultiplier(1)
end



hook.Add("HUDPaint", "KvnMairie_Election", function()
	if not IsValid(LocalPlayer()) then return end
	if E.resultat then
		resultat()
	elseif E.phase == "vote" then
		bandeauVote()
	elseif E.phase == "candidatures" and #E.candidats > 0 then
		pastilleCandidatures()
	end
end)

