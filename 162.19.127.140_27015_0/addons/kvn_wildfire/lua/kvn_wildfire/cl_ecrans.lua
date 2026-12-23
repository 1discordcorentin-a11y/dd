-- oink.industries
-- lua source: addons/kvn_wildfire/lua/kvn_wildfire/cl_ecrans.lua







local W = KvnWildfire
local C = W.Config
local E = W.E or {}
W.E = E
W.Ecrans = W.Ecrans or {}



local function rgb(r, g, b, a) return Color(r, g, b, a or 255) end
local ENCRE = rgb(39, 27, 24, 246)
local GLYPHE = rgb(39, 27, 24)
local BANDE = rgb(28, 19, 17, 232)
local CONTOUR = rgb(20, 14, 12)
local OMBRE = rgb(21, 15, 13)
local PISTE = rgb(58, 44, 39)
local TOUCHE = rgb(58, 41, 36)
local BRAISE = rgb(255, 90, 31)
local BRAISE_S = rgb(201, 58, 22)
local OR = rgb(255, 209, 102)
local CREME = rgb(255, 243, 228)
local GRIS = rgb(196, 178, 166)
local CENDRE = rgb(228, 216, 206)
local SEP = rgb(228, 216, 206, 26)
local MARCHE = rgb(50, 37, 32)
local MARCHE_OR = rgb(78, 60, 30)

local LISERE = { braise = rgb(91, 56, 32), ["or"] = rgb(149, 121, 62), neutre = rgb(106, 96, 90), alerte = BRAISE, orfort = OR }
local PAST = {
	braise = { rgb(201, 58, 22), rgb(255, 90, 31), rgb(255, 154, 77) },
	["or"] = { rgb(214, 150, 40), rgb(255, 209, 102), rgb(255, 236, 176) },
	clair = { rgb(150, 136, 128), rgb(228, 216, 206), rgb(255, 250, 242) },
}

local PALIERS = { M = rgb(255, 209, 102), L = rgb(255, 138, 76), E = rgb(183, 140, 242), R = rgb(78, 168, 240), C = rgb(143, 169, 176) }
local NOMS_PALIER = { M = "Mythique", L = "Légendaire", E = "Épique", R = "Rare", C = "Commun" }

local DEGRADE = { rgb(255, 233, 168), rgb(255, 194, 74), rgb(255, 138, 42), rgb(255, 90, 31), rgb(217, 58, 20) }

local T1, T2 = Color(0, 0, 0), Color(0, 0, 0)
local function ca(c, a) T1.r, T1.g, T1.b, T1.a = c.r, c.g, c.b, (c.a or 255) * (a or 1) return T1 end
local function cb(c, a) T2.r, T2.g, T2.b, T2.a = c.r, c.g, c.b, (c.a or 255) * (a or 1) return T2 end



local S, SW, SH = 1, 1920, 1080
local POLICES = {
	bandeau = { "Kaven Titre", 96 }, bandeau_s = { "Kaven Texte Fort", 30 },
	gros = { "Kaven Titre", 34 }, carte = { "Kaven Titre", 34 }, carte_g = { "Kaven Titre", 40 }, tete = { "Kaven Titre", 21 },
	cap = { "Kaven Titre", 23 }, texte = { "Kaven Texte Fort", 19 }, texte_g = { "Kaven Texte Fort", 25 },
	regle = { "Kaven Texte Fort", 27 }, petit = { "Kaven Texte Fort", 17 }, mini = { "Kaven Texte Fort", 15 },
	touche = { "Kaven Titre", 17 }, touche_g = { "Kaven Titre", 24 }, nom = { "Kaven Titre", 24 },
	podium1 = { "Kaven Titre", 46 }, podium = { "Kaven Titre", 36 }, titre_regles = { "Kaven Titre", 44 },
	monde = { "Kaven Titre", 18 }, gain = { "Kaven Titre", 28 }, ville = { "Kaven Titre", 15 },
	eclat = { "Kaven Titre", 112 }, compte = { "Kaven Titre", 230 }, liste = { "Kaven Titre", 25 },
}
local HAUT = {}
local function polices()
	SW, SH = ScrW(), ScrH()
	S = SH / 1080
	for nom, p in pairs(POLICES) do
		local id = "kvn_wfe_" .. nom
		surface.CreateFont(id, { font = p[1], size = math.max(12, math.Round(p[2] * S)), weight = p[1] == "Kaven Titre" and 400 or 600, extended = true })
		surface.SetFont(id)
		local _, h = surface.GetTextSize("Ag")
		HAUT[id] = h
	end
end
polices()
hook.Add("OnScreenSizeChanged", "kvn_wildfire_ecrans", polices)

local function R(v) return math.Round(v * S) end
local function sortie(k) k = math.Clamp(k, 0, 1) return 1 - (1 - k) ^ 3 end
local function nombre(n)
	return (string.gsub(string.Comma(math.floor(n or 0)), ",", " "))
end
local function rangTexte(r) return r == 1 and "1er" or (r .. "e") end



local function boite(r, x, y, w, h, c, a)
	draw.RoundedBox(r, math.Round(x), math.Round(y), math.Round(w), math.Round(h), ca(c, a))
end


local function panneau(x, y, w, h, liser, a)
	a = a or 1
	local r, o = R(18), math.max(1, R(2))
	boite(r, x, y + R(6), w, h, OMBRE, a)
	boite(r, x, y, w, h, CONTOUR, a)
	boite(r - o, x + o, y + o, w - 2 * o, h - 2 * o, LISERE[liser or "braise"], a)
	boite(r - 2 * o, x + 2 * o, y + 2 * o, w - 4 * o, h - 4 * o, ENCRE, a)
end

local function texte(t, f, x, y, c, a, ax, ay)
	draw.SimpleText(t, f, math.Round(x), math.Round(y), ca(c, a), ax or TEXT_ALIGN_LEFT, ay or TEXT_ALIGN_TOP)
end


local function largeur(f, ...)
	surface.SetFont(f)
	local w = 0
	for i = 1, select("#", ...), 2 do w = w + (surface.GetTextSize((select(i, ...)))) end
	return w
end


local function morceaux(f, x, y, a, ...)
	surface.SetFont(f)
	for i = 1, select("#", ...), 2 do
		local t, c = select(i, ...)
		surface.SetTextColor(c.r, c.g, c.b, (c.a or 255) * a)
		surface.SetTextPos(math.Round(x), math.Round(y))
		surface.DrawText(t)
		x = x + (surface.GetTextSize(t))
	end
	return x
end

local function image(nom, x, y, w, h, c, a, rot)
	local m = W.Mat and W.Mat(nom)
	if not m then return false end
	surface.SetMaterial(m)
	if c then surface.SetDrawColor(c.r, c.g, c.b, 255 * (a or 1)) else surface.SetDrawColor(255, 255, 255, 255 * (a or 1)) end
	if rot then surface.DrawTexturedRectRotated(x + w / 2, y + h / 2, w, h, rot) else surface.DrawTexturedRect(x, y, w, h) end
	return true
end


local function pastille(cx, cy, d, var, ico, a)
	local p = PAST[var or "braise"]
	d = math.Round(d)
	local o = math.max(2, math.Round(d * 0.07))
	boite(d / 2, cx - d / 2, cy - d / 2, d, d, CONTOUR, a)
	local i = d - 2 * o
	boite(i / 2, cx - i / 2, cy - i / 2, i, i, p[1], a)
	local j = math.Round(i * 0.88)
	boite(j / 2, cx - j / 2, cy - i / 2 + 1, j, j, p[2], a)
	local hw, hh = i * 0.56, i * 0.3
	boite(hh / 2, cx - hw / 2, cy - i / 2 + i * 0.1, hw, hh, cb(p[3], 0.55), a)
	if ico then
		local g = d * 0.62
		image("ico_" .. ico, cx - g / 2, cy - g / 2, g, g, GLYPHE, a)
	end
end


local function touche(x, y, t, enOr, a, grand)
	local h = R(grand and 46 or 34)
	local f = grand and "kvn_wfe_touche_g" or "kvn_wfe_touche"
	surface.SetFont(f)
	local w = math.max(h, (surface.GetTextSize(t)) + R(20))
	local r, o = R(9), math.max(1, R(2))
	boite(r, x, y + R(3), w, h, OMBRE, a)
	boite(r, x, y, w, h, CONTOUR, a)
	boite(r - o, x + o, y + o, w - 2 * o, h - 2 * o, enOr and OR or TOUCHE, a)
	texte(t, f, x + w / 2, y + h / 2, enOr and GLYPHE or CREME, a, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return w, h
end
local function largeurTouche(t, grand)
	surface.SetFont(grand and "kvn_wfe_touche_g" or "kvn_wfe_touche")
	return math.max(R(grand and 46 or 34), (surface.GetTextSize(t)) + R(20))
end

local function jauge(x, y, w, h, k, c, a)
	boite(h / 2, x, y, w, h, PISTE, a)
	k = math.Clamp(k or 0, 0, 1)
	if k > 0 then boite(h / 2, x, y, math.max(h, w * k), h, c, a) end
end

local function separateur(x, y, w, a)
	boite(0, x, y, w, math.max(1, R(2)), SEP, a)
end





local SIL = W.Silhouettes or {}
W.Silhouettes = SIL
local function silhouetteMat(cls)
	if not cls or cls == "" then return nil end
	local m = SIL[cls]
	if m == nil then
		m = false
		local src = Material("entities/" .. cls .. ".png", "smooth")
		local t = src and not src:IsError() and src:GetTexture("$basetexture")
		if t and not t:IsError() then
			m = CreateMaterial("kvn_wf_sil_" .. cls, "UnlitGeneric", {
				["$basetexture"] = "color/white", ["$alphatest"] = "1", ["$alphatestreference"] = "0.4",
				["$vertexcolor"] = "1", ["$vertexalpha"] = "1",
			})
			m:SetTexture("$basetexture", t)
		end
		SIL[cls] = m
	end
	return m or nil
end


local function silhouette(cls, x, y, w, h, c, a)
	local m = silhouetteMat(cls)
	if not m then return false end
	render.SetStencilWriteMask(0xFF)
	render.SetStencilTestMask(0xFF)
	render.SetStencilReferenceValue(0)
	render.SetStencilPassOperation(STENCIL_KEEP)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.OverrideColorWriteEnable(true, false)
	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRectUV(x, y, w, h, 0, 0.25, 1, 0.75)
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	surface.SetDrawColor(c.r, c.g, c.b, 255 * (a or 1))
	surface.DrawRect(x, y, w, h)
	render.SetStencilEnable(false)
	return true
end



local BANDEAUX = {
	approche = { "WILDFIRE · 18:00", "80 € à gagner · Le feu arrive sur la ville", "or", "trophee" },
	preparation = { "PRÉPARATION · 15 MIN", "Équipe-toi. Personne ne peut tuer avant 18 h.", "braise", "chrono" },
	feu = { "LE FEU EST LÀ", "Reste dans le cercle. Les 20 meilleurs vont en finale.", "braise", "cercle_feu" },
	dix = { "10 MIN AVANT LA FINALE", "Les 20 meilleurs partent en finale.", "braise", "chrono" },
	finale = { "LA FINALE", "Mêmes armes pour tous. Une seule vie.", "braise", "arme" },
	stop = { "WILDFIRE ARRÊTÉ", "Tout revient comme avant.", "clair", "valide" },
}

W.Ecrans.annonce = function(id, d)
	local t = CurTime()

	if id == "finale" then E.eclat = { titre = "COMBAT !", sous = "Une seule vie. Les 3 derniers gagnent 50 €, 20 € et 10 €.", t = t, duree = 3 }
	elseif BANDEAUX[id] then E.bandeau = { id = id, t = t }
	elseif id == "qualifie" then E.qualif = { ok = true, rang = d and d.rang or 0, t = t } E.transit = { ok = true, t = t }
	elseif id == "pas_qualifie" then E.qualif = { ok = false, t = t } E.transit = { ok = false, t = t }
	elseif id == "largage" then E.largage = { ou = d and d.ou, t = t }
	elseif id == "elimine" then E.elimine = { nom = d and d.nom or "", reste = d and d.reste or 0, t = t }
	end
end



local function panneauEvent(p, me, now)
	if p ~= W.APPROCHE and p ~= W.PREPARATION and p ~= W.FEU and p ~= W.QUALIF then E.panT = nil return end
	E.panT = E.panT or now
	local a = sortie((now - E.panT) / 0.18)
	local x, y, w, h = R(40), math.Round(136 * S + (1 - a) * 12 * S), R(307), R(235)
	panneau(x, y, w, h, "braise", a)
	local g, d = x + R(20), R(34)


	local titre, temps, ico = "LE FEU", W.MMSS(W.Reste()), "feu"
	if p == W.APPROCHE then titre, temps = "WILDFIRE", "18 h"
	elseif p == W.PREPARATION then titre, ico = "PRÉPARATION", "chrono"
	elseif p == W.QUALIF then titre, ico = "QUALIFICATION", "classement" end
	pastille(g + d / 2, y + R(33), d, "braise", ico, a)
	morceaux("kvn_wfe_tete", g + d + R(10), y + R(33) - HAUT.kvn_wfe_tete / 2, a, titre, BRAISE, " · ", GRIS, temps, CREME)


	local grand, petit, petitC = "", "", GRIS
	if p == W.APPROCHE then
		local s = math.max(0, W.FeuA() - CurTime())
		grand = s >= 3600 and string.format("dans %d h %02d", math.floor(s / 3600), math.floor(s % 3600 / 60)) or ("dans " .. W.MMSS(s))
		petit, petitC = "80 € à gagner", OR
	elseif p == W.PREPARATION then
		grand, petit = "Équipe-toi", "Personne ne peut tuer avant 18 h"
	elseif W.Hors(me) then
		grand, petit = "Hors classement", "Tu ne comptes pas au classement"
	else
		local r, k = W.Rang(me), W.Kills(me)
		if E.kills ~= k then E.kills, E.popT = k, now end
		grand = (r > 0 and (rangTexte(r) .. " · ") or "") .. k .. (k > 1 and " kills" or " kill")
		petit = p == W.QUALIF and "Les 20 meilleurs partent en finale" or "Top 20 → finale"
	end
	local pop = E.popT and now - E.popT < 0.35 and p == W.FEU
	texte(grand, "kvn_wfe_gros", g, y + R(58), pop and OR or CREME, a)
	texte(petit, "kvn_wfe_texte", g, y + R(100), petitC, a)
	separateur(g, y + R(136), w - R(40), a)


	local j, o = GetGlobal2Int("kvn_wf_jauge", 0), GetGlobal2Int("kvn_wf_objectif", 0)
	if p >= W.FEU and o > 0 then
		morceaux("kvn_wfe_ville", g, y + R(152), a, "LA VILLE", CREME, " · " .. nombre(j) .. " / " .. nombre(o) .. " kills", CREME)
		jauge(g, y + R(178), w - R(40), R(12), j / o, OR, a)
		image("ico_cle", g - R(2), y + R(198), R(22), R(22), OR, a)
		texte(j >= o and "Jauge pleine : une clé pour les joueurs actifs !" or "→ une clé WILDFIRE pour tous", "kvn_wfe_mini", g + R(24), y + R(200), OR, a)
	else
		texte("18 h : le feu · 18 h 40 : la finale", "kvn_wfe_petit", g, y + R(154), CREME, a)
		texte("!wildfire : comment ça marche", "kvn_wfe_petit", g, y + R(184), GRIS, a)
	end
end



local function fil(p, now)
	if p < W.FEU or p > W.RESULTATS then return end
	local droite = SW - R(40)
	local y, h, ecart, n = R(136), R(38), R(7), 0
	local f, fh = "kvn_wfe_petit", HAUT.kvn_wfe_petit
	local sw, sh = R(58), R(22)
	for i, l in ipairs(W.Fil) do
		local age = now - l.t
		if age < 5.2 and n < 4 then
			n = n + 1
			local a = 1 - math.Clamp((age - 5) / 0.2, 0, 1)
			local entre = sortie(age / 0.16)
			local pad, esp = R(14), R(8)

			local sil = false
			local skinC = PALIERS[l.palier] or CREME

			surface.SetFont(f)
			local w = pad * 2
			if l.tueur ~= "" then w = w + (surface.GetTextSize(l.tueur)) + esp else w = w + (surface.GetTextSize("Le feu")) + esp end
			if l.tueur ~= "" then
				if sil then w = w + sw + esp else w = w + (surface.GetTextSize(l.arme)) + esp end
				if l.skin ~= "" then w = w + (surface.GetTextSize(l.skin)) + esp end
			end
			w = w + R(18) + esp + (surface.GetTextSize(l.victime))
			local x = droite - w + (1 - entre) * R(60)
			local fa = a * entre
			boite(R(11), x, y, w, h, ENCRE, fa * (n == 1 and 0.96 or 0.84))
			local cx, ty = x + pad, y + h / 2 - fh / 2
			if l.tueur ~= "" then
				cx = morceaux(f, cx, ty, fa, l.tueur, CREME) + esp
				if sil then
					silhouette(l.classe, cx, y + h / 2 - sh / 2, sw, sh, CREME, fa)
					cx = cx + sw + esp
				else
					cx = morceaux(f, cx, ty, fa, l.arme, OR) + esp
				end
				if l.skin ~= "" then cx = morceaux(f, cx, ty, fa, l.skin, skinC) + esp end
			else
				cx = morceaux(f, cx, ty, fa, "Le feu", BRAISE) + esp
			end
			image("ico_crane", cx, y + h / 2 - R(9), R(18), R(18), GRIS, fa)
			morceaux(f, cx + R(18) + esp, ty, fa, l.victime, CREME)
			y = y + h + ecart
		end
	end
end




local function capsule(cle, now, liser, var, ico, rot, ligne, ligneC, k, kC, ...)
	if E.capK ~= cle then E.capK, E.capT = cle, now end
	local a = sortie((now - E.capT) / 0.18)

	local grand = cle == "protege"
	local ft, fl = grand and "kvn_wfe_carte" or "kvn_wfe_cap", grand and "kvn_wfe_texte_g" or "kvn_wfe_petit"
	local tw = largeur(ft, ...)
	local lw = ligne and largeur(fl, ligne, CREME) or 0
	if k then lw = math.max(lw, R(grand and 460 or 300)) end
	local d = R(grand and 68 or (ligne and 48 or 40))
	local hT, hL = HAUT[ft], HAUT[fl]
	local jh = R(grand and 12 or 8)
	local h = R(grand and 16 or 12) + hT + (ligne and (R(2) + hL) or 0) + (k and (jh + R(6)) or 0) + R(grand and 16 or 12)
	h = math.max(h, d + R(24))
	local w = R(14) + d + R(14) + math.max(tw, lw) + R(22)
	local x, y = math.Round(SW / 2 - w / 2), R(24)
	local Z = KAVEN and KAVEN.Zones
	if Z and Z.Sous and Z.Poser then
		y = Z.Sous("wildfire", x, y, w, h, 11, R(8))
		Z.Poser("wildfire", x, y, w, h, 11)
	end
	y = math.Round(y - (1 - a) * R(12))
	panneau(x, y, w, h, liser, a)
	local px, py = x + R(14) + d / 2, y + h / 2
	if var == "image" then
		image(ico, px - d / 2, py - d / 2, d, d, nil, a, rot)
	else
		pastille(px, py, d, var, ico, a)
	end
	local tx = x + R(14) + d + R(14)
	local blocH = hT + (ligne and (R(2) + hL) or 0) + (k and (jh + R(6)) or 0)
	local ty = y + h / 2 - blocH / 2
	morceaux(ft, tx, ty, a, ...)
	if ligne then texte(ligne, fl, tx, ty + hT + R(2), ligneC or CREME, a) end
	if k then jauge(tx, ty + blocH - jh, math.max(tw, lw), jh, k, kC or CENDRE, a) end
end

local function capsules(p, me, now)

	if W.Combat() and me:Alive() and W.Joue(me) then
		local c = W.Cercle()
		local dp = c and W.Profondeur(me:GetPos())
		if dp and dp > -1500 then
			local vers = Vector(c.x, c.y, me:GetPos().z) - me:GetPos()
			local rot = vers:Angle().y - EyeAngles().y
			local m = math.floor(math.abs(dp) * 0.01905)
			if dp > 0 then
				capsule("alerte", now, "alerte", "image", "fleche_feu", rot, nil, nil, nil, nil, "Le feu ! ", BRAISE, "Rentre dans le cercle · " .. m .. " m", CREME)
			else
				capsule("approche", now, "braise", "image", "fleche_feu", rot, nil, nil, nil, nil, "Le feu approche", BRAISE, " · " .. m .. " m", CREME)
			end
			return
		end
	end

	if W.Protege(me) and me:Alive() then
		local s = me:GetNW2Float("kvn_wf_protege", 0) - CurTime()
		local bat = s < 3 and (s % 1) > 0.8
		capsule("protege", now, "neutre", "clair", "bouclier", nil, "Personne ne peut te toucher. Tu ne peux pas tirer.", GRIS, s / C.Protection, CENDRE,
			"PROTÉGÉ", CREME, " · " .. math.ceil(s) .. " s", bat and OR or CREME)
		return
	end

	local lg = E.largage
	if lg and now - lg.t < 6 and p == W.FEU then
		capsule("largage", now, "braise", "braise", "largage", nil, lg.ou and ("Il tombe " .. lg.ou) or "Il tombe dans le cercle", GRIS, nil, nil,
			"LARGAGE PHÉNIX", BRAISE, " · des armes pour le premier", CREME)
		return
	end

	if p == W.FINALE then
		local el = E.elimine
		local ligne, ligneC
		if el and now - el.t < 3 then ligne, ligneC = el.nom .. " éliminé", BRAISE
		elseif W.Finaliste(me) and not W.Elimine(me) then ligne, ligneC = "Une seule vie · les 3 derniers debout gagnent", GRIS
		else ligne, ligneC = "Les 3 derniers debout : 50 € · 20 € · 10 €", OR end
		capsule("finale", now, "braise", "braise", "arme", nil, ligne, ligneC, nil, nil,
			"FINALE", BRAISE, " · " .. GetGlobal2Int("kvn_wf_vivants", 0) .. " en vie", CREME)
		return
	end

	local roi = GetGlobal2Entity("kvn_wf_roi")
	if p == W.FEU and IsValid(roi) and roi:IsPlayer() then
		local k = W.Kills(roi)
		if roi == me then
			capsule("roi_moi", now, "or", "image", "couronne", nil, "Ta tête vaut " .. W.Argent(C.PrimeRoi) .. ". Tiens bon !", GRIS, nil, nil,
				"TU ES LE ROI DU FEU", OR, " · " .. k .. " kills", CREME)
		else
			capsule("roi", now, "braise", "image", "couronne", nil, "Tue-le pour prendre sa couronne.", GRIS, nil, nil,
				"ROI DU FEU", BRAISE, " · " .. roi:Nick() .. " · " .. k .. " kills · ", CREME, "prime " .. W.Argent(C.PrimeRoi), OR)
		end
		return
	end
	E.capK = nil
end



local function titreFeu(t, f, x, y, a)
	surface.SetFont(f)
	local w, h = surface.GetTextSize(t)
	x, y = math.Round(x), math.Round(y)
	local o = math.max(2, R(6))

	surface.SetTextColor(CONTOUR.r, CONTOUR.g, CONTOUR.b, 255 * a)
	surface.SetTextPos(x, y + o * 1.7)
	surface.DrawText(t)
	for i = 0, 11 do
		local an = i * math.pi / 6
		surface.SetTextPos(x + math.cos(an) * o, y + math.sin(an) * o)
		surface.DrawText(t)
	end

	local N, haut, bas = 12, y + h * 0.16, y + h * 0.84
	for i = 0, N - 1 do
		local y1 = i == 0 and y or haut + (bas - haut) * i / N
		local y2 = i == N - 1 and y + h or haut + (bas - haut) * (i + 1) / N
		local k = (i + 0.5) / N * (#DEGRADE - 1)
		local j = math.floor(k)
		local f2 = k - j
		local c1, c2 = DEGRADE[j + 1], DEGRADE[math.min(#DEGRADE, j + 2)]
		render.SetScissorRect(x - o * 2, math.floor(y1), x + w + o * 2, math.ceil(y2), true)
		surface.SetTextColor(Lerp(f2, c1.r, c2.r), Lerp(f2, c1.g, c2.g), Lerp(f2, c1.b, c2.b), 255 * a)
		surface.SetTextPos(x, y)
		surface.DrawText(t)
	end
	render.SetScissorRect(0, 0, 0, 0, false)
	return w, h
end

local DUREE_BANDEAU = 4.2
local function bandeau(now)
	local b = E.bandeau
	if not b then return end
	local age = now - b.t
	if age > DUREE_BANDEAU + 0.25 then E.bandeau = nil return end
	local def = BANDEAUX[b.id]
	local ouv = sortie(age / 0.26)
	local a = age > DUREE_BANDEAU and (1 - math.Clamp((age - DUREE_BANDEAU) / 0.22, 0, 1)) or 1
	local y, h = R(220), R(200)
	local w = SW * ouv
	local x = SW / 2 - w / 2
	local Z = KAVEN and KAVEN.Zones
	if Z and Z.Poser then Z.Poser("wildfire_bandeau", 0, y - R(100), SW, h + R(100), 11) end

	local fm = W.Mat and W.Mat("flammes_bord_bas")
	if fm then
		local fh = R(100)
		local fw = fh * 8
		render.SetScissorRect(math.floor(x), y - fh, math.ceil(x + w), y + R(4), true)
		surface.SetMaterial(fm)
		surface.SetDrawColor(255, 255, 255, 255 * a)
		local ox = (now * 40 * S) % fw
		for fx = -ox, SW, fw do surface.DrawTexturedRect(fx, y - fh + R(6), fw, fh) end
		render.SetScissorRect(0, 0, 0, 0, false)
	end
	boite(0, x, y, w, h, BANDE, a)
	boite(0, x, y, w, R(3), BRAISE, a)
	boite(0, x, y + h - R(3), w, R(3), BRAISE_S, a)
	if ouv < 0.55 then return end

	local ta = math.Clamp((age - 0.12) / 0.2, 0, 1) * a
	local chute = (1 - sortie((age - 0.12) / 0.2)) * -R(26)
	local md, ecart = R(156), R(30)
	surface.SetFont("kvn_wfe_bandeau")
	local tw = surface.GetTextSize(def[1])
	local pd = R(40)
	local sw2 = def[2] and (pd + R(12) + largeur("kvn_wfe_bandeau_s", def[2], CREME)) or 0
	local gx = math.Round(SW / 2 - (md + ecart + math.max(tw, sw2)) / 2)
	image("medaillon_wildfire", gx, y + h / 2 - md / 2, md, md, nil, ta)
	local tx = gx + md + ecart
	local th = HAUT.kvn_wfe_bandeau
	if def[2] then
		titreFeu(def[1], "kvn_wfe_bandeau", tx, y + R(14) + chute, ta)
		local sy = y + h - R(66)
		pastille(tx + pd / 2, sy + pd / 2, pd, def[3], def[4], ta)
		morceaux("kvn_wfe_bandeau_s", tx + pd + R(12), sy + pd / 2 - HAUT.kvn_wfe_bandeau_s / 2, ta, def[2], CREME)
	else
		titreFeu(def[1], "kvn_wfe_bandeau", tx, y + h / 2 - th / 2 + chute, ta)
	end
end



local ATTENTE_FINALE = C.Transport or 3
local function carteQualif(now)
	local q = E.qualif
	if not q then return end
	local age = now - q.t
	if age > ATTENTE_FINALE + 0.3 then E.qualif = nil return end
	local a = sortie(age / 0.18) * (1 - math.Clamp((age - ATTENTE_FINALE) / 0.3, 0, 1))
	local w = R(760)
	local x = math.Round(SW / 2 - w / 2)
	if q.ok then
		local y, h = R(380), R(184)
		panneau(x, y, w, h, "or", a)
		pastille(x + R(32) + R(36), y + h / 2, R(72), "or", "valide", a)
		local tx = x + R(132)
		morceaux("kvn_wfe_carte_g", tx, y + R(30), a, "QUALIFIÉ · " .. rangTexte(q.rang), OR)
		local s = math.max(0, math.ceil(ATTENTE_FINALE - age))
		texte("Tu pars en finale dans " .. s .. " s.", "kvn_wfe_texte_g", tx, y + R(88), CREME, a)
		jauge(tx, y + R(136), w - R(132) - R(36), R(12), 1 - age / ATTENTE_FINALE, OR, a)
	else
		local y, h = R(420), R(120)
		panneau(x, y, w, h, "neutre", a)
		pastille(x + R(28) + R(30), y + h / 2, R(60), "clair", "camera", a)
		texte("Pas qualifié cette fois. Regarde la finale !", "kvn_wfe_carte", x + R(112), y + h / 2, CREME, a, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	end
end



local NOMS_OFFRE = { gilet_moyen = "Gilet moyen" }
local function nomOffre(id)
	if NOMS_OFFRE[id] then return NOMS_OFFRE[id] end
	local P = KAVEN and KAVEN.Perm and KAVEN.Perm.Noms
	return (P and P[id]) or string.upper(id)
end

local function carteMort(me, now)
	local m = W.MaMort
	if not m or me:Alive() or now - m.t > 120 then return end
	local a = sortie((now - m.t) / 0.18)
	local w, h = R(620), R(m.finale and 170 or 118)
	local x, y = math.Round(SW / 2 - w / 2), R(330)
	panneau(x, y, w, h, "braise", a)
	local pd = R(64)
	pastille(x + R(28) + pd / 2, y + R(26) + pd / 2, pd, "braise", m.tueur ~= "" and "crane" or "feu", a)
	local tx = x + R(28) + pd + R(18)
	texte(m.tueur ~= "" and ("Tué par " .. m.tueur) or "Mort dans le feu", "kvn_wfe_carte", tx, y + R(22), CREME, a)
	local ly = y + R(66)
	local f, fh = "kvn_wfe_texte", HAUT.kvn_wfe_texte
	if m.tueur ~= "" and m.arme ~= "" then
		local cx = tx
		cx = morceaux(f, cx, ly, a, m.arme, CREME)
		if m.skin ~= "" then
			cx = morceaux(f, cx, ly, a, " " .. m.skin, PALIERS[m.palier] or OR)
			if NOMS_PALIER[m.palier] then morceaux(f, cx, ly, a, " (" .. NOMS_PALIER[m.palier] .. ")", GRIS) end
		end
	elseif m.tueur == "" then
		texte("Reste dans le cercle : le feu brûle tout.", f, tx, ly, GRIS, a)
	end

	if m.finale then
		separateur(x + R(28), y + R(114), w - R(56), a)
		texte("Éliminé de la finale : tu regardes la suite.", f, x + R(28), y + R(130), GRIS, a)
	end


	if m.finale or m.offre == "" then return end
	local ow, oh = R(780), R(100)
	local ox, oy = math.Round(SW / 2 - ow / 2), y + h + R(34)
	panneau(ox, oy, ow, oh, "or", a)
	local bx, bw, bh = ox + R(20), R(96), R(64)
	boite(R(12), bx, oy + oh / 2 - bh / 2, bw, bh, TOUCHE, a)
	image(m.offre:find("gilet", 1, true) and "ico_bouclier" or "ico_arme", bx + bw / 2 - R(18), oy + oh / 2 - R(18), R(36), R(36), CREME, a)
	local nom = nomOffre(m.offre)

	local phrase = m.offre:find("gilet", 1, true) and (nom .. " à vie : tu reviens protégé à chaque fois.")
		or (nom .. " à vie : tu reviens avec à chaque fois.")
	local kw = largeurTouche("F7", true)
	texte(phrase, "kvn_wfe_texte_g", bx + bw + R(22), oy + oh / 2, OR, a, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	touche(ox + ow - R(24) - kw, oy + oh / 2 - R(23), "F7", true, a, true)
end



local function spectateur(p, me, now)
	if (p ~= W.FINALE and p ~= W.QUALIF and p ~= W.RESULTATS) or me:GetObserverMode() == OBS_MODE_NONE then return end

	local f = "kvn_wfe_texte_g"
	local pd, esp = R(44), R(10)
	local k0, k1, k2 = largeurTouche("ZQSD"), largeurTouche("Clic gauche"), largeurTouche("Clic droit")
	local w = R(22) + pd + R(14) + largeur(f, "Tu regardes la finale", CREME) + largeur(f, "  ·  ", GRIS) + k0 + esp
		+ largeur(f, "pour voler", CREME) + largeur(f, "  ·  ", GRIS) + k1 + esp + k2 + esp + largeur(f, "aller voir un finaliste", CREME) + R(24)
	local h = R(75)
	local x, y = math.Round(SW / 2 - w / 2), SH - R(128)
	panneau(x, y, w, h, "neutre", 1)
	local cy = y + h / 2
	pastille(x + R(22) + pd / 2, cy, pd, "clair", "oeil", 1)
	local cx = x + R(22) + pd + R(14)
	cx = morceaux(f, cx, cy - HAUT[f] / 2, 1, "Tu regardes la finale", CREME, "  ·  ", GRIS)
	local ky = cy - R(17)
	cx = cx + touche(cx, ky, "ZQSD", false, 1) + esp
	cx = morceaux(f, cx, cy - HAUT[f] / 2, 1, "pour voler", CREME, "  ·  ", GRIS)
	cx = cx + touche(cx, ky, "Clic gauche", false, 1) + esp
	cx = cx + touche(cx, ky, "Clic droit", false, 1) + esp
	morceaux(f, cx, cy - HAUT[f] / 2, 1, "aller voir un finaliste", CREME)
end



local REGLES = {
	{ "cercle_feu", "braise", "18 h : le feu encercle la ville. Reste dans le cercle." },
	{ "crane", "braise", "Fais un max de kills : les 20 meilleurs vont en finale." },
	{ "arme", "braise", "Finale : mêmes armes pour tous, une seule vie." },
}
local DUREE_REGLES = 10
local function regles(p, now)
	if not W.Regles then return end

	local b = E.bandeau
	if b and now < b.t + DUREE_BANDEAU + 0.3 and W.Regles < b.t + DUREE_BANDEAU + 0.3 then W.Regles = b.t + DUREE_BANDEAU + 0.3 end

	if now < W.Regles or now - W.Regles > DUREE_REGLES or p == W.RIEN or p == W.RESULTATS then return end
	E.reglesVue = now
	local a = math.Clamp((now - W.Regles) / 0.25, 0, 1) * math.Clamp((W.Regles + DUREE_REGLES - now) / 0.5, 0, 1)
	local w, h = R(980), R(553)
	local x, y = math.Round(SW / 2 - w / 2), R(196)
	panneau(x, y, w, h, "braise", a)
	local g = x + R(34)
	local md = R(84)
	image("medaillon_wildfire", g, y + R(34), md, md, nil, a)
	local quand = p >= W.FEU and " · en direct" or (os.date("*t").wday == 6 and " · ce soir 18 h" or " · vendredi 18 h")
	morceaux("kvn_wfe_titre_regles", g + md + R(22), y + R(34) + md / 2 - HAUT.kvn_wfe_titre_regles / 2, a, "WILDFIRE", BRAISE, quand, CREME)
	local ly, pd, pas = y + R(150), R(56), R(74)
	local f = "kvn_wfe_regle"
	for i, l in ipairs(REGLES) do
		pastille(g + pd / 2, ly + pd / 2, pd, l[2], l[1], a)
		morceaux(f, g + pd + R(18), ly + pd / 2 - HAUT[f] / 2, a, l[3], CREME)
		ly = ly + pas
	end
	pastille(g + pd / 2, ly + pd / 2, pd, "or", "trophee", a)
	morceaux(f, g + pd + R(18), ly + pd / 2 - HAUT[f] / 2, a, "Les 3 derniers debout gagnent ", CREME, "50 €, 20 € et 10 €", OR, ".", CREME)
	separateur(g, y + R(450), w - R(68), a)
	texte("Après chaque réapparition : " .. C.Protection .. " s où personne ne peut te toucher, et tu ne peux pas tirer.", "kvn_wfe_petit", g, y + R(470), GRIS, a)
	texte("Anti-triche en mode event : une preuve = ban définitif.", "kvn_wfe_petit", g, y + R(498), GRIS, a)

	local kw = largeurTouche("E", true)
	local fw = largeur("kvn_wfe_texte_g", "Fermer", CREME)
	local bx = x + w - R(34) - kw - R(12) - fw
	morceaux("kvn_wfe_texte_g", bx, y + h - R(62) + R(23) - HAUT.kvn_wfe_texte_g / 2, a, "Fermer", CREME)
	touche(x + w - R(34) - kw, y + h - R(62), "E", true, a, true)
end
hook.Add("PlayerBindPress", "kvn_wildfire_regles", function(_, bind, presse)
	if presse and W.Regles and E.reglesVue and CurTime() - E.reglesVue < 0.2 and string.find(bind, "+use", 1, true) then W.Regles = nil end
end)



local function marche(cx, base, mw, mh, rang, res, a)
	local x, y = cx - mw / 2, base - mh
	local premier = rang == 1
	local r, o = R(14), math.max(1, R(2))
	boite(r, x, y, mw, mh, CONTOUR, a)
	boite(r - o, x + o, y + o, mw - 2 * o, mh - 2 * o, premier and OR or LISERE["or"], a)
	boite(r - 2 * o, x + 2 * o, y + 2 * o, mw - 4 * o, mh - 4 * o, premier and MARCHE_OR or MARCHE, a)
	local euros = rang == 1 and 50 or (rang == 2 and 20 or 10)
	local qui = res.podium and res.podium[rang]
	if qui and qui.euros then euros = qui.euros end
	texte(rangTexte(rang) .. " · " .. euros .. " €", premier and "kvn_wfe_podium1" or "kvn_wfe_podium", cx, y + mh / 2, OR, a, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	texte(qui and qui.nom or "—", "kvn_wfe_nom", cx, y - R(10), CREME, a, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
end

local function resultats(me, now)
	local res = W.Res
	if not res then return end
	local age = now - res.t
	if age > 60 then W.Res = nil return end
	local a = sortie(age / 0.3) * (1 - math.Clamp((age - 59.5) / 0.5, 0, 1))

	local pw, ph = R(800), R(534)
	image("phenix_face", SW / 2 - pw / 2, -R(10) + (1 - a) * R(30), pw, ph, nil, a)
	local w, h = R(920), R(490)
	local x, y = math.Round(SW / 2 - w / 2), R(400)
	panneau(x, y, w, h, "or", a)
	local cx = SW / 2
	image("mot_wildfire", cx - R(160), y + R(24), R(320), R(77), nil, a)
	local base, mw = y + R(318), R(236)
	marche(cx - mw - R(16), base, mw, R(108), 2, res, a)
	marche(cx, base, mw, R(158), 1, res, a)
	marche(cx + mw + R(16), base, mw, R(82), 3, res, a)
	separateur(x + R(34), y + R(338), w - R(68), a)

	local f = "kvn_wfe_texte_g"
	local k, ar, kr = W.Kills(me), me:GetNW2Int("kvn_wf_argent", 0), me:GetNW2Int("kvn_wf_kristaux", 0)
	local s1 = "Ta soirée : " .. k .. (k > 1 and " kills" or " kill")
	local s2, s3 = W.Argent(ar), kr .. " Kristaux"
	local lw = largeur(f, s1, CREME, " · ", GRIS, s2, OR, " · ", GRIS, s3, CREME)
	morceaux(f, cx - lw / 2, y + R(356), a, s1, CREME, " · ", GRIS, s2, OR, " · ", GRIS, s3, CREME)

	local j, o = res.jauge or 0, res.objectif or 0
	local ly = y + R(404)
	if me:GetNW2Bool("kvn_wf_cle", false) then
		local t = "La ville a fait " .. nombre(j) .. " kills : une clé WILDFIRE pour toi !"
		local kw = largeurTouche("F9")
		local tw = R(30) + largeur(f, t, OR) + R(12) + kw
		local tx = cx - tw / 2
		image("ico_cle", tx, ly + HAUT[f] / 2 - R(12), R(24), R(24), OR, a)
		morceaux(f, tx + R(30), ly, a, t, OR)
		touche(tx + tw - kw, ly + HAUT[f] / 2 - R(17), "F9", true, a)
	elseif o > 0 and j >= o then
		texte("La ville a fait " .. nombre(j) .. " kills : une clé WILDFIRE pour chaque joueur actif.", f, cx, ly, OR, a, TEXT_ALIGN_CENTER)
	elseif o > 0 then
		texte("La ville a fait " .. nombre(j) .. " / " .. nombre(o) .. " kills : pas de clé cette fois.", f, cx, ly, GRIS, a, TEXT_ALIGN_CENTER)
	end
	texte("Les gains en euros sont versés après la vérification anti-triche.", "kvn_wfe_petit", cx, y + R(448), GRIS, a, TEXT_ALIGN_CENTER)
end



local METRES = 0.01905

local function etiquette(t, f, cx, y, c, a)
	surface.SetFont(f)
	local w, h = surface.GetTextSize(t)
	local pw, ph = w + R(16), h + R(6)
	boite(R(8), cx - pw / 2, y, pw, ph, ENCRE, a * 0.92)
	texte(t, f, cx, y + ph / 2, c, a, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return ph
end


local function aLEcran(pos)
	local sp = pos:ToScreen()
	local x, y = sp.x, sp.y
	local marge = R(60)
	if sp.visible and x > marge and x < SW - marge and y > marge and y < SH - marge then return x, y, true end
	local v = (pos - EyePos()):GetNormalized()
	local an = EyeAngles()
	local dx, dy = v:Dot(an:Right()), -v:Dot(an:Up())
	if v:Dot(an:Forward()) < 0 and math.abs(dx) < 0.2 then dx = dx < 0 and -1 or 1 end
	local ang = math.atan2(dy, dx)
	return SW / 2 + math.cos(ang) * (SW / 2 - R(80)), SH / 2 + math.sin(ang) * (SH / 2 - R(80)), false
end

local function largages(me, now)
	for _, e in ipairs(ents.FindByClass("kvn_wf_largage")) do
		if IsValid(e) then
			local ouverte = e:GetNW2Bool("kvn_ouverte", false)
			local pos = e.Position and e:Position() or e:GetPos()
			local pres = me:GetPos():DistToSqr(e:GetPos()) < 140 * 140
			if not ouverte then
				local x, y = aLEcran(pos + Vector(0, 0, 60))
				local rw, rh = R(50), R(55)
				image("repere_largage", x - rw / 2, y - rh, rw, rh, nil, 1)
				etiquette("LARGAGE PHÉNIX · " .. math.floor(me:GetPos():Distance(pos) * METRES) .. " m", "kvn_wfe_monde", x, y + R(4), CREME, 1)
			end

			local o = e:GetNW2Entity("kvn_ouvreur")
			if (not ouverte and (o == me or (pres and e:GetNW2Float("kvn_atterrit", 0) <= CurTime()))) or (ouverte and pres) then
				local w, h = R(ouverte and 420 or 320), R(104)
				local x, y = math.Round(SW / 2 - w / 2), R(840)
				panneau(x, y, w, h, "braise", 1)
				local kw = largeurTouche("E", true)
				local titre = ouverte and "Arme lourde aléatoire" or "Maintiens"
				local tw = largeur("kvn_wfe_carte", titre, CREME) + R(14) + kw
				local tx = SW / 2 - tw / 2
				morceaux("kvn_wfe_carte", tx, y + R(18) + R(23) - HAUT.kvn_wfe_carte / 2, 1, titre, CREME)
				touche(tx + tw - kw, y + R(18), "E", false, 1, true)
				if ouverte then
					texte(e:GetNW2Int("kvn_reste", 0) .. " restantes", "kvn_wfe_petit", SW / 2, y + R(76), GRIS, 1, TEXT_ALIGN_CENTER)
				else
					local k = o == me and math.Clamp((CurTime() - e:GetNW2Float("kvn_debut", CurTime())) / C.LargageOuverture, 0, 1) or 0
					jauge(x + R(26), y + R(78), w - R(52), R(10), k, BRAISE, 1)
				end
			end
		end
	end
end







local MAT, VT, VS = Matrix(), Vector(), Vector(1, 1, 1)
local function zoom(cx, cy, s)
	MAT:Identity()
	VT:SetUnpacked(cx, cy, 0) MAT:Translate(VT)
	VS:SetUnpacked(s, s, 1) MAT:Scale(VS)
	VT:SetUnpacked(-cx, -cy, 0) MAT:Translate(VT)
	cam.PushModelMatrix(MAT)
end


local function plein(t, f, x, y, c, a, o)
	surface.SetFont(f)
	surface.SetTextColor(CONTOUR.r, CONTOUR.g, CONTOUR.b, 255 * a)
	surface.SetTextPos(x, y + o * 1.7)
	surface.DrawText(t)
	for i = 0, 11 do
		local an = i * math.pi / 6
		surface.SetTextPos(x + math.cos(an) * o, y + math.sin(an) * o)
		surface.DrawText(t)
	end
	surface.SetTextColor(c.r, c.g, c.b, 255 * a)
	surface.SetTextPos(x, y)
	surface.DrawText(t)
end


local function transit(now)
	local tr = E.transit
	if not tr then return end
	local age = now - tr.t
	local T0 = (C.Transport or 3) - 0.7
	if age > T0 + 2.2 then E.transit = nil return end
	local k = age < T0 and 0 or age < T0 + 0.6 and (age - T0) / 0.6 or age < T0 + 1.3 and 1 or 1 - (age - T0 - 1.3) / 0.8
	if k <= 0 then return end
	surface.SetDrawColor(8, 5, 4, 255 * k)
	surface.DrawRect(0, 0, SW, SH)
	local ta = math.Clamp((k - 0.4) / 0.6, 0, 1)
	if ta <= 0 then return end
	local t1 = tr.ok and "L'ARÈNE" or "LA FINALE"
	surface.SetFont("kvn_wfe_bandeau")
	local w = surface.GetTextSize(t1)
	titreFeu(t1, "kvn_wfe_bandeau", SW / 2 - w / 2, SH / 2 - HAUT.kvn_wfe_bandeau - R(4), ta)
	texte(tr.ok and "Mêmes armes pour tous. Une seule vie." or "Les 20 meilleurs s'affrontent. Tu regardes.",
		"kvn_wfe_bandeau_s", SW / 2, SH / 2 + R(18), CREME, ta, TEXT_ALIGN_CENTER)
end


local LISTE, nListe, listeT = {}, 0, 0
local function parRang(a, b) return a:GetNW2Int("kvn_wf_rang", 99) < b:GetNW2Int("kvn_wf_rang", 99) end
local function finalistes(p, me, now)
	if p ~= W.QUALIF then return end
	local reste = W.Reste()
	local ecoule = C.Qualif - reste
	local L0 = (C.Transport or 3) + 1.6
	if ecoule < L0 or reste <= 5.2 then return end
	if now - listeT > 0.5 then
		listeT = now
		for i = 1, nListe do LISTE[i] = nil end
		nListe = 0
		for _, q in player.Iterator() do
			if W.Finaliste(q) then nListe = nListe + 1 LISTE[nListe] = q end
		end
		table.sort(LISTE, parRang)
	end
	if nListe == 0 then return end
	local a = math.Clamp((ecoule - L0) / 0.3, 0, 1) * math.Clamp((reste - 5.2) / 0.3, 0, 1)
	local lignes = math.min(10, nListe)
	local rh, cw = R(42), R(410)
	local w, h = cw * 2 + R(60), R(96) + lignes * rh + R(20)
	local x, y = math.Round(SW / 2 - w / 2), R(180)
	panneau(x, y, w, h, "or", a)
	local t1 = "LES " .. nListe .. " FINALISTES"
	surface.SetFont("kvn_wfe_titre_regles")
	local tw = surface.GetTextSize(t1)
	titreFeu(t1, "kvn_wfe_titre_regles", SW / 2 - tw / 2, y + R(22), a)
	for i = 1, math.min(nListe, 20) do
		local q = LISTE[i]
		if IsValid(q) then
			local col, ligne = i <= 10 and 0 or 1, (i - 1) % 10
			local ka = math.Clamp((ecoule - L0 - 0.3 - i * 0.07) / 0.25, 0, 1) * a
			if ka > 0 then
				local lx = x + R(30) + col * cw + (1 - sortie(ka)) * R(30)
				local ly = y + R(96) + ligne * rh
				local mh = (rh - R(6)) / 2
				boite(R(9), lx, ly, cw - R(10), rh - R(6), q == me and TOUCHE or PISTE, ka * 0.75)
				local rang = q:GetNW2Int("kvn_wf_rang", 0)
				if rang <= 0 then rang = i end
				texte(rangTexte(rang), "kvn_wfe_liste", lx + R(14), ly + mh, rang <= 3 and OR or GRIS, ka, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				texte(q:Nick(), "kvn_wfe_liste", lx + R(74), ly + mh, q == me and OR or CREME, ka, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				texte(q:GetNW2Int("kvn_wf_kills", 0) .. " kills", "kvn_wfe_petit", lx + cw - R(24), ly + mh, GRIS, ka, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
		end
	end
end


local dernierChiffre
local function compte(p, now)
	if p ~= W.QUALIF then dernierChiffre = nil return end
	local reste = W.Reste()
	if reste > 5 or reste <= 0 then return end
	local n = math.ceil(reste)
	local fr = n - reste
	if n ~= dernierChiffre then
		dernierChiffre = n
		surface.PlaySound("buttons/blip1.wav")
	end
	local s = 1.5 - 0.5 * sortie(fr / 0.22)
	local a = math.Clamp(fr / 0.08, 0, 1) * (1 - math.Clamp((fr - 0.75) / 0.25, 0, 1))
	local t1 = tostring(n)
	surface.SetFont("kvn_wfe_compte")
	local w, h = surface.GetTextSize(t1)
	local cx, cy = SW / 2, SH * 0.4
	zoom(cx, cy, s)
	plein(t1, "kvn_wfe_compte", cx - w / 2, cy - h / 2, n <= 3 and BRAISE or OR, a, math.max(3, R(9)))
	cam.PopModelMatrix()
	texte("La finale commence", "kvn_wfe_bandeau_s", cx, cy + h / 2 + R(6), CREME, 1, TEXT_ALIGN_CENTER)
end


local PALIERS_FINALE = {
	[10] = { voix = "top10", "TOP 10", "Plus que 10 en vie." },
	[5] = { voix = "top5", "TOP 5", "Plus que 5 en vie." },
	[3] = { voix = "podium", "LE PODIUM", "Les 3 derniers sont sur le podium : 50 €, 20 € et 10 €." },
	[2] = { voix = "duel", "DERNIER DUEL", "Le dernier debout prend 50 €." },
}
local vivantsAvant
local function paliers(p, now)
	if p ~= W.FINALE then vivantsAvant = nil return end
	local v = GetGlobal2Int("kvn_wf_vivants", 0)
	if vivantsAvant and v < vivantsAvant then
		local d
		for n = vivantsAvant - 1, v, -1 do d = PALIERS_FINALE[n] or d end
		if d then
			E.eclat = { titre = d[1], sous = d[2], t = now }
			W.Jouer("depart", 0.3)
			if W.Voix and d.voix then W.Voix(d.voix, 0.3) end
		end
	end
	vivantsAvant = v
end

local function eclat(now)
	local e = E.eclat
	if not e then return end
	local age = now - e.t
	local duree = e.duree or 2.6
	if age > duree + 0.3 then E.eclat = nil return end
	local a = math.Clamp(age / 0.12, 0, 1) * (1 - math.Clamp((age - duree) / 0.3, 0, 1))
	local chute = (1 - sortie(age / 0.3)) * -R(34)
	surface.SetFont("kvn_wfe_eclat")
	local w, h = surface.GetTextSize(e.titre)
	local y = R(150)
	local Z = KAVEN and KAVEN.Zones
	if Z and Z.Poser then Z.Poser("wildfire_eclat", SW / 2 - w / 2, y, w, h + R(60), 11) end
	titreFeu(e.titre, "kvn_wfe_eclat", SW / 2 - w / 2, y + chute, a)
	if e.sous then
		surface.SetFont("kvn_wfe_bandeau_s")
		local sw2, sh2 = surface.GetTextSize(e.sous)
		boite(R(12), SW / 2 - sw2 / 2 - R(18), y + h + R(4), sw2 + R(36), sh2 + R(14), ENCRE, a * 0.9)
		texte(e.sous, "kvn_wfe_bandeau_s", SW / 2, y + h + R(11), CREME, a, TEXT_ALIGN_CENTER)
	end
end










local NOMS_LIEUX = { mairie = "Mairie", hopital = "Hôpital", garage = "Garage", banque = "Banque", depanneur = "Dépanneur",
	mine = "Mine", plage = "Plage", port = "Port", pizzeria = "Pizzeria", vignes = "Vignes", casino = "Casino", gare = "Gare" }
local function nomLieu(n) return NOMS_LIEUX[n] or (string.upper(string.sub(n, 1, 1)) .. string.gsub(string.sub(n, 2), "_", " ")) end
net.Receive(W.Net.lieux, function()
	local n = net.ReadUInt(5)
	local l = {}
	for i = 1, n do l[i] = { nom = net.ReadString(), x = net.ReadFloat(), y = net.ReadFloat() } end
	W.Lieux = l
	E.lieu, E.lieuxT = "", CurTime()
end)

local ARMES_RETOUR
local function armesRetour()
	if ARMES_RETOUR then return ARMES_RETOUR end
	local l = {}
	for _, s in ipairs(CustomShipments or {}) do
		if s.kvnWildfire then l[#l + 1] = { cls = s.entity, nom = s.name, prix = s.pricesep or s.price or 0 } end
	end
	table.sort(l, function(a, b) return a.prix < b.prix end)
	if #l > 0 then ARMES_RETOUR = l end
	return l
end

local function bouton(x, y, w, h, t, choisi, permis, a, val, genre, sx, sy, prix)
	local survol = permis and sx >= x and sx <= x + w and sy >= y and sy <= y + h
	if survol then E.survol, E.survolGenre = val, genre end
	boite(R(9), x, y, w, h, choisi and OR or (survol and PISTE or TOUCHE), a * (permis and 1 or 0.45))
	local c = choisi and CONTOUR or (permis and CREME or GRIS)
	if prix then
		texte(t, "kvn_wfe_texte", x + R(10), y + h / 2, c, a, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		texte(prix, "kvn_wfe_mini", x + w - R(10), y + h / 2, choisi and CONTOUR or (permis and OR or GRIS), a, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	else
		texte(t, "kvn_wfe_texte", x + w / 2, y + h / 2, c, a, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

local function carteSpawn(p, me, now)
	E.survol, E.survolGenre = nil, nil
	local m, l = W.MaMort, W.Lieux
	if p ~= W.FEU or me:Alive() or not m or m.finale or not l or now - (E.lieuxT or 0) > 120 then return end
	E.carteVue = now
	local armes = armesRetour()
	local a = sortie((now - E.lieuxT) / 0.2)
	local w = R(540)
	local bh, ec = R(32), R(5)
	local colL, colA = 3, 3
	local nL = #l + 1
	local hL = math.ceil(nL / colL) * (bh + ec)
	local nA = #armes + 1
	local hA = math.ceil(nA / colA) * (bh + ec)
	local h = R(58) + R(28) + hL + R(14) + R(28) + hA + R(52)
	local x, y = SW - R(40) - w, math.max(R(330), math.Round(SH / 2 - h / 2))
	panneau(x, y, w, h, "braise", a)
	texte("AU RETOUR", "kvn_wfe_carte", x + R(18), y + R(12), CREME, a)
	local sx, sy = gui.MousePos()
	local g, iw = x + R(18), w - R(36)

	local cy = y + R(58)
	texte("OÙ", "kvn_wfe_cap", g, cy, OR, a)
	cy = cy + R(28)
	local bw = (iw - ec * (colL - 1)) / colL
	for i = 1, nL do
		local li = l[i - 1]
		local val = li and li.nom or ""
		local col, lig = (i - 1) % colL, math.floor((i - 1) / colL)
		bouton(g + col * (bw + ec), cy + lig * (bh + ec), bw, bh, li and nomLieu(li.nom) or "Au calme", (E.lieu or "") == val, true, a, val, "lieu", sx, sy)
	end
	cy = cy + hL + R(14)

	local argent = me.getDarkRPVar and me:getDarkRPVar("money") or 0
	morceaux("kvn_wfe_cap", g, cy, a, "TON ARME", OR, "  · payée à ton retour, en main", GRIS)
	cy = cy + R(28)
	bw = (iw - ec * (colA - 1)) / colA
	for i = 1, nA do
		local ar = armes[i - 1]
		local val = ar and ar.cls or ""
		local col, lig = (i - 1) % colA, math.floor((i - 1) / colA)
		local permis = not ar or argent >= ar.prix
		bouton(g + col * (bw + ec), cy + lig * (bh + ec), bw, bh, ar and ar.nom or "Rien", (W.AchatRetour or "") == val, permis, a, val, "arme", sx, sy, ar and W.Argent(ar.prix) or nil)
	end
	cy = cy + hA + R(10)
	local nomA
	for _, ar in ipairs(armes) do if ar.cls == W.AchatRetour then nomA = ar.nom .. " (" .. W.Argent(ar.prix) .. ")" end end
	morceaux("kvn_wfe_texte", g, cy, a, "Tu reviens : ", GRIS, (E.lieu or "") ~= "" and nomLieu(E.lieu) or "au calme", OR,
		nomA and "  ·  " or "", GRIS, nomA or "", OR)
	texte("ESPACE pour revenir", "kvn_wfe_mini", g, cy + R(22), GRIS, a)
end

local function envoyerChoix()
	net.Start(W.Net.choix)
	net.WriteString(E.lieu or "")
	net.WriteString(W.AchatRetour or "")
	net.SendToServer()
end
hook.Add("GUIMousePressed", "kvn_wildfire_carte", function(code)
	if code ~= MOUSE_LEFT or E.survol == nil or not E.carteVue or CurTime() - E.carteVue > 0.2 then return end
	if E.survolGenre == "lieu" then E.lieu = E.survol else W.AchatRetour = E.survol end
	envoyerChoix()
	surface.PlaySound("buttons/button15.wav")
end)


hook.Add("Think", "kvn_wildfire_carte", function()
	local voulu = E.carteVue ~= nil and CurTime() - E.carteVue < 0.25
	if voulu and not vgui.CursorVisible() then
		gui.EnableScreenClicker(true)
		E.souris = true
	elseif not voulu and E.souris then
		E.souris = nil
		gui.EnableScreenClicker(false)
	end
end)






surface.CreateFont("kvn_wfe_tete3d", { font = "Kaven Titre", size = 64, weight = 400, extended = true })
local ANG_TETE = Angle(0, 0, 90)
hook.Add("PostDrawTranslucentRenderables", "kvn_wildfire_spawn", function(profondeur, ciel)
	if profondeur or ciel or not W.Combat() then return end
	local now, me, oeil = CurTime(), LocalPlayer(), EyePos()
	ANG_TETE.y = EyeAngles().y - 90
	for _, p in player.Iterator() do
		local fin = p:GetNW2Float("kvn_wf_protege", 0)
		if fin > now and p ~= me and p:Alive() and not p:IsDormant() then
			local pos = p:GetPos()
			if pos:DistToSqr(oeil) < 2500 * 2500 then
				pos.z = pos.z + 88
				local t1, t2 = "VIENT DE SPAWN", " · " .. math.ceil(fin - now)
				cam.Start3D2D(pos, ANG_TETE, 0.08)
					surface.SetFont("kvn_wfe_tete3d")
					local w1, h = surface.GetTextSize(t1)
					local w = w1 + (surface.GetTextSize(t2)) + 48
					draw.RoundedBox(22, -w / 2 - 4, -h / 2 - 16, w + 8, h + 32, LISERE.braise)
					draw.RoundedBox(18, -w / 2, -h / 2 - 12, w, h + 24, ENCRE)
					surface.SetTextColor(CREME.r, CREME.g, CREME.b, 255)
					surface.SetTextPos(-w / 2 + 24, -h / 2)
					surface.DrawText(t1)
					surface.SetTextColor(OR.r, OR.g, OR.b, 255)
					surface.DrawText(t2)
				cam.End3D2D()
			end
		end
	end
end)

local function roiDansLeMonde(me)
	local roi = GetGlobal2Entity("kvn_wf_roi")
	if W.Phase() ~= W.FEU or not IsValid(roi) or roi == me or not roi:Alive() then return end
	local sp = (roi:GetPos() + Vector(0, 0, 92)):ToScreen()
	if not sp.visible then return end
	local dist = me:GetPos():Distance(roi:GetPos())
	local t = math.Clamp(R(84) - dist / 50 * S, R(30), R(84))
	image("couronne", sp.x - t / 2, sp.y - t, t, t, nil, 1)
	etiquette(roi:Nick(), "kvn_wfe_monde", sp.x, sp.y + R(2), CREME, 1)
end



local function gain(now)
	local g = W.DernierGain
	if not g or now - g.t > 2.2 then return end
	local k = 1 - math.Clamp((now - g.t - 1.6) / 0.6, 0, 1)
	local t = "+" .. W.Argent(g.argent) .. (g.kristaux > 0 and ("  ·  +" .. g.kristaux .. " Kristaux") or "") .. (g.roi and "  ·  ROI ABATTU" or "")
	draw.SimpleTextOutlined(t, "kvn_wfe_gain", SW / 2, SH / 2 + R(44) - (now - g.t) * R(14), ca(OR, k), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2, cb(CONTOUR, k))
end



local function mairieZoneSure(pos)
	local Z = KAVEN and KAVEN.ZoneSure
	for _, z in ipairs(Z and Z.Zones or {}) do
		if pos:WithinAABox(z.min, z.max) then return true end
	end
	return false
end
local function envelopperRSP()
	if not (RSP and isfunction(RSP.InsideSafeZone)) or W.RSPJoueur then return end
	local o = RSP.InsideSafeZone
	W.RSPJoueur = o
	RSP.InsideSafeZone = function(self, pos, ...)
		if W.Combat() and pos and mairieZoneSure(pos) then return false end
		return o(self, pos, ...)
	end
end
hook.Add("InitPostEntity", "kvn_wildfire_rsp_joueur", function() timer.Simple(5, envelopperRSP) end)
if IsValid(LocalPlayer()) then envelopperRSP() end





local function regarde()
	local p = W.Phase()
	return p >= W.QUALIF and p <= W.RESULTATS and LocalPlayer():GetObserverMode() ~= OBS_MODE_NONE
end
hook.Add("PreDrawViewModel", "kvn_wildfire_spectateur", function() if regarde() then return true end end)
hook.Add("PreDrawPlayerHands", "kvn_wildfire_spectateur", function() if regarde() then return true end end)



W.Ecrans.hud = true
hook.Add("HUDPaint", "kvn_wildfire_ecrans", function()
	local p = W.Phase()
	if p == W.RIEN and not W.Res then E.panT, E.capK = nil, nil return end
	local me = LocalPlayer()
	if not IsValid(me) then return end
	local now = CurTime()
	if p == W.FEU or p == W.FINALE then
		largages(me, now)
		roiDansLeMonde(me)
	end
	panneauEvent(p, me, now)
	fil(p, now)
	capsules(p, me, now)
	carteMort(me, now)
	carteSpawn(p, me, now)
	carteQualif(now)
	finalistes(p, me, now)
	compte(p, now)
	spectateur(p, me, now)
	resultats(me, now)
	regles(p, now)
	bandeau(now)
	paliers(p, now)
	eclat(now)
	gain(now)
	transit(now)
end)

