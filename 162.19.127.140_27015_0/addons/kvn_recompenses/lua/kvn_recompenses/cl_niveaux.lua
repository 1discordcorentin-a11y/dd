-- oink.industries
-- lua source: addons/kvn_recompenses/lua/kvn_recompenses/cl_niveaux.lua



















local P = KvnRec.P
local S = KvnRec.S
local MAT = KvnRec.Mat

KvnRec.Niveaux = KvnRec.Niveaux or {}
local O = KvnRec.Niveaux

local function NV() return KAVEN and KAVEN.Niveaux end
local function VT() return KAVEN and KAVEN.Vitrine end


function O.Actif()
	local nv = NV()
	return nv ~= nil and nv.Paliers ~= nil and VT() ~= nil and KVN_REC_NIV ~= nil
end



O.FEN_W, O.FEN_H = 1320, 854
local SC = { x = 21, y = 88, w = 1272, h = 432, r = 26 }
local ZONE = { x = 40, y = 40, w = 720, h = 272 }
local SOL = 334
local COL_X, COL_W, COL_HAUT, COL_BAS = 812, 420, 36, 36
local TETE_H, DESC_H, BONUS_H, ACTION_H = 56, 24, 54, 60
local G_TETE, G_NOM, G_BONUS, G_ACTION = 18, 8, 18, 26
local Y_TETE_PARCOURS = SC.y + SC.h + 20
local PISTE = { x = 76, y = 580, w = 1160, h = 256 }
local CARTE_W, CARTE_H, PAS, VOIE, G_VOIE = 148, 180, 164, 40, 14
local DEBUT = 20



local F = {}
local function police(nom, famille, css)
	KvnRec.Police("KvnRec.N." .. nom, famille, css)
	F[nom] = { "KvnRec.N." .. nom, css, famille }
end
police("nom44", "titre", 44)
police("nom38", "titre", 38)
police("btn", "titre", 22)
police("t17", "titre", 17)
police("t13", "titre", 13)
police("t12", "titre", 12)
police("desc", "moyen", 17)
police("m16", "moyen", 16)
police("m14", "moyen", 14)
police("f16", "fort", 16)
police("f15", "fort", 15)
police("f14", "fort", 14)
police("f13", "fort", 13)
police("g15", "gras", 15)
police("g12", "gras", 12)
police("g115", "gras", 11.5)
police("g11", "gras", 11)
police("g105", "gras", 10.5)
police("g10", "gras", 10)
O.F = F


local flous = {}
local function policeFloue(nom, css, flou)
	local s = KvnRec.Echelle()
	surface.CreateFont("KvnRec.N." .. nom, { font = "Kaven Titre", size = math.max(8, math.Round(css * 1.145 * s)), weight = 400,
		antialias = true, extended = true, blursize = math.max(1, math.Round(flou * s)) })
	flous[nom] = { css, flou }
	F[nom] = { "KvnRec.N." .. nom, css, "titre" }
end
policeFloue("nom44f", 44, 9)
policeFloue("nom38f", 38, 8)



local TX = {
	recuperer = "Récupérer", unInstant = "Un instant…", parcours = "Ton parcours",
	recuperes = " sur 19 récupérés", toutRecuperer = "Tout récupérer",
	debloqueAu = "Débloqué au ", niveau = "niveau ", encoreN = "encore %d niveaux", encore1 = "encore 1 niveau",
	collection = "Dans ta collection", enBonus = "En bonus", pourCarte = "pour ta carte de niveau", avecCouteau = "avec le couteau",
	porter = "Porter", porte = "Porté", aPrendre = "À prendre", plusCadre = "+ cadre", plusVape = "+ vape",
	palier = "Palier %d · %s",
}
O.TX = TX


local DESC = {
	skin = "Sur ton %s, même sans VIP.",
	couteau = "Dans tes mains à chaque apparition.",
	vape = "Dans ta poche à chaque apparition.",
}
local VAPES = {
	weapon_vape_juicy = "Fruitée", weapon_vape_american = "Américaine",
	weapon_vape_butterfly = "Papillon", weapon_vape_hallucinogenic = "Hallucinogène",
}





local RAR = {
	couteau = { nom = "EXTRAORDINAIRE", c = Color(228, 174, 57), t = Color(255, 217, 140), etoile = true },
	vape = { nom = "EXCLUSIVE", c = Color(63, 214, 198), t = Color(166, 243, 234) },
	autre = { nom = "SKIN", c = Color(143, 169, 176), t = Color(199, 212, 215) },
}
local MAJ = { S = "SECRET", M = "MYTHIQUE", L = "LÉGENDAIRE", E = "ÉPIQUE", R = "RARE", C = "COMMUN" }
local parPalier = {}


local function canal(v) return math.Clamp(math.Round(v), 0, 255) end

local function rarete(o)
	if o.genre ~= "skin" then return RAR[o.genre] or RAR.autre end
	local r = NV().Rarete(o)
	local id = r.palier or "?"
	local t = parPalier[id]
	if not t then
		local c, Cs = r.couleur, KAVEN.Caisses
		local p = Cs and Cs.Palier and Cs.Palier[id]
		t = { nom = MAJ[id] or RAR.autre.nom, c = Color(canal(c.r), canal(c.g), canal(c.b)),
			t = Color(canal(c.r + (255 - c.r) * 0.5), canal(c.g + (255 - c.g) * 0.5), canal(c.b + (255 - c.b) * 0.5)),
			fort = p ~= nil and Cs.Palier.L ~= nil and p.rang <= Cs.Palier.L.rang }
		parPalier[id] = t
	end
	return t
end

local fiches = {}

local function fiche(o)
	local f = fiches[o]
	if f then return f end
	local nv = NV()
	if o.genre == "skin" then
		local arme = nv.NomsArmes[o.arme] or "?"
		f = { type = arme, nom = o.nom, desc = string.format(DESC.skin, arme), aide = { arme .. " en main, appuie sur ", "C" } }
	elseif o.genre == "couteau" then
		f = { type = "Couteau", nom = nv.Nom(o), desc = DESC.couteau, aide = { "Range-le ou ressors-le avec ", "!perm" } }
	elseif o.genre == "vape" then
		f = { type = "Vapoteuse", nom = VAPES[o.classe] or nv.Nom(o), desc = DESC.vape, aide = { "Range-la ou ressors-la avec ", "!perm" } }
	else
		f = { type = "Cadre", nom = nv.Nom(o), desc = TX.pourCarte, aide = { "", "" } }
	end
	fiches[o] = f
	return f
end
O.Fiche = fiche



O.choix = O.choix or nil
O.choixT = 0
O.defil, O.defilCible = 0, 0
O.vit, O.vitRang = nil, nil
O.revele = nil
O.pops = {}
O.enCours = nil
O.erreur = nil
O.ouverture = 0
O.glisse = nil
O.lacetMain, O.lacetMainT = 0, 0

local function lp() return LocalPlayer() end
local function nb() return #NV().Paliers end

local function etat(rang)
	local nv = NV()
	local p = lp()
	if nv.EstPris(p, rang) then return "pris" end
	if nv.Atteint(p, rang) then return "prendre" end
	return "verrou"
end

local function xCarte(i) return DEBUT + (i - 1) * PAS end
local function defilMax() return math.max(0, DEBUT + (nb() - 1) * PAS + CARTE_W + 76 - PISTE.w) end
local function centrerSur(rang, tout)
	O.defilCible = math.Clamp(xCarte(rang) + CARTE_W / 2 - PISTE.w / 2, 0, defilMax())
	if tout then O.defil = O.defilCible end
end


local function choixParDefaut()
	local nv = NV()
	for i in ipairs(nv.Paliers) do if etat(i) == "prendre" then return i end end
	local niv = nv.Niveau(lp())
	for i, pal in ipairs(nv.Paliers) do if pal.niveau > niv then return i end end
	return nb()
end

function O.Choisir(rang, sansDefil)
	if not NV().Paliers[rang] or O.choix == rang then return end
	O.choix = rang
	O.choixT = RealTime()
	O.erreur = nil
	if not sansDefil then centrerSur(rang) end
end


function O.Attente()
	if not O.Actif() then return 0 end
	return #NV().ARecuperer(lp())
end




local XP_MINUTE = 100
local function xpJoueur() local p = lp() return tonumber(p.getDarkRPVar and p:getDarkRPVar("xp")) or 0 end
local function minutesJusque(cible)
	local X = KAVEN.XP
	if not (X and X.Seuil) then return nil end
	local niv = NV().Niveau(lp())
	if niv >= cible then return 0 end
	local reste = math.max(0, X.Seuil(niv) - xpJoueur())
	for l = niv + 1, cible - 1 do reste = reste + X.Seuil(l) end
	return reste / XP_MINUTE
end


local function duree(minutes)
	minutes = math.max(1, math.ceil(minutes))
	if minutes < 60 then return minutes .. " min de jeu" end
	return KvnRec.Chiffres(math.Round(minutes / 60)) .. " h de jeu"
end


local function fracNiveau()
	local X = KAVEN.XP
	local niv = NV().Niveau(lp())
	if not (X and X.Seuil) or niv >= 99 then return 1 end
	return math.Clamp(xpJoueur() / math.max(1, X.Seuil(niv)), 0, 1)
end



local function sonRevelation(o)
	if o.genre == "couteau" or (o.genre == "skin" and rarete(o).fort) then
		KvnRec.Son("garrysmod/content_downloaded.wav", 0.55, 92)
		timer.Simple(0.08, function() KvnRec.Son("plats/elevbell1.wav", 0.4, 120) end)
	else
		KvnRec.Son("garrysmod/content_downloaded.wav", 0.5, 104)
	end
end

function O.Prendre(niveau)
	if O.enCours and RealTime() - O.enCours.t0 < 3 then return end
	O.enCours = { t0 = RealTime() }
	O.erreur = nil
	NV().Prendre(niveau)
end

function O.ToutPrendre()
	if O.enCours and RealTime() - O.enCours.t0 < 3 then return end
	O.enCours = { t0 = RealTime() }
	O.erreur = nil
	NV().ToutPrendre()
end



hook.Add("KvnNiveaux_Recu", "KvnRec_Niveaux", function(niveaux, refus)
	O.enCours = nil
	if refus then O.erreur = { texte = refus, t0 = RealTime() } return end
	local nv = NV()
	local t = RealTime()
	local haut, choisiDedans
	for i, n in ipairs(niveaux or {}) do
		local rang = nv.Rang[n]
		if rang then
			O.pops[rang] = t + (i - 1) * 0.09
			if rang == O.choix then choisiDedans = true end
			if not haut or rang > haut then haut = rang end
		end
	end
	if not haut then return end

	local cible = (#niveaux == 1 and choisiDedans) and O.choix or haut
	O.Choisir(cible)
	O.revele = { rang = cible, t0 = t }
	sonRevelation(nv.Paliers[cible].objets[1])
end)



local function vitrine(rang)

	if O.vitRang == rang then return O.vit end
	local vt = VT()
	if O.vit then vt.Liberer(O.vit) end
	O.vit, O.vitRang = nil, rang
	local pal = NV().Paliers[rang]
	if pal then O.vit = vt.Creer(pal.objets[1]) end
	return O.vit
end

local rtScene, matScene, rtW, rtH
local function texteScene()
	local w, h = math.ceil(S(ZONE.w) * 2), math.ceil(S(ZONE.h) * 2)
	if rtScene and rtW == w and rtH == h then return end
	rtW, rtH = w, h
	rtScene = GetRenderTargetEx("kvn_niv_scene_" .. w .. "x" .. h, w, h, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256), 0, IMAGE_FORMAT_RGBA8888)
	matScene = CreateMaterial("kvn_niv_scene_" .. w .. "x" .. h, "UnlitGeneric", {
		["$basetexture"] = rtScene:GetName(), ["$translucent"] = 1, ["$vertexalpha"] = 1, ["$vertexcolor"] = 1,
	})
	matScene:SetTexture("$basetexture", rtScene)
end

local function ease(t) t = math.Clamp(t, 0, 1) return 1 - (1 - t) ^ 3 end
local function vecteur(c) return Vector(c.r / 255, c.g / 255, c.b / 255) end


local cam_ = { lacet = 0, tangage = 9, zoom = 1, teinte = Vector(1, 1, 1), eclat = 0, masque = true, remplir = 0.9 }
local function reglagesObjet(maintenant)
	local lacet = 18 + math.sin(maintenant * (2 * math.pi / 11)) * 14

	if O.glisse then lacet = lacet + O.lacetMain
	else
		local k = math.Clamp((maintenant - O.lacetMainT) / 1.2, 0, 1)
		lacet = lacet + O.lacetMain * (1 - ease(k))
	end

	lacet = lacet - 40 * (1 - ease((maintenant - O.choixT) / 0.45))
	local zoom, eclat = 1, 0
	local rv = O.revele
	if rv and rv.rang == O.choix then
		local t = maintenant - rv.t0
		lacet = lacet + 360 * ease(t / 1.1)
		zoom = 1 + 0.05 * math.sin(math.Clamp(t / 0.7, 0, 1) * math.pi)
		eclat = math.Clamp(1 - math.abs(t - 0.1) / 0.35, 0, 1) * 0.8
	end
	cam_.lacet, cam_.tangage, cam_.zoom, cam_.eclat = lacet, 9 + math.sin(maintenant * 0.4) * 2, zoom, eclat
	return cam_
end

local function rendreScene()
	if not (O.ouvert and KvnRec.Menu and KvnRec.Menu.Onglet == "niveaux" and KvnRec.Menu.Ouvert()) then return end
	local vit = O.choix and vitrine(O.choix)
	texteScene()
	render.PushRenderTarget(rtScene)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0, true, true)
	if vit then
		local r = reglagesObjet(RealTime())
		r.teinte = vecteur(rarete(NV().Paliers[O.choix].objets[1]).c)
		VT().Dessiner(vit, 0, 0, rtW, rtH, r)
	end
	render.OverrideAlphaWriteEnable(false)
	render.PopRenderTarget()
end

function O.Fermer()
	O.ouvert = false
	hook.Remove("PreRender", "KvnRec_NivScene")
	local vt = VT()
	if O.vit and vt then vt.Liberer(O.vit) end
	O.vit, O.vitRang = nil, nil
	O.revele, O.enCours, O.glisse = nil, nil, nil
	O.pops = {}
	if NV() then NV().MenuOuvert = false end
end

function O.Ouvrir()
	if not O.Actif() then return end
	O.ouvert = true
	O.ouverture = RealTime()
	O.choix = nil
	O.Choisir(choixParDefaut(), true)
	centrerSur(O.choix, true)
	O.lacetMain = 0
	NV().MenuOuvert = true
	hook.Add("PreRender", "KvnRec_NivScene", rendreScene)

	local vt = VT()
	for _, pal in ipairs(NV().Paliers) do
		local o = pal.objets[1]
		vt.Vignette(vt.Cle(o) .. "_c", o, 264, { lacet = 16, tangage = 10, remplir = 0.95 }, 192)
		local o2 = pal.objets[2]
		if o2 and o2.classe then vt.Vignette(vt.Cle(o2) .. "_b", o2, 128, { lacet = 16, tangage = 10, remplir = 0.98 }, 100) end
	end
end

function O.Molette(delta)
	O.defilCible = math.Clamp(O.defilCible - delta * PAS * 1.5, 0, defilMax())
end

function O.Touche(k)
	if k == KEY_LEFT or k == KEY_A then O.Choisir(math.max(1, (O.choix or 1) - 1)) return true end
	if k == KEY_RIGHT or k == KEY_D then O.Choisir(math.min(nb(), (O.choix or 1) + 1)) return true end
end



local OX, OY = 0, 0
local A = 1
local V = {}
local BLANC = Color(255, 255, 255)
local NOIR = Color(0, 0, 0)
local OR_ = Color(255, 209, 102)
local VERT_ = Color(155, 225, 93)
local CORAIL = Color(255, 107, 87)
local ENCRE_T = Color(16, 49, 58)

local function mat(nom) return MAT["n_" .. nom] end

local function preparer()
	if V.prets then return end
	for nom, d in pairs(KVN_REC_NIV.verres) do
		V[nom] = { h = d.h, r = d.r, p = mat("v_" .. nom .. "_p"), b = mat("v_" .. nom .. "_b") }
	end
	V.prets = true
end

local function X_(x) return math.Round(OX + S(x)) end
local function Y_(y) return math.Round(OY + S(y)) end









local function decS(x)
	x = x / 255
	return x <= 0.04045 and x / 12.92 or ((x + 0.055) / 1.055) ^ 2.4
end
local LUT = {}
for i = 0, 255 do LUT[i] = math.Clamp(math.Round(255 * decS(i) ^ (1 / 2.2)), 0, 255) end
local LIN = {}
for i = 0, 255 do LIN[i] = decS(i) end
O.LUT = LUT

local FOND = Color(11, 35, 44)
local FOND_SC = Color(8, 32, 42)
local FOND_HAUT = Color(15, 45, 55)


local OR_LUEUR = Color(255, 190, 60)
local SC_HAUT = Color(11, 40, 48)
local SC_SOL_BAS = Color(6, 25, 32)
local SC_SOL = Color(11, 39, 48)
local SARCELLE = Color(34, 201, 190)
local CREME_LUM = Color(255, 247, 224)
local POUSSIERE = Color(255, 246, 218)
local NUIT = Color(2, 12, 16)
local OMBRE_TXT = Color(4, 16, 21)
local POULS = Color(255, 230, 154)
local POINT = Color(255, 246, 220)
local FEN_BASE = Color(10, 33, 42)
local FEN_HAUT_C = Color(17, 50, 60)
local alphas = setmetatable({}, { __mode = "k" })

local function alphaLin(a, c, f)
	if a >= 0.999 then return 1 end
	if a <= 0 then return 0 end
	f = f or FOND
	local parC = alphas[c]
	if not parC then parC = {} alphas[c] = parC end
	local parF = parC[f]
	if not parF then parF = {} parC[f] = parF end
	local cle = math.floor(a * 1000 + 0.5)
	local v = parF[cle]
	if v then return v end
	local num, den = 0, 0
	local ch = { { c.r, f.r, 0.2126 }, { c.g, f.g, 0.7152 }, { c.b, f.b, 0.0722 } }
	for _, k in ipairs(ch) do
		local lc, lf = LIN[k[1]], LIN[k[2]]
		local lr = decS(a * k[1] + (1 - a) * k[2])
		if math.abs(lc - lf) > 1e-5 then num = num + k[3] * (lr - lf) den = den + k[3] * (lc - lf) end
	end
	v = den > 0 and math.Clamp(num / den, 0, 1) or (den < 0 and math.Clamp(num / den, 0, 1) or a)
	parF[cle] = v
	return v
end
O.AlphaLin = alphaLin

local fondCourant = FOND
local function couleur(c, a, f)
	local al = alphaLin(math.Clamp((a or 255) / 255, 0, 1), c, f or fondCourant) * A
	surface.SetDrawColor(LUT[c.r], LUT[c.g], LUT[c.b], math.Clamp(al * 255, 0, 255))
end


local function image(m, x, y, w, h, c, a)
	if not m then return end
	surface.SetMaterial(m)
	couleur(c or BLANC, a)
	local x1, y1 = X_(x), Y_(y)
	surface.DrawTexturedRect(x1, y1, X_(x + w) - x1, Y_(y + h) - y1)
end



local function degrade(nom, x, y, w, h, c, a, inverse)
	local m = mat(nom)
	if not m then return end
	surface.SetMaterial(m)
	couleur(c or BLANC, a)
	local x1, y1 = X_(x), Y_(y)
	local w_, h_ = math.max(1, X_(x + w) - x1), math.max(1, Y_(y + h) - y1)
	if nom == "deg_h" then
		if inverse then surface.DrawTexturedRectUV(x1, y1, w_, h_, 1, 0, 0, 1) else surface.DrawTexturedRectUV(x1, y1, w_, h_, 0, 0, 1, 1) end
	else
		if inverse then surface.DrawTexturedRectUV(x1, y1, w_, h_, 0, 1, 1, 0) else surface.DrawTexturedRectUV(x1, y1, w_, h_, 0, 0, 1, 1) end
	end
end
local function rect(x, y, w, h, c, a)
	couleur(c, a)
	local x1, y1 = X_(x), Y_(y)
	surface.DrawRect(x1, y1, math.max(1, X_(x + w) - x1), math.max(1, Y_(y + h) - y1))
end



local function tranches(m, r, x, y, w, h, c, a, rTex)
	if not m then return end
	surface.SetMaterial(m)
	couleur(c or BLANC, a)

	rTex = rTex or r
	local u1, u2 = rTex / (2 * rTex + 2), (rTex + 2) / (2 * rTex + 2)
	local x1, x4, y1, y2 = X_(x), X_(x + w), Y_(y), Y_(y + h)
	local x2, x3 = X_(x + r), X_(x + w - r)
	surface.DrawTexturedRectUV(x1, y1, x2 - x1, y2 - y1, 0, 0, u1, 1)
	if x3 > x2 then surface.DrawTexturedRectUV(x2, y1, x3 - x2, y2 - y1, u1, 0, u2, 1) end
	surface.DrawTexturedRectUV(x3, y1, x4 - x3, y2 - y1, u2, 0, 1, 1)
end


local function verre(nom, x, y, w, aFond, aBord, teinte)
	local v = V[nom]
	if not v then return end
	if aFond and aFond > 0 then tranches(v.p, v.r, x, y, w, v.h, teinte or BLANC, aFond) end
	if aBord and aBord > 0 then tranches(v.b, v.r, x, y, w, v.h, BLANC, aBord) end
end



local OMB_XS, OMB_YS, OMB_US = { 0, 0, 0, 0 }, { 0, 0, 0, 0 }, { 0, 0, 0, 1 }
local function ombre(x, y, w, h, a, c, k)
	local m = mat("ombre")
	if not m then return end
	k = k or 1
	local coin = KVN_REC_NIV.ombreCoin * k
	local marge = coin - 20 * k
	local x0, y0, x3, y3 = x - marge, y - marge, x + w + marge, y + h + marge

	local xs, ys, us = OMB_XS, OMB_YS, OMB_US
	xs[1], xs[2], xs[3], xs[4] = X_(x0), X_(x0 + coin), X_(x3 - coin), X_(x3)
	ys[1], ys[2], ys[3], ys[4] = Y_(y0), Y_(y0 + coin), Y_(y3 - coin), Y_(y3)
	us[2], us[3] = 0.5 - 0.5 / (coin * 2 + 2) * 2, 0.5 + 0.5 / (coin * 2 + 2) * 2
	surface.SetMaterial(m)
	couleur(c or NOIR, a)
	for i = 1, 3 do
		for j = 1, 3 do
			local w_, h_ = xs[i + 1] - xs[i], ys[j + 1] - ys[j]
			if w_ > 0 and h_ > 0 then surface.DrawTexturedRectUV(xs[i], ys[j], w_, h_, us[i], us[j], us[i + 1], us[j + 1]) end
		end
	end
end


local function halo(cx, cy, w, h, c, a, additif)
	local m = mat("halo")
	if not m or a <= 0 then return end
	if additif then render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD) end
	image(m, cx - w / 2, cy - h / 2, w, h, c, a)
	if additif then render.OverrideBlend(false) end
end


local teinteBoite = Color(0, 0, 0)
local function boite(x, y, w, h, r, c, a)
	local x1, y1 = X_(x), Y_(y)
	local w_, h_ = X_(x + w) - x1, Y_(y + h) - y1
	if w_ <= 0 or h_ <= 0 then return end
	local al = alphaLin(math.Clamp((a or 255) / 255, 0, 1), c, fondCourant) * A
	teinteBoite.r, teinteBoite.g, teinteBoite.b, teinteBoite.a = LUT[c.r], LUT[c.g], LUT[c.b], math.Clamp(al * 255, 0, 255)
	draw.RoundedBox(math.min(S(r), w_ / 2, h_ / 2), x1, y1, w_, h_, teinteBoite)
end




local polys = {}
local coins = { { 1, 0, -90 }, { 1, 1, 0 }, { 0, 1, 90 }, { 0, 0, 180 } }
local function pochoirEcran(x1, y1, x2, y2, rr, seg)
	seg = seg or 8
	local poly = polys[seg]
	if not poly then
		poly = {}
		for i = 1, 4 * (seg + 1) do poly[i] = { x = 0, y = 0 } end
		polys[seg] = poly
	end
	local n = 0
	for _, c in ipairs(coins) do
		local cx = c[1] == 1 and (x2 - rr) or (x1 + rr)
		local cy = c[2] == 1 and (y2 - rr) or (y1 + rr)
		for k = 0, seg do
			local a = math.rad(c[3] + k * 90 / seg)
			n = n + 1
			local p = poly[n]
			p.x, p.y = cx + math.cos(a) * rr, cy + math.sin(a) * rr
		end
	end
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	draw.NoTexture()
	surface.SetDrawColor(0, 0, 0, 1)
	surface.DrawPoly(poly)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
end
local function pochoir(x, y, w, h, r, seg)
	pochoirEcran(OX + S(x), OY + S(y), OX + S(x + w), OY + S(y + h), S(r), seg)
end
local function finPochoir()
	render.SetStencilEnable(false)
	render.ClearStencil()
end




local function haut(y, lh, f) return KvnRec.Base(y, lh, f[2], f[3]) - (f[3] == "titre" and 0.970 or 0.999) * f[2] end

local largeurs = {}
local function largeur(f, t)
	local pp = largeurs[f[1]]
	if not pp then pp = {} largeurs[f[1]] = pp end
	local l = pp[t]
	if not l then
		surface.SetFont(f[1])
		l = (surface.GetTextSize(t)) / KvnRec.Echelle()
		pp[t] = l
	end
	return l
end

local function texte(f, t, x, y, lh, c, a, ax)
	if t == "" then return end
	surface.SetFont(f[1])
	local al = alphaLin(math.Clamp((a or 255) / 255, 0, 1), c, fondCourant) * A
	surface.SetTextColor(LUT[c.r], LUT[c.g], LUT[c.b], math.Clamp(al * 255, 0, 255))
	local px = OX + S(x)
	if ax == TEXT_ALIGN_CENTER then px = px - S(largeur(f, t)) / 2 elseif ax == TEXT_ALIGN_RIGHT then px = px - S(largeur(f, t)) end
	surface.SetTextPos(math.Round(px), math.Round(OY + S(haut(y, lh, f))))
	surface.DrawText(t)
end


local teinteEspace = Color(0, 0, 0)


local largeursEspace = {}
local function espace(f, t, x, y, lh, c, a, esp, ax)
	local cle = f[1] .. "\1" .. t .. "\1" .. tostring(esp)
	local w = largeursEspace[cle]
	if not w then
		w = KvnRec.Espace(t, f[1], -10000, -10000, c, esp, nil, 0) / KvnRec.Echelle()
		largeursEspace[cle] = w
	end
	if (a or 255) <= 0 then return w end
	local px = x
	if ax == TEXT_ALIGN_CENTER then px = x - w / 2 elseif ax == TEXT_ALIGN_RIGHT then px = x - w end
	local al = alphaLin(math.Clamp((a or 255) / 255, 0, 1), c, fondCourant) * A
	teinteEspace.r, teinteEspace.g, teinteEspace.b = LUT[c.r], LUT[c.g], LUT[c.b]
	KvnRec.Espace(t, f[1], math.Round(OX + S(px)), math.Round(OY + S(haut(y, lh, f))), teinteEspace, esp, nil, math.Clamp(al * 255, 0, 255))
	return w
end


local coupes = {}
local function lignes(f, t, max)
	local cle = f[1] .. "|" .. t .. "|" .. max
	local r = coupes[cle]
	if r then return r end
	if largeur(f, t) <= max then r = { t }
	else
		local mots = string.Explode(" ", t)
		local meilleur, score
		for n = 1, #mots - 1 do
			local a, b = table.concat(mots, " ", 1, n), table.concat(mots, " ", n + 1)
			local la, lb = largeur(f, a), largeur(f, b)
			if la <= max and lb <= max then
				local s = math.max(la, lb)
				if not score or s < score then meilleur, score = { a, b }, s end
			end
		end
		r = meilleur or { t }
	end
	coupes[cle] = r
	return r
end

hook.Add("KvnRec_Echelle", "KvnRec_Niveaux", function()
	largeurs, coupes, largeursEspace = {}, {}, {}
	for nom, d in pairs(flous) do policeFloue(nom, d[1], d[2]) end
end)




local function nombre(t, cx, cy, h, a)
	local C = KVN_REC_NIV.chiffres
	local m = mat("chiffres")
	if not m then return end
	local f = h / C.h
	local approche = -0.06 * C.h
	local total = 0
	for i = 1, #t do
		local d = C.c[string.byte(t, i) - 47]
		total = total + (i < #t and (d.a + approche) or d.l)
	end
	local x = cx - total * f / 2
	surface.SetMaterial(m)
	couleur(BLANC, a)
	for i = 1, #t do
		local d = C.c[string.byte(t, i) - 47]
		local x1, y1 = X_(x), Y_(cy - h / 2)
		surface.DrawTexturedRectUV(x1, y1, X_(x + d.l * f) - x1, Y_(cy + h / 2) - y1, d.x / C.w, 0, (d.x + d.l) / C.w, 1)
		x = x + (d.a + approche) * f
	end
end


local function insigne(metal, n, taille, x, y, a)
	image(mat("ins_" .. metal), x, y, taille, taille, BLANC, a)
	if n then

		local t = tostring(math.max(0, math.floor(tonumber(n) or 0)))
		nombre(t, x + taille / 2, y + taille / 2 + taille * 0.006, taille * (#t < 3 and 0.335 or 0.29), a)
	end
end
O.Insigne = insigne



local function zone(id, x, y, w, h, actif, action)
	local M = KvnRec.Menu
	if M and M.Zone then M.Zone(id, X_(x), Y_(y), X_(x + w), Y_(y + h), actif, action) end
end
local function anim(id)
	local M = KvnRec.Menu
	return M and M.Anim and M.Anim(id) or { h = 0, p = 0 }
end




local function boutonOr(id, x, y, w, h, texteB, action, actif, maintenant)
	local an = anim(id)
	local leve = actif and (2 * an.h - 2 * an.p) or 0
	y = y - leve
	ombre(x + 6, y + 10, w - 12, h - 6, (0.28 + 0.12 * an.h) * 255 * (actif and 1 or 0.4), OR_LUEUR)
	local m = mat("bouton_or")
	tranches(m, 16, x, y, w, h + 2, BLANC, actif and 255 or 150)
	if actif and an.h > 0 then
		render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
		tranches(m, 16, x, y, w, h + 2, BLANC, 28 * an.h)
		render.OverrideBlend(false)
	end

	if actif then
		local t = ((maintenant - 1.2) % 4.2) / 4.2
		local md = mat("deg_h")
		if t < 0.6 and md then
			local k = t / 0.6
			local bx = x - 90 + (w + 180) * (k < 0.5 and 2 * k * k or 1 - (-2 * k + 2) ^ 2 / 2)
			render.SetScissorRect(X_(x), Y_(y), X_(x + w), Y_(y + h), true)
			surface.SetMaterial(md)
			couleur(BLANC, 0.38 * 255)
			surface.DrawTexturedRectRotated(OX + S(bx + 22.5), OY + S(y + h / 2), S(45), S(h * 1.6), 160)
			surface.DrawTexturedRectRotated(OX + S(bx + 67.5), OY + S(y + h / 2), S(45), S(h * 1.6), -20)
			render.SetScissorRect(0, 0, 0, 0, false)
		end
	end
	texte(F.btn, texteB, x + w / 2, y, h, ENCRE_T, actif and 255 or 170, TEXT_ALIGN_CENTER)
	zone(id, x, y, w, h + 2, actif, action)
end


local function boutonVerre(id, nomVerre, x, y, w, actif, action, contenu)
	local an = anim(id)
	local v = V[nomVerre]
	local a = actif and 1 or 0.45
	ombre(x + 4, y + 6, w - 8, v.h - 4, 0.22 * 255 * a)
	verre(nomVerre, x, y, w, (0.13 + 0.06 * an.h - 0.04 * an.p) * 255 * a, (0.30 + 0.12 * an.h) * 255 * a)
	contenu(x + w / 2, y + v.h / 2, a)
	zone(id, x, y, w, v.h, actif, action)
end




local POUSSIERES = {}
do
	local r = 7
	local function alea() r = (r * 16807) % 2147483647 return r / 2147483647 end
	for i = 1, 14 do
		POUSSIERES[i] = { x = alea() * 600 - 300, y = 30 + alea() * (SOL - 40), d = (alea() < 0.6) and 2 or 3,
			duree = 8 + alea() * 6, decal = alea() * 14, o = 0.18 + alea() * 0.27, dx = alea() * 32 - 16 }
	end
end


local mises = {}
local function miseEnPage(rang)
	local cle = rang .. "|" .. KvnRec.Echelle()
	local m = mises[cle]
	if m then return m end
	local pal = NV().Paliers[rang]
	local fi = fiche(pal.objets[1])
	local bonus = pal.objets[2] ~= nil
	local utile = SC.h - COL_HAUT - COL_BAS
	local function total(nl, lh)
		local t = TETE_H + G_TETE + nl * lh + G_NOM + DESC_H + G_ACTION + ACTION_H
		if bonus then t = t + G_BONUS + BONUS_H end
		return t
	end
	local f, lh = F.nom44, 48
	local l = lignes(f, fi.nom, COL_W)
	if total(#l, lh) > utile then f, lh = F.nom38, 42 l = lignes(f, fi.nom, COL_W) end
	local h = COL_HAUT + (utile - total(#l, lh)) / 2
	m = { f = f, ff = f == F.nom44 and F.nom44f or F.nom38f, lh = lh, lignes = l, bonus = bonus }
	m.tete = h
	m.nom = h + TETE_H + G_TETE
	m.desc = m.nom + #l * lh + G_NOM
	local y = m.desc + DESC_H
	if bonus then m.bonusY = y + G_BONUS y = m.bonusY + BONUS_H end
	m.action = y + G_ACTION
	mises[cle] = m
	return m
end

local function tagRarete(r, x, y)
	local wt = espace(F.g115, r.nom, -10000, -10000, 24, BLANC, 0, 1.6)
	local w = 9 + (r.etoile and 11 or 7) + 7 + wt + 11

	boite(x, y, w, 24, 12, r.c, 0.12 * 255)
	tranches(V.tag24.b, 12, x, y, w, 24, r.c, 0.55 * 255)
	if r.etoile then
		image(mat("etoile"), x + 9, y + 6.5, 11, 11, r.c)
	else
		halo(x + 9 + 3.5, y + 12, 14, 14, r.c, 0.5 * 255, true)
		boite(x + 9, y + 8.5, 7, 7, 3.5, r.c)
	end
	espace(F.g115, r.nom, x + 9 + (r.etoile and 11 or 7) + 7, y, 24, r.t, 255, 1.6)
	return w
end

local function carteBonus(pal, et, x, y, maintenant)
	local o2 = pal.objets[2]
	local nv = NV()
	local cadre = o2.genre == "cadre"

	local w = COL_W
	verre("bonus", x, y, w, 0.075 * 255, 0.22 * 255)

	if cadre then
		local id = ({ "bronze", "argent", "or", "diamant" })[o2.cadre] or "or"
		insigne(id, nil, 46, x + 12 + 1, y + 4)
	else
		local vt = VT()
		local m = vt.Vignettes[vt.Cle(o2) .. "_b"]
		if m then image(m, x + 12, y + 7, 48, 38) end
	end
	local tx = x + 12 + 48 + 12
	espace(F.g11, string.upper(TX.enBonus), tx, y + 9, 13, OR_, 255, 1.6)
	local titre = cadre and nv.Nom(o2) or ("Vapoteuse " .. string.lower(VAPES[o2.classe] or ""))
	texte(F.f16, titre, tx, y + 24, 20, BLANC)

	if cadre and et == "pris" then
		local porte = nv.Cadre(lp()) == o2.cadre
		if porte then
			local wt = largeur(F.g12, TX.porte)
			local xr = x + w - 16 - wt
			image(mat("coche"), xr - 6 - 16, y + 19, 16, 16)
			texte(F.g12, TX.porte, xr, y + 17, 20, VERT_)
		else
			local bw = 78
			boutonVerre("niv_cadre", "pilule20", x + w - 14 - bw, y + 17, bw, true, function() nv.ChoisirCadre(o2.cadre) end, function(cx, cy)
				texte(F.g105, TX.porter, cx, cy - 10, 20, BLANC, 255, TEXT_ALIGN_CENTER)
			end)
		end
	else
		texte(F.m16, " " .. (cadre and TX.pourCarte or TX.avecCouteau), tx + largeur(F.f16, titre), y + 24, 20, BLANC, 0.55 * 255)
	end
end

local function action(pal, rang, et, x, y, maintenant)
	local nv = NV()
	if et == "prendre" then

		local attend = O.enCours ~= nil and maintenant - O.enCours.t0 < 3
		boutonOr("niv_prendre", x, y, COL_W, ACTION_H, attend and TX.unInstant or TX.recuperer, function() O.Prendre(pal.niveau) end,
			not attend, maintenant)
		return
	end
	if et == "verrou" then
		verre("action", x, y, COL_W, 0.07 * 255, 0.22 * 255)
		local niv = nv.Niveau(lp())
		local reste = pal.niveau - niv
		local frac, droite
		if reste <= 5 then
			local prec = pal.niveau - 5
			frac = math.Clamp((niv - prec + fracNiveau()) / 5, 0, 1)
			local mn = minutesJusque(pal.niveau)
			droite = mn and ("encore " .. duree(mn)) or ""
		else
			frac = math.Clamp((niv + fracNiveau()) / pal.niveau, 0, 1)
			droite = reste == 1 and TX.encore1 or string.format(TX.encoreN, reste)
		end
		image(mat("cadenas"), x + 18, y + 15.5, 15, 15, BLANC, 0.62 * 255)
		local tx = x + 18 + 15 + 8
		texte(F.f15, TX.debloqueAu, tx, y + 13, 20, BLANC, 0.72 * 255)
		texte(F.g15, TX.niveau .. pal.niveau, tx + largeur(F.f15, TX.debloqueAu), y + 13, 20, BLANC)
		texte(F.f14, droite, x + COL_W - 18, y + 13, 20, OR_, 255, TEXT_ALIGN_RIGHT)

		local jx, jy, jw = x + 18, y + 44, COL_W - 36
		boite(jx, jy, jw, 8, 4, NOIR, 0.35 * 255)
		if frac > 0 then
			halo(jx + jw * frac / 2, jy + 4, jw * frac + 24, 26, OR_, 0.35 * 255, true)
			boite(jx, jy, math.max(8, jw * frac), 8, 4, OR_)
			degrade("deg_v", jx + 3, jy + 1, math.max(2, jw * frac - 6), 3, BLANC, 0.45 * 255)
		end
		return
	end


	local k = 1
	local rv = O.revele
	if rv and rv.rang == rang then
		local t = maintenant - rv.t0
		if t < 0.25 then
			local aa = A
			A = A * (1 - t / 0.25)
			boutonOr("niv_prendre_fini", x, y, COL_W, ACTION_H, TX.recuperer, nil, true, maintenant)
			A = aa
		end
		k = ease((t - 0.15) / 0.35)
	end
	if k <= 0 then return end
	local dy = 8 * (1 - k)
	local aa = A
	A = A * k
	verre("action", x, y + dy, COL_W, 0, 0.28 * 255)
	tranches(V.action.p, 16, x, y + dy, COL_W, ACTION_H, VERT_, 0.16 * 255)
	local fi = fiche(pal.objets[1])
	image(mat("coche"), x + 18, y + dy + 16, 28, 28)
	local tx = x + 18 + 28 + 14
	texte(F.t17, TX.collection, tx, y + dy + 10.5, 20, BLANC)
	local avant, cle = fi.aide[1], fi.aide[2]
	texte(F.m14, avant, tx, y + dy + 33.5, 18, BLANC, 0.66 * 255)
	local ax = tx + largeur(F.m14, avant)
	if cle == "C" then
		verre("touche24", ax, y + dy + 30.5, 24, 0.16 * 255, 0.35 * 255)
		texte(F.t13, "C", ax + 12, y + dy + 30.5, 24, BLANC, 255, TEXT_ALIGN_CENTER)
	else
		texte(F.f14, cle, ax, y + dy + 33.5, 18, BLANC)
	end
	A = aa
end

local function dessinerScene(maintenant)
	fondCourant = FOND_SC
	local nv = NV()
	local rang = O.choix
	local pal = nv.Paliers[rang]
	if not pal then return end
	local o = pal.objets[1]
	local r = rarete(o)
	local c = r.c
	local et = etat(rang)
	local rv = O.revele
	if rv and maintenant - rv.t0 > 2.4 then O.revele = nil rv = nil end
	local enRevelation = rv and rv.rang == rang
	local x0, y0 = SC.x, SC.y


	ombre(x0 + 10, y0 + 24, SC.w - 20, SC.h - 14, 0.35 * 255)
	boite(x0, y0, SC.w, SC.h, SC.r, FOND_SC)
	pochoir(x0, y0, SC.w, SC.h, SC.r, 12)

	degrade("deg_v", x0, y0, SC.w, SOL, SC_HAUT, 255)
	rect(x0, y0 + SOL, SC.w, SC.h - SOL, SC_SOL_BAS, 255)
	degrade("deg_v", x0, y0 + SOL, SC.w, SC.h - SOL, SC_SOL, 255)


	local flotte = math.sin(maintenant * (2 * math.pi / 5.2)) * 3.5 - 3.5
	local ocx, ocy = x0 + ZONE.x + ZONE.w / 2, y0 + ZONE.y + ZONE.h / 2 + flotte
	local entree = ease((maintenant - O.choixT) / 0.35)


	local respire = 0.85 + 0.15 * math.sin(maintenant * (2 * math.pi / 7))
	local fort = enRevelation and (1 + 0.8 * math.Clamp(1 - (maintenant - rv.t0) / 1.6, 0, 1)) or 1
	halo(ocx, ocy, 900 * (1 + 0.05 * respire), 620 * (1 + 0.05 * respire), c, 0.26 * 255 * respire * fort * entree)
	halo(ocx, ocy, 440, 300, c, 0.18 * 255 * fort * entree)
	halo(x0 + 1240, y0 - 40, 760, 560, SARCELLE, 0.10 * 255)

	render.SetScissorRect(X_(x0), Y_(y0), X_(x0 + SC.w), Y_(y0 + SOL + 20), true)
	halo(ocx, y0, 448, (SOL + 20) * 2, CREME_LUM, 0.16 * 255, true)
	render.SetScissorRect(0, 0, 0, 0, false)

	degrade("deg_h", x0, y0 + SOL, 193, 1, BLANC, 0.10 * 255, true)
	rect(x0 + 193, y0 + SOL, 232, 1, BLANC, 0.10 * 255)
	degrade("deg_h", x0 + 425, y0 + SOL, 308, 1, BLANC, 0.10 * 255)
	halo(ocx, y0 + SOL + 11, 720, 90, CREME_LUM, 0.10 * 255)


	if matScene then
		local ix, iy, iw, ih = x0 + ZONE.x, y0 + ZONE.y + flotte, ZONE.w, ZONE.h

		local bas = y0 + SC.h
		local fin = y0 + SOL + (SC.h - SOL) * 0.75
		local yHaut = 2 * (y0 + SOL) - (iy + ih)
		if yHaut < fin then
			surface.SetMaterial(matScene)
			local bandes = 10
			local debut = math.max(y0 + SOL, yHaut)
			for b = 0, bandes - 1 do
				local ya, yb = debut + (fin - debut) * b / bandes, debut + (fin - debut) * (b + 1) / bandes
				local am = 0.22 * (1 - ((ya + yb) / 2 - (y0 + SOL)) / (fin - (y0 + SOL)))

				local va = 1 - (ya - yHaut) / ih
				local vb = 1 - (yb - yHaut) / ih
				couleur(BLANC, 255 * math.max(0, am) * entree)
				local x1, y1 = X_(ix), Y_(ya)
				surface.DrawTexturedRectUV(x1, y1, X_(ix + iw) - x1, Y_(yb) - y1, 0, va, 1, vb)
			end
		end
		halo(ocx, y0 + SOL + 3, ZONE.w * 0.55, 20, NOIR, 0.5 * 255 * entree)

		render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
		local mh = mat("halo")
		if mh then
			surface.SetMaterial(mh)
			for _, g in ipairs(POUSSIERES) do
				local t = ((maintenant + g.decal) % g.duree) / g.duree
				local a = g.o * math.Clamp(math.min(t / 0.15, (1 - t) / 0.15), 0, 1)
				local gx, gy = ocx + g.x + g.dx * t, y0 + g.y - 120 * t
				couleur(POUSSIERE, 255 * a)
				local d = g.d * 3
				surface.DrawTexturedRect(X_(gx - d / 2), Y_(gy - d / 2), S(d), S(d))
			end
		end
		render.OverrideBlend(false)

		surface.SetMaterial(matScene)
		couleur(BLANC, 255 * entree)
		local x1, y1 = X_(ix), Y_(iy)
		surface.DrawTexturedRect(x1, y1, X_(ix + iw) - x1, Y_(iy + ih) - y1)

		if enRevelation then
			local t = maintenant - rv.t0
			local e = math.Clamp(1 - math.abs(t - 0.12) / 0.4, 0, 1)
			halo(ocx, ocy, 700, 420, BLANC, 0.30 * 255 * e, true)
			halo(ocx, ocy, 380, 240, c, 0.45 * 255 * e, true)
		end
	end

	degrade("deg_v", x0, y0, SC.w, 110, NUIT, 0.55 * 255)
	degrade("deg_v", x0, y0 + SC.h - 110, SC.w, 110, NUIT, 0.55 * 255, true)
	degrade("deg_h", x0, y0, 110, SC.h, NUIT, 0.45 * 255)
	degrade("deg_h", x0 + SC.w - 110, y0, 110, SC.h, NUIT, 0.45 * 255, true)
	finPochoir()

	tranches(V.scene.b, SC.r, x0, y0, SC.w, SC.h, BLANC, 0.16 * 255)


	local mp = miseEnPage(rang)
	local fi = fiche(o)
	local aa = A
	A = A * entree
	local x = x0 + COL_X
	local dyc = 6 * (1 - entree)
	local th = y0 + mp.tete + dyc
	insigne(et == "verrou" and "acier" or "or", pal.niveau, 56, x - 6, th)
	local cy = th + (TETE_H - 49) / 2
	tagRarete(r, x + 64, cy)
	texte(F.f15, string.format(TX.palier, pal.niveau, fi.type), x + 64, cy + 31, 18, BLANC, 0.66 * 255)

	local y = y0 + mp.nom + dyc
	for i, l in ipairs(mp.lignes) do
		local ly = y + (i - 1) * mp.lh
		texte(mp.ff, l, x, ly + 8, mp.lh, NOIR, 0.35 * 255)
		texte(mp.f, l, x, ly + 2, mp.lh, OMBRE_TXT, 0.55 * 255)
		texte(mp.f, l, x, ly, mp.lh, BLANC)
	end
	texte(F.desc, fi.desc, x, y0 + mp.desc + dyc, DESC_H, BLANC, 0.66 * 255)
	if mp.bonus then carteBonus(pal, et, x, y0 + mp.bonusY + dyc, maintenant) end
	A = aa
	action(pal, rang, et, x, y0 + mp.action, maintenant)

	if O.erreur and maintenant - O.erreur.t0 < 4 then
		texte(F.f14, O.erreur.texte, x, y0 + mp.action + ACTION_H + 8, 18, CORAIL)
	end

	zone("niv_scene", x0, y0, COL_X - 20, SC.h, false)
end



local function dessinerCarte(i, pal, x, y, maintenant)
	local o = pal.objets[1]
	local r = rarete(o)
	local et = etat(i)
	local pop = O.pops[i]
	if pop and maintenant < pop then et = "prendre" end
	local choisi = O.choix == i
	local id = "niv_carte_" .. i
	local an = anim(id)
	local leve = (choisi and 6 or 0) + 3 * an.h * (choisi and 0 or 1)
	y = y - leve


	local c = et == "prendre" and OR_ or r.c
	local force = (choisi or et == "prendre") and 0.30 or (et == "verrou" and 0.12 or 0.17)
	if et == "prendre" then force = force * (0.8 + 0.2 * math.sin(maintenant * (2 * math.pi / 3.2))) end
	force = force + 0.08 * an.h
	halo(x + CARTE_W / 2, y + 74, CARTE_W + 64, CARTE_H + 24, c, force * 255)

	ombre(x + 6, y + 16, CARTE_W - 12, CARTE_H - 10, 0.30 * 255)
	local teinte, aFond = BLANC, 0.10
	if et == "prendre" then teinte, aFond = OR_, 0.16 elseif choisi then aFond = 0.15 end
	verre("carte", x, y, CARTE_W, (aFond + 0.03 * an.h) * 255, 0, teinte)
	pochoir(x, y, CARTE_W, CARTE_H, 20)

	halo(x + CARTE_W * 0.18, y, 214, 152, BLANC, 0.09 * 255)
	halo(x + CARTE_W / 2, y + 111, CARTE_W - 60, 14, NOIR, 0.35 * 255)
	local vt = VT()
	local m = vt.Vignettes[vt.Cle(o) .. "_c"] or vt.Vignette(vt.Cle(o) .. "_c", o, 264, { lacet = 16, tangage = 10, remplir = 0.95 }, 192)
	if m then image(m, x + 8, y + 14, 132, 96, BLANC, et == "verrou" and 0.84 * 255 or 255) end
	finPochoir()
	tranches(V.carte.b, 20, x, y, CARTE_W, CARTE_H, BLANC, ((choisi or et == "prendre") and 0.55 or 0.20) * 255)

	local fi = fiche(o)
	espace(F.g10, string.upper(fi.type), x + CARTE_W / 2, y + 124, 12, r.t, 255, 1.5, TEXT_ALIGN_CENTER)
	local ls = lignes(F.f14, fi.nom, CARTE_W - 20)
	for k, l in ipairs(ls) do
		texte(F.f14, l, x + CARTE_W / 2, y + 140 + (k - 1) * 16, 16, BLANC, et == "verrou" and 0.72 * 255 or 255, TEXT_ALIGN_CENTER)
	end

	halo(x + CARTE_W / 2, y + CARTE_H - 1, 64, 12, r.c, 0.35 * 255, true)
	boite(x + CARTE_W / 2 - 22, y + CARTE_H - 2, 44, 2, 1, r.c)

	if et == "pris" then
		local k = 1
		if pop then k = KvnRec.SortieDos(math.Clamp((maintenant - pop) / 0.32, 0, 1), 2.2) end
		local d = 20 * k
		if d > 1 then image(mat("coche"), x + CARTE_W - 10 - 10 - d / 2, y + 20 - d / 2, d, d) end
	elseif et == "verrou" then
		image(mat("cadenas"), x + CARTE_W - 11 - 14, y + 11, 14, 14, BLANC, 0.55 * 255)
	else
		local w = largeur(F.g105, TX.aPrendre) + 16
		ombre(x + CARTE_W - 10 - w + 4, y + 13, w - 8, 14, 0.35 * 255, OR_LUEUR)
		boite(x + CARTE_W - 10 - w, y + 10, w, 20, 10, OR_)
		texte(F.g105, TX.aPrendre, x + CARTE_W - 10 - w / 2, y + 10, 20, ENCRE_T, 255, TEXT_ALIGN_CENTER)
	end
	if pal.objets[2] then
		local mot = pal.objets[2].genre == "cadre" and TX.plusCadre or TX.plusVape
		local w = largeur(F.g105, mot) + 16
		verre("pilule20", x + 10, y + 10, w, 0.10 * 255, 0.14 * 255)
		texte(F.g105, mot, x + 10 + w / 2, y + 10, 20, BLANC, 0.86 * 255, TEXT_ALIGN_CENTER)
	end


	local zx1, zx2 = math.max(x, PISTE.x), math.min(x + CARTE_W, PISTE.x + PISTE.w)
	if zx2 > zx1 then zone(id, zx1, y, zx2 - zx1, CARTE_H, true, function() O.Choisir(i, true) end) end
end

local function dessinerParcours(maintenant, dt)
	fondCourant = FOND
	local nv = NV()
	local p = lp()
	local niv = nv.Niveau(p)

	local pris, attente = 0, 0
	for i in ipairs(nv.Paliers) do
		local e = etat(i)
		if e == "pris" then pris = pris + 1 elseif e == "prendre" then attente = attente + 1 end
	end
	local y = Y_TETE_PARCOURS
	local w = espace(F.g12, string.upper(TX.parcours), 32, y, 34, BLANC, 0.5 * 255, 2)
	boite(32 + w + 12, y + 15.5, 3, 3, 1.5, BLANC, 0.3 * 255)
	local nx = 32 + w + 12 + 3 + 12
	texte(F.f14, tostring(pris), nx, y, 34, BLANC)
	texte(F.m14, TX.recuperes, nx + largeur(F.f14, tostring(pris)), y, 34, BLANC, 0.5 * 255)
	if attente >= 2 then
		local bw = 196
		boutonVerre("niv_tout", "btn38", 1314 - 30 - bw, y - 2, bw, not (O.enCours and maintenant - O.enCours.t0 < 3), function() O.ToutPrendre() end, function(cx, cy, a)
			local n = tostring(attente)
			local wt = largeur(F.f15, TX.toutRecuperer) + 8 + largeur(F.t13, n)
			texte(F.f15, TX.toutRecuperer, cx - wt / 2, cy - 10, 20, BLANC, 255 * a)
			texte(F.t13, n, cx + wt / 2 - largeur(F.t13, n), cy - 10, 20, OR_, 255 * a)
		end)
	end


	O.defil = Lerp(math.min(1, dt * 12), O.defil, O.defilCible)
	if math.abs(O.defil - O.defilCible) < 0.3 then O.defil = O.defilCible end
	local px, py = PISTE.x - O.defil, PISTE.y + 6
	render.SetScissorRect(X_(PISTE.x), Y_(PISTE.y - 4), X_(PISTE.x + PISTE.w), Y_(PISTE.y + PISTE.h + 12), true)


	local function cx(i) return px + xCarte(i) + CARTE_W / 2 end
	local xa, xb = cx(1) - PAS / 2, cx(nb()) + PAS / 2
	boite(xa, py + 18, xb - xa, 4, 2, NOIR, 0.32 * 255)
	local xj = cx(1) - PAS
	local nivF = niv + fracNiveau()
	for i, pal in ipairs(nv.Paliers) do
		if nivF < pal.niveau then
			local prec = i > 1 and nv.Paliers[i - 1].niveau or 0
			local x0 = i > 1 and cx(i - 1) or (cx(1) - PAS)
			xj = x0 + (cx(i) - x0) * (nivF - prec) / (pal.niveau - prec)
			break
		end
		xj = cx(i)
	end
	local remplir = ease((maintenant - O.ouverture - 0.1) / 0.8)
	local xjA = xa + (xj - xa) * remplir
	if xjA > xa then
		halo((xa + xjA) / 2, py + 20, xjA - xa + 30, 24, OR_, 0.30 * 255, true)
		degrade("deg_h", xa, py + 18, math.min(PAS / 2, xjA - xa), 4, OR_, 255, true)
		if xjA - xa > PAS / 2 then boite(xa + PAS / 2 - 1, py + 18, xjA - xa - PAS / 2 + 1, 4, 2, OR_) end
	end

	for i, pal in ipairs(nv.Paliers) do
		local x = px + xCarte(i)
		if x > PISTE.x - CARTE_W - 20 and x < PISTE.x + PISTE.w + 20 then
			insigne(etat(i) == "verrou" and "acier" or "or", pal.niveau, 40, x + CARTE_W / 2 - 20, py)
			dessinerCarte(i, pal, x, py + VOIE + G_VOIE, maintenant)
		end
	end

	local t = (maintenant % 2) / 2
	halo(xjA, py + 20, 14 + 22 * t, 14 + 22 * t, POULS, 0.5 * 255 * (1 - t), true)
	halo(xjA, py + 20, 34, 34, OR_, 0.8 * 255, true)
	boite(xjA - 5, py + 15, 10, 10, 5, POINT)
	render.SetScissorRect(0, 0, 0, 0, false)


	local fond = FOND
	degrade("deg_h", PISTE.x, PISTE.y - 4, 44, PISTE.h + 16, fond, 255)
	degrade("deg_h", PISTE.x + PISTE.w - 70, PISTE.y - 4, 70, PISTE.h + 16, fond, 255, true)
	local yf = PISTE.y + 6 + VOIE + G_VOIE + CARTE_H / 2 - 22
	local gauche, droite = O.defilCible > 1, O.defilCible < defilMax() - 1
	boutonVerre("niv_gauche", "rond44", 22, yf, 44, gauche, function() O.Molette(2) end, function(cxx, cyy, a)
		local mc = mat("chevron")
		if mc then
			surface.SetMaterial(mc)
			couleur(BLANC, 255 * (gauche and 1 or 0.35))
			surface.DrawTexturedRectRotated(X_(cxx), Y_(cyy), S(18), S(18), 180)
		end
	end)
	boutonVerre("niv_droite", "rond44", 1314 - 22 - 44, yf, 44, droite, function() O.Molette(-2) end, function(cxx, cyy, a)
		image(mat("chevron"), cxx - 9, cyy - 9, 18, 18, BLANC, 255 * (droite and 1 or 0.35))
	end)
end





function O.Fenetre(px, py, w, h, a)
	preparer()
	OX, OY, A = px, py, a
	fondCourant = FOND_HAUT
	local k = KvnRec.Echelle()
	local W, H = w / k, h / k
	ombre(40, 50, W - 80, H - 40, 0.55 * 255, NOIR, 3)
	boite(0, 0, W, H, 30, P.encreN)
	boite(3, 3, W - 6, H - 6, 27, FEN_BASE)
	pochoir(3, 3, W - 6, H - 6, 27, 16)
	degrade("deg_v", 3, 3, W - 6, H - 6, FEN_HAUT_C, 255)
	halo(250, 40, 900, 600, SARCELLE, 0.09 * 255)
	finPochoir()
	tranches(V.fen_haut.b, 27, 3, 3, W - 6, 90, BLANC, 0.12 * 255)
end



local ONGLETS = { { "recompenses", "Récompenses" }, { "niveaux", "Niveaux" } }
local largeursOnglets = { 0, 0 }
function O.DessinerOnglets(ox, oy, a, actif, attente, choisir)
	preparer()
	OX, OY, A = ox, oy, a
	fondCourant = FOND_HAUT
	for i, n in ipairs(ONGLETS) do
		local w = 18 + largeur(F.t17, n[2]) + 18
		if n[1] == "niveaux" and attente > 0 then w = w + 9 + math.max(20, largeur(F.t12, tostring(attente)) + 12) end
		largeursOnglets[i] = w
	end
	local total = 4 + largeursOnglets[1] + 2 + largeursOnglets[2] + 4
	boite(24, 22, total, 48, 16, NOIR, 0.24 * 255)
	degrade("deg_v", 30, 22, total - 12, 3, NOIR, 0.3 * 255)
	local x = 28
	for i, n in ipairs(ONGLETS) do
		local id = "onglet_" .. n[1]
		local an = anim(id)
		local est = actif == n[1]
		local w = largeursOnglets[i]
		if est then
			ombre(x + 4, 32, w - 8, 30, 0.25 * 255)
			verre("onglet", x, 26, w, 0.18 * 255, 0.32 * 255)
		elseif an.h > 0 then
			boite(x, 26, w, 40, 12, BLANC, 0.06 * 255 * an.h)
		end
		texte(F.t17, n[2], x + 18, 26, 40, BLANC, est and 255 or (0.55 + 0.3 * an.h) * 255)
		if n[1] == "niveaux" and attente > 0 then
			local t = tostring(attente)
			local bw = math.max(20, largeur(F.t12, t) + 12)
			local bx = x + 18 + largeur(F.t17, n[2]) + 9
			ombre(bx + 3, 39, bw - 6, 14, 0.45 * 255, CORAIL)
			boite(bx, 36, bw, 20, 10, CORAIL)
			texte(F.t12, t, bx + bw / 2, 36, 20, BLANC, 255, TEXT_ALIGN_CENTER)
		end
		zone(id, x, 26, w, 40, not est, function() choisir(n[1]) end)
		x = x + w + 2
	end
end



function O.DessinerDroite(ox, oy, a, wInt, fermer, nomTouche)
	preparer()
	OX, OY, A = ox, oy, a
	fondCourant = FOND_HAUT
	boutonVerre("fermer", "rond40", wInt - 64, 24, 40, true, fermer, function(cx, cy)
		image(mat("croix"), cx - 8, cy - 8, 16, 16)
	end)
	local wk = math.max(30, largeur(F.t13, nomTouche) + 14)
	local xk = wInt - 64 - 12 - wk
	verre("touche30", xk, 29, wk, 0.16 * 255, 0.35 * 255)
	texte(F.t13, nomTouche, xk + wk / 2, 29, 30, BLANC, 255, TEXT_ALIGN_CENTER)
	return xk
end





function O.BoutonEcran(genre, x, y, w, h, survol, appui)
	preparer()
	local k = KvnRec.Echelle()
	OX, OY, A = 0, 0, 1
	fondCourant = FOND
	local X, Yd, W, H = x / k, y / k, w / k, h / k
	if genre == "or" then
		Yd = Yd - 2 * survol * (1 - appui) + 1.5 * appui
		ombre(X + 6, Yd + H * 0.17, W - 12, H * 0.9, (0.28 + 0.12 * survol) * 255, OR_LUEUR)
		local m = mat("bouton_or")
		tranches(m, 16 * H / 60, X, Yd, W, H * 62 / 60, BLANC, 255, 16)
		if survol > 0 then
			render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE, BLENDFUNC_ADD)
			tranches(m, 16 * H / 60, X, Yd, W, H * 62 / 60, BLANC, 28 * survol, 16)
			render.OverrideBlend(false)
		end
	else
		local v = V.rond44
		local al = genre == "eteint" and 0.45 or 1
		Yd = Yd - 1.5 * survol * (1 - appui) + appui
		ombre(X + 4, Yd + 6, W - 8, H - 4, 0.22 * 255 * al)
		tranches(v.p, H / 2, X, Yd, W, H, BLANC, (0.13 + 0.06 * survol - 0.04 * appui) * 255 * al, 22)
		tranches(v.b, H / 2, X, Yd, W, H, BLANC, (0.30 + 0.12 * survol) * 255 * al, 22)
	end
	return Yd * k
end



function O.CreuxEcran(x, y, w, h, r, bord)
	preparer()
	local k = KvnRec.Echelle()
	OX, OY, A = 0, 0, 1
	fondCourant = FOND
	local X, Yd, W, H = x / k, y / k, w / k, h / k
	boite(X, Yd, W, H, r, NOIR, 0.26 * 255)
	degrade("deg_v", X + r * 0.6, Yd, W - r * 1.2, 3, NOIR, 0.30 * 255)
	if bord then tranches(V.action.b, 16 * H / 60, X, Yd, W, H, bord, (bord == BLANC and 0.22 or 0.9) * 255, 16) end
end
O.BLANC = BLANC



function O.DessinerEntete(ox, oy, a)
	if not O.Actif() then return end
	preparer()
	OX, OY, A = ox, oy, a
	fondCourant = FOND_HAUT
	local niv = NV().Niveau(lp())
	local frac = fracNiveau()
	insigne("or", niv, 52, 924, 18)
	texte(F.t17, "Niveau " .. niv, 988, 27, 20, BLANC)
	texte(F.f13, math.floor(frac * 100) .. " %", 988 + 184, 27, 20, BLANC, 0.55 * 255, TEXT_ALIGN_RIGHT)
	boite(988, 55, 184, 6, 3, NOIR, 0.35 * 255)
	if frac > 0 then
		halo(988 + 184 * frac / 2, 58, 184 * frac + 20, 20, OR_, 0.3 * 255, true)
		boite(988, 55, math.max(6, 184 * frac), 6, 3, OR_)
	end
end




function O.Dessiner(ox, oy, a, maintenant, dt)
	if not O.Actif() then return end
	preparer()


	if not O.ouvert and KvnRec.Menu.Ouvert() then O.Ouvrir() end
	OX, OY, A = ox, oy, a

	for rang, t in pairs(O.pops) do if maintenant - t > 1 then O.pops[rang] = nil end end

	if O.glisse then
		if input.IsMouseDown(MOUSE_LEFT) then
			local mx = input.GetCursorPos()
			O.lacetMain = O.glisse.lacet0 + (mx - O.glisse.x0) / KvnRec.Echelle() * 0.6
		else
			O.glisse = nil
			O.lacetMainT = maintenant
		end
	end
	dessinerScene(maintenant)
	dessinerParcours(maintenant, dt)
end


function O.Attraper(mx)

	O.lacetMain = O.lacetMain * (1 - ease((RealTime() - (O.lacetMainT or 0)) / 1.2))
	O.glisse = { x0 = mx, lacet0 = O.lacetMain }
end

