-- oink.industries
-- lua source: addons/kvn_combat/lua/kvn_combat/cl_panneau.lua






















if SERVER then return end

KvnCombat = KvnCombat or {}
local K = KvnCombat
K.Panneaux = K.Panneaux or {}
local PN = K.Panneaux

local H
local E = "\194\160"
local DISTANCE = 900
local LW, LH = 1024, 461
local HI = 2048
local U_HI = 2048 / 1600



local function hex(s, a)
	return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16), a or 255)
end
local C = {
	cadre = hex("07111B"), fond = hex("0A1F26"), piste = hex("05141B"), craie = hex("F4F7F3"),
	craie80 = hex("F4F7F3", 204), craie75 = hex("F4F7F3", 191), craie70 = hex("F4F7F3", 179), craie60 = hex("F4F7F3", 153),
	craie55 = hex("F4F7F3", 140), craie40 = hex("F4F7F3", 102),
	corail = hex("F06A5A"), corailClair = hex("FF8A73"), bleu = hex("4EA8F0"), bleuClair = hex("8CC8FF"),
	vert = hex("9BE15D"), vertFond = hex("9BE15D", 41), jaune = hex("FFD166"),
}
PN.C = C

local function outils()
	local P = KvnPolice and KvnPolice.Hud
	if P == H and H ~= nil then return H end
	H = nil
	if not istable(P) then return nil end
	for _, f in ipairs({ "Boite", "Cercle", "Texte", "TexteEspace", "Largeur", "LargeurEspacee", "LigneDeBase", "Normale",
		"Police", "Majuscules" }) do
		if not isfunction(P[f]) then return nil end
	end
	H = P
	return H
end



local function prenom(nom)
	nom = tostring(nom or "")
	return string.match(nom, "^%s*(%S+)") or nom
end

local function somme(n)
	local s = isfunction(K.Argent) and K.Argent(n) or (tostring(math.floor(tonumber(n) or 0)) .. E .. "$")
	return s
end
local function sommeTitre(n) return (string.gsub(somme(n), E, " ")) end

local function cote(x)
	if isfunction(K.Cote) then return K.Cote(x) end
	x = tonumber(x)
	if not x then return "\226\128\147" end
	local c = math.floor(x * 100 + 1e-6)
	return string.format("%d,%02d", math.floor(c / 100), c % 100)
end

local function mmss(s)
	s = math.max(0, math.ceil((tonumber(s) or 0) - 0.001))
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

local function heureParlee(t)
	t = tonumber(t)
	if not t then return "" end
	return tonumber(os.date("%H", t)) .. E .. "h" .. E .. os.date("%M", t)
end

local function pluriel(n, mot) return n .. E .. mot .. (n > 1 and "s" or "") end


local function ajuster(texte, style, css, max, em)
	local w = em and H.LargeurEspacee(texte, style, 40, em) or H.Largeur(texte, style, 40)
	w = w * css / 40
	if w <= max then return css end
	return math.max(12, math.floor(css * max / w))
end

local function largeur(texte, style, css, em)
	return (em and H.LargeurEspacee(texte, style, 40, em) or H.Largeur(texte, style, 40)) * css / 40
end



local ETAPES = { paris = true, preparation = true, combat = true, fin = true }

local function ring()
	local r = K.RingEtat
	return istable(r) and r or {}
end

local function pvMax()
	local C2 = K.Config or {}
	return math.max(1, tonumber(C2.PV) or 100)
end

local function pv(coin)
	local r = ring()
	local f = r[coin]
	local e = istable(f) and tonumber(f.ent) and Entity(math.floor(tonumber(f.ent))) or nil
	if IsValid(e) and e:IsPlayer() then return math.Clamp(e:Health(), 0, pvMax()) end
	local d = K.Direct
	if istable(d) and istable(d.pv) and tonumber(d.pv[coin]) then return math.Clamp(tonumber(d.pv[coin]), 0, pvMax()) end
	return pvMax()
end


local calme = { orga = nil, prochain = nil }

local function orgaEnService()
	local e = isfunction(K.EquipeOrga) and K.EquipeOrga() or TEAM_ORGANISATEUR
	if not e then return nil end
	for _, p in ipairs(team.GetPlayers(e)) do
		if IsValid(p) then return p:Nick() end
	end
	return nil
end




local function cadre(ox, oy, u)
	H.Boite(ox, oy, 1600 * u, 720 * u, 40 * u, C.cadre)
	H.Boite(ox + 16 * u, oy + 16 * u, 1568 * u, 688 * u, 24 * u, C.fond)
end


local function T(texte, style, css, x, base, c, align, u, em)
	if em then
		H.TexteEspace(texte, style, css, x, base, c, em, u, align)
		return H.LargeurEspacee(texte, style, css, em) * u
	end
	return H.Texte(texte, style, css, x, base, c, align, u)
end


local function entete(ox, oy, u, centre)
	T("LE RING", "titre", 68, ox + 66 * u, oy + (16 + centre - 34 + H.LigneDeBase("titre", 68, 68)) * u, C.craie, 0, u)
end


local function barrePV(x, y, w, frac, couleur, droite, u)
	H.Boite(x, y, w * u, 60 * u, 30 * u, C.cadre)
	H.Boite(x + 8 * u, y + 8 * u, (w - 16) * u, 44 * u, 22 * u, C.piste)
	local l = (w - 16) * frac
	if l < 0.5 then return end
	local r = math.min(22, l / 2)
	local fx = droite and (x + (8 + w - 16 - l) * u) or (x + 8 * u)
	H.Boite(fx, y + 8 * u, l * u, 44 * u, r * u, couleur)
	if frac < 1 and l > r then

		surface.SetDrawColor(couleur.r, couleur.g, couleur.b, couleur.a)
		draw.NoTexture()
		if droite then
			surface.DrawRect(math.floor(fx + 0.5), math.floor(y + 8 * u + 0.5), math.ceil(r * u), math.ceil(44 * u))
		else
			surface.DrawRect(math.floor(fx + (l - r) * u + 0.5), math.floor(y + 8 * u + 0.5), math.ceil(r * u), math.ceil(44 * u))
		end
	end
end

local function dessinerParis(ox, oy, u, d)
	local x0, y0 = ox + 16 * u, oy + 16 * u

	entete(ox, oy, u, 74)
	local droite = 1518
	local base72 = y0 + (38 + H.LigneDeBase("titre", 72, 72)) * u
	local wChrono = largeur(d.chrono, "titre", 72)
	T(d.chrono, "titre", 72, x0 + droite * u, base72, C.craie, 2, u)
	local xLib = droite - wChrono - 24
	T("paris fermés dans", "fort", 40, x0 + xLib * u, y0 + (74 - H.Normale("fort", 40) / 2 + H.LigneDeBase("fort", 40)) * u, C.craie70, 2, u)
	local wLib = largeur("paris fermés dans", "fort", 40)
	local wTxt = largeur("PARIS OUVERTS", "gras", 38, 0.08)
	local wPill = 26 + 22 + 14 + wTxt + 26
	local xPill = xLib - wLib - 24 - wPill
	H.Boite(x0 + xPill * u, y0 + 41 * u, wPill * u, 66 * u, 33 * u, C.vertFond)
	H.Cercle(x0 + (xPill + 26 + 11) * u, y0 + 74 * u, 11 * u, C.vert)
	T("PARIS OUVERTS", "gras", 38, x0 + (xPill + 26 + 22 + 14) * u, y0 + (74 - H.Normale("gras", 38) / 2 + H.LigneDeBase("gras", 38)) * u, C.vert, 0, u, 0.08)

	local hCol = 116 + 6 + H.Normale("fort", 44)
	local col = (1468 - largeur("contre", "titre", 52)) / 2 - 16
	for _, coin in ipairs({ "rouge", "bleu" }) do
		local n = d.noms[coin]
		local css = ajuster(n, "titre", 116, col)
		local x = coin == "rouge" and (x0 + 50 * u) or (x0 + 1518 * u)
		local al = coin == "rouge" and 0 or 2

		T(n, "titre", css, x, y0 + (170 + H.LigneDeBase("titre", 116, 116)) * u, coin == "rouge" and C.corailClair or C.bleuClair, al, u)
		T(d.sous[coin], "fort", 44, x, y0 + (170 + 116 + 6 + H.LigneDeBase("fort", 44)) * u, C.craie75, al, u)
	end
	T("contre", "titre", 52, x0 + 784 * u, y0 + (170 + hCol / 2 - H.Normale("titre", 52) / 2 + H.LigneDeBase("titre", 52)) * u, C.craie40, 1, u)

	local base = y0 + (380 + H.LigneDeBase("titre", 96)) * u
	T(d.cotes.rouge, "titre", 96, x0 + 50 * u, base, C.craie, 0, u)
	T("cotes du moment", "fort", 40, x0 + 784 * u, base, C.craie60, 1, u)
	T(d.cotes.bleu, "titre", 96, x0 + 1518 * u, base, C.craie, 2, u)

	local wr = (1468 - 8) * d.part
	if wr >= 1 then H.Boite(x0 + 50 * u, y0 + 520 * u, wr * u, 28 * u, 14 * u, C.corail) end
	if 1460 - wr >= 1 then H.Boite(x0 + (50 + wr + 8) * u, y0 + 520 * u, (1460 - wr) * u, 28 * u, 14 * u, C.bleu) end

	local b2 = y0 + (580 + H.LigneDeBase("fort", 44)) * u
	local wc = T(d.cagnotte, "titre", 44, x0 + 50 * u, b2, C.jaune, 0, u)
	if d.parieurs then T(" · " .. d.parieurs, "fort", 44, x0 + 50 * u + wc, b2, C.craie, 0, u) end
	T("On parie sur le téléphone, appli Le Ring", "fort", 40, x0 + 1518 * u, b2, C.craie70, 2, u)
end

local function dessinerCombat(ox, oy, u, d)
	local x0, y0 = ox + 16 * u, oy + 16 * u
	entete(ox, oy, u, 72)

	local wEt = largeur(d.titre, "gras", 40, 0.08)
	local base = y0 + (72 - H.Normale("gras", 40) / 2 + H.LigneDeBase("gras", 40)) * u
	T(d.titre, "gras", 40, x0 + 1518 * u, base, d.couleurTitre, 2, u, 0.08)
	H.Cercle(x0 + (1518 - wEt - 14 - 12) * u, y0 + 72 * u, 12 * u, d.point)

	local wChrono = largeur(d.chrono, "titre", 130)
	local col = (1468 - 80 - wChrono) / 2
	local hNom = H.Normale("titre", 84)
	local hCol = hNom + 22 + 60
	local baseNom = y0 + (200 + H.LigneDeBase("titre", 84)) * u
	for _, coin in ipairs({ "rouge", "bleu" }) do
		local x = coin == "rouge" and 50 or (50 + col + 40 + wChrono + 40)
		local n = d.noms[coin]
		local cssNom = ajuster(n, "titre", 84, col - largeur(d.pv[coin], "titre", 84) - 24)
		local cn = coin == "rouge" and C.corailClair or C.bleuClair
		if coin == "rouge" then
			T(n, "titre", cssNom, x0 + x * u, baseNom, cn, 0, u)
			T(d.pv[coin], "titre", 84, x0 + (x + col) * u, baseNom, C.craie, 2, u)
		else
			T(d.pv[coin], "titre", 84, x0 + x * u, baseNom, C.craie, 0, u)
			T(n, "titre", cssNom, x0 + (x + col) * u, baseNom, cn, 2, u)
		end
		barrePV(x0 + x * u, y0 + (200 + hNom + 22) * u, col, d.frac[coin], coin == "rouge" and C.corail or C.bleu, coin == "bleu", u)
	end
	T(d.chrono, "titre", 130, x0 + (50 + col + 40) * u, y0 + (200 + hCol / 2 - 65 + H.LigneDeBase("titre", 130, 130)) * u, C.craie, 0, u)

	local b2 = y0 + (560 + H.LigneDeBase("fort", 44)) * u
	T(d.cotesFigees, "fort", 44, x0 + 50 * u, b2, C.craie75, 0, u)
	local wJeu = largeur(" en jeu", "fort", 44)
	T(" en jeu", "fort", 44, x0 + 1518 * u, b2, C.craie75, 2, u)
	T(d.cagnotte, "titre", 44, x0 + (1518 - wJeu) * u, b2, C.jaune, 2, u)
end


local mRot, vRot, aRot = Matrix(), Vector(0, 0, 0), Angle(0, 0, 0)
local function textePenche(texte, css, cx, cy, deg, c, u)
	local base = cy + (-css / 2 + H.LigneDeBase("titre", css, css)) * u
	if H.Apercu then
		if FAUX and FAUX.pivot then FAUX.pivot(cx, cy, deg, 1) end
		T(texte, "titre", css, cx, base, c, 1, u)
		if FAUX and FAUX.pivot then FAUX.pivot() end
		return
	end
	mRot:Identity()
	vRot:SetUnpacked(cx, cy, 0)
	mRot:Translate(vRot)
	aRot:SetUnpacked(0, deg, 0)
	mRot:Rotate(aRot)
	vRot:SetUnpacked(-cx, -cy, 0)
	mRot:Translate(vRot)
	cam.PushModelMatrix(mRot, true)
	T(texte, "titre", css, cx, base, c, 1, u)
	cam.PopModelMatrix()
end

local function dessinerFin(ox, oy, u, d)
	local x0, y0 = ox + 16 * u, oy + 16 * u
	entete(ox, oy, u, 72)
	local css = ajuster(d.titre, "titre", 150, 1400)
	textePenche(d.titre, css, x0 + 784 * u, y0 + 265 * u, -3, d.couleurTitre, u)
	T(d.ligne1, "gras", 64, x0 + 784 * u, y0 + (358 + H.LigneDeBase("gras", 64)) * u, C.craie, 1, u)
	if d.ligne2 then
		local css2 = ajuster(d.ligne2, "fort", 44, 1468)
		T(d.ligne2, "fort", css2, x0 + 784 * u, y0 + (358 + H.Normale("gras", 64) + 18 + H.LigneDeBase("fort", 44)) * u, C.craie70, 1, u)
	end
end

local function dessinerCalme(ox, oy, u, d)
	local x0, y0 = ox + 16 * u, oy + 16 * u
	local total = 170 + (d.ligne1 and 30 + H.Normale("fort", 56) or 0) + (d.ligne2 and 30 + H.Normale("fort", 44) or 0)
	local haut = 180 + (170 + 30 + H.Normale("fort", 56) + 30 + H.Normale("fort", 44) - total) / 2
	T("LE RING", "titre", 170, x0 + 784 * u, y0 + (haut + H.LigneDeBase("titre", 170, 170)) * u, C.craie, 1, u)
	local y = haut + 170 + 30
	if d.ligne1 then
		T(d.ligne1, "fort", 56, x0 + 784 * u, y0 + (y + H.LigneDeBase("fort", 56)) * u, C.craie80, 1, u)
		y = y + H.Normale("fort", 56) + 30
	end
	if d.ligne2 then
		local css = ajuster(d.ligne2, "fort", 44, 1468)
		T(d.ligne2, "fort", css, x0 + 784 * u, y0 + (y + H.LigneDeBase("fort", 44)) * u, C.craie55, 1, u)
	end
end

local DESSINS = { paris = dessinerParis, preparation = dessinerCombat, combat = dessinerCombat, fin = dessinerFin, calme = dessinerCalme }

local function dessinerToile(ox, oy, u, d)
	cadre(ox, oy, u)
	local f = DESSINS[d.etat]
	if f then f(ox, oy, u, d) end
end
function PN.DessinerToile(ox, oy, u, d)
	if outils() and istable(d) then dessinerToile(ox, oy, u, d) end
end



local METHODES = { ko = "par KO", points = "aux points", abandon = "par abandon" }


local function part(r)
	local t = istable(r.totaux) and r.totaux
	if t and tonumber(t.rouge) and tonumber(t.bleu) then
		local a, b = tonumber(t.rouge), tonumber(t.bleu)
		return a + b > 0 and a / (a + b) or 0.5
	end
	local co = istable(r.cotes) and r.cotes or {}
	local cr, cb = tonumber(co.rouge), tonumber(co.bleu)
	if not cr and not cb then return 0.5 end
	if not cr then return 0 end
	if not cb then return 1 end
	local C2 = K.Config or {}
	local q = 1 - (tonumber(C2.Commission) or 0.2)
	local ba = (cr - 1) / q
	return 1 / (1 + math.max(0, ba))
end

local function sousNom(coin, f)
	local p = istable(f) and istable(f.palmares) and f.palmares
	local base = coin == "rouge" and "coin rouge" or "coin bleu"
	if p and tonumber(p.v) and tonumber(p.d) then return base .. " · " .. math.floor(p.v) .. " V · " .. math.floor(p.d) .. " D" end
	return base
end


local d = { noms = {}, sous = {}, cotes = {}, pv = {}, frac = {} }
local function contenu(maintenant)
	local r = ring()
	local etat = ETAPES[r.etat] and r.etat or "calme"
	d.etat = etat
	if etat == "calme" then
		d.ligne1 = calme.prochain and ("Prochain combat possible à " .. heureParlee(calme.prochain)) or nil
		d.ligne2 = calme.orga and ("Organisateur ce soir" .. E .. ": " .. calme.orga) or nil
		return d, 0, 0, 0
	end
	for _, coin in ipairs({ "rouge", "bleu" }) do
		d.noms[coin] = H.Majuscules(prenom(istable(r[coin]) and r[coin].nom or "?"))
	end
	local co = istable(r.cotes) and r.cotes or {}
	local cagnotte = math.max(0, tonumber(r.cagnotte) or 0)
	d.cagnotte = sommeTitre(cagnotte)
	local nParieurs = tonumber(r.parieurs)
	if etat == "paris" then
		local s = math.ceil(((tonumber(r.fermeture) or maintenant) - maintenant) - 0.001)
		d.chrono = mmss(s)
		d.sous.rouge, d.sous.bleu = sousNom("rouge", r.rouge), sousNom("bleu", r.bleu)
		d.cotes.rouge, d.cotes.bleu = cote(co.rouge), cote(co.bleu)
		d.part = math.Clamp(part(r), 0, 1)
		d.parieurs = nParieurs and pluriel(math.floor(nParieurs), "parieur") or nil
		return d, s, 0, 0
	end
	if etat == "fin" then
		local res = istable(r.resultat) and r.resultat or {}
		local v = res.vainqueur
		local nom = (v == "rouge" or v == "bleu") and d.noms[v] or nil
		if nom then
			d.titre = nom .. " GAGNE"
			d.couleurTitre = v == "rouge" and C.corailClair or C.bleuClair
			local m = METHODES[res.methode] or ""
			d.ligne1 = m .. ((tonumber(res.duree) or 0) > 0 and (" en " .. mmss(res.duree)) or "")
			local t = {}
			if tonumber(res.rapport) then t[#t + 1] = "Rapport " .. cote(res.rapport) end
			t[#t + 1] = cagnotte > 0 and ("cagnotte de " .. somme(cagnotte)) or "aucun pari"
			if nParieurs and nParieurs > 0 then t[#t + 1] = pluriel(math.floor(nParieurs), "parieur") end
			d.ligne2 = table.concat(t, " · ")
			if #t > 0 then d.ligne2 = string.upper(string.sub(d.ligne2, 1, 1)) .. string.sub(d.ligne2, 2) end
		elseif v == "nul" then
			d.titre, d.couleurTitre = "MATCH NUL", C.craie
			d.ligne1 = "Égalité" .. ((tonumber(res.duree) or 0) > 0 and (" après " .. mmss(res.duree)) or "")
			d.ligne2 = cagnotte > 0 and "Tout le monde est remboursé." or nil
		else
			d.titre, d.couleurTitre = "COMBAT ANNULÉ", C.craie
			local raison = isstring(res.raison) and res.raison ~= "" and res.raison or nil
			d.ligne1 = raison or "Mises rendues"
			d.ligne2 = (raison and cagnotte > 0) and ("Mises rendues : " .. somme(cagnotte) .. ".") or nil
		end
		return d, 0, 0, 0
	end

	local prepa = etat == "preparation"
	local cible = prepa and (tonumber(r.gong) or maintenant) or (tonumber(r.fin) or (istable(K.Direct) and tonumber(K.Direct.fin)) or maintenant)
	local s = math.ceil((cible - maintenant) - 0.001)
	d.chrono = mmss(s)
	d.titre = prepa and "LES JEUX SONT FAITS" or "COMBAT EN COURS"
	d.couleurTitre = prepa and C.jaune or C.corailClair
	d.point = prepa and C.jaune or C.corail
	local pr, pb = math.floor(pv("rouge") + 0.5), math.floor(pv("bleu") + 0.5)
	d.pv.rouge, d.pv.bleu = tostring(pr), tostring(pb)
	d.frac.rouge, d.frac.bleu = pr / pvMax(), pb / pvMax()
	d.cotesFigees = "Cotes figées" .. E .. ": " .. cote(co.rouge) .. " · " .. cote(co.bleu)
	return d, s, pr, pb
end
function PN.Contenu(maintenant)
	if not outils() then return nil end
	return contenu(maintenant)
end



local rtHi, rtLo, matHi, matLo
local function textures()
	if rtLo then return true end
	rtHi = GetRenderTargetEx("kvn_police_hud_hi", HI, HI, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_BGRA8888)
	rtLo = GetRenderTargetEx("kvn_combat_panneau", 1024, 512, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_BGRA8888)
	if not rtHi or not rtLo then return false end
	matHi = CreateMaterial("kvn_combat_panneau_hi_mat", "UnlitGeneric", { ["$basetexture"] = rtHi:GetName(),
		["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$ignorez"] = "1", ["$nolod"] = "1" })
	matLo = CreateMaterial("kvn_combat_panneau_mat", "UnlitGeneric", { ["$basetexture"] = rtLo:GetName(),
		["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nolod"] = "1" })
	return true
end

local cuit = { version = -1, s = nil, pr = nil, pb = nil }
PN.Version = PN.Version or 0

local function cuire(donnees)
	local clip = DisableClipping(true)
	render.PushRenderTarget(rtHi)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0, true, true)
	cam.Start2D()
	render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	local ok, err = pcall(dessinerToile, 0, 0, U_HI, donnees)
	render.OverrideBlend(false)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()

	render.PushRenderTarget(rtLo)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0, true, true)
	cam.Start2D()
	render.OverrideBlend(true, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD, BLEND_ONE, BLEND_ZERO, BLENDFUNC_ADD)
	render.PushFilterMin(TEXFILTER.LINEAR)
	render.PushFilterMag(TEXFILTER.LINEAR)
	surface.SetMaterial(matHi)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRectUV(0, 0, LW, LH, 0, 0, 1600 * U_HI / HI, 720 * U_HI / HI)
	render.PopFilterMag()
	render.PopFilterMin()
	render.OverrideBlend(false)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()
	DisableClipping(clip)
	if not ok then ErrorNoHalt("[Kaven Combat] panneau : " .. tostring(err) .. "\n") end
end


local function signature(maintenant)
	local r = ring()
	local e = r.etat
	if e == "paris" then return math.ceil(((tonumber(r.fermeture) or maintenant) - maintenant) - 0.001), 0, 0 end
	if e == "preparation" or e == "combat" then
		local cible = e == "preparation" and tonumber(r.gong) or tonumber(r.fin) or (istable(K.Direct) and tonumber(K.Direct.fin))
		return math.ceil(((cible or maintenant) - maintenant) - 0.001), math.floor(pv("rouge") + 0.5), math.floor(pv("bleu") + 0.5)
	end
	return 0, 0, 0
end


local function avantRendu()
	if not outils() or not textures() then return end
	local maintenant = CurTime()
	local s, pr, pb = signature(maintenant)
	if cuit.version == PN.Version and cuit.s == s and cuit.pr == pr and cuit.pb == pb and cuit.k == H then return end
	cuit.version, cuit.s, cuit.pr, cuit.pb, cuit.k = PN.Version, s, pr, pb, H
	cuire((contenu(maintenant)))
end

local function poser(prof, ciel)
	if prof or ciel or not matLo or cuit.version < 0 then return end
	local R = isfunction(K.Ring) and K.Ring()
	local p = LocalPlayer()
	if not R or not istable(R.panneaux) or not IsValid(p) then return end
	local oeil = EyePos()

	local n = ETAPES[ring().etat] and #R.panneaux or 1
	for i = 1, n do
		local pan = R.panneaux[i]
		if istable(pan) and isvector(pan.pos) and oeil:DistToSqr(pan.pos) < DISTANCE * DISTANCE then
			local l, h = tonumber(pan.l) or 160, tonumber(pan.h) or 72
			cam.Start3D2D(pan.pos, pan.ang, l / 1600)
			surface.SetMaterial(matLo)
			surface.SetDrawColor(255, 255, 255, 255)
			render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
			surface.DrawTexturedRectUV(0, 0, 1600, 1600 * h / l, 0, 0, LW / 1024, LH / 512)
			render.OverrideBlend(false)
			cam.End3D2D()
		end
	end
end



local actif = false
local function poserCrochets(oui)
	if oui == actif then return end
	actif = oui
	if oui then
		cuit.version = -1
		hook.Add("PreRender", "KvnCombat_Panneaux", function() avantRendu() end)
		hook.Add("PostDrawTranslucentRenderables", "KvnCombat_Panneaux", function(prof, ciel) poser(prof, ciel) end)
	else
		hook.Remove("PreRender", "KvnCombat_Panneaux")
		hook.Remove("PostDrawTranslucentRenderables", "KvnCombat_Panneaux")
	end
end


function PN.Controler()
	local R = isfunction(K.Ring) and K.Ring()
	local p = LocalPlayer()
	local dedans = R ~= nil and istable(R.salle) and IsValid(p) and isfunction(K.DansBoite) and K.DansBoite(p:GetPos(), R.salle)
	if dedans then
		local orga = orgaEnService()
		local r = ring()
		local pr = tonumber(r.prochain)
		if pr and pr <= (isfunction(K.Maintenant) and K.Maintenant() or os.time()) then pr = nil end
		if orga ~= calme.orga or pr ~= calme.prochain then
			calme.orga, calme.prochain = orga, pr
			PN.Version = PN.Version + 1
		end
	end
	poserCrochets(dedans == true and outils() ~= nil)
end


hook.Add("KvnCombat_Ring", "KvnCombat_Panneaux", function()
	PN.Version = PN.Version + 1
end)
hook.Add("KvnCombat_Direct", "KvnCombat_Panneaux", function()
	if actif then PN.Version = PN.Version + 1 end
end)



timer.Create("KvnCombat_Panneaux", 1, 0, function()
	local carte = game.GetMap()
	if isstring(carte) and carte ~= "" and not (isfunction(K.Ring) and K.Ring()) then
		timer.Remove("KvnCombat_Panneaux")
		poserCrochets(false)
		return
	end
	local ok, err = pcall(PN.Controler)
	if not ok then ErrorNoHalt("[Kaven Combat] panneaux : " .. tostring(err) .. "\n") end
end)

