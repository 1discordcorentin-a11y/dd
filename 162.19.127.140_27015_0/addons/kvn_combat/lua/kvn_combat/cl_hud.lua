-- oink.industries
-- lua source: addons/kvn_combat/lua/kvn_combat/cl_hud.lua


























if SERVER then return end

KvnCombat = KvnCombat or {}
local K = KvnCombat
K.HudCombat = K.HudCombat or {}
local HB = K.HudCombat

local H
local E = "\194\160"



local function hex(s, a)
	return Color(tonumber(s:sub(1, 2), 16), tonumber(s:sub(3, 4), 16), tonumber(s:sub(5, 6), 16), a or 255)
end

local C = {
	encre = hex("06181E"), piste = hex("05141B"), pastille = hex("0F2A33"), craie = hex("F4F7F3"),
	craie85 = hex("F4F7F3", 217), craie90 = hex("F4F7F3", 230), lagon = hex("7FE8DC"), jaune = hex("FFD166"),
	vert = hex("9BE15D"), corail = hex("F06A5A"), corailClair = hex("FF8A73"), corailFonce = hex("D9503F"),
	bleu = hex("4EA8F0"), bleuClair = hex("8CC8FF"), bleuFonce = hex("2F86D6"),
	indice = hex("06181E", 184), voilePastille = hex("06181E", 204), noir = Color(0, 0, 0, 255),
}
HB.C = C


local function cerne(e, d, dy, fond)
	return { { 0, dy, fond or C.encre }, { -d, -d }, { d, -d }, { -d, d }, { d, d }, { 0, -e }, { 0, e }, { -e, 0 }, { e, 0 } }
end
local OMBRES = {
	nom = { { 0, -2 }, { -2, 0 }, { 2, 0 }, { 0, 3 } },
	chiffre = cerne(6, 4, 14),
	combat = cerne(6, 4, 13),
	koGagne = cerne(6, 4, 14, C.corail),
	koPerdu = cerne(6, 4, 14, C.bleu),
	deux = { { 0, 2 } },
	quatre = { { 0, 4 } },
}



local function outils()
	local P = KvnPolice and KvnPolice.Hud
	if P == H and H ~= nil then return H end
	H = nil
	if not istable(P) then return nil end
	for _, f in ipairs({ "Sprite", "Poser", "Boite", "Texte", "TexteEspace", "Largeur", "LargeurEspacee", "LigneDeBase",
		"Normale", "Police", "Visible", "Majuscules" }) do
		if not isfunction(P[f]) then return nil end
	end
	H = P
	return H
end
HB.Outils = outils


local function texteOmbre(texte, style, css, x, base, c, align, u, ombres, em)
	for i = #ombres, 1, -1 do
		local o = ombres[i]
		local co = o[3] or C.encre
		if em then
			H.TexteEspace(texte, style, css, x + o[1] * u, base + o[2] * u, co, em, u, align)
		else
			H.Texte(texte, style, css, x + o[1] * u, base + o[2] * u, co, align, u)
		end
	end
	if em then H.TexteEspace(texte, style, css, x, base, c, em, u, align) else H.Texte(texte, style, css, x, base, c, align, u) end
end


local function degrade3(x, y, w, h, r, c1, c2, c3, m)
	if w <= 0 or h <= 0 then return end
	x, y, w, h = math.floor(x + 0.5), math.floor(y + 0.5), math.floor(w + 0.5), math.floor(h + 0.5)
	r = math.max(0, math.min(r, w / 2, h / 2))
	draw.NoTexture()
	for yy = 0, h - 1 do
		local haut, bas, retrait = yy + 0.5, h - yy - 0.5, 0
		if haut < r then
			local d = r - haut
			retrait = r - math.sqrt(math.max(0, r * r - d * d))
		elseif bas < r then
			local d = r - bas
			retrait = r - math.sqrt(math.max(0, r * r - d * d))
		end
		local t = (yy + 0.5) / h
		local a, b, s
		if t < m then a, b, s = c1, c2, t / m else a, b, s = c2, c3, (t - m) / (1 - m) end
		surface.SetDrawColor(Lerp(s, a.r, b.r), Lerp(s, a.g, b.g), Lerp(s, a.b, b.b), 255)
		local rx = math.floor(retrait + 0.5)
		surface.DrawRect(x + rx, y + yy, w - rx * 2, 1)
	end
end

local function mmss(s, haut)
	s = tonumber(s) or 0
	s = math.max(0, haut and math.ceil(s - 0.001) or math.floor(s))
	return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

local function prenom(nom)
	nom = tostring(nom or "")
	return string.match(nom, "^%s*(%S+)") or nom
end


local function somme(n)
	local s = isfunction(K.Argent) and K.Argent(n) or (tostring(math.floor(tonumber(n) or 0)) .. " $")
	return (string.gsub(s, E, " "))
end





local TW, TH = 1024, 320
local CELLULE_MAX = 240
local titres = {}
local mTitre, vTitre, aTitre, sTitre = Matrix(), Vector(0, 0, 0), Angle(0, 0, 0), Vector(1, 1, 1)

local function place(nom)
	local t = titres[nom]
	if t then return t end
	local rt = GetRenderTargetEx("kvn_combat_hud_" .. nom, TW, TH, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_SEPARATE,
		bit.bor(4, 8, 256, 512), 0, IMAGE_FORMAT_BGRA8888)
	local mat = CreateMaterial("kvn_combat_hud_" .. nom .. "_mat", "UnlitGeneric", {
		["$basetexture"] = rt:GetName(), ["$translucent"] = "1", ["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
		["$ignorez"] = "1", ["$nolod"] = "1" })
	t = { rt = rt, mat = mat }
	titres[nom] = t
	return t
end


local function dessinerTitre(ox, oy, u, d)
	texteOmbre(d.texte, "titre", d.css, ox, oy + (-d.ligne / 2 + H.LigneDeBase("titre", d.css, d.ligne)) * u, d.couleur, 1, u, d.ombres)
end


local function titre(nom, texte, css, couleur, ombres)
	local t = place(nom)
	local k = H.k or 1
	local cle = texte .. "|" .. css .. "|" .. k .. "|" .. tostring(couleur) .. "|" .. tostring(ombres)
	if t.cle == cle then return t end
	t.cle = cle
	t.d = { texte = texte, css = css, couleur = couleur, ombres = ombres, ligne = css }
	if H.Apercu then return t end


	local largeur = H.Largeur(texte, "titre", 40) * css / 40 + 16
	local hauteur = H.Normale("titre", css) + 28
	local F = math.min(2, CELLULE_MAX / (H.Normale("titre", css) * k), (TW - 8) / (largeur * k), (TH - 8) / (hauteur * k))
	t.F = F
	t.pw, t.ph = math.ceil(largeur * k * F), math.ceil(hauteur * k * F)
	local clip = DisableClipping(true)
	render.PushRenderTarget(t.rt)
	render.OverrideAlphaWriteEnable(true, true)
	render.Clear(0, 0, 0, 0, true, true)
	cam.Start2D()
	render.OverrideBlend(true, BLEND_SRC_ALPHA, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)
	local ok, err = pcall(dessinerTitre, t.pw / 2, (hauteur / 2 - 6) * k * F, k * F, t.d)
	render.OverrideBlend(false)
	cam.End2D()
	render.OverrideAlphaWriteEnable(false, false)
	render.PopRenderTarget()
	DisableClipping(clip)
	if not ok then ErrorNoHalt("[Kaven Combat] HUD, titre : " .. tostring(err) .. "\n") end
	return t
end



local function poserTitre(t, cx, cy, deg, echelle, alpha)
	if alpha <= 0.004 then return end
	if H.Apercu then
		if FAUX and FAUX.pivot then FAUX.pivot(cx, cy, deg or 0, echelle or 1) end
		surface.SetAlphaMultiplier(alpha)
		dessinerTitre(cx, cy, H.k, t.d)
		surface.SetAlphaMultiplier(1)
		if FAUX and FAUX.pivot then FAUX.pivot() end
		return
	end
	if not t.F then return end
	local s = (echelle or 1) / t.F



	mTitre:Identity()
	vTitre:SetUnpacked(cx, cy, 0)
	mTitre:Translate(vTitre)
	aTitre:SetUnpacked(0, deg or 0, 0)
	mTitre:Rotate(aTitre)
	sTitre:SetUnpacked(s, s, 1)
	mTitre:Scale(sTitre)
	vTitre:SetUnpacked(-cx, -cy, 0)
	mTitre:Translate(vTitre)
	local clip = DisableClipping(true)
	cam.PushModelMatrix(mTitre, true)
	local a = math.floor(255 * alpha + 0.5)
	surface.SetMaterial(t.mat)
	surface.SetDrawColor(a, a, a, a)
	render.OverrideBlend(true, BLEND_ONE, BLEND_ONE_MINUS_SRC_ALPHA, BLENDFUNC_ADD)

	surface.DrawTexturedRectUV(cx - t.pw / 2, cy - t.ph / 2 + 6 * (H.k or 1) * t.F, t.pw, t.ph, 0, 0, t.pw / TW, t.ph / TH)
	render.OverrideBlend(false)
	cam.PopModelMatrix()
	DisableClipping(clip)
end



local M = { moment = nil }


local function reglage(nom, repli)
	local C2 = K.Config
	return istable(C2) and tonumber(C2[nom]) or repli
end

local ETAPES = { preparation = true, combat = true, fin = true }

local function ring()
	local r = K.RingEtat
	return istable(r) and r or nil
end


local function monCoin()
	local p = LocalPlayer()
	if not IsValid(p) then return nil end
	local c = p:GetNW2String("kvn_combat_coin", "")
	if c == "rouge" or c == "bleu" then return c end
	local r = ring()
	if r and ETAPES[r.etat] then
		local i = p:EntIndex()
		if istable(r.rouge) and r.rouge.ent == i then return "rouge" end
		if istable(r.bleu) and r.bleu.ent == i then return "bleu" end
	end
	return nil
end

local function etape()
	local p = LocalPlayer()
	local e = IsValid(p) and p:GetNW2String("kvn_combat_etat", "") or ""
	if ETAPES[e] then return e end
	local r = ring()
	return r and ETAPES[r.etat] and r.etat or nil
end


local function heureGong()
	local r = ring()
	local m = M.moment
	if m and m.genre == "gong" and tonumber(m.debut) then return tonumber(m.debut) end
	if r and tonumber(r.gong) then return tonumber(r.gong) end
	if m and m.genre == "preparation" and tonumber(m.debut) then return tonumber(m.debut) + (tonumber(m.duree) or reglage("DureePreparation", 5)) end
	return nil
end

local function heureFin()
	local r = ring()
	if r and tonumber(r.fin) then return tonumber(r.fin) end
	local d = K.Direct
	if istable(d) and tonumber(d.fin) then return tonumber(d.fin) end
	local g = heureGong()
	local C2 = K.Config or {}
	return g and (g + (tonumber(C2.DureeCombat) or 180)) or nil
end

local function pvMax()
	local C2 = K.Config or {}
	return math.max(1, tonumber(C2.PV) or 100)
end


local function pv(coin)
	local r = ring()
	local f = r and r[coin]
	local e = istable(f) and tonumber(f.ent) and Entity(math.floor(tonumber(f.ent))) or nil
	if IsValid(e) and e:IsPlayer() then return math.Clamp(e:Health(), 0, pvMax()) end
	local d = K.Direct
	if istable(d) and istable(d.pv) and tonumber(d.pv[coin]) then return math.Clamp(tonumber(d.pv[coin]), 0, pvMax()) end
	return pvMax()
end

local function nomCoin(coin)
	local r = ring()
	local f = r and r[coin]
	if istable(f) and f.nom then return f.nom end
	local e = K.Etat
	local c = istable(e) and istable(e.combat) and e.combat[coin]
	if istable(c) and c.nom then return c.nom end
	return "?"
end


local function finEnCours(maintenant)
	local m = M.moment
	if not m or (m.genre ~= "fin" and m.genre ~= "ko") then return nil end
	local debut, duree = tonumber(m.debut) or 0, tonumber(m.duree) or reglage("DureeFin", 8)
	if m.genre == "ko" then duree = reglage("DureeFin", 8) end
	if maintenant < debut - 1 or maintenant > debut + duree then return nil end
	return m, debut, duree
end




local function dessinerColonne(ox, oy, u, d)
	local base = oy + H.LigneDeBase("titre", 26) * u
	local gauche, droite = ox + 4 * u, ox + 419 * u
	if d.coin == "rouge" then
		texteOmbre(d.nom, "titre", 26, gauche, base, C.craie, 0, u, OMBRES.nom, 0.02)
		texteOmbre(d.pv, "titre", 26, droite, base, C.craie, 2, u, OMBRES.nom)
	else
		texteOmbre(d.pv, "titre", 26, gauche, base, C.craie, 0, u, OMBRES.nom)
		texteOmbre(d.nom, "titre", 26, droite, base, C.craie, 2, u, OMBRES.nom, 0.02)
	end
	local yb = oy + (H.Normale("titre", 26) + 8) * u
	H.Boite(ox, yb + 4 * u, 423 * u, 26 * u, 13 * u, C.encre)
	H.Boite(ox, yb, 423 * u, 26 * u, 13 * u, C.encre)
	H.Boite(ox + 3 * u, yb + 3 * u, 417 * u, 20 * u, 10 * u, C.piste)
	local w = 417 * d.frac
	if w >= 0.5 then
		local x = d.coin == "rouge" and (ox + 3 * u) or (ox + (3 + 417 - w) * u)
		if d.coin == "rouge" then
			degrade3(x, yb + 3 * u, w * u, 20 * u, math.min(10, w / 2) * u, C.corailClair, C.corail, C.corailFonce, 0.55)
		else
			degrade3(x, yb + 3 * u, w * u, 20 * u, math.min(10, w / 2) * u, C.bleuClair, C.bleu, C.bleuFonce, 0.55)
		end
	end
end

local function dessinerPastille(ox, oy, u, d)
	H.Boite(ox, oy + 6 * u, 118 * u, 96 * u, 26 * u, C.encre)
	H.Boite(ox, oy, 118 * u, 96 * u, 26 * u, C.encre)
	H.Boite(ox + 4 * u, oy + 4 * u, 110 * u, 88 * u, 22 * u, C.pastille)
	local haut = 4 + (88 - (40 + H.Normale("gras", 13))) / 2
	H.Texte(d.chrono, "titre", 40, ox + 59 * u, oy + (haut + H.LigneDeBase("titre", 40, 40)) * u, C.craie, 1, u)
	H.TexteEspace("RING", "gras", 13, ox + 59 * u, oy + (haut + 40 + H.LigneDeBase("gras", 13)) * u, C.lagon, 0.12, u, 1)
end

local INDICE = "Poings seulement · personne d'autre ne peut te toucher"
local function dessinerIndice(ox, oy, u, d)
	H.Boite(ox, oy, d.w * u, (12 + H.Normale("fort", 16)) * u, 12 * u, C.indice)
	H.Texte(INDICE, "fort", 16, ox + 14 * u, oy + (6 + H.LigneDeBase("fort", 16)) * u, C.craie85, 0, u)
end

local dR, dB, dP, dI = { coin = "rouge" }, { coin = "bleu" }, { s = -1 }, {}
local MG_COL, MG_PAST, MG_IND = { 6, 6, 6, 10 }, { 2, 2, 2, 8 }, { 2, 2, 2, 2 }
local COLONNES = { dR, dB }


local PV_TEXTES = {}
for i = 0, 1000 do PV_TEXTES[i] = tostring(i) end
local nomsMemo = {}
local function nomAffiche(nom)
	local r = nomsMemo[nom]
	if r then return r end
	r = H.Majuscules(prenom(nom))
	if H.Largeur(r, "titre", 26) > 300 and isfunction(H.Tronquer) then r = H.Tronquer(r, "titre", 26, 300) end
	nomsMemo[nom] = r
	return r
end

local function barre(maintenant, alpha, depuisGong)
	local k = H.k
	local max = pvMax()
	for _, d in ipairs(COLONNES) do
		local v = math.floor(pv(d.coin) + 0.5)
		d.nom, d.pvN, d.pv, d.frac = nomAffiche(nomCoin(d.coin)), v, PV_TEXTES[v] or "?", math.Clamp(v / max, 0, 1)
	end
	local fin = heureFin()
	local s = math.max(0, math.ceil((fin and (fin - maintenant) or 0) - 0.001))
	if s ~= dP.s then dP.s, dP.chrono = s, mmss(s, true) end
	local spR = H.Sprite("combat_barre_rouge", dR.pvN, dR.nom, 423, 64, MG_COL, dessinerColonne, dR)
	local spB = H.Sprite("combat_barre_bleu", dB.pvN, dB.nom, 423, 64, MG_COL, dessinerColonne, dB)
	local spP = H.Sprite("combat_chrono", dP.s, 0, 118, 96, MG_PAST, dessinerPastille, dP)
	local yc = 26 + (96 - (H.Normale("titre", 26) + 8 + 26)) / 2
	H.Poser(spR, 460 * k, yc * k, alpha)
	H.Poser(spB, 1037 * k, yc * k, alpha)
	H.Poser(spP, 901 * k, 26 * k, alpha)

	if depuisGong and depuisGong < 5 then
		local a = alpha * (depuisGong > 4.7 and (5 - depuisGong) / 0.3 or 1)
		if not dI.w then dI.w = H.Largeur(INDICE, "fort", 16) + 28 end
		local sp = H.Sprite("combat_indice", dI.w, 0, dI.w, 12 + H.Normale("fort", 16), MG_IND, dessinerIndice, dI)
		H.Poser(sp, (960 - dI.w / 2) * k, 140 * k, a)
	end
end



local function voile(a)
	if a <= 0.004 then return end
	surface.SetDrawColor(0, 0, 0, math.floor(255 * a + 0.5))
	draw.NoTexture()
	surface.DrawRect(0, 0, ScrW(), ScrH())
end

local function dessinerLigne(ox, oy, u, d)
	if d.em then
		texteOmbre(d.texte, d.style, d.css, ox + d.w / 2 * u, oy + H.LigneDeBase(d.style, d.css) * u, d.couleur, 1, u, d.ombres, d.em)
	else
		texteOmbre(d.texte, d.style, d.css, ox + d.w / 2 * u, oy + H.LigneDeBase(d.style, d.css) * u, d.couleur, 1, u, d.ombres)
	end
end


local lignes = {}
local MG_LIGNE = { 8, 8, 8, 8 }
local function ligne(nom, texte, style, css, couleur, ombres, em, y, alpha)
	local d = lignes[nom]
	if not d then d = {} lignes[nom] = d end
	if d.texte ~= texte or d.k ~= H.k then
		d.texte, d.style, d.css, d.couleur, d.ombres, d.em, d.k = texte, style, css, couleur, ombres, em, H.k
		d.w = em and H.LargeurEspacee(texte, style, css, em) or H.Largeur(texte, style, css)
		d.version = (d.version or 0) + 1
	end
	local sp = H.Sprite("combat_" .. nom, d.version, 0, d.w, H.Normale(style, css), MG_LIGNE, dessinerLigne, d)
	H.Poser(sp, (960 - d.w / 2) * H.k, y * H.k, alpha)
end

local function dessinerCommission(ox, oy, u, d)
	H.Boite(ox, oy, d.w * u, (16 + H.Normale("titre", 30)) * u, 14 * u, C.voilePastille)
	H.Texte(d.texte, "titre", 30, ox + 18 * u, oy + (8 + H.LigneDeBase("titre", 30)) * u, C.jaune, 0, u)
end
local dC = {}

local function preparation(maintenant)
	local gong = heureGong()
	local prepa = reglage("DureePreparation", 5)
	local reste = gong and (gong - maintenant) or prepa
	local m = M.moment
	local debut = (m and m.genre == "preparation" and tonumber(m.debut)) or (gong and gong - prepa) or maintenant
	local a = math.Clamp((maintenant - debut) / 0.15, 0, 1)
	voile(0.2 * a)
	local haut = 540 - (H.Normale("gras", 20) + 4 + 190 + 4 + H.Normale("fort", 22)) / 2
	ligne("jeux", "LES JEUX SONT FAITS", "gras", 20, C.lagon, OMBRES.deux, 0.14, haut, a)
	local n = math.ceil(reste - 0.001)
	if n >= 1 and n <= 3 then
		local t = titre("chiffre", tostring(n), 190, C.craie, OMBRES.chiffre)
		local depuis = 1 - (reste - (n - 1))
		local e = 1.15 - 0.15 * (H.Sortie and H.Sortie(math.Clamp(depuis / 0.18, 0, 1)) or 1)
		poserTitre(t, 960 * H.k, (haut + H.Normale("gras", 20) + 4 + 95) * H.k, 0, e, a * math.Clamp(depuis / 0.08, 0, 1))
	end
	local coin = (m and m.coin) or monCoin() or "rouge"
	local adv = m and m.adversaire or nomCoin(coin == "rouge" and "bleu" or "rouge")
	local sous = (coin == "rouge" and "Coin rouge" or "Coin bleu") .. " contre " .. tostring(adv or "?")
	ligne("sous", sous, "fort", 22, C.craie90, OMBRES.deux, nil, haut + H.Normale("gras", 20) + 4 + 190 + 4, a)
end

local function gong(maintenant, depuis)
	local a = depuis < 0.65 and 1 or math.Clamp((0.8 - depuis) / 0.15, 0, 1)
	voile(0.2 * a)
	local t = titre("gong", "Combat" .. E .. "!", 150, C.jaune, OMBRES.combat)
	local e = 1.25 - 0.25 * (H.Sortie and H.Sortie(math.Clamp(depuis / 0.15, 0, 1)) or 1)
	poserTitre(t, 960 * H.k, 540 * H.k, -4, e, a)
end

local METHODES = { points = "aux points", abandon = "par abandon" }

local function fin(maintenant, m, debut, duree)
	local coin = m.coin or monCoin()
	local v = m.vainqueur
	local gagne = v == coin
	local joue = v == "rouge" or v == "bleu"
	local depuis = maintenant - debut
	local a = math.Clamp(depuis / 0.2, 0, 1) * math.Clamp((debut + duree - maintenant) / 0.25, 0, 1)
	voile((gagne and 0.45 or 0.55) * a)

	local grand, couleur, ombres, sous, couleurSous
	if joue and m.methode == "ko" then
		grand, couleur, ombres = "K.O.", C.craie, gagne and OMBRES.koGagne or OMBRES.koPerdu
		sous, couleurSous = gagne and "Victoire" or "Défaite", gagne and C.vert or C.craie85
	elseif joue then
		grand = gagne and "Victoire" or "Défaite"
		couleur, ombres = gagne and C.vert or C.craie, gagne and OMBRES.koGagne or OMBRES.koPerdu
		sous, couleurSous = METHODES[m.methode], C.craie85
	elseif v == "nul" then
		grand, couleur, ombres = "Match" .. E .. "nul", C.craie, OMBRES.chiffre
	else
		grand, couleur, ombres = "Combat" .. E .. "annulé", C.craie, OMBRES.chiffre
		sous, couleurSous = "Mises rendues", C.craie85
	end
	local com = math.floor(tonumber(m.commission) or 0)
	local texteCom = com > 0 and ("+" .. somme(com) .. (joue and not gagne and " de commission quand même" or " de commission")) or nil

	local hSous = sous and H.Normale("titre", 44) or 0
	local hCom = texteCom and (16 + H.Normale("titre", 30)) or 0
	local total = 170 + (sous and 14 + hSous or 0) + (texteCom and 14 + hCom or 0)
	local haut = 540 - total / 2
	local t = titre("fin", grand, 170, couleur, ombres)
	local e = 1.2 - 0.2 * (H.Sortie and H.Sortie(math.Clamp(depuis / 0.2, 0, 1)) or 1)
	poserTitre(t, 960 * H.k, (haut + 85) * H.k, -4, e, a)
	local y = haut + 170 + 14
	if sous then
		ligne("fin_sous", sous, "titre", 44, couleurSous, OMBRES.quatre, nil, y, a)
		y = y + hSous + 14
	end
	if texteCom then
		if dC.texte ~= texteCom or dC.k ~= H.k then
			dC.texte, dC.k = texteCom, H.k
			dC.w = H.Largeur(texteCom, "titre", 30) + 36
		end
		local sp = H.Sprite("combat_commission", texteCom, 0, dC.w, hCom, MG_IND, dessinerCommission, dC)
		H.Poser(sp, (960 - dC.w / 2) * H.k, y * H.k, a)
	end
end



local function visible()
	if hook.Run("HUDShouldDraw", "KvnCombat") == false then return false end
	local ok, v = pcall(H.Visible)
	return ok and v == true
end


local function aDessiner(maintenant)
	local m, debut, duree = finEnCours(maintenant)
	if m then return "fin", m, debut, duree end
	if not monCoin() then
		local mm = M.moment

		if mm and mm.genre == "preparation" and maintenant < (tonumber(mm.debut) or 0) + (tonumber(mm.duree) or reglage("DureePreparation", 5)) + 1 then return "preparation" end
		return nil
	end
	local e = etape()
	if e == "preparation" then return "preparation" end
	if e == "combat" then return "combat" end
	return nil
end
HB.ADessiner = aDessiner

local actif = false
local retrait = false
local erreurs = 0

local function dessiner()
	local maintenant = CurTime()
	local quoi, m, debut, duree = aDessiner(maintenant)
	if not quoi then
		if not retrait then
			retrait = true
			timer.Simple(0, function() retrait = false HB.MajCrochet() end)
		end
		return
	end
	if not outils() or not visible() then return end
	if not H.Apercu then
		render.PushFilterMag(TEXFILTER.LINEAR)
		render.PushFilterMin(TEXFILTER.LINEAR)
	end
	local ok, err = pcall(function()
		if quoi == "fin" then
			fin(maintenant, m, debut, duree)
		elseif quoi == "preparation" then
			preparation(maintenant)
		else
			local g = heureGong()
			local depuis = g and (maintenant - g) or 10
			barre(maintenant, math.Clamp(depuis / 0.2, 0, 1), depuis)
			if depuis >= 0 and depuis < 0.8 then gong(maintenant, depuis) end
		end
	end)
	if not H.Apercu then
		render.PopFilterMin()
		render.PopFilterMag()
	end
	if not ok and erreurs < 5 then
		erreurs = erreurs + 1
		ErrorNoHalt("[Kaven Combat] HUD : " .. tostring(err) .. "\n")
	end
end
HB.Dessiner = dessiner


function HB.MajCrochet()
	local b = aDessiner(CurTime()) ~= nil
	if b == actif then return end
	actif = b
	if b then
		hook.Add("HUDPaint", "KvnCombat_HUD", dessiner)
	else
		hook.Remove("HUDPaint", "KvnCombat_HUD")
	end
end


hook.Add("KvnCombat_Moment", "KvnCombat_HUD", function(t)
	if not istable(t) then return end
	M.moment = t
	HB.MajCrochet()
end)

hook.Add("KvnCombat_Ring", "KvnCombat_HUD", function(t)
	if actif or not istable(t) or not ETAPES[t.etat] then return end
	HB.MajCrochet()
end)


if K.Moment then M.moment = K.Moment end
timer.Simple(0, function() if HB.MajCrochet then HB.MajCrochet() end end)

