-- oink.industries
-- lua source: addons/kvn_recompenses/lua/kvn_recompenses/cl_menu.lua















local C = KvnRec.C
local P = KvnRec.P
local S = KvnRec.S
local OP, OPC, RES = KvnRec.OP, KvnRec.OPC, KvnRec.RES
local MAT = KvnRec.Mat
local T_ = KvnRec.Teinte

KvnRec.Menu = KvnRec.Menu or {}
local M = KvnRec.Menu



local T = {
	titre = "Récompenses",
	encore = "Encore ", aPrendre = " à prendre.",
	toutPris = "Tout est pris.",
	serie = "TA SÉRIE", jour = "Jour %d", demain = "Demain : ", recuperer = "Récupérer",
	touche_ = "TOUCHÉ", demainM = "DEMAIN", jour7 = "JOUR 7", aPrendreM = "À PRENDRE",
	discord = "Rejoins le Discord",
	discordCorps = { { "Tape ", "n" }, { "/lier", "m" }, { " sur le Discord, le bot te donne un code. Colle-le ici.", "n" } },
	ouvrirDiscord = "Ouvrir le Discord", code = "CODE", valider = "Valider", onVerifie = "On vérifie",
	discordVerse = "Ton Discord est lié à ton compte. On se voit là-bas.",
	pseudo = "KAVEN RP dans ton pseudo Steam", tonPseudo = "Ton pseudo",
	pseudoAide = "Dans Steam : ton profil › Modifier le profil › Nom du profil.",
	pseudoVu = "On vérifie aussi côté Steam au clic, ça prend une seconde.",
	pseudoSteam = "On demande à Steam…",
	verifier = "Vérifier",
	pseudoVerse = "Garde KAVEN RP dans ton pseudo, c'est notre meilleure pub.",
	verses = "versés, merci !",
	notifDiscord = "Discord lié : %s versés, merci !",
	notifPseudo = "KAVEN RP dans ton pseudo : %s versés, merci !",
	erreurs = {
		[RES.CODE] = "Code inconnu ou périmé. Refais /lier, il dure 15 min.",
		[RES.AUTRE_STEAM] = "Ton Steam est déjà lié à un autre Discord. Ouvre un ticket si c'est une erreur.",
		[RES.DEJA_DISCORD] = "Ce Discord a déjà touché sa prime sur un autre compte.",
		[RES.DEJA] = "Déjà touchée sur ce compte (ou sur le compte qui te prête le jeu).",
		[RES.LIE] = "Discord lié. La prime avait déjà été touchée sur ce compte.",
		[RES.INJOIGNABLE] = "Pas de réponse pour l'instant. Réessaie dans une minute.",
		[RES.PAS_DE_MOT] = "Le jeu ne voit pas encore KAVEN RP dans ton pseudo.",
		[RES.STEAM_ANCIEN] = "Steam a encore ton ancien pseudo. Réessaie dans une minute.",
		[RES.TROP] = "Doucement : réessaie dans quelques minutes.",
		[RES.REFUS] = "Le serveur a gelé l'argent quelques minutes : ta prime arrive toute seule.",
		[RES.FERME] = "Souci de réglage chez nous : préviens le staff, ta prime ne bouge pas.",
	},
}



local MENTHE = Color(127, 232, 220)
local SARC_F = Color(11, 143, 134)
local PLATEAU = Color(10, 33, 41)
local AVENIR = Color(19, 47, 56)
local OMBRE55 = Color(6, 24, 30, 140)
local OR_FONCE = Color(183, 128, 31)
local REFLET = Color(255, 237, 184, 204)
local VOILE_A = 140



local F = {}
local function police(nom, famille, css)
	KvnRec.Police("KvnRec.M." .. nom, famille, css)
	F[nom] = { "KvnRec.M." .. nom, css, famille }
end
police("titre", "titre", 40)
police("sous", "fort", 18)
police("sousT", "titre", 20)
police("touche", "titre", 15)
police("label", "gras", 12)
police("jour", "titre", 34)
police("demain", "fort", 15)
police("demainG", "gras", 15)
police("num", "titre", 18)
police("numJour", "titre", 28)
police("mt", "fort", 12.5)
police("mtG", "gras", 12.5)
police("mt7", "titre", 13)
police("mini", "gras", 10)
police("ligne", "titre", 24)
police("corps", "moyen", 16)
police("corpsG", "gras", 16)
police("corpsF", "fort", 16)
police("aide", "moyen", 14.5)
police("aideF", "fort", 14.5)
police("petit", "moyen", 15)
police("puce", "gras", 16)
police("puceK", "titre", 16)
police("montant", "titre", 30)
police("btn", "titre", 19)
police("btn17", "titre", 17)
police("btn15", "titre", 15)
police("code", "titre", 22)
police("verses", "gras", 20)


do
	local CHIFFRES = "+-0123456789 $€"
	local function ch(nom, texte) KvnRec.Chauffer(F[nom][1], texte) end
	ch("titre", T.titre)
	ch("sous", T.encore .. T.aPrendre .. T.toutPris) ch("sousT", CHIFFRES)
	ch("touche", C.Menu.NomTouche) ch("label", T.serie) ch("jour", "Jour " .. CHIFFRES)
	ch("demain", T.demain) ch("demainG", CHIFFRES) ch("num", "1234567") ch("numJour", "1234567")
	ch("mt", CHIFFRES) ch("mtG", CHIFFRES) ch("mt7", CHIFFRES) ch("mini", T.touche_ .. T.demainM .. T.jour7 .. T.aPrendreM)
	ch("ligne", T.discord .. T.pseudo)
	ch("corps", T.discordCorps[1][1] .. T.discordCorps[3][1] .. T.discordVerse .. T.pseudoVerse)
	ch("corpsG", "/lier") ch("corpsF", table.concat(T.erreurs, " "))
	ch("aide", T.pseudoAide .. T.pseudoVu .. T.pseudoSteam) ch("aideF", table.concat(T.erreurs, " "))
	ch("petit", T.tonPseudo) ch("puce", "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 _-|.")
	ch("puceK", "KAVEN RP") ch("montant", CHIFFRES) ch("btn", T.valider .. T.verifier .. T.recuperer)
	ch("btn17", T.ouvrirDiscord .. T.onVerifie) ch("btn15", T.recuperer .. CHIFFRES)
	ch("code", "ABCDEFGHJKLMNPQRSTUVWXYZ23456789") ch("verses", T.verses)
end



local EPAIS = function(v) return math.max(1, math.Round(S(v))) end
local function haut(y, lh, f) return KvnRec.Base(y, lh, f[2], f[3]) - (f[3] == "titre" and 0.970 or 0.999) * f[2] end
local OX, OY = 0, 0

local function texte(f, t, x, y, lh, c, a, ax)
	draw.SimpleText(t, f[1], OX + S(x), OY + S(haut(y, lh, f)), T_(c, a), ax or TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
end
local largeurs = {}
local function largeur(f, t)
	local parPolice = largeurs[f[1]]
	if not parPolice then parPolice = {} largeurs[f[1]] = parPolice end
	local l = parPolice[t]
	if not l then
		surface.SetFont(f[1])
		l = (surface.GetTextSize(t)) / KvnRec.Echelle()
		parPolice[t] = l
	end
	return l
end
local function boite(x, y, w, h, r, c, a)
	draw.RoundedBox(S(r), OX + S(x), OY + S(y), S(w), S(h), T_(c, a))
end
local function image(mat, cx, cy, w, h, c, a)
	if not mat then return end
	surface.SetMaterial(mat)
	surface.SetDrawColor(c and c.r or 255, c and c.g or 255, c and c.b or 255, a or 255)
	surface.DrawTexturedRect(OX + S(cx - w / 2), OY + S(cy - h / 2), S(w), S(h))
end

local function jeton(cx, cy, d, face, contour, ombre)
	local x, y, dd = OX + S(cx - d / 2), OY + S(cy - d / 2), S(d)
	local c = EPAIS(contour)
	draw.RoundedBox(dd / 2, x, y + math.Round(S(ombre)), dd, dd, P.encreN)
	draw.RoundedBox(dd / 2, x, y, dd, dd, P.encreN)
	draw.RoundedBox(dd / 2 - c, x + c, y + c, dd - c * 2, dd - c * 2, face)
end

local function sortieCube(t) t = 1 - math.Clamp(t, 0, 1) return 1 - t * t * t end
local function entreeSortie(t) t = math.Clamp(t, 0, 1) return t < 0.5 and 4 * t * t * t or 1 - (-2 * t + 2) ^ 3 / 2 end


local mises = {}
local function paragraphe(morceaux, fN, fG, x, y, larg, lh, couleurN, a)
	local cle = fN[1] .. "|" .. larg .. "|" .. KvnRec.Echelle()
	for _, m in ipairs(morceaux) do cle = cle .. "|" .. m[1] .. m[2] end
	local mise = mises[cle]
	if not mise then
		mise = {}
		local lx, ln, max = 0, 0, larg * KvnRec.Echelle()
		local reste = false
		for _, m in ipairs(morceaux) do
			local f = m[2] == "n" and fN or fG
			surface.SetFont(f[1])
			local premier = true
			for espace, mot in string.gmatch(m[1], "(%s*)(%S+)") do
				if premier and espace == "" and reste then espace = " " end
				premier = false
				local we = (espace ~= "" and lx > 0) and surface.GetTextSize(" ") or 0
				local wm = surface.GetTextSize(mot)
				if lx > 0 and lx + we + wm > max and not string.find(mot, "^[%?:!;»]") then lx, ln, we = 0, ln + 1, 0 end
				mise[#mise + 1] = { mot, f, lx + we, ln, m[2] }
				lx = lx + we + wm
			end
			if string.find(m[1], "%s$") then reste = true elseif string.find(m[1], "%S") then reste = false end
		end
		mises[cle] = mise
	end
	for _, m in ipairs(mise) do
		local f = m[2]
		local c = m[5] == "m" and MENTHE or (m[5] == "g" and P.creme or couleurN)
		draw.SimpleText(m[1], f[1], OX + S(x) + m[3], OY + S(haut(y + m[4] * lh, lh, f)), T_(c, m[5] == "n" and a or 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
	end
end
local function uneLigne(t) return { { t, "n" } } end



local zones, nZones = {}, 0
local survol, appui = nil, nil
local anim = {}
local derniere = RealTime()

function M.Anim(id)
	local a = anim[id]
	if not a then a = { h = 0, p = 0 } anim[id] = a end
	return a
end

local function zone(id, x, y, w, h, actif, action)
	nZones = nZones + 1
	local z = zones[nZones]
	if not z then z = {} zones[nZones] = z end
	z.id, z.x1, z.y1, z.x2, z.y2, z.actif, z.action = id, OX + S(x), OY + S(y), OX + S(x + w), OY + S(y + h), actif, action
	return z
end


function M.Zone(id, x1, y1, x2, y2, actif, action)
	nZones = nZones + 1
	local z = zones[nZones]
	if not z then z = {} zones[nZones] = z end
	z.id, z.x1, z.y1, z.x2, z.y2, z.actif, z.action = id, x1, y1, x2, y2, actif, action
	return z
end
local function zoneSous(mx, my)
	for i = nZones, 1, -1 do
		local z = zones[i]
		if mx >= z.x1 and mx <= z.x2 and my >= z.y1 and my <= z.y2 then return z end
	end
end


local STYLES = {
	jaune = { fond = P.jaune, texte = P.encre },
	creme = { fond = P.creme, texte = P.encre },
	occupe = { fond = P.jaune, texte = P.encre },
	eteint = { fond = P.piste, texte = Color(244, 247, 243, 115) },
}


local STYLES_VERRE = {
	jaune = { genre = "or", texte = Color(16, 49, 58) },
	occupe = { genre = "or", texte = Color(16, 49, 58) },
	creme = { genre = "verre", texte = Color(255, 255, 255) },
	eteint = { genre = "eteint", texte = Color(244, 247, 243, 115) },
}



local function bouton(id, x, y, w, h, style, action, contenu)
	local st = STYLES[style]
	local actif = style == "jaune" or style == "creme"
	local a = anim[id]
	if not a then a = { h = 0, p = 0 } anim[id] = a end
	local n = KvnRec.Niveaux
	if n and n.Actif and n.Actif() and n.BoutonEcran then
		local sv = STYLES_VERRE[style]
		local face = n.BoutonEcran(sv.genre, OX + S(x), OY + S(y), S(w), S(h), a.h, a.p)
		contenu(x + w / 2, (face - OY) / KvnRec.Echelle() + h / 2, sv)
		zone(id, x, y - 2, w, h + 5, actif, action)
		return
	end
	local o = style == "eteint" and 3 or 5
	local faceY = y - 2 * a.h * (1 - a.p) + (o - 2) * a.p
	local ombre = o + 2 * a.h * (1 - a.p) - (o - 2) * a.p
	KvnRec.Autocollant(OX + S(x), OY + S(faceY), S(w), S(h), S(14), st.fond, 3, ombre)
	contenu(x + w / 2, faceY + h / 2, st)
	zone(id, x, y - 2, w, h + o, actif, action)
end

local function texteBouton(f, t)
	return function(cx, cy, st)
		draw.SimpleText(t, f[1], OX + S(cx), OY + S(cy), st.texte, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end
local function rouetBouton(f, t)
	return function(cx, cy, st)
		local w = 18 + 8 + largeur(f, t)
		local x0 = cx - w / 2
		KvnRec.Icone("spin", OX + S(x0 + 9), OY + S(cy), S(18), st.texte, -(RealTime() * 400) % 360)
		draw.SimpleText(t, f[1], OX + S(x0 + 26), OY + S(cy), st.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end



M.E = M.E
local L = {
	discord = { etat = "saisie", code = "" },
	pseudo = { etat = "normal" },
}
M.L = L


local ordre = { "discord", "pseudo" }
local HAUT = { discord = 156, pseudo = 136 }
local repli = {}

local function visible(id)
	local E = M.E
	if not E then return false end
	if id == "discord" then return E.botPret and (not E.discordPris or L.discord.etat == "verse") end
	if id == "pseudo" then return not E.pseudoPris or L.pseudo.etat == "verse" end
	return true
end


local function facteur(id, maintenant)
	if not visible(id) then return nil end
	local r = repli[id]
	if not r then return 1 end
	local t = (maintenant - r) / 0.32
	if t >= 1 then return nil end
	return 1 - entreeSortie(t)
end

local function totalAPrendre()
	local E = M.E
	if not E then return 0 end
	local t = 0
	if E.botPret and not E.discordPris and L.discord.etat ~= "verse" then t = t + C.Uniques.discord end
	if not E.pseudoPris and L.pseudo.etat ~= "verse" then t = t + C.Uniques.pseudo end
	if E.dispoSerie then t = t + KvnRec.MontantSerie(E.serie + 1) end
	return t
end



local LARG = 880


local ENTETE_ANCIEN, ENTETE_ONGLETS = 112, 88
local ENTETE, SERIE_H = ENTETE_ANCIEN, 136

M.Onglet = M.Onglet or "recompenses"
local function niveaux() local n = KvnRec.Niveaux return n and n.Actif and n.Actif() and n or nil end

local function dessinerEntete(fermer)
	local tr = MAT.trame
	if tr then image(tr, 436, 56, 872, 112, P.sarcelle, 56) end

	texte(F.titre, T.titre, 32, 20, 48, P.creme)

	local wt = math.max(42, largeur(F.touche, C.Menu.NomTouche) + 16)
	local kx, ky = 32 + largeur(F.titre, T.titre) + 14, 28
	KvnRec.Autocollant(OX + S(kx), OY + S(ky), S(wt), S(32), S(8), P.creme, 3, 3)
	draw.SimpleText(C.Menu.NomTouche, F.touche[1], OX + S(kx + wt / 2), OY + S(ky + 16), P.encre, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)


	local total = totalAPrendre()
	local y, lh = 70, 24
	if total > 0 then
		local x = 32
		texte(F.sous, T.encore, x, y, lh, P.creme, 184) x = x + largeur(F.sous, T.encore)
		local mt = KvnRec.Argent(total)
		texte(F.sousT, mt, x, y, lh, P.jaune) x = x + largeur(F.sousT, mt)
		texte(F.sous, T.aPrendre, x, y, lh, P.creme, 184)
	else
		texte(F.sous, T.toutPris, 32, y, lh, P.creme, 184)
	end


	bouton("fermer", 872 - 24 - 46, 26, 46, 46, "creme", fermer, function(bx, by, st)
		KvnRec.Icone("croix", OX + S(bx), OY + S(by), S(22), st.texte)
	end)
end



function M.ChoisirOnglet(nom)
	if M.Onglet == nom then return end
	M.Onglet = nom
	M.DernierOnglet = nom
	local p = M.Panneau and M.Panneau()
	if IsValid(p) then p.bascule = RealTime() end
	local n = niveaux()
	if n then if nom == "niveaux" then n.Ouvrir() else n.Fermer() end end
end

local function dessinerEnteteOnglets(n, fermer, wInt, a)
	n.DessinerOnglets(OX, OY, a, M.Onglet, n.Attente(), M.ChoisirOnglet)
	local xk = n.DessinerDroite(OX, OY, a, wInt, fermer, C.Menu.NomTouche)
	if M.Onglet ~= "recompenses" then return end

	local total = totalAPrendre()
	local y, lh = 34, 24
	local fin = xk - 20
	if total > 0 then
		local mt = KvnRec.Argent(total)
		local w = largeur(F.sous, T.encore) + largeur(F.sousT, mt) + largeur(F.sous, T.aPrendre)
		local x = fin - w
		texte(F.sous, T.encore, x, y, lh, P.creme, 184) x = x + largeur(F.sous, T.encore)
		texte(F.sousT, mt, x, y, lh, P.jaune) x = x + largeur(F.sousT, mt)
		texte(F.sous, T.aPrendre, x, y, lh, P.creme, 184)
	else
		texte(F.sous, T.toutPris, fin, y, lh, P.creme, 184, TEXT_ALIGN_RIGHT)
	end
end



local CENTRES = {}
for i = 1, 7 do CENTRES[i] = 206 + 87 * (i - 1) + 43.5 end

local function dessinerSerie(maintenant)
	local E = M.E

	local nv = KvnRec.Niveaux
	if nv and nv.Actif and nv.Actif() and nv.CreuxEcran then
		nv.CreuxEcran(OX + S(20), OY + S(ENTETE), S(832), S(136), 18)
	else
		boite(20, ENTETE, 832, 136, 18, PLATEAU)
		boite(20 + 14, ENTETE, 832 - 28, 3, 0, P.encreN, 140)
	end
	local ox0, oy0 = OX, OY
	OX, OY = ox0 + S(20), oy0 + S(ENTETE)

	local touche = E.touche
	local debut = E.serie == 0 and not touche and not E.dispoSerie
	local jour = touche and math.max(1, E.serie) or (E.serie + 1)
	local pos = ((jour - 1) % 7) + 1

	KvnRec.Espace(T.serie, F.label[1], OX + S(24), OY + S(haut(20, 16, F.label)), MENTHE, 2)
	texte(F.jour, string.format(T.jour, jour), 24, 36, 42, P.creme)
	if E.dispoSerie then

		local w = math.max(150, largeur(F.btn15, T.recuperer) + 32)
		bouton("serie", 24, 80, w, 34, "jaune", function()
			M.Fermer()
			KvnRec.Demander(OPC.SERIE)
		end, texteBouton(F.btn15, T.recuperer))
	else
		local mtDemain = "+" .. KvnRec.Argent(KvnRec.MontantSerie(debut and 1 or jour + 1))
		texte(F.demain, T.demain, 24, 78, 20, P.creme, 184)
		texte(F.demainG, mtDemain, 24 + largeur(F.demain, T.demain), 78, 20, P.jaune)
	end


	local ry = 16 + 30
	boite(CENTRES[1], ry, CENTRES[7] - CENTRES[1], 8, 4, P.piste)
	local fin = touche and pos or (pos - 1)
	if fin > 1 then boite(CENTRES[1], ry, CENTRES[fin] - CENTRES[1], 8, 4, P.sarcelle) end

	local cy = 16 + 34
	for i = 1, 7 do
		local cx = CENTRES[i]
		local montant = KvnRec.MontantSerie(jour - pos + i)
		local mt = KvnRec.Argent(montant)
		if i < pos then
			jeton(cx, cy, 44, P.sarcelle, 4, 4)
			KvnRec.Icone("check", OX + S(cx), OY + S(cy), S(22), P.encre)
			texte(F.mt, mt, cx, 84, 16, P.creme, 115, TEXT_ALIGN_CENTER)
		elseif i == pos then

			local d = 58
			local x, y = OX + S(cx - d / 2), OY + S(cy - d / 2)
			draw.RoundedBox(S(d) / 2, x, y + math.Round(S(5)), S(d), S(d), P.encreN)
			image(MAT.p_or, cx, cy, d, d)
			if i == 7 then image(MAT.etoile_or, cx, cy, 30, 30)
			else
				draw.SimpleText(tostring(pos), F.numJour[1], OX + S(cx), OY + S(cy + 2), REFLET, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				draw.SimpleText(tostring(pos), F.numJour[1], OX + S(cx), OY + S(cy), OR_FONCE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
			if touche then
				jeton(cx + 21, cy - 21, 24, P.vert, 3, 0)
				KvnRec.Icone("check", OX + S(cx + 21), OY + S(cy - 21), S(13), P.encre)
			end
			texte(i == 7 and F.mt7 or F.mtG, mt, cx, 84, 16, P.jaune, 255, TEXT_ALIGN_CENTER)
			KvnRec.Espace(touche and T.touche_ or (debut and T.demainM or T.aPrendreM), F.mini[1], OX + S(cx), OY + S(haut(100, 14, F.mini)), touche and P.vert or P.jaune, 1.5, TEXT_ALIGN_CENTER)
		elseif i == 7 then

			draw.RoundedBox(S(54) / 2, OX + S(cx - 27), OY + S(cy - 27) + math.Round(S(5)), S(54), S(54), P.encreN)
			image(MAT.p_ombre84, cx, cy, 60, 60)
			image(MAT.etoile, cx, cy, 26, 26, P.jaune, 153)
			texte(F.mt7, mt, cx, 84, 16, P.jaune, 217, TEXT_ALIGN_CENTER)
			KvnRec.Espace(i == pos + 1 and T.demainM or T.jour7, F.mini[1], OX + S(cx), OY + S(haut(100, 14, F.mini)), i == pos + 1 and MENTHE or P.jaune, 1.2, TEXT_ALIGN_CENTER, i == pos + 1 and 255 or 178)
		elseif i == pos + 1 and not debut then
			jeton(cx, cy, 44, P.piste, 4, 4)
			image(MAT.pointilles, cx, cy, 44, 44, P.jaune, 140)
			texte(F.num, tostring(i), cx, cy - 11, 22, P.creme, 153, TEXT_ALIGN_CENTER)
			texte(F.mt, mt, cx, 84, 16, P.creme, 184, TEXT_ALIGN_CENTER)
			KvnRec.Espace(T.demainM, F.mini[1], OX + S(cx), OY + S(haut(100, 14, F.mini)), MENTHE, 1.5, TEXT_ALIGN_CENTER)
		else
			jeton(cx, cy, 44, AVENIR, 4, 4)
			texte(F.num, tostring(i), cx, cy - 11, 22, P.creme, 82, TEXT_ALIGN_CENTER)
			texte(F.mt, mt, cx, 84, 16, P.creme, 115, TEXT_ALIGN_CENTER)
		end
	end
	OX, OY = ox0, oy0
end



local function medaille(couleur, icone, colore)
	local cx, cy = OX + S(60), OY + S(50)

	local d = S(56)
	draw.RoundedBox(d / 2, cx - d / 2, cy - d / 2 + math.Round(S(4)), d, d, P.encreN)
	draw.RoundedBox(d / 2, cx - d / 2, cy - d / 2, d, d, P.encreN)
	KvnRec.Medaille(cx, cy, S(50), couleur)
	if colore then
		surface.SetMaterial(MAT[icone])
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(cx - S(15), cy - S(15), S(30), S(30))
	elseif icone then
		KvnRec.Icone(icone, cx, cy, S(28), P.encre)
	end
end

local function montantDroite(mt)
	texte(F.montant, mt, 872 - 32, 16, 36, P.jaune, 255, TEXT_ALIGN_RIGHT)
end


local function dessinerVerse(montant, phrase, depuis, barre)
	medaille(P.vert, "check")
	local mt = KvnRec.Argent(montant)
	texte(F.montant, mt, 108, 16, 36, P.jaune)
	texte(F.verses, T.verses, 108 + largeur(F.montant, mt) + 10, 23, 28, P.creme)
	paragraphe(uneLigne(phrase), F.corps, F.corpsG, 108, 56, 640, 22, P.creme, 199)
	local t = math.Clamp((RealTime() - depuis) / 2, 0, 1)
	boite(20, barre - 15, 832, 3, 2, P.piste)
	if t < 1 then boite(20, barre - 15, 832 * (1 - t), 3, 2, P.vert) end
end

local function filet(h)
	boite(32, h - 2, 808, 2, 1, P.creme, 20)
end



local entree
local entreeVue = false

local function envoyerCode()
	local ld = L.discord
	if ld.etat == "attente" or #ld.code ~= 6 then return end
	ld.etat, ld.erreur, ld.depuis = "attente", nil, RealTime()
	net.Start("kvn_rec")
	net.WriteUInt(OPC.DISCORD, 4)
	net.WriteString(ld.code)
	net.SendToServer()

	timer.Create("KvnRec_MenuDiscord", 20, 1, function()
		if ld.etat == "attente" then ld.etat, ld.erreur = "saisie", RES.INJOIGNABLE end
	end)
end

local function champCode(x, y, w, h)
	local ld = L.discord
	local erreur = ld.erreur and ld.etat == "saisie"
	local nv = KvnRec.Niveaux
	if nv and nv.Actif and nv.Actif() and nv.CreuxEcran then
		nv.CreuxEcran(OX + S(x), OY + S(y), S(w), S(h), 14, erreur and P.corail or nv.BLANC)
	else
		KvnRec.Autocollant(OX + S(x), OY + S(y), S(w), S(h), S(14), PLATEAU, 3, 0, erreur and P.corail or P.encreN)
		boite(x + 10, y + 3, w - 20, 3, 0, P.encreN, 153)
	end
	local focus = IsValid(entree) and entree:HasFocus()
	local code = ld.code
	if code == "" and not focus then
		KvnRec.Espace(T.code, F.code[1], OX + S(x + w / 2), OY + S(haut(y, h, F.code)), P.creme, 6, TEXT_ALIGN_CENTER, 89)
	else
		local case = (w - 28) / 6
		local a = ld.etat == "attente" and 153 or 255
		for i = 1, 6 do
			local c = string.sub(code, i, i)
			local cx = x + 14 + case * (i - 0.5)
			if c ~= "" then
				draw.SimpleText(c, F.code[1], OX + S(cx), OY + S(y + h / 2), T_(P.creme, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			elseif i == #code + 1 and focus and math.floor(RealTime() * 2) % 2 == 0 then
				boite(cx - 7, y + h - 12, 14, 3, 1, MENTHE)
			end
		end
	end
	zone("code", x, y, w, h, false)

	if IsValid(entree) then
		local ex, ey, ew, eh = math.Round(OX + S(x)), math.Round(OY + S(y)), math.Round(S(w)), math.Round(S(h))
		if entree.kx ~= ex or entree.ky ~= ey or entree.kw ~= ew then
			entree:SetPos(ex, ey) entree:SetSize(ew, eh)
			entree.kx, entree.ky, entree.kw = ex, ey, ew
		end
		entreeVue = ld.etat ~= "attente"
	end
end

local function dessinerDiscord()
	local ld = L.discord
	if ld.etat == "verse" then return dessinerVerse(ld.montant or C.Uniques.discord, T.discordVerse, ld.depuis, HAUT.discord) end
	medaille(P.violet, "discord")
	texte(F.ligne, T.discord, 108, 18, 30, P.creme)
	if ld.erreur and ld.etat == "saisie" then
		paragraphe(uneLigne(T.erreurs[ld.erreur] or T.erreurs[RES.INJOIGNABLE]), F.corpsF, F.corpsF, 108, 50, 540, 22, P.corail, 255)
	else
		paragraphe(T.discordCorps, F.corps, F.corpsG, 108, 50, 540, 22, P.creme, 199)
	end

	local wo = largeur(F.btn17, T.ouvrirDiscord) + 32 + 8 + 16
	bouton("ouvrirDiscord", 108, 86, wo, 46, "creme", function() gui.OpenURL(C.Discord.Invitation) end, function(cx, cy, st)
		local w = largeur(F.btn17, T.ouvrirDiscord) + 8 + 16
		local x0 = cx - w / 2
		draw.SimpleText(T.ouvrirDiscord, F.btn17[1], OX + S(x0), OY + S(cy), st.texte, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		KvnRec.Icone("fleche", OX + S(x0 + w - 8), OY + S(cy), S(16), st.texte)
	end)
	champCode(108 + wo + 12, 86, 176, 46)
	montantDroite("+" .. KvnRec.Argent(C.Uniques.discord))
	local wv = 140
	if ld.etat == "attente" then
		bouton("valider", 872 - 32 - wv, 86, wv, 46, "occupe", nil, rouetBouton(F.btn17, T.onVerifie))
	else
		bouton("valider", 872 - 32 - wv, 86, wv, 46, #ld.code == 6 and "jaune" or "eteint", envoyerCode, texteBouton(F.btn, T.valider))
	end
end



local function nomSteam()
	local lp = LocalPlayer()
	if not IsValid(lp) then return "" end
	return (lp.SteamName and lp:SteamName()) or lp:Nick()
end


local coupes = {}
local function couper(f, t, max)
	local cle = f[1] .. t .. max .. KvnRec.Echelle()
	local c = coupes[cle]
	if c then return c end
	c = t
	if largeur(f, t) > max then
		local car = {}
		for _, code in utf8.codes(t) do car[#car + 1] = utf8.char(code) end
		while #car > 1 and largeur(f, table.concat(car) .. "…") > max do car[#car] = nil end
		c = table.concat(car) .. "…"
	end
	coupes[cle] = c
	return c
end


local function pointilles(x1, y1, x2, y2, c, a)
	local ep = EPAIS(2)
	surface.SetDrawColor(c.r, c.g, c.b, a)
	if y1 == y2 then
		local x = x1
		while x < x2 do
			local fin = math.min(x + 6, x2)
			surface.DrawRect(OX + S(x), OY + S(y1), math.max(1, S(fin - x)), ep)
			x = x + 10
		end
	else
		local y = y1
		while y < y2 do
			local fin = math.min(y + 6, y2)
			surface.DrawRect(OX + S(x1), OY + S(y), ep, math.max(1, S(fin - y)))
			y = y + 10
		end
	end
end

local function puceNom(x, y, nom, avecMot)

	local debut, fin = string.find(string.lower(nom), C.Pseudo.Mot, 1, true)
	local avant, mot, apres = nom, "", ""
	if debut then avant, mot, apres = string.sub(nom, 1, debut - 1), string.sub(nom, debut, fin), string.sub(nom, fin + 1) end
	avant = couper(F.puce, avant, 150)
	apres = couper(F.puce, apres, 80)
	local w = 24 + largeur(F.puce, avant) + largeur(F.puceK, mot) + largeur(F.puce, apres) + (debut and 24 or 0)

	local nv = KvnRec.Niveaux
	local verre = nv and nv.Actif and nv.Actif() and nv.BoutonEcran
	local encre, marque = P.encre, SARC_F
	if verre then
		nv.BoutonEcran("verre", OX + S(x), OY + S(y), S(w), S(30), 0, 0)
		encre, marque = P.creme, MENTHE
	else
		KvnRec.Autocollant(OX + S(x), OY + S(y), S(w), S(30), S(10), P.creme, 2, 0)
	end
	local cx = x + 12
	texte(F.puce, avant, cx, y + 3, 24, encre) cx = cx + largeur(F.puce, avant)
	if debut then
		texte(F.puceK, mot, cx, y + 3, 24, marque) cx = cx + largeur(F.puceK, mot)
		texte(F.puce, apres, cx, y + 3, 24, encre) cx = cx + largeur(F.puce, apres)
		jeton(cx + 12, y + 15, 18, P.vert, 2, 0)
		KvnRec.Icone("check", OX + S(cx + 12), OY + S(y + 15), S(10), P.encre)
	end
	return w
end

local function dessinerPseudo()
	local lp = L.pseudo
	if lp.etat == "verse" then return dessinerVerse(lp.montant or C.Uniques.pseudo, T.pseudoVerse, lp.depuis, HAUT.pseudo) end
	medaille(P.sarcelle, "c_badge", true)
	texte(F.ligne, T.pseudo, 108, 18, 30, P.creme)
	local nom = nomSteam()
	local vu = string.find(string.lower(nom), C.Pseudo.Mot, 1, true) ~= nil
	texte(F.petit, T.tonPseudo, 108, 54, 30, P.creme, 153)
	local x = 108 + largeur(F.petit, T.tonPseudo) + 10
	local w = puceNom(x, 54, nom, vu)
	if not vu then

		KvnRec.Icone("suite", OX + S(x + w + 19), OY + S(69), S(18), P.creme, nil, 115)
		local sx = x + w + 38
		local base = couper(F.puce, nom, 150)
		local ws = 24 + largeur(F.puce, base .. " ") + largeur(F.puceK, "KAVEN RP")
		pointilles(sx + 8, 54, sx + ws - 8, 54, MENTHE, 178)
		pointilles(sx + 8, 82, sx + ws - 8, 82, MENTHE, 178)
		pointilles(sx, 62, sx, 76, MENTHE, 178)
		pointilles(sx + ws - 2, 62, sx + ws - 2, 76, MENTHE, 178)
		texte(F.puce, base .. " ", sx + 12, 57, 24, P.creme, 191)
		texte(F.puceK, "KAVEN RP", sx + 12 + largeur(F.puce, base .. " "), 57, 24, P.sarcelle)
	end
	local aide, fonte, couleur, a = T.pseudoAide, F.aide, P.creme, 153
	if lp.etat == "attente" then aide = T.pseudoSteam
	elseif lp.erreur then aide, fonte, couleur, a = T.erreurs[lp.erreur] or T.erreurs[RES.INJOIGNABLE], F.aideF, P.corail, 255
	elseif vu then aide = T.pseudoVu end
	texte(fonte, aide, 108, 96, 20, couleur, a)
	montantDroite("+" .. KvnRec.Argent(C.Uniques.pseudo))
	local wv = math.max(140, largeur(F.btn, T.recuperer) + 44)
	if lp.etat == "attente" then
		bouton("pseudo", 872 - 32 - wv, 70, wv, 46, "occupe", nil, rouetBouton(F.btn17, T.onVerifie))
	else
		bouton("pseudo", 872 - 32 - wv, 70, wv, 46, vu and "jaune" or "creme", function()
			lp.etat, lp.erreur, lp.depuis = "attente", nil, RealTime()
			KvnRec.Demander(OPC.PSEUDO)
			timer.Create("KvnRec_MenuPseudo", 20, 1, function()
				if lp.etat == "attente" then lp.etat, lp.erreur = "normal", RES.INJOIGNABLE end
			end)
		end, texteBouton(F.btn, vu and T.recuperer or T.verifier))
	end
end

local DESSIN = { discord = dessinerDiscord, pseudo = dessinerPseudo }



local fond


function M.Ouvert() return IsValid(fond) and not fond.fermeture end



local function retirerFond()
	if not IsValid(fond) then fond = nil return end
	local ancien = fond
	fond = nil
	ancien:Remove()
end
function M.Panneau() return fond end

local function peutOuvrir()
	local lp = LocalPlayer()
	if not IsValid(lp) or not lp:Alive() then return false end
	if gui.IsGameUIVisible() then return false end
	if KvnAccueil and KvnAccueil.Ecran and KvnAccueil.Ecran.Actif and KvnAccueil.Ecran.Actif() then return false end
	if KvnPerso and KvnPerso.EcranActif and KvnPerso.EcranActif() then return false end
	return true
end




local function hauteurInterieure(maintenant)
	local lignes = 0
	for _, id in ipairs(ordre) do
		local f = facteur(id, maintenant)
		if f then lignes = lignes + HAUT[id] * f end
	end
	return ENTETE + SERIE_H + lignes + 20 + math.min(8, lignes)
end

local function peindre(self, w, h)
	local maintenant = RealTime()
	local dt = math.min(maintenant - derniere, 0.1)
	derniere = maintenant


	local a
	if self.fermeture then
		a = 1 - math.Clamp((maintenant - self.fermeture) / 0.12, 0, 1)
		if a <= 0 then return end
	else
		a = sortieCube((maintenant - self.ouverture) / 0.18)
	end
	surface.SetDrawColor(P.encreN.r, P.encreN.g, P.encreN.b, VOILE_A * a)
	surface.DrawRect(0, 0, w, h)
	if not M.E then return end


	for id, debut in pairs(repli) do
		if maintenant - debut >= 0.32 then
			repli[id] = nil
			if id == "discord" then M.E.discordPris = true L.discord = { etat = "saisie", code = "" } end
			if id == "pseudo" then M.E.pseudoPris = true L.pseudo = { etat = "normal" } end
		end
	end

	for _, id in ipairs({ "discord", "pseudo" }) do
		local l = L[id]
		if l.etat == "verse" and not repli[id] and maintenant - l.depuis >= 2 then repli[id] = maintenant end
	end

	local n = niveaux()
	ENTETE = n and ENTETE_ONGLETS or ENTETE_ANCIEN
	local hi = hauteurInterieure(maintenant)


	local cibleW, cibleH = LARG, hi + 8
	if n and M.Onglet == "niveaux" then cibleW, cibleH = n.FEN_W, n.FEN_H end
	if not self.kW then self.kW, self.kH = cibleW, cibleH end



	if not self.kHaut or self.kOnglet ~= M.Onglet then self.kHaut, self.kOnglet, self.kCentre = cibleH, M.Onglet, true end
	if self.kCentre then
		local k = math.min(1, dt / 0.26 * 2.2)
		self.kW, self.kH = Lerp(k, self.kW, cibleW), Lerp(k, self.kH, cibleH)
		if math.abs(self.kW - cibleW) < 0.5 and math.abs(self.kH - cibleH) < 0.5 then
			self.kW, self.kH, self.kCentre = cibleW, cibleH, nil
		end
	else
		self.kW, self.kH = cibleW, cibleH
	end
	local px = math.Round((w - S(self.kW)) / 2)
	local py = math.Round((h - S(self.kHaut)) / 2 + S(8) * (1 - a))
	if self.kCentre then py = math.Round((h - S(self.kH)) / 2 + S(8) * (1 - a)) end
	self.kpx, self.kpy, self.khi, self.kLarg = px, py, self.kH - 8, self.kW
	surface.SetAlphaMultiplier(a)
	nZones = 0
	entreeVue = false

	local apparition = math.Clamp(((maintenant - (self.bascule or self.ouverture)) - 0.14) / 0.2, 0, 1)
	if not self.bascule then apparition = 1 end

	if n then
		n.Fenetre(px, py, S(self.kW), S(self.kH), a)
		OX, OY = px + S(3), py + S(3)
		dessinerEnteteOnglets(n, M.Fermer, self.kW - 6, a)
		if M.Onglet == "niveaux" and apparition > 0 then n.DessinerEntete(OX, OY, a * apparition) end
		render.SetScissorRect(math.floor(px + S(3)), math.floor(py + S(ENTETE)), math.ceil(px + S(self.kW - 3)), math.ceil(py + S(self.kH - 3)), true)
		if M.Onglet == "niveaux" then
			if apparition > 0 then n.Dessiner(OX, OY, a * apparition, maintenant, dt) end
			render.SetScissorRect(0, 0, 0, 0, false)
		end
	else
		KvnRec.Autocollant(px, py, S(LARG), S(hi + 8), S(26), P.encre, 4, 7, P.encreN, OMBRE55)
		OX, OY = px + S(4), py + S(4)
		dessinerEntete(M.Fermer)
	end

	if not n or M.Onglet == "recompenses" then
		OX, OY = px + S(4), py + S(4)
		surface.SetAlphaMultiplier(a * apparition)
		dessinerSerie(maintenant)
		local y = ENTETE + SERIE_H + 16
		local premier = true
		for _, id in ipairs(ordre) do
			local f = facteur(id, maintenant)
			if f then
				local hl = HAUT[id] * f
				local ox0, oy0 = OX, OY
				OY = oy0 + S(y)
				if f < 1 then
					render.SetScissorRect(math.floor(OX), math.floor(OY), math.ceil(OX + S(872)), math.ceil(OY + S(hl)), true)
					surface.SetAlphaMultiplier(a * apparition * f)
				end
				if not premier then boite(32, -2, 808, 2, 1, P.creme, 20) end
				DESSIN[id]()
				if f < 1 then
					render.SetScissorRect(0, 0, 0, 0, false)
					surface.SetAlphaMultiplier(a * apparition)
				end
				OX, OY = ox0, oy0
				y = y + hl
				premier = false
			end
		end
		if n then render.SetScissorRect(0, 0, 0, 0, false) end
	end
	surface.SetAlphaMultiplier(1)
	if IsValid(entree) and entree:IsVisible() ~= entreeVue then
		entree:SetVisible(entreeVue)
		if not entreeVue then entree:KillFocus() end
	end


	local mx, my = input.GetCursorPos()
	local z = zoneSous(mx, my)
	survol = z and z.actif and z.id or nil
	for id, an in pairs(anim) do
		local cible = (id == survol) and 1 or 0
		an.h = math.Approach(an.h, cible, dt / 0.12)
		an.p = math.Approach(an.p, (id == appui and id == survol) and 1 or 0, dt / 0.08)
	end
	local curseur = survol and "hand" or ((z and z.id == "code") and "beam" or ((z and z.id == "niv_scene") and "sizewe" or "arrow"))
	if self.kcurseur ~= curseur then self:SetCursor(curseur) self.kcurseur = curseur end
end

function M.Fermer()
	if not IsValid(fond) or fond.fermeture then return end
	fond.fermeture = RealTime()
	fond:SetMouseInputEnabled(false)
	fond:SetKeyboardInputEnabled(false)
	if IsValid(entree) then entree:KillFocus() end
	hook.Remove("OnPauseMenuShow", "KvnRec_Menu")
	local n = niveaux()
	if n then n.Fermer() end
end

function M.Ouvrir()
	if M.Ouvert() then return end
	retirerFond()
	if not peutOuvrir() then return end
	if not M.E then

		M.OuvrirALaReception = true
		KvnRec.Demander(OPC.MENU)
		return
	end
	if RealTime() - (M.E.recu or 0) > C.Menu.Rafraichir then KvnRec.Demander(OPC.MENU) end

	derniere = RealTime()
	appui, survol = nil, nil

	local n = niveaux()
	if n and n.Attente() > 0 then M.Onglet = "niveaux"
	else M.Onglet = (n and M.DernierOnglet) or "recompenses" end
	if n and M.Onglet == "niveaux" then n.Ouvrir() end
	fond = vgui.Create("EditablePanel")
	fond.ouverture = RealTime()
	fond:SetPos(0, 0)
	fond:SetSize(ScrW(), ScrH())
	fond:MakePopup()
	fond:SetKeyboardInputEnabled(true)
	fond.Paint = peindre
	fond.Think = function(self)
		if self.fermeture and RealTime() - self.fermeture >= 0.12 then
			if fond == self then fond = nil end
			self:Remove()
		end
	end
	fond.OnRemove = function(self)

		if fond ~= self and fond ~= nil then return end
		fond = nil
		timer.Remove("KvnRec_MenuDiscord") timer.Remove("KvnRec_MenuPseudo")
		hook.Remove("OnPauseMenuShow", "KvnRec_Menu")
		local nv = niveaux()
		if nv then nv.Fermer() end
	end
	fond.OnKeyCodePressed = function(_, k)
		if k == C.Menu.Touche then M.Fermer() return end
		local nv = niveaux()
		if nv and M.Onglet == "niveaux" then nv.Touche(k) end
	end
	fond.OnMouseWheeled = function(_, delta)
		local nv = niveaux()
		if nv and M.Onglet == "niveaux" then nv.Molette(delta) end
	end
	fond.OnMousePressed = function(self, code)
		if code ~= MOUSE_LEFT then return end
		local mx, my = input.GetCursorPos()
		local z = zoneSous(mx, my)
		if z then
			if z.actif then appui = z.id self:MouseCapture(true)
			elseif z.id == "niv_scene" then
				local nv = niveaux()
				if nv then nv.Attraper(mx) end
			end
			return
		end

		local px, py, hi = self.kpx, self.kpy, self.khi
		if px and (mx < px or mx > px + S(self.kLarg or LARG) or my < py or my > py + S(hi + 8)) then M.Fermer() end
	end
	fond.OnMouseReleased = function(self, code)
		if code ~= MOUSE_LEFT then return end
		self:MouseCapture(false)
		local id = appui
		appui = nil
		if not id then return end
		local mx, my = input.GetCursorPos()
		local z = zoneSous(mx, my)
		if z and z.id == id and z.actif and z.action then
			KvnRec.Son("garrysmod/ui_click.wav", 0.4)
			z.action()
		end
	end


	entree = vgui.Create("DTextEntry", fond)
	entree:SetSize(1, 1)
	entree:SetFont(F.code[1])
	entree:SetDrawLanguageID(false)
	entree:SetUpdateOnType(true)
	entree:SetText(L.discord.code)
	entree:SetCursor("beam")
	entree.Paint = function() end
	entree.AllowInput = function(self, car)

		local c = string.upper(car)
		if not string.match(c, "^[ABCDEFGHJKLMNPQRSTUVWXYZ23456789]$") then return true end
		return #self:GetValue() >= 6
	end
	entree.OnValueChange = function(self, v)
		local propre = string.gsub(string.upper(v or ""), "[^ABCDEFGHJKLMNPQRSTUVWXYZ23456789]", "")
		propre = string.sub(propre, 1, 6)
		if propre ~= v then self:SetText(propre) self:SetCaretPos(#propre) end
		if propre ~= L.discord.code then L.discord.code, L.discord.erreur = propre, nil end
	end
	entree.OnKeyCodeTyped = function(self, k)
		if k == C.Menu.Touche then M.Fermer() return true end
		if k == KEY_ENTER or k == KEY_PAD_ENTER then envoyerCode() return true end
	end


	hook.Add("OnPauseMenuShow", "KvnRec_Menu", function()
		if M.Ouvert() then M.Fermer() return false end
	end)
end

function M.Basculer()
	if M.Ouvert() then M.Fermer() else M.Ouvrir() end
end





hook.Add("PlayerButtonDown", "KvnRec_Menu", function(ply, touche)
	if touche ~= C.Menu.Touche or ply ~= LocalPlayer() or not IsFirstTimePredicted() then return end
	if M.Ouvert() then M.Fermer() return end
	if IsValid(vgui.GetKeyboardFocus()) or ply:IsTyping() then return end
	M.Ouvrir()
end)

hook.Add("KvnRec_Echelle", "KvnRec_Menu", function()
	mises, coupes, largeurs = {}, {}, {}
	retirerFond()
end)



KvnRec.Recepteurs[OP.MENU] = function()
	local E = {
		serie = net.ReadUInt(16),
		touche = net.ReadBool(),
		dispoSerie = net.ReadBool(),
		discordPris = net.ReadBool(),
		pseudoPris = net.ReadBool(),
		botPret = net.ReadBool(),
	}
	local ouvrir = net.ReadBool()
	E.recu = RealTime()

	if M.E and L.discord.etat == "verse" then E.discordPris = false end
	if M.E and L.pseudo.etat == "verse" then E.pseudoPris = false end
	M.E = E
	if ouvrir or M.OuvrirALaReception then
		M.OuvrirALaReception = nil
		M.Ouvrir()
	end
end


local function notifier(genre, texte, montant)
	if montant then texte = string.format(texte, KvnRec.Argent(montant)) end
	if KvnNotif and KvnNotif.Ajouter then KvnNotif.Ajouter({ genre = genre, texte = texte })
	else KvnRec.LigneChat("F6", { { texte } }) end
end

KvnRec.Recepteurs[OP.UNIQUE] = function()
	local genre = net.ReadUInt(1) == 0 and "discord" or "pseudo"
	local res = net.ReadUInt(4)
	local montant = net.ReadUInt(32)
	local l = L[genre]
	timer.Remove(genre == "discord" and "KvnRec_MenuDiscord" or "KvnRec_MenuPseudo")
	local ouvert = M.Ouvert()
	if res == RES.VERSE then
		l.etat, l.montant, l.depuis, l.erreur = "verse", montant, RealTime(), nil
		KvnRec.Son("buttons/bell1.wav", 0.4, 110)
		if not ouvert then

			notifier("argent", (genre == "discord" and T.notifDiscord or T.notifPseudo), montant)
			if M.E then M.E[genre == "discord" and "discordPris" or "pseudoPris"] = true end
			L[genre] = genre == "discord" and { etat = "saisie", code = "" } or { etat = "normal" }
		end
	elseif res == RES.DEJA or res == RES.LIE then

		l.etat, l.erreur = genre == "discord" and "saisie" or "normal", res
		if M.E then M.E[genre == "discord" and "discordPris" or "pseudoPris"] = true end
		if not ouvert then notifier(res == RES.LIE and "succes" or "erreur", T.erreurs[res]) end
	else
		l.etat, l.erreur = genre == "discord" and "saisie" or "normal", res
		if not ouvert then notifier(res == RES.REFUS and "attente" or "erreur", T.erreurs[res] or T.erreurs[RES.INJOIGNABLE]) end
	end
end




concommand.Add("kvn_rec_menu_demo", function(_, _, args)
	local quoi = args[1] or "tout"
	M.E = { serie = 3, touche = true, dispoSerie = false, discordPris = false, pseudoPris = false, botPret = true,
		recu = RealTime() }
	L.discord, L.pseudo = { etat = "saisie", code = "" }, { etat = "normal" }
	repli = {}
	retirerFond()
	if quoi == "code" then L.discord.code = "K7M2QX"
	elseif quoi == "attente" then L.discord.code, L.discord.etat = "K7M2QX", "attente" L.pseudo.etat = "attente"
	elseif quoi == "erreur" then L.discord.code, L.discord.erreur = "K7M2QZ", RES.CODE L.pseudo.erreur = RES.STEAM_ANCIEN
	elseif quoi == "verse" then L.discord.etat, L.discord.depuis, L.discord.montant = "verse", RealTime(), C.Uniques.discord
	elseif quoi == "pris" then M.E.discordPris, M.E.pseudoPris = true, true
	elseif quoi == "serie" then M.E.touche, M.E.dispoSerie, M.E.serie = false, true, 3
	elseif quoi == "jour7" then M.E.serie = 7
	end
	M.Ouvrir()
end)

