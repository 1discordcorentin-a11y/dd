-- oink.industries
-- lua source: gamemodes/darkrp/gamemode/client/82-annonces-admin.lua






































local H = KAVEN.AnnoncesAdmin
local N = KAVEN.Net
local CH = KAVEN.Charte



local TURQ, OR = CH.Turquoise, CH.Etincelle
local CRAIE = CH.Craie
local FAIBLE = CH.CraieFaible
local TRES_FAIBLE = CH.CraieTresFaible
local ENCRE, PROFOND = CH.Encre, CH.EncreProfond
local MESSAGE = Color(244, 247, 243, 219)
local BLANC = Color(255, 255, 255)
local NOIR = Color(0, 0, 0)
local VERRE_HAUT = Color(18, 51, 64)
local PISTE = Color(244, 247, 243, 31)
local ALERTE = CH.Alerte

local VOILE = Color(10, 31, 38, 150)
local LISERE = CH.VerreLisere
local DOUX = Color(244, 247, 243, 20)
local DOUX_SURVOL = Color(244, 247, 243, 36)
local BORD_PILULE = Color(244, 247, 243, 51)
local BORD_PUCE = Color(244, 247, 243, 41)
local SELECTION = Color(34, 201, 190, 90)




local STYLES = {
	annonce = { a = Color(34, 201, 190), b = Color(91, 155, 232), t = Color(169, 233, 255), ico = "megaphone", fx = "bulles",
		sons = { "buttons/bell1.wav", "buttons/blip1.wav" } },
	event = { a = Color(164, 107, 255), b = Color(255, 95, 168), t = Color(255, 194, 226), ico = "etoile", fx = "confettis",
		sons = { "ambient/levels/canals/windchime2.wav", "buttons/bell1.wav" } },
	important = { a = Color(240, 106, 90), b = Color(255, 162, 76), t = Color(255, 210, 166), ico = "alerte", fx = "alarme",
		sons = { "ambient/alarms/warningbell1.wav", "buttons/blip1.wav" } },
	cadeau = { a = Color(62, 220, 138), b = Color(255, 209, 102), t = Color(255, 233, 168), ico = "cadeau", fx = "etincelles",
		sons = { "garrysmod/content_downloaded.wav", "buttons/bell1.wav" } },
	staff = { a = Color(255, 209, 102), b = Color(255, 159, 67), t = Color(255, 226, 176), ico = "bouclier", fx = "bulles",
		sons = { "ui/hint.wav", "buttons/blip1.wav" } },
}
for cle, s in pairs(STYLES) do
	s.cle = cle
	local def = H.TonParCle and H.TonParCle[cle]
	s.nom = def and def.nom or "Staff"
	s.etiquette = def and def.etiquette or "STAFF"

	s.aHalo, s.bHalo = Color(s.a.r, s.a.g, s.a.b, 0), Color(s.b.r, s.b.g, s.b.b, 0)
	s.lavis = Color(s.a.r, s.a.g, s.a.b, 66)
	s.pilule = Color(s.a.r, s.a.g, s.a.b, 41)
end


local function styleDe(staff, ton)
	if staff then return STYLES.staff end
	local def = H.Tons[ton] or H.Tons[H.TonDefaut]
	return STYLES[def.cle] or STYLES.annonce
end
H.Style = styleDe



local OMBRES = {}
do
	local couches, opacite, avant = 8, 0.40, 0
	for i = couches, 1, -1 do
		local t = i / couches
		local cumul = opacite * (1 - t)
		local a = (cumul - avant) / (1 - avant)
		avant = cumul
		OMBRES[i] = Color(0, 0, 0, math.Round(a * 255))
	end
end



local MAT = {}

local SANS_MIPS = { degrade = true, degrade_haut = true, bande = true, lueur = true }
local function chargerImages()
	local images = H.Icones
	if not images then return end
	file.CreateDir("kvn_annonces_admin")
	for nom, b64 in pairs(images) do
		local chemin = "kvn_annonces_admin/" .. nom .. ".png"
		local octets = util.Base64Decode(b64)
		if octets and file.Size(chemin, "DATA") ~= #octets then file.Write(chemin, octets) end
		local m = Material("data/" .. chemin, SANS_MIPS[nom] and "smooth" or "smooth mips")
		if m and not m:IsError() then MAT[nom] = m end
	end
end
chargerImages()





local k, u = 1, 1
local function K(v) return v * k end
local function U(v) return math.floor(v * u + 0.5) end


local CELLULE = { ["Kaven Titre"] = 1.145, ["Kaven Texte"] = 1.251, ["Kaven Texte Moyen"] = 1.251, ["Kaven Texte Fort"] = 1.251 }


local POLICES_BANDEAU = {
	{ "KvnAnnAdmin.Etiquette", "Kaven Titre", 12 },
	{ "KvnAnnAdmin.Auteur", "Kaven Texte", 14 },
	{ "KvnAnnAdmin.Pastille", "Kaven Texte", 13 },
	{ "KvnAnnAdmin.Titre", "Kaven Titre", 30 },
	{ "KvnAnnAdmin.Message", "Kaven Texte", 18 },
}
local POLICES_MENU = {
	{ "KvnAnnAdminM.Titre", "Kaven Titre", 26 },
	{ "KvnAnnAdminM.Onglet", "Kaven Titre", 16 },
	{ "KvnAnnAdminM.Aide", "Kaven Texte", 14 },
	{ "KvnAnnAdminM.Etiquette", "Kaven Texte", 15 },
	{ "KvnAnnAdminM.Compteur", "Kaven Texte", 13 },
	{ "KvnAnnAdminM.Champ", "Kaven Texte", 18 },
	{ "KvnAnnAdminM.Zone", "Kaven Texte", 17 },
	{ "KvnAnnAdminM.Puce", "Kaven Texte Fort", 15 },
	{ "KvnAnnAdminM.Duree", "Kaven Texte Fort", 16 },
	{ "KvnAnnAdminM.DureeOff", "Kaven Texte Moyen", 16 },
	{ "KvnAnnAdminM.Annuler", "Kaven Texte Fort", 17 },
	{ "KvnAnnAdminM.Bouton", "Kaven Titre", 18 },
}

local CELL = {}
local ETIQ = {}
local PIL_TEXTE = "vu par le staff seulement"
local PIL_L = 0

local function creer(def, echelle)
	surface.CreateFont(def[1], { font = def[2], size = math.max(8, math.Round(def[3] * (CELLULE[def[2]] or 1.2) * echelle)),
		weight = 400, antialias = true, extended = true })
	surface.SetFont(def[1])
	local _, h = surface.GetTextSize("ÀgÉ")
	CELL[def[1]] = h
end



local function etiquette(texte)
	surface.SetFont("KvnAnnAdmin.Etiquette")
	local e = { c = {}, x = {}, l = 0 }
	local x, ecart = 0, K(2)
	for ch in string.gmatch(texte, "[%z\1-\127\194-\244][\128-\191]*") do
		e.c[#e.c + 1] = ch
		e.x[#e.x + 1] = math.Round(x)
		x = x + surface.GetTextSize(ch) + ecart
	end
	e.l = x
	return e
end

local function oublierMises()
	if H.Courante then H.Courante.mise = nil end
	for _, a in ipairs(H.File or {}) do a.mise = nil end
	H.ApercuMise = nil
end



local TAILLE = 1

local function polices()
	k = math.Clamp(ScrH() / 1080 * TAILLE, 0.5, 3)
	for _, def in ipairs(POLICES_BANDEAU) do creer(def, k) end
	for _, s in pairs(STYLES) do ETIQ[s.cle] = etiquette(s.etiquette) end
	surface.SetFont("KvnAnnAdmin.Pastille")
	PIL_L = surface.GetTextSize(PIL_TEXTE)
	oublierMises()
end
polices()

local echelleMenu
local function policesMenu()


	local s = math.Clamp(ScrH() / 1080, 0.75, 1.6)
	if echelleMenu == s then return end
	echelleMenu, u = s, s
	for _, def in ipairs(POLICES_MENU) do creer(def, s) end
end



hook.Add("OnScreenSizeChanged", "kaven_annonces_admin", function() polices() echelleMenu = nil end)
hook.Add("Kaven_PolicesRefaites", "kaven_annonces_admin", function() polices() echelleMenu = nil end)



local CARAC = "[%z\1-\127\194-\244][\128-\191]*"

local function largeur(texte, police)
	surface.SetFont(police)
	return (surface.GetTextSize(texte))
end


local function sansDernier(s)
	local i = #s
	while i > 1 and string.byte(s, i) >= 128 and string.byte(s, i) < 192 do i = i - 1 end
	return string.sub(s, 1, i - 1)
end

local function tronquer(texte, police, max)
	if largeur(texte, police) <= max then return texte end
	while #texte > 0 and largeur(texte .. "…", police) > max do texte = sansDernier(texte) end
	return texte .. "…"
end



local function couper(texte, police, max, lignes)
	surface.SetFont(police)
	local sortie, ligne = {}, ""
	for mot in string.gmatch(texte, "%S+") do
		local essai = ligne == "" and mot or (ligne .. " " .. mot)
		if surface.GetTextSize(essai) <= max then
			ligne = essai
		else
			if ligne ~= "" then sortie[#sortie + 1] = ligne end
			ligne = ""
			if surface.GetTextSize(mot) <= max then
				ligne = mot
			else
				for ch in string.gmatch(mot, CARAC) do
					if ligne ~= "" and surface.GetTextSize(ligne .. ch) > max then
						sortie[#sortie + 1] = ligne
						ligne = ch
					else
						ligne = ligne .. ch
					end
				end
			end
		end
	end
	if ligne ~= "" then sortie[#sortie + 1] = ligne end
	if lignes and #sortie > lignes then
		for i = #sortie, lignes + 1, -1 do sortie[i] = nil end
		sortie[lignes] = tronquer(sortie[lignes] .. "…", police, max)
	end
	return sortie
end



local function melange(c1, c2, f)
	return c1.r + (c2.r - c1.r) * f, c1.g + (c2.g - c1.g) * f, c1.b + (c2.b - c1.b) * f
end

local function lisse(t) t = math.Clamp(t, 0, 1) return t * t * (3 - 2 * t) end
local function sortieCube(t) t = 1 - math.Clamp(t, 0, 1) return 1 - t * t * t end

local function rebond(t)
	t = math.Clamp(t, 0, 1)
	local c1 = 1.70158
	return 1 + (c1 + 1) * (t - 1) ^ 3 + c1 * (t - 1) ^ 2
end



local function arrondi(w, h, r)
	r = math.min(r, w / 2, h / 2)
	local p = { rel = {}, abs = {} }
	local pas = 6
	local coins = { { w - r, r, -90 }, { w - r, h - r, 0 }, { r, h - r, 90 }, { r, r, 180 } }
	for _, c in ipairs(coins) do
		for i = 0, pas do
			local a = math.rad(c[3] + 90 * i / pas)
			p.rel[#p.rel + 1] = { c[1] + math.cos(a) * r, c[2] + math.sin(a) * r }
			p.abs[#p.abs + 1] = { x = 0, y = 0 }
		end
	end
	return p
end

local function poserPoly(p, x, y)
	for i, s in ipairs(p.rel) do p.abs[i].x, p.abs[i].y = x + s[1], y + s[2] end
	return p.abs
end


local function stencilDebut()
	render.SetStencilWriteMask(0xFF)
	render.SetStencilTestMask(0xFF)
	render.SetStencilReferenceValue(0)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_KEEP)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.ClearStencil()
	render.SetStencilEnable(true)
end

local function masque(p, x, y, ref)
	render.SetStencilReferenceValue(ref)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.OverrideColorWriteEnable(true, false)
	draw.NoTexture()
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawPoly(poserPoly(p, x, y))
	render.OverrideColorWriteEnable(false, false)
	render.SetStencilPassOperation(STENCIL_KEEP)
end


local function dedans(ref, auMoins)
	render.SetStencilReferenceValue(ref)
	render.SetStencilCompareFunction(auMoins and STENCIL_LESSEQUAL or STENCIL_EQUAL)
end

local function stencilFin()
	render.SetStencilEnable(false)
	render.OverrideColorWriteEnable(false, false)
end


local function degrade(x, y, w, h, a, b, alpha)
	alpha = alpha or 255
	surface.SetDrawColor(a.r, a.g, a.b, alpha)
	surface.DrawRect(x, y, w, h)
	if MAT.degrade then
		surface.SetMaterial(MAT.degrade)
		surface.SetDrawColor(b.r, b.g, b.b, alpha)
		surface.DrawTexturedRectUV(x, y, w, h, 1, 0, 0, 1)
	end
end


local POLYS = {}
local function degradeArrondi(r, x, y, w, h, a, b, alpha)
	local cle = math.floor(w) .. "x" .. math.floor(h) .. "x" .. math.floor(r)
	local p = POLYS[cle]
	if not p then
		if table.Count(POLYS) > 64 then POLYS = {} end
		p = arrondi(math.floor(w), math.floor(h), r)
		POLYS[cle] = p
	end
	stencilDebut()
	masque(p, x, y, 1)
	dedans(1)
	degrade(x, y, w, h, a, b, alpha)
	stencilFin()
end

local function image(nom, x, y, w, h, r, g, b, a)
	local m = MAT[nom]
	if not m then return end
	surface.SetMaterial(m)
	surface.SetDrawColor(r, g, b, a or 255)
	surface.DrawTexturedRect(x, y, w, h)
end

local function imageCentre(nom, cx, cy, d, col, a, rot)
	local m = MAT[nom]
	if not m then return end
	surface.SetMaterial(m)
	surface.SetDrawColor(col.r, col.g, col.b, a or 255)
	if rot then
		surface.DrawTexturedRectRotated(cx, cy, d, d, rot)
	else
		surface.DrawTexturedRect(cx - d / 2, cy - d / 2, d, d)
	end
end





local function alea(graine)
	local s = graine % 2147483647
	if s <= 0 then s = s + 2147483646 end
	return function(a, b)
		s = (s * 16807) % 2147483647
		return a + (b - a) * (s - 1) / 2147483646
	end
end

local function tirer(st, graine)
	local r = alea(graine)
	local P = { confettis = {}, bulles = {}, etincelles = {} }
	if st.fx == "confettis" then
		local couleurs = { st.a, st.b, OR, CRAIE, CH.TurquoiseClair }
		for i = 1, 36 do
			P.confettis[i] = {
				x = r(-0.08, 1.08), y = r(10, 90), dx = r(-70, 70), rot = (r(0, 1) < 0.5 and -1 or 1) * r(300, 720),
				duree = r(2.6, 4.2), repos = r(0, 1.2), retard = r(0, 0.5),
				c = couleurs[math.floor(r(1, #couleurs + 0.999))], w = r(6, 8), h = r(10, 13), flip = r(2, 5),
			}
		end
	end
	if st.fx == "bulles" or st.fx == "confettis" then
		for i = 1, 12 do
			P.bulles[i] = { x = r(0.12, 0.96), s = r(5, 10), duree = r(2.4, 3.8), decal = r(0, 3.8) }
		end
	end
	if st.fx == "etincelles" then
		for i = 1, 14 do
			local cote = math.floor(r(1, 4.999))
			local fx, fy
			if cote == 1 then fx, fy = r(0.08, 0.92), r(-0.12, 0.08)
			elseif cote == 2 then fx, fy = r(0.08, 0.92), r(0.95, 1.15)
			elseif cote == 3 then fx, fy = r(-0.03, 0.02), r(0.15, 0.9)
			else fx, fy = r(0.98, 1.03), r(0.15, 0.9) end
			local c = ({ st.a, st.b, BLANC })[math.floor(r(1, 3.999))]
			P.etincelles[i] = { fx = fx, fy = fy, s = r(14, 26), duree = r(1.4, 2.4), decal = r(0, 2.4), c = c }
		end
	end
	return P
end









local function mettreEnPage(a)
	local L = {}
	L.w = math.floor(math.min(K(720), ScrW() - 32))
	L.r = math.Round(K(22))
	L.bord = math.max(1, math.Round(K(2)))
	local b = L.bord
	L.pastX, L.pastD = math.Round(b + K(20)), math.Round(K(64))
	L.icoD = math.Round(K(a.staff and 32 or 34))
	L.tx = math.Round(b + K(20 + 64 + 20))
	local large = L.w - L.tx - K(26) - b


	local E = ETIQ[a.style.cle]
	L.etiq = E
	L.etiqPad = math.Round(K(11))
	L.etiqW = math.Round(E.l - K(2) + 2 * L.etiqPad)
	L.etiqH = math.Round(K(22))
	local x1 = L.etiqW + K(10)
	local rangH = math.max(L.etiqH, CELL["KvnAnnAdmin.Auteur"])
	if a.staff then
		L.pilX = math.Round(L.tx + x1)
		L.pilW = math.Round(PIL_L + K(18))
		L.pilH = math.Round(K(13 * 1.21 + 4))
		L.pilPad = math.Round(K(9))
		x1 = x1 + L.pilW + K(10)
		rangH = math.max(rangH, L.pilH)
	end
	L.auteurX = math.Round(L.tx + x1)
	L.auteur = tronquer(a.signature, "KvnAnnAdmin.Auteur", math.max(K(40), large - x1))

	L.titre = couper(a.titre, "KvnAnnAdmin.Titre", large, 3)
	L.titreL = 0
	for _, l in ipairs(L.titre) do L.titreL = math.max(L.titreL, largeur(l, "KvnAnnAdmin.Titre")) end
	L.msg = a.message ~= "" and couper(a.message, "KvnAnnAdmin.Message", large, 5) or {}

	local lhT, lhM = K(33), K(24.3)
	local colH = rangH + K(5) + #L.titre * lhT + (#L.msg > 0 and (K(5) + #L.msg * lhM) or 0)
	local contenu = math.max(K(64), colH)
	L.h = math.Round(b + K(18) + contenu + K(26) + b)
	local colY = b + K(18) + (contenu - colH) / 2
	L.pastY = math.Round(b + K(18) + (contenu - K(64)) / 2)

	local centre = colY + rangH / 2
	L.etiqY = math.Round(centre - L.etiqH / 2)
	L.etiqTexteY = math.Round(centre - CELL["KvnAnnAdmin.Etiquette"] / 2 + K(0.5))
	L.auteurY = math.Round(centre - CELL["KvnAnnAdmin.Auteur"] / 2)
	if a.staff then
		L.pilY = math.Round(centre - L.pilH / 2)
		L.pilTexteY = math.Round(centre - CELL["KvnAnnAdmin.Pastille"] / 2)
	end


	L.titreY, L.msgY = {}, {}
	local yT = colY + rangH + K(5)
	for i = 1, #L.titre do L.titreY[i] = math.Round(yT + (i - 1) * lhT + (lhT - CELL["KvnAnnAdmin.Titre"]) / 2) end
	L.titreHaut, L.titreBas = math.Round(yT - K(6)), math.Round(yT + #L.titre * lhT + K(8))
	local yM = yT + #L.titre * lhT + K(5)
	for i = 1, #L.msg do L.msgY[i] = math.Round(yM + (i - 1) * lhM + (lhM - CELL["KvnAnnAdmin.Message"]) / 2) end

	L.barX = math.Round(b + K(20))
	L.barH = math.max(2, math.Round(K(4)))
	L.barY = L.h - math.Round(b + K(10)) - L.barH
	L.barW = L.w - 2 * L.barX


	L.polyCadre = arrondi(L.w, L.h, L.r)
	L.polyVerre = arrondi(L.w - 2 * b, L.h - 2 * b, L.r - b)
	L.polyEtiq = arrondi(L.etiqW, L.etiqH, L.etiqH / 2)
	return L
end



local function ombre(x, y, w, h, r)
	local etalement, dy = K(26), K(14)
	local n = #OMBRES
	for i = n, 1, -1 do
		local col = OMBRES[i]
		if col.a > 0 then
			local g = etalement * i / n
			draw.RoundedBox(r + g, x - g, y + dy - g, w + 2 * g, h + 2 * g, col)
		end
	end
end


local function confettis(a, x, y, temps)
	local P, L = a.parts, a.mise
	if #P.confettis == 0 or temps < 0.3 then return end
	draw.NoTexture()
	local chute = K(230)
	for _, c in ipairs(P.confettis) do
		local age = temps - 0.3 - c.retard
		if age >= 0 then
			local periode = c.duree + c.repos
			local p = (age % periode) / c.duree
			if p <= 1 then
				local al = (p < 0.06 and p / 0.06 or (p > 0.8 and (1 - p) / 0.2 or 1)) * 255
				local px = x + c.x * L.w + K(c.dx) * p
				local py = y + K(c.y) + chute * p
				local flip = math.abs(math.cos(p * c.flip * math.pi))
				surface.SetDrawColor(c.c.r, c.c.g, c.c.b, al)
				surface.DrawTexturedRectRotated(px, py, math.max(1, K(c.w) * flip), K(c.h), c.rot * p)
			end
		end
	end
end


local function bulles(a, x, y, temps, st)
	local P, L = a.parts, a.mise
	if #P.bulles == 0 or not MAT.lueur then return end
	surface.SetMaterial(MAT.lueur)
	for _, bu in ipairs(P.bulles) do
		local p = ((temps + bu.decal) % bu.duree) / bu.duree
		local al = p < 0.25 and p / 0.25 * 0.7 or (1 - p) / 0.75 * 0.7
		local s = K(bu.s) * (0.6 + 0.4 * p)
		local cx = x + bu.x * L.w
		local cy = y + L.h - K(2) - K(110) * p
		surface.SetDrawColor(st.a.r, st.a.g, st.a.b, al * 230)
		surface.DrawTexturedRect(cx - s * 1.3, cy - s * 1.3, s * 2.6, s * 2.6)
		surface.SetDrawColor(255, 255, 255, al * 200)
		surface.DrawTexturedRect(cx - s * 0.45, cy - s * 0.45, s * 0.9, s * 0.9)
	end
end


local function etincelles(a, x, y, temps)
	local P, L = a.parts, a.mise
	if #P.etincelles == 0 then return end
	for _, e in ipairs(P.etincelles) do
		local p = ((temps + e.decal) % e.duree) / e.duree
		local sc = math.sin(p * math.pi)
		if sc > 0.02 then
			local cx, cy = x + e.fx * L.w, y + e.fy * L.h
			local d = K(e.s) * sc
			imageCentre("lueur", cx, cy, d * 2.8, e.c, 150 * sc)
			imageCentre("etincelle", cx, cy, d, e.c, 255 * sc, -90 * p)
		end
	end
end




local TRANCHES = 14
local function titre(a, x, y, temps, revele, st)
	local L = a.mise
	local x0, w = x + L.tx, L.titreL
	if w <= 0 or revele <= 0 then return end
	local haut, bas = y + L.titreHaut, y + L.titreBas
	local marge = K(6)
	local fin = revele >= 1 and (x0 + w + marge) or (x0 + w * revele)
	surface.SetFont("KvnAnnAdmin.Titre")


	render.SetScissorRect(math.floor(x0 - marge), math.floor(haut), math.ceil(fin), math.ceil(bas + K(3)), true)
	surface.SetTextColor(0, 0, 0, 90)
	for i = 1, #L.titre do
		surface.SetTextPos(x0, y + L.titreY[i] + K(2))
		surface.DrawText(L.titre[i])
	end

	if a.vide then

		surface.SetTextColor(TRES_FAIBLE.r, TRES_FAIBLE.g, TRES_FAIBLE.b, TRES_FAIBLE.a)
		for i = 1, #L.titre do
			surface.SetTextPos(x0, y + L.titreY[i])
			surface.DrawText(L.titre[i])
		end
		render.SetScissorRect(0, 0, 0, 0, false)
		return
	end

	local p = (temps % 3.6) / 3.6
	local eclat = p < 0.45 and (-0.25 + p / 0.45 * 1.5) or nil
	for t = 0, TRANCHES - 1 do
		local sx0 = t == 0 and (x0 - marge) or (x0 + math.floor(w * t / TRANCHES))
		local sx1 = t == TRANCHES - 1 and (x0 + w + marge) or (x0 + math.floor(w * (t + 1) / TRANCHES))
		if sx0 >= fin then break end
		sx1 = math.min(sx1, fin)
		local f = (t + 0.5) / TRANCHES
		local r, g, b
		if f < 0.3 then r, g, b = CRAIE.r, CRAIE.g, CRAIE.b else r, g, b = melange(CRAIE, st.t, (f - 0.3) / 0.7) end
		if eclat then
			local s = math.max(0, 1 - math.abs(f - eclat) / 0.12) * 0.9
			if s > 0 then r, g, b = r + (255 - r) * s, g + (255 - g) * s, b + (255 - b) * s end
		end
		render.SetScissorRect(math.floor(sx0), math.floor(haut), math.ceil(sx1), math.ceil(bas), true)
		surface.SetTextColor(r, g, b, 255)
		for i = 1, #L.titre do
			surface.SetTextPos(x0, y + L.titreY[i])
			surface.DrawText(L.titre[i])
		end
	end
	render.SetScissorRect(0, 0, 0, 0, false)
end



local function dessiner(a, x, y, reste, temps)
	local L = a.mise
	local st = a.style
	local A, B = st.a, st.b
	local b = L.bord
	local alarme = st.fx == "alarme"


	confettis(a, x, y, temps)
	ombre(x, y, L.w, L.h, L.r)
	local respire = alarme and (0.5 - 0.5 * math.cos(temps * math.pi / 0.55)) or (0.5 - 0.5 * math.cos(temps * math.pi / 2.6))
	local halo = (0.26 + 0.29 * respire) * 255
	if MAT.lueur then
		image("lueur", x - L.w * 0.12, y - L.h * 0.75, L.w * 0.72, L.h * 2.5, A.r, A.g, A.b, halo)
		image("lueur", x + L.w * 0.40, y - L.h * 0.75, L.w * 0.72, L.h * 2.5, B.r, B.g, B.b, halo)
	end


	stencilDebut()
	masque(L.polyCadre, x, y, 1)
	masque(L.polyVerre, x + b, y + b, 2)


	dedans(1, true)
	degrade(x, y, L.w, L.h, A, B)
	if alarme then
		local bat = 0.5 - 0.5 * math.cos(temps * 2 * math.pi / 1.1)
		surface.SetDrawColor(255, 255, 255, 150 * bat)
		surface.DrawRect(x, y, L.w, L.h)
	end


	dedans(2)
	local vx, vy, vw, vh = x + b, y + b, L.w - 2 * b, L.h - 2 * b
	surface.SetDrawColor(PROFOND.r, PROFOND.g, PROFOND.b, 255)
	surface.DrawRect(vx, vy, vw, vh)
	image("degrade_haut", vx, vy, vw, vh * 0.7, VERRE_HAUT.r, VERRE_HAUT.g, VERRE_HAUT.b, 255)
	image("degrade", vx, vy, vw * 0.6, vh, st.lavis.r, st.lavis.g, st.lavis.b, st.lavis.a)

	if MAT.bande then
		image("bande", vx + K(18), vy, vw - K(36), math.max(1, K(1)), 255, 255, 255, 90)
	end
	bulles(a, x, y, temps, st)

	local pr = (temps % 4.5) / 1.575
	if pr <= 1 and MAT.bande then
		surface.SetMaterial(MAT.bande)
		surface.SetDrawColor(255, 255, 255, 34)
		surface.DrawTexturedRectRotated(x + L.w * (-0.3 + 1.55 * pr), y + L.h / 2, K(120), L.h * 2.2, -22)
	end

	local eclair = temps > 0.25 and math.Clamp(1 - (temps - 0.25) / 0.6, 0, 1) or 0
	if eclair > 0 then
		surface.SetDrawColor(255, 255, 255, 128 * eclair)
		surface.DrawRect(vx, vy, vw, vh)
	end
	stencilFin()



	local pd = L.pastD
	local cx, cy = x + L.pastX + pd / 2, y + L.pastY + pd / 2
	for i = 0, 1 do
		local p = ((temps + i) % 2) / 2
		imageCentre("anneau", cx, cy, pd * (1 + 0.9 * p), A, 180 * (1 - p))
	end
	if temps > 0.35 and temps < 1.5 then
		local p = (temps - 0.35) / 1.15
		imageCentre("anneau", cx, cy, pd * (1 + 2.4 * sortieCube(p)), BLANC, 230 * (1 - p))
	end
	local sc
	if temps < 0.25 then sc = 0.3
	elseif temps < 0.65 then sc = 0.3 + 0.88 * lisse((temps - 0.25) / 0.4)
	elseif temps < 0.95 then sc = 1.18 - 0.18 * lisse((temps - 0.65) / 0.3)
	else sc = 1 end
	local d = pd * sc
	imageCentre("lueur", cx, cy, d * 1.9, A, 150)
	if MAT.disque then
		imageCentre("disque", cx, cy, d, B, 255)
		imageCentre("disque_degrade", cx, cy, d, A, 255)
		imageCentre("brillant", cx, cy, d, BLANC, 110)
	else
		draw.RoundedBox(d / 2, cx - d / 2, cy - d / 2, d, d, A)
	end
	local ico = MAT[st.ico]
	if ico then
		local di = L.icoD * sc
		surface.SetMaterial(ico)
		surface.SetDrawColor(PROFOND.r, PROFOND.g, PROFOND.b, 255)
		surface.DrawTexturedRect(cx - di / 2, cy - di / 2, di, di)
	end


	local ex, ey = x + L.tx, y + L.etiqY
	imageCentre("lueur", ex + L.etiqW / 2, ey + L.etiqH / 2, L.etiqW * 1.6, A, 70)
	degradeArrondi(L.etiqH / 2, ex, ey, L.etiqW, L.etiqH, A, B)
	local E = L.etiq
	surface.SetFont("KvnAnnAdmin.Etiquette")
	surface.SetTextColor(PROFOND.r, PROFOND.g, PROFOND.b, 255)
	for i = 1, #E.c do
		surface.SetTextPos(ex + L.etiqPad + E.x[i], y + L.etiqTexteY)
		surface.DrawText(E.c[i])
	end


	if a.staff then
		draw.RoundedBox(L.pilH / 2, x + L.pilX, y + L.pilY, L.pilW, L.pilH, st.pilule)
		surface.SetFont("KvnAnnAdmin.Pastille")
		surface.SetTextColor(A.r, A.g, A.b, 255)
		surface.SetTextPos(x + L.pilX + L.pilPad, y + L.pilTexteY)
		surface.DrawText(PIL_TEXTE)
	end


	surface.SetFont("KvnAnnAdmin.Auteur")
	surface.SetTextColor(FAIBLE.r, FAIBLE.g, FAIBLE.b, FAIBLE.a)
	surface.SetTextPos(x + L.auteurX, y + L.auteurY)
	surface.DrawText(L.auteur)


	titre(a, x, y, temps, sortieCube((temps - 0.6) / 0.7), st)
	if #L.msg > 0 then
		local m = sortieCube((temps - 1) / 0.5)
		if m > 0 then
			surface.SetFont("KvnAnnAdmin.Message")
			surface.SetTextColor(MESSAGE.r, MESSAGE.g, MESSAGE.b, MESSAGE.a * m)
			local dy = math.Round((1 - m) * K(6))
			for i = 1, #L.msg do
				surface.SetTextPos(x + L.tx, y + L.msgY[i] + dy)
				surface.DrawText(L.msg[i])
			end
		end
	end


	local bx, by, bw, bh = x + L.barX, y + L.barY, L.barW, L.barH
	local rb = bh / 2
	draw.RoundedBox(rb, bx, by, bw, bh, PISTE)
	local plein = math.floor(bw * math.Clamp(reste, 0, 1))
	if plein >= 2 then
		draw.RoundedBox(rb, bx, by, plein, bh, A)
		if MAT.degrade and plein > 2 * rb then
			surface.SetMaterial(MAT.degrade)
			surface.SetDrawColor(B.r, B.g, B.b, 255)

			local f = plein / bw
			surface.DrawTexturedRectUV(bx + rb, by, plein - 2 * rb, bh, 1 - rb / bw, 0, 1 - f + rb / bw, 1)
		end
		local tx, ty = bx + plein, by + bh / 2
		imageCentre("lueur", tx, ty, K(26), B, 220)
		imageCentre("disque", tx, ty, K(9), BLANC, 255)
	end


	etincelles(a, x, y, temps)
end


H.MettreEnPage = mettreEnPage
H.Dessiner = dessiner



H.File = H.File or {}
local FILE_MAX = 6
local PEREMPTION = 180
local ARRIVEE, SORTIE = 0.55, 0.35



local function construire(d, vide, graine)
	local a = {
		staff = d.staff == true,
		ton = math.Clamp(math.floor(tonumber(d.ton) or H.TonDefaut), 1, #H.Tons),
		titre = H.Nettoyer(d.titre, H.TitreMax),
		message = H.Nettoyer(d.message, H.MessageMax),
		duree = math.Clamp(math.floor(tonumber(d.duree) or H.DureeDefaut), 5, 60),
		recu = RealTime(), vu = 0, vide = vide,
	}
	a.style = styleDe(a.staff, a.ton)
	local auteur, grade = H.Nettoyer(d.auteur, 32), H.Nettoyer(d.grade, 32)
	a.signature = grade ~= "" and (auteur .. " · " .. grade) or auteur
	if a.titre == "" then return nil end
	a.parts = tirer(a.style, graine or math.floor(SysTime() * 1000))
	a.mise = mettreEnPage(a)
	return a
end

function H.Ajouter(d)
	local a = construire(d)
	if not a then return end
	if #H.File >= FILE_MAX then table.remove(H.File, 1) end
	H.File[#H.File + 1] = a
	H.EcrireChat(a)
end

N.Recevoir("kvn.annadmin.diffuser", function(d) H.Ajouter(d) end)





local function debuter(a)
	local p = LocalPlayer()
	for _, son in ipairs(a.style.sons) do
		if file.Exists("sound/" .. son, "GAME") then
			if IsValid(p) then p:EmitSound(son, 0, 100, 0.55, CHAN_AUTO) end
			break
		end
	end
end



local function ecrireChat(a)
	local suite = a.message ~= "" and (" : " .. a.message) or ""
	chat.AddText(a.style.a, "[" .. a.style.nom .. "] ", CRAIE, a.titre, MESSAGE, suite, FAIBLE, "  (" .. a.signature .. ")")
end
H.EcrireChat = ecrireChat



local Menu = { staff = false, ton = H.TonDefaut, duree = H.DureeDefaut, titre = "", message = "", refus = nil, refusFin = 0,
	attente = nil, depuis = 0 }
H.Menu = Menu

local cvHud = GetConVar("cl_drawhud")



local function libre()
	if IsValid(Menu.fen) then return false end
	if cvHud and not cvHud:GetBool() then return false end
	local G = KAVEN.Guide
	if G and G.VoieLibre then return G.VoieLibre() end
	local p = LocalPlayer()
	return IsValid(p) and p:Alive() and not gui.IsGameUIVisible()
end


local function dessinerSur(a, x, y, reste, temps)
	local bon, err = pcall(dessiner, a, x, y, reste, temps)
	render.SetStencilEnable(false)
	render.OverrideColorWriteEnable(false, false)
	render.SetScissorRect(0, 0, 0, 0, false)
	return bon, err
end

local NOM_ZONE = "annonce_admin"
local derniere = RealTime()
local vis = 0


hook.Add("PostDrawHUD", "kaven_annonces_admin", function()
	local a = H.Courante
	if not a and H.File[1] == nil then return end
	local maintenant = RealTime()
	local dt = math.Clamp(maintenant - derniere, 0, 0.1)
	derniere = maintenant
	local ok = libre()

	if not a then
		if not ok then return end
		while H.File[1] do
			local s = table.remove(H.File, 1)
			if maintenant - s.recu <= PEREMPTION then a = s break end
		end
		if not a then return end
		H.Courante = a
		vis = 1
		debuter(a)
	end


	if ok then a.vu = a.vu + dt end
	vis = math.Approach(vis, ok and 1 or 0, dt * 6)
	if a.vu >= a.duree then H.Courante = nil return end
	if vis <= 0.01 then return end

	a.mise = a.mise or mettreEnPage(a)
	local L = a.mise
	local x = math.floor((ScrW() - L.w) / 2)
	local haut = math.floor(K(24))

	local Z = KAVEN.Zones
	if Z and Z.Sous then
		haut = Z.Sous(NOM_ZONE, x, haut, L.w, L.h, Z.RANG.annonce_admin, math.floor(K(8)))
		Z.Poser(NOM_ZONE, x, haut, L.w, L.h, Z.RANG.annonce_admin)
	end

	a.haut = a.haut and (a.haut + (haut - a.haut) * (1 - math.exp(-dt * 12))) or haut

	local entree = rebond(a.vu / ARRIVEE)
	local sortie = math.Clamp((a.duree - a.vu) / SORTIE, 0, 1)
	local y = math.Round(a.haut - (1 - entree) * (L.h + K(60)) - (1 - sortie) * K(14))

	surface.SetAlphaMultiplier(math.Clamp(a.vu / 0.15, 0, 1) * sortie * vis)

	local reste = 1 - math.Clamp((a.vu - 0.9) / math.max(1, a.duree - 0.9 - SORTIE), 0, 1)
	local bon, err = dessinerSur(a, x, y, reste, a.vu)
	surface.SetAlphaMultiplier(1)
	if not bon then
		ErrorNoHalt("[KAVEN] annonces du staff : " .. tostring(err) .. "\n")
		H.Courante = nil
	end
end)



if KAVEN.Zones and KAVEN.Zones.RANG then KAVEN.Zones.RANG.annonce_admin = KAVEN.Zones.RANG.annonce_admin or 11 end



local fen

local function styleMenu() return styleDe(Menu.staff, Menu.ton) end

local function fermer()
	if IsValid(fen) then

		if IsValid(fen.kvnTitre) then Menu.titre = fen.kvnTitre:GetText() end
		if IsValid(fen.kvnMessage) then Menu.message = fen.kvnMessage:GetText() end
		fen:Remove()
	end
	fen, Menu.fen = nil, nil
end
H.FermerMenu = fermer



local function apercu()
	if H.ApercuMise then return H.ApercuMise end
	local p = LocalPlayer()
	local R = KAVEN.Roles
	local titre = H.Nettoyer(Menu.titre, H.TitreMax)
	local a = construire({
		staff = Menu.staff,
		ton = Menu.ton,
		titre = titre ~= "" and titre or "Ton titre ici",
		message = Menu.message,
		auteur = IsValid(p) and (p.SteamName and p:SteamName() or p:Nick()) or "",
		grade = (R and R.Grade and IsValid(p)) and R.Grade(p).nom or "",
		duree = Menu.duree,
	}, titre == "", (Menu.staff and 5 or Menu.ton) * 7919)
	H.ApercuMise = a
	return a
end


local function rejouer() Menu.depuis = RealTime() H.ApercuMise = nil end



local Q1 = { { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 }, { x = 0, y = 0 } }
local Q2 = { Q1[4], Q1[3], Q1[2], Q1[1] }
local function trait(x1, y1, x2, y2, ep, col)
	local dx, dy = x2 - x1, y2 - y1
	local l = math.sqrt(dx * dx + dy * dy)
	if l <= 0 then return end
	local nx, ny = -dy / l * ep / 2, dx / l * ep / 2
	Q1[1].x, Q1[1].y = x1 + nx, y1 + ny
	Q1[2].x, Q1[2].y = x2 + nx, y2 + ny
	Q1[3].x, Q1[3].y = x2 - nx, y2 - ny
	Q1[4].x, Q1[4].y = x1 - nx, y1 - ny
	draw.NoTexture()
	surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)
	surface.DrawPoly(Q1)
	surface.DrawPoly(Q2)
end

local function bouton(parent, x, y, w, h, peindre, clic)
	local b = vgui.Create("DButton", parent)
	b:SetText("")
	b:SetPos(x, y)
	b:SetSize(w, h)
	b.Paint = peindre
	b.DoClick = function() surface.PlaySound("garrysmod/ui_click.wav") clic() end
	return b
end

local function longueur(s)
	local n = 0
	for i = 1, #s do
		local c = string.byte(s, i)
		if c < 0x80 or c >= 0xC0 then n = n + 1 end
	end
	return n
end



local function champ(parent, x, y, w, h, police, multiligne, max, initial, exemple, quand)
	local cadre = vgui.Create("DPanel", parent)
	cadre:SetPos(x, y)
	cadre:SetSize(w, h)
	cadre.Paint = function(self, cw, chh)
		draw.RoundedBox(U(12), 0, 0, cw, chh, LISERE)
		draw.RoundedBox(U(12) - U(2), U(2), U(2), cw - U(4), chh - U(4), PROFOND)
	end
	local e = vgui.Create("DTextEntry", cadre)
	e:SetFont(police)
	e:SetMultiline(multiligne)
	e:SetDrawLanguageID(false)
	e:SetText(initial or "")


	if multiligne then
		e:SetPos(U(16) - 3, U(14) - 3)
		e:SetSize(w - 2 * U(16) + 6, h - 2 * U(14) + 6)
	else
		e:SetPos(U(16) - 3, U(2))
		e:SetSize(w - 2 * U(16) + 6, h - U(4))
	end
	e.Paint = function(self)
		if self:GetText() == "" and exemple then


			self.kvnPeint = true
			self:SetText(exemple)
			self:DrawTextEntryText(TRES_FAIBLE, SELECTION, CRAIE)
			self:SetText("")
			self.kvnPeint = nil
			return
		end
		self:DrawTextEntryText(CRAIE, SELECTION, CRAIE)
	end
	e.OnChange = function(self)
		if self.kvnPeint then return end
		local t = self:GetText()
		local propre = string.gsub(t, "[\r\n\t]", " ")
		if longueur(propre) > max then propre = H.Couper(propre, max) end
		if propre ~= t then
			local caret = self:GetCaretPos()
			self:SetText(propre)
			self:SetCaretPos(math.min(caret, longueur(propre)))
		end
		quand(propre)
	end

	local base = e.OnKeyCodeTyped
	e.OnKeyCodeTyped = function(self, code)
		if code == KEY_ENTER or code == KEY_PAD_ENTER then
			if self.kvnSuivant and IsValid(self.kvnSuivant) then self.kvnSuivant:RequestFocus() end
			return true
		end
		if base then return base(self, code) end
	end
	cadre.kvnEntree = e
	return e, cadre
end

local function envoyer()
	if not IsValid(fen) then return end
	if Menu.attente and RealTime() < Menu.attente then return end
	local titre = H.Nettoyer(fen.kvnTitre:GetText(), H.TitreMax)
	if titre == "" then
		Menu.refus, Menu.refusFin = "Écris d'abord un titre.", RealTime() + 3
		surface.PlaySound("buttons/button10.wav")
		fen.kvnTitre:RequestFocus()
		return
	end
	Menu.attente = RealTime() + 5
	N.Envoyer("kvn.annadmin.envoyer", {
		staff = Menu.staff, titre = titre,
		message = H.Nettoyer(fen.kvnMessage:GetText(), H.MessageMax),
		duree = Menu.duree,
		ton = Menu.ton,
	})
end

local function ouvrirMenu()
	policesMenu()
	if IsValid(fen) then fen:MakePopup() return end
	if IsValid(H.Fenetre) then H.Fenetre:Remove() end
	rejouer()
	Menu.attente, Menu.refus = nil, nil



	local W, Hc, P = U(600), U(688), U(26)
	local interieur = W - 2 * P

	fen = vgui.Create("EditablePanel")
	H.Fenetre, Menu.fen = fen, fen
	fen:SetSize(ScrW(), ScrH())
	fen:SetPos(0, 0)
	fen:MakePopup()
	fen.Paint = function(self, w, h)
		surface.SetDrawColor(VOILE.r, VOILE.g, VOILE.b, VOILE.a)
		surface.DrawRect(0, 0, w, h)
		local a = apercu()
		if not a then return end
		local L = a.mise
		local temps = RealTime() - Menu.depuis
		local x = math.floor((w - L.w) / 2)
		local y = math.floor(K(24)) - math.Round((1 - rebond(temps / ARRIVEE)) * (L.h + K(60)))
		local bon, err = dessinerSur(a, x, y, 1, temps)
		if not bon then ErrorNoHalt("[KAVEN] apercu de l'annonce : " .. tostring(err) .. "\n") end
		draw.SimpleText(Menu.staff and "Aperçu : ce que verra le staff en ligne" or "Aperçu : ce que verra tout le serveur",
			"KvnAnnAdminM.Aide", w / 2, math.floor(K(24)) + L.h + U(16), FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	end

	local carte = vgui.Create("EditablePanel", fen)
	carte:SetSize(W, Hc)
	carte:SetPos(math.floor((ScrW() - W) / 2), ScrH() - Hc - U(40))
	fen.kvnCarte = carte


	local yEntete = P
	local ySeg = yEntete + U(44) + U(16)
	local yAide = ySeg + U(60) + U(8)
	local yStyle = yAide + U(17) + U(16)
	local yPuces = yStyle + U(18) + U(6)
	local yTitre = yPuces + U(48) + U(16)
	local yChampT = yTitre + U(18) + U(6)
	local yMsg = yChampT + U(46) + U(16)
	local yChampM = yMsg + U(18) + U(6)
	local hChampM = U(3 * 17 * 1.35 + 28)
	local yDuree = yChampM + hChampM + U(16)
	local yBoutons = Hc - P - U(52)
	local yVide = yDuree + U(44) + U(16)

	carte.Paint = function(self, w, h)
		draw.RoundedBox(U(20), 0, 0, w, h, LISERE)
		draw.RoundedBox(U(20) - U(2), U(2), U(2), w - U(4), h - U(4), ENCRE)


		for i = 1, 2 do
			local cadre = i == 1 and fen.kvnCadreT or fen.kvnCadreM
			local e = IsValid(cadre) and cadre.kvnEntree
			if IsValid(e) and e:HasFocus() then
				local cx, cy = cadre:GetPos()
				local cw, chh = cadre:GetSize()
				draw.RoundedBox(U(12) + U(3), cx - U(3), cy - U(3), cw + U(6), chh + U(6), TURQ)
				draw.RoundedBox(U(12) + U(1), cx - U(1), cy - U(1), cw + U(2), chh + U(2), ENCRE)
			end
		end
		draw.SimpleText("Faire une annonce", "KvnAnnAdminM.Titre", P, yEntete + U(22), CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		draw.RoundedBox(U(14), P, ySeg, interieur, U(60), PROFOND)
		draw.SimpleText(Menu.staff and "Seul le staff en ligne la voit, en or." or "Tout le serveur la voit en haut de l’écran.",
			"KvnAnnAdminM.Aide", P, yAide, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

		draw.SimpleText("Style", "KvnAnnAdminM.Etiquette", P, yStyle, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		if Menu.staff then

			draw.RoundedBox(U(12), P, yPuces, interieur, U(48), PROFOND)
			draw.SimpleText("Une annonce au staff a toujours son style : or, avec un bouclier.", "KvnAnnAdminM.Aide",
				P + interieur / 2, yPuces + U(24), FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
		draw.SimpleText("Titre", "KvnAnnAdminM.Etiquette", P, yTitre, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		draw.SimpleText("Message", "KvnAnnAdminM.Etiquette", P, yMsg, FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
		local nt, nm = longueur(Menu.titre), longueur(Menu.message)
		draw.SimpleText(nt .. "/" .. H.TitreMax, "KvnAnnAdminM.Compteur", w - P, yTitre + U(2), nt >= H.TitreMax and OR or TRES_FAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		draw.SimpleText(nm .. "/" .. H.MessageMax, "KvnAnnAdminM.Compteur", w - P, yMsg + U(2), nm >= H.MessageMax and OR or TRES_FAIBLE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP)
		draw.SimpleText("Durée", "KvnAnnAdminM.Etiquette", P, yDuree + U(22), FAIBLE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

		if Menu.refus and RealTime() < Menu.refusFin then
			draw.SimpleText(Menu.refus, "KvnAnnAdminM.Etiquette", w / 2, (yVide + yBoutons) / 2 - U(8), ALERTE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end

	bouton(carte, W - P - U(44), yEntete, U(44), U(44), function(self, w, h)
		draw.RoundedBox(U(12), 0, 0, w, h, self:IsHovered() and DOUX_SURVOL or DOUX)
		local d = U(5)
		trait(w / 2 - d, h / 2 - d, w / 2 + d, h / 2 + d, math.max(1.5, 2 * u), CRAIE)
		trait(w / 2 + d, h / 2 - d, w / 2 - d, h / 2 + d, math.max(1.5, 2 * u), CRAIE)
	end, fermer)


	local lo = math.floor((interieur - U(12) - U(6)) / 2)
	for i, cible in ipairs({ { false, "Joueurs", TURQ }, { true, "Staff", OR } }) do
		bouton(carte, P + U(6) + (i - 1) * (lo + U(6)), ySeg + U(6), lo, U(48), function(self, w, h)
			if Menu.staff == cible[1] then
				draw.RoundedBox(U(10), 0, 0, w, h, cible[3])
				draw.SimpleText(cible[2], "KvnAnnAdminM.Onglet", w / 2, h / 2, PROFOND, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				if self:IsHovered() then draw.RoundedBox(U(10), 0, 0, w, h, DOUX) end
				draw.SimpleText(cible[2], "KvnAnnAdminM.Onglet", w / 2, h / 2, FAIBLE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end, function()
			if Menu.staff ~= cible[1] then Menu.staff = cible[1] rejouer() end
		end)
	end



	local np = #H.Tons
	local lp = math.floor((interieur - (np - 1) * U(8)) / np)
	for i = 1, np do
		local st = styleDe(false, i)
		local b = bouton(carte, P + (i - 1) * (lp + U(8)), yPuces, lp, U(48), function(self, w, h)
			if Menu.staff then return end
			local choisi = Menu.ton == i
			if choisi then
				degradeArrondi(U(12), 0, 0, w, h, st.a, st.b)
			else
				draw.RoundedBox(U(12), 0, 0, w, h, self:IsHovered() and FAIBLE or BORD_PUCE)
				draw.RoundedBox(U(12) - U(2), U(2), U(2), w - U(4), h - U(4), PROFOND)
			end
			surface.SetFont("KvnAnnAdminM.Puce")
			local tw = surface.GetTextSize(st.nom)
			local d = U(20)
			local gx = math.floor((w - d - U(7) - tw) / 2)
			local ico = MAT[st.ico]
			if ico then
				surface.SetMaterial(ico)
				local c = choisi and PROFOND or st.a
				surface.SetDrawColor(c.r, c.g, c.b, 255)
				surface.DrawTexturedRect(gx, math.floor((h - d) / 2), d, d)
			end
			draw.SimpleText(st.nom, "KvnAnnAdminM.Puce", gx + d + U(7), h / 2, choisi and PROFOND or CRAIE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		end, function()
			if Menu.ton ~= i then Menu.ton = i rejouer() end
		end)
		b.Think = function(self) self:SetVisible(not Menu.staff) end
	end


	local function change() H.ApercuMise = nil end
	fen.kvnTitre, fen.kvnCadreT = champ(carte, P, yChampT, interieur, U(46), "KvnAnnAdminM.Champ", false, H.TitreMax, Menu.titre,
		"Ex. : Event ce soir à 21h", function(t) Menu.titre = t change() end)
	fen.kvnMessage, fen.kvnCadreM = champ(carte, P, yChampM, interieur, hChampM, "KvnAnnAdminM.Zone", true, H.MessageMax, Menu.message,
		"Ex. : Course de voitures sur le port, 2 M$ pour le premier. Rendez-vous devant la mairie.",
		function(t) Menu.message = t change() end)
	fen.kvnTitre.kvnSuivant = fen.kvnMessage


	surface.SetFont("KvnAnnAdminM.Etiquette")
	local x = P + surface.GetTextSize("Durée") + U(10)
	for _, s in ipairs(H.Durees) do
		local texte = s .. " s"
		surface.SetFont("KvnAnnAdminM.Duree")
		local w = math.max(U(64), surface.GetTextSize(texte) + U(28) + U(4))
		bouton(carte, x, yDuree, w, U(44), function(self, bw, bh)
			local r = math.floor(bh / 2)
			if Menu.duree == s then
				local st = styleMenu()
				degradeArrondi(r, 0, 0, bw, bh, st.a, st.b)
				draw.SimpleText(texte, "KvnAnnAdminM.Duree", bw / 2, bh / 2, PROFOND, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			else
				draw.RoundedBox(r, 0, 0, bw, bh, self:IsHovered() and FAIBLE or BORD_PILULE)
				draw.RoundedBox(r - U(2), U(2), U(2), bw - U(4), bh - U(4), ENCRE)
				draw.SimpleText(texte, "KvnAnnAdminM.DureeOff", bw / 2, bh / 2, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			end
		end, function() Menu.duree = s H.ApercuMise = nil end)
		x = x + w + U(10)
	end


	local wa = math.floor((interieur - U(10)) / 3)
	bouton(carte, P, yBoutons, wa, U(52), function(self, w, h)
		draw.RoundedBox(U(14), 0, 0, w, h, self:IsHovered() and DOUX_SURVOL or DOUX)
		draw.SimpleText("Annuler", "KvnAnnAdminM.Annuler", w / 2, h / 2, CRAIE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end, fermer)
	bouton(carte, P + wa + U(10), yBoutons, interieur - wa - U(10), U(52), function(self, w, h)
		local st = styleMenu()
		local attente = Menu.attente and RealTime() < Menu.attente
		degradeArrondi(U(14), 0, 0, w, h, st.a, st.b)
		if self:IsHovered() and not attente then draw.RoundedBox(U(14), 0, 0, w, h, DOUX_SURVOL) end
		local texte = attente and "Envoi…" or (Menu.staff and "Prévenir le staff" or "Annoncer à tout le serveur")
		draw.SimpleText(texte, "KvnAnnAdminM.Bouton", w / 2, h / 2, PROFOND, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end, envoyer)

	fen.kvnTitre:RequestFocus()
	fen.kvnTitre:SetCaretPos(longueur(Menu.titre))
end
H.OuvrirMenu = ouvrirMenu


hook.Add("OnPauseMenuShow", "kaven_annonces_admin", function()
	if IsValid(fen) then
		fermer()
		return false
	end
end)



N.Recevoir("kvn.annadmin.menu", function() ouvrirMenu() end)

N.Recevoir("kvn.annadmin.reponse", function(d)
	Menu.attente = nil
	if d.ok then

		Menu.titre, Menu.message = "", ""
		if IsValid(fen) then fen.kvnTitre:SetText("") fen.kvnMessage:SetText("") end
		fermer()
		chat.AddText(TURQ, "[KAVEN] ", CRAIE, d.texte ~= "" and d.texte or "Annonce envoyée.")
	else
		Menu.refus, Menu.refusFin = d.texte ~= "" and d.texte or "Annonce refusée.", RealTime() + 3
		surface.PlaySound("buttons/button10.wav")
		if not IsValid(fen) then chat.AddText(ALERTE, "[KAVEN] ", CRAIE, Menu.refus) end
	end
end)


concommand.Add("kaven_annonce", function() N.Envoyer("kvn.annadmin.ouvrir", {}) end)



local DEMO = {
	{ cle = "annonce", titre = "Redémarrage à 6h00", message = "Le serveur redémarre dans 10 minutes. Range ta voiture et mets ton argent à la banque." },
	{ cle = "event", titre = "Course de voitures à 21h", message = "Départ devant la mairie. 2 M$ pour le premier, 500 000 $ pour le deuxième." },
	{ cle = "important", titre = "Le freekill, c'est 3 jours de ban", message = "Tuer sans raison RP est sanctionné tout de suite. Le règlement est sur le Discord." },
	{ cle = "cadeau", titre = "Salaires x2 jusqu'à 22h", message = "Merci d'être 80 ce soir ! Tous les salaires comptent double pendant une heure." },
	{ cle = "staff", titre = "Réunion staff dans 10 min", message = "Tout le monde sur le vocal Discord « Staff ». On parle de l'event de ce soir." },
}
concommand.Add("kaven_annonce_demo", function(_, _, args)
	local p = LocalPlayer()
	local nom = IsValid(p) and (p.SteamName and p:SteamName() or p:Nick()) or "Thomas"
	local voulu = string.lower(args[1] or "")
	for _, d in ipairs(DEMO) do
		if voulu == "" or voulu == d.cle then
			local def = H.TonParCle[d.cle]
			H.Ajouter({ staff = d.cle == "staff", ton = def and def.num or H.TonDefaut, titre = d.titre, message = d.message,
				duree = 10, auteur = nom, grade = "Fondateur" })
		end
	end
end, function(cmd)
	local l = {}
	for _, d in ipairs(DEMO) do l[#l + 1] = cmd .. " " .. d.cle end
	return l
end)

