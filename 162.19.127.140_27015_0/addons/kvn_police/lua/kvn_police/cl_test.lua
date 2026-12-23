-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_test.lua

















if SERVER then return end

KvnPolice = KvnPolice or {}
KvnPolice.TestEcran = KvnPolice.TestEcran or {}
local M = KvnPolice.TestEcran

local D
local LF, HF = 1000, 640
local NBSP = "\194\160"
local VOILE = Color(3, 6, 12)
local Z



local X0, Y0, K = 0, 0, 1
local function ex(u) return X0 + u * K end
local function ey(u) return Y0 + u * K end
local function px(u) return u * K end

local function T(texte, fam, css, x, haut, c, align, a, lh)
	return D.TexteHaut(texte, fam, css, ex(x), ey(haut), c or D.T.texte, align, a, lh) / K
end
local function L(texte, fam, css) return D.Largeur(texte, fam, css) / K end
local function Cap(texte, css, x, haut, c, a, align)
	return D.Capitales(texte, css, ex(x), D.Base(ey(haut), css, "titre"), c or D.T.texte, 0.08, align, a) / K
end
local function Verre(x, y, w, h, r, aFond, aFilet, teinte) D.Verre(ex(x), ey(y), px(w), px(h), r, aFond, aFilet, teinte) end
local function Filet(x, y, w, h, r, c, a) D.Filet(ex(x), ey(y), px(w), px(h), r, c, a) end
local function Zone(id, x, y, w, h, action, arg) Z:Ajouter(id, ex(x), ey(y), px(w), px(h), action, arg) end
local function Bouton(id, x, y, w, h, texte, style, actif, action, arg, css)
	return D.Bouton(Z, id, ex(x), ey(y), px(w), px(h), texte, D.T, style, actif, action, arg, css)
end


local function Paragraphe(texte, fam, css, cx, haut, largeur, c, a, lh)
	lh = lh or math.floor(css * 1.45)
	local lignes = D.Couper(texte, fam, css, px(largeur))
	for i, l in ipairs(lignes) do T(l, fam, css, cx, haut + (i - 1) * lh, c, 1, a) end
	return #lignes * lh
end


local function Pastille(icone, cy, c, lueur)
	D.Lueur(ex(LF / 2), ey(cy), px(460), px(300), lueur or D.T.lueur, 44)
	D.Image("disque", ex(LF / 2 - 46), ey(cy - 46), px(92), px(92), c, 30)
	D.Image("anneau", ex(LF / 2 - 46), ey(cy - 46), px(92), px(92), c, 150)
	D.Icone(icone, ex(LF / 2 - 20), ey(cy - 20), px(40), c, 255)
end



local function cfgTest()
	local C = KvnPolice.Config
	return C and C.Test or { questions = 10, reussite = 8, attente = 900, parQuestion = 3 }
end
local function maintenantServeur() return KvnPolice.Maintenant and KvnPolice.Maintenant() or os.time() end
local function envoyer(op, t) if KvnPolice.Envoyer and op then KvnPolice.Envoyer(op, t or {}) end end
local OP = KvnPolice.OP or {}

local function toast(texte, ok)
	if not isstring(texte) or texte == "" then return end
	M.toast = { texte = texte, ok = ok, t = RealTime() }
	if D then D.Son(ok and "ok" or "erreur") end
end

local function changerEcran(e)
	if M.ecran ~= e then M.ecran, M.tEcran = e, RealTime() end
	M.confirmer = false
end



local function poserQuestion(n)
	M.n = n
	M.choisi = nil
	M.debutQ = RealTime()
	local pq = M.parQ or 3
	M.pret = math.max(M.debutQ + pq, (M.debutSession or M.debutQ) + n * pq) + 0.15
	M.anim = {}
	if M.ecran ~= "question" then changerEcran("question") end
end
M.PoserQuestion = poserQuestion



local function commencer()
	if M.demande and RealTime() < M.demande then return end
	M.demande = RealTime() + 6
	envoyer(OP.TEST_COMMENCER)
	if D then D.Son("clic") end
end

local function repondre(i)
	if M.ecran ~= "question" or M.choisi or RealTime() < (M.pret or 0) then return end
	local q = M.questions and M.questions[M.n]
	if not (q and istable(q.r) and q.r[i]) then return end
	M.choisi = { r = i, t = RealTime() }
	envoyer(OP.TEST_REPONDRE, { session = M.session, n = M.n, r = i })
	if D then D.Son("clic") end
end

local function abandonner()
	if M.session then envoyer(OP.TEST_ABANDONNER, { session = M.session }) end
	M.session, M.questions = nil, nil
	M.Fermer()
end

M.Abandonner = abandonner

local function continuer() M.confirmer = false end


local function echap()
	if M.dernierEchap and RealTime() - M.dernierEchap < 0.15 then return end
	M.dernierEchap = RealTime()
	if M.ecran == "question" or M.ecran == "correction" then
		M.confirmer = not M.confirmer
	else
		M.Fermer()
	end
end



local function entete()
	D.Embleme("gendarmerie", ex(30), ey(20), px(48))
	Cap("Test d'entrée", 21, 92, 21)
	local total = (M.questions and #M.questions) or cfgTest().questions or 10
	local sous = (M.ecran == "question" and M.n) and ("Question " .. M.n .. " sur " .. total) or "Gendarmerie de Kaven"
	T(sous, "fort", 14, 93, 48, nil, 0, D.T2)
	local quitter = M.ecran == "question" or M.ecran == "correction"
	local mot = quitter and "pour quitter" or "pour fermer"
	local wf = L(mot, "fort", 13)
	T(mot, "fort", 13, LF - 78, 32, nil, 2, D.T3)
	local wk = D.LargeurTouche("Échap", 12, 24) / K
	D.Touche("Échap", ex(LF - 78 - wf - 6 - wk), ey(29), 12, 24)
	local s = Z:Survol("fermer")
	Verre(LF - 66, 21, 40, 40, 20, 10 + 16 * s, 30 + 30 * s)
	draw.NoTexture()
	D.Couleur(D.T.texte, D.T2 + (240 - D.T2) * s)
	surface.DrawTexturedRectRotated(ex(LF - 46), ey(41), px(14), math.max(1, px(2)), 45)
	surface.DrawTexturedRectRotated(ex(LF - 46), ey(41), px(14), math.max(1, px(2)), -45)
	Zone("fermer", LF - 66, 21, 40, 40, echap)
	if M.ecran ~= "question" then D.Rect(ex(0), ey(84), px(LF), 1, D.T.filet, 16) end
end



local ECRANS = {}

function ECRANS.accueil()
	local C = cfgTest()
	D.Lueur(ex(LF / 2), ey(186), px(560), px(320), D.T.lueur, 40)
	D.Embleme("gendarmerie", ex(LF / 2 - 54), ey(118), px(108))
	T("Dix questions avant l'uniforme", "titre", 34, LF / 2, 244, nil, 1)
	T("Sur le règlement de la ville et le métier de gendarme. Aucun piège.", "moyen", 16.5, LF / 2, 292, nil, 1, D.T2)

	local faits = {
		{ tostring(C.questions or 10), "questions, quatre réponses" },
		{ tostring(C.reussite or 8), "bonnes réponses pour réussir" },
		{ D.Duree(C.attente or 900), "avant de retenter si c'est raté" },
	}
	local w, g = 250, 20
	local x = LF / 2 - (3 * w + 2 * g) / 2
	for i, f in ipairs(faits) do
		local fx = x + (i - 1) * (w + g)
		Verre(fx, 344, w, 100, 20, 8, 26)
		T(f[1], "titre", 30, fx + w / 2, 358, nil, 1)
		T(f[2], "moyen", 13.5, fx + w / 2, 404, nil, 1, D.T2)
	end
	T("Quitter en cours de route compte comme un essai raté.", "moyen", 13.5, LF / 2, 478, nil, 1, D.T3)
	local attente = M.demande and RealTime() < M.demande
	Bouton("plustard", LF / 2 - 236, 532, 180, 50, "Plus tard", "verre", true, M.Fermer)
	Bouton("commencer", LF / 2 - 44, 532, 280, 50, attente and "Un instant" or "Commencer le test", "plein", not attente, commencer)
end

function ECRANS.question(maintenant)
	local q = M.questions and M.questions[M.n]
	if not q then return end
	local total = #M.questions

	local x0, wTot, ecart = 40, LF - 80, 6
	local ws = (wTot - (total - 1) * ecart) / total
	for i = 1, total do
		local sx = x0 + (i - 1) * (ws + ecart)
		local c, a = D.T.texte, 22
		if i < M.n or (i == M.n and M.choisi) then c, a = D.T.accent, 235
		elseif i == M.n then c, a = D.T.accent, 110 end
		D.Boite(ex(sx), ey(84), px(ws), px(4), 2, c, a)
	end


	local lignes = D.Couper(tostring(q.q or ""), "gras", 25, px(860))
	local nl = math.max(1, math.min(3, #lignes))
	local qy = math.max(112, math.floor(354 - (nl * 36 + 352) / 2))
	for i = 1, nl do T(lignes[i] or "", "gras", 25, 70, qy + (i - 1) * 36) end
	local ly, ay = qy + nl * 36 + 14, qy + nl * 36 + 44

	local pq = math.max(0.01, (M.pret or 0) - (M.debutQ or 0))
	local frac = math.Clamp((maintenant - (M.debutQ or 0)) / pq, 0, 1)
	local efface = math.Clamp((maintenant - (M.pret or 0)) / 0.35, 0, 1)
	if efface < 1 then
		local a = 1 - efface
		D.Boite(ex(70), ey(ly), px(860), px(2), 1, D.T.texte, 16 * a)
		D.Boite(ex(70), ey(ly), px(860 * frac), px(2), 1, D.T.accent, 170 * a)
	end

	local pret = maintenant >= (M.pret or 0)
	for i, rep in ipairs(q.r or {}) do
		if i > 4 then break end
		local x, y, w, h = 60, ay + (i - 1) * 80, 880, 68
		local apparition = D.Sortie((maintenant - (M.debutQ or 0) - 0.06 * (i - 1)) / 0.3)
		y = y + (1 - apparition) * 8
		local id = "r" .. i
		local s = pret and Z:Survol(id) or 0
		local choisi = M.choisi and M.choisi.r == i
		local a = apparition * (pret and 1 or 0.62)
		local f0 = D.Fondu
		D.Fondu = f0 * a
		Verre(x, y, w, h, 18, 9 + 12 * s + (choisi and 14 or 0), 28 + 34 * s)
		if s > 0.01 or choisi then
			D.Masque(ex(x), ey(y), px(w), px(h), 18)
			D.Lueur(ex(x + 150), ey(y + h / 2), px(640), px(170), D.T.lueur, choisi and 70 or 40 * s)
			D.FinMasque()
		end
		if choisi then Filet(x, y, w, h, 18, D.T.accent, 190) end
		D.Touche(tostring(i), ex(x + 22), ey(y + h / 2 - 13), 13, 26)
		local lr = D.Couper(tostring(rep), "gras", 18, px(w - 92))
		if #lr <= 1 then
			T(lr[1] or "", "gras", 18, x + 72, y + h / 2 - 13)
		else
			T(lr[1], "gras", 17, x + 72, y + 9)
			T(D.Tronquer(lr[2], "gras", 17, px(w - 92)), "gras", 17, x + 72, y + 34)
		end
		D.Fondu = f0
		if pret and not M.choisi then Zone(id, x, y, w, h, repondre, i) end
	end
end

function ECRANS.correction(maintenant)
	D.Lueur(ex(LF / 2), ey(300), px(560), px(320), D.T.lueur, 40)
	D.Embleme("gendarmerie", ex(LF / 2 - 54), ey(200), px(108))
	T("On regarde tes réponses", "titre", 28, LF / 2, 340, nil, 1)
	for i = 1, 3 do
		local a = 0.35 + 0.65 * math.max(0, math.sin((maintenant * 3 - i * 0.6) % (2 * math.pi)))
		D.Image("disque", ex(LF / 2 - 34 + (i - 1) * 26), ey(398), px(12), px(12), D.T.accent, a)
	end
end


local function suite(r)
	local m = isstring(r.message) and r.message or ""
	if r.ok then
		if r.gendarme then return "Tu es Gendarme. Bon service." end
		m = string.gsub(m, "^Test réussi%.%s*", "")
		return m ~= "" and m or "Choisis Gendarme au F4."
	end
	m = string.gsub(m, "^%d+/%d+%.%s*Il en faut %d+%.%s*", "")
	if m == "" then m = "Nouvel essai dans " .. D.Duree(r.attente or cfgTest().attente) .. "." end
	return m .. " Relis le règlement d'ici là."
end

function ECRANS.resultat()
	local r = M.resultat or {}
	local ok = r.ok == true
	local c = ok and D.VERT or D.T.accent
	Pastille(ok and "coche" or "horloge", 176, c, ok and D.VERT or nil)
	T(ok and "Bienvenue dans la gendarmerie" or "Pas cette fois", "titre", 34, LF / 2, 248, nil, 1)
	local total, bonnes = tonumber(r.total) or 10, tonumber(r.bonnes) or 0
	local score = bonnes .. " bonne" .. (bonnes > 1 and "s" or "") .. " réponse" .. (bonnes > 1 and "s" or "") .. " sur " .. total .. "."
	if not ok then score = score .. " Il en fallait " .. (tonumber(r.reussite) or cfgTest().reussite or 8) .. "." end
	T(score, "gras", 18, LF / 2, 298, nil, 1, D.T2)

	local detail = istable(r.detail) and r.detail or {}
	local d0, e0 = 16, 12
	local larg = total * d0 + (total - 1) * e0
	for i = 1, total do
		local bx = LF / 2 - larg / 2 + (i - 1) * (d0 + e0)
		if detail[i] then
			D.Image("disque", ex(bx), ey(350), px(d0), px(d0), c, 255)
		else
			D.Image("anneau", ex(bx), ey(350), px(d0), px(d0), D.T.texte, D.T3)
		end
	end
	Paragraphe(suite(r), "moyen", 16, LF / 2, 398, 700, nil, D.T2)
	Bouton("ok", LF / 2 - 140, 532, 280, 50, ok and "C'est parti" or "Fermer", "plein", true, M.Fermer)
end

function ECRANS.attente(maintenant)
	local reste = math.max(0, (M.prochain or 0) - maintenantServeur())
	Pastille("horloge", 196, D.T.accent)
	T("Prochain essai dans", "fort", 18, LF / 2, 272, nil, 1, D.T2)
	T(D.Duree(reste), "titre", 52, LF / 2, 300, nil, 1)
	Paragraphe("Relis le règlement d'ici là : les questions viennent de lui.", "moyen", 16, LF / 2, 386, 640, nil, D.T2)
	Bouton("ok", LF / 2 - 140, 532, 280, 50, "Fermer", "verre", true, M.Fermer)
end

function ECRANS.acquis()
	Pastille("coche", 196, D.VERT, D.VERT)
	T("Test déjà réussi", "titre", 34, LF / 2, 268, nil, 1)
	Paragraphe("Il reste acquis. Choisis Gendarme au F4 quand une place est libre.", "moyen", 16, LF / 2, 322, 640, nil, D.T2)
	Bouton("ok", LF / 2 - 140, 532, 280, 50, "Fermer", "plein", true, M.Fermer)
end


local function confirmation()
	D.Boite(ex(0), ey(0), px(LF), px(HF), 28, D.T.fond, 210)
	local w, h = 560, 236
	local x, y = LF / 2 - w / 2, HF / 2 - h / 2
	D.Ombre(ex(x), ey(y), px(w), px(h), 24, 150, 10, true)
	D.Boite(ex(x), ey(y), px(w), px(h), 24, D.T.fondHaut, 250)
	Filet(x, y, w, h, 24, D.T.filet, 50)
	T("Quitter le test ?", "titre", 26, LF / 2, y + 34, nil, 1)
	Paragraphe("Ça compte comme un essai raté : nouvel essai dans " .. D.Duree(cfgTest().attente or 900) .. ".", "moyen", 15.5,
		LF / 2, y + 82, w - 80, nil, D.T2)
	Bouton("continuer", x + 30, y + h - 76, 240, 48, "Continuer", "plein", true, continuer)
	Bouton("quitter", x + w - 270, y + h - 76, 240, 48, "Quitter", "verre", true, abandonner)
end



local function essai(fn, ...)
	local ok, err = pcall(fn, ...)
	if not ok then ErrorNoHalt("[Kaven Gendarmerie] test : " .. tostring(err) .. "\n") end
end

local function peindre(self, w, h)
	D = KvnPolice.Dessin
	if not D then return end
	local maintenant = RealTime()
	local t, glisse
	if M.fermeture then
		local f = math.Clamp((maintenant - M.fermeture) / 0.2, 0, 1)
		if f >= 1 then M.Detruire() return end
		t, glisse = 1 - f * f, 8 * f
	else
		t = D.Sortie((maintenant - M.t0) / 0.28)
		glisse = 14 * (1 - t)
	end
	D.PoserTheme(D.Theme("gendarmerie"))
	K = D.k
	D.Fondu = 1
	D.FlouMonde(w, h, t)
	D.Rect(0, 0, w, h, VOILE, 0.4 * 255 * t)
	D.Image("vignette", -w * 0.1, -h * 0.1, w * 1.2, h * 1.2, VOILE, 0.55 * t)
	D.Fondu = t
	X0 = math.floor((w - LF * K) / 2)
	Y0 = math.floor((h - HF * K) / 2 + glisse * K)
	Z:Debut()
	D.Fenetre(ex(0), ey(0), px(LF), px(HF), D.T, 28)
	if M.confirmer then

		D.Fondu = t * 0.3
		essai(entete)
		essai(ECRANS[M.ecran] or ECRANS.accueil, maintenant)
		D.Fondu = t
		Z.n = 0
		essai(confirmation)
	else
		essai(entete)

		local ft = math.Clamp((maintenant - (M.tEcran or 0)) / 0.18, 0, 1)
		D.Fondu = t * ft
		local y0 = Y0
		Y0 = Y0 + math.floor((1 - D.Sortie(ft)) * 8 * K)
		essai(ECRANS[M.ecran] or ECRANS.accueil, maintenant)
		Y0 = y0
	end

	local m = M.toast
	if m then
		local age = maintenant - m.t
		if age > 3.5 then
			M.toast = nil
		else
			D.Fondu = t * math.Clamp(math.min(age / 0.15, (3.5 - age) / 0.4), 0, 1)
			local texte = D.Tronquer(m.texte, "fort", 14.5, px(620))
			local wt = L(texte, "fort", 14.5)
			local tx, ty = LF / 2 - (wt + 62) / 2, HF + 16
			Verre(tx, ty, wt + 62, 38, 19, 30, 50, not m.ok and D.ROUGE or nil)
			D.Icone(m.ok and "coche" or "alerte", ex(tx + 14), ey(ty + 10), px(18), m.ok and D.T.accent or D.ROUGE_CLAIR, 255)
			T(texte, "fort", 14.5, tx + 40, ty + 8, nil, 0, 255)
		end
	end
	D.Fondu = 1
	Z:Fin(self)
end



function M.Ouvert() return IsValid(M.panel) and not M.fermeture end

local function ouvrirFenetre(ecran)
	if ecran then changerEcran(ecran) end
	if IsValid(M.panel) and not M.fermeture then return end
	if IsValid(M.panel) then M.panel:Remove() end

	local Menus = KAVEN and KAVEN.Menus
	if Menus then
		if isfunction(Menus.Enregistrer) then Menus.Enregistrer("police_test", M.Ouvert, function() M.Fermer() end) end
		if isfunction(Menus.FermerAutres) then Menus.FermerAutres("police_test") end
	end
	M.t0, M.fermeture, M.toast, M.confirmer, M.demande = RealTime(), nil, nil, false, nil
	M.tEcran = RealTime()
	Z = KvnPolice.Dessin and KvnPolice.Dessin.NouvellesZones() or nil
	if not Z then return end
	local p = vgui.Create("EditablePanel")
	p:SetSize(ScrW(), ScrH())
	p:SetPos(0, 0)
	p:MakePopup()
	p:SetKeyboardInputEnabled(true)
	p.Paint = peindre
	p.OnMousePressed = function(_, code)
		if code == MOUSE_LEFT and Z then Z:Clic() end
	end
	p.OnKeyCodePressed = function(_, code)
		if code == KEY_ESCAPE then echap() return end
		if M.confirmer then
			if code == KEY_ENTER or code == KEY_PAD_ENTER then continuer() end
			return
		end
		if M.ecran == "question" then
			local i = (code >= KEY_1 and code <= KEY_4) and (code - KEY_1 + 1)
				or ((code >= KEY_PAD_1 and code <= KEY_PAD_4) and (code - KEY_PAD_1 + 1)) or nil
			if i then repondre(i) end
		elseif code == KEY_ENTER or code == KEY_PAD_ENTER then
			if M.ecran == "accueil" then commencer() else M.Fermer() end
		end
	end
	M.panel = p
	if KvnPolice.Dessin then KvnPolice.Dessin.Son("ouvrir") end
end

function M.Fermer()
	if not IsValid(M.panel) or M.fermeture then return end
	M.fermeture = RealTime()
	M.panel:SetMouseInputEnabled(false)
	M.panel:SetKeyboardInputEnabled(false)
	if KvnPolice.Dessin then KvnPolice.Dessin.Son("fermer") end
end

function M.Detruire()
	if IsValid(M.panel) then M.panel:Remove() end
	M.panel, M.fermeture = nil, nil
	if KvnPolice.Dessin then KvnPolice.Dessin.Fondu = 1 end
end



function KvnPolice.OuvrirTest()
	local p = LocalPlayer()
	if not IsValid(p) then return end
	if KvnPolice.TestOk and KvnPolice.TestOk(p) then return ouvrirFenetre("acquis") end
	local attente = KvnPolice.TestAttente and KvnPolice.TestAttente(p) or 0
	if attente > 0 then
		M.prochain = maintenantServeur() + attente
		return ouvrirFenetre("attente")
	end
	if M.session and M.questions and M.n then

		ouvrirFenetre("accueil")
		return commencer()
	end
	ouvrirFenetre("accueil")
end



KvnPolice.Recevoir = KvnPolice.Recevoir or {}
local R = KvnPolice.Recevoir

if OP.TEST_QUESTIONS then
	R[OP.TEST_QUESTIONS] = function(t)
		if type(t) ~= "table" or type(t.questions) ~= "table" or #t.questions == 0 then return end
		M.demande = nil
		M.session = t.session
		M.questions = t.questions
		M.parQ = tonumber(t.parQuestion) or cfgTest().parQuestion or 3
		local n = math.Clamp(math.floor(tonumber(t.n) or 1), 1, #t.questions)
		M.debutSession = RealTime() - (n - 1) * M.parQ
		ouvrirFenetre()
		poserQuestion(n)
	end
end

if OP.TEST_RESULTAT then
	R[OP.TEST_RESULTAT] = function(t)
		if type(t) ~= "table" then return end
		M.resultat = t
		M.session, M.questions, M.n = nil, nil, nil

		local m = KvnPolice.Moi
		if m then
			if t.ok then m.testOk = true else m.testProchain = maintenantServeur() + (tonumber(t.attente) or 0) end
		end
		ouvrirFenetre("resultat")
		if D then D.Son(t.ok and "ok" or "erreur") end
	end
end

if OP.TEST_REFUS then
	R[OP.TEST_REFUS] = function(t)
		if type(t) ~= "table" then return end
		M.demande = nil

		if t.n and M.questions and M.questions[tonumber(t.n) or 0] then
			poserQuestion(tonumber(t.n))
			toast(t.message, false)
			return
		end

		if (tonumber(t.attente) or 0) > 0 then
			M.prochain = maintenantServeur() + tonumber(t.attente)
			if KvnPolice.Moi then KvnPolice.Moi.testProchain = M.prochain end
			ouvrirFenetre("attente")
			return
		end
		if M.Ouvert() then toast(t.message, false) else notification.AddLegacy(tostring(t.message or ""), NOTIFY_ERROR, 4) end
	end
end







hook.Add("KavenF4_ClicMetier", "KvnPolice_Test", function(teamId, item, row)
	if not TEAM_POLICE or teamId ~= TEAM_POLICE then return end
	local p = LocalPlayer()
	if not IsValid(p) or (KvnPolice.TestOk and KvnPolice.TestOk(p)) then return end
	local m = KvnPolice.Moi
	if not m then return end
	local maintenant = maintenantServeur()
	if m.radie or (tonumber(m.suspenduJusqua) or 0) > maintenant or (tonumber(m.renvoiJusqua) or 0) > maintenant then return end

	local requis = istable(row) and tonumber(row.l) or 8
	local niveau = p.getDarkRPVar and tonumber(p:getDarkRPVar("level")) or nil
	local carteTest = istable(row) and isstring(row.lockReason) and string.StartWith(row.lockReason, "Test d'entrée")
	if not carteTest and (not niveau or niveau < requis) then return end
	timer.Simple(0, function() if KvnPolice.OuvrirTest then KvnPolice.OuvrirTest() end end)
	return true, ""
end)


hook.Add("OnPauseMenuShow", "KvnPolice_Test", function()
	if M.Ouvert() then echap() return false end
end)


hook.Add("HUDShouldDraw", "KvnPolice_Test", function(nom)
	if nom == "KvnPolice" and IsValid(M.panel) then return false end
end)


hook.Add("Think", "KvnPolice_Test", function()
	if not M.panel or M.fermeture then return end
	local p = LocalPlayer()
	if IsValid(p) and not p:Alive() then M.Fermer() return end
	local maintenant = RealTime()
	if M.ecran == "question" and M.choisi and maintenant - M.choisi.t > 0.22 then
		if M.n < #(M.questions or {}) then
			poserQuestion(M.n + 1)
		else
			M.choisi = nil
			M.tCorrection = maintenant
			changerEcran("correction")
		end
	elseif M.ecran == "attente" and (M.prochain or 0) <= maintenantServeur() then
		changerEcran("accueil")
	elseif M.ecran == "correction" and maintenant - (M.tCorrection or maintenant) > 10 then
		M.session, M.questions = nil, nil
		changerEcran("accueil")
		toast("Le serveur n'a pas répondu. Réessaie dans un instant.", false)
	end
end)

if KAVEN and KAVEN.Menus and isfunction(KAVEN.Menus.Enregistrer) then
	KAVEN.Menus.Enregistrer("police_test", M.Ouvert, function() M.Fermer() end)
end

