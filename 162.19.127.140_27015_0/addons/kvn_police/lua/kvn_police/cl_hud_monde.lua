-- oink.industries
-- lua source: addons/kvn_police/lua/kvn_police/cl_hud_monde.lua









if SERVER then return end

local K = KvnPolice
local H = K.Hud
local C = H.C

local ETIQUETTE = Color(7, 17, 27, 224)

local GENRES = {
	mission = { fond = C.bleu, icone = "telephone", couleurIcone = C.craie, dist = C.bleuClair, fleche = C.craie,
		halo = Color(61, 139, 255, 56), fil = Color(61, 139, 255, 230), filFin = Color(61, 139, 255, 0) },
	braquage = { fond = C.corail, icone = "sirene", couleurIcone = C.contour, dist = C.corailClair, fleche = C.contour,
		halo = Color(240, 106, 90, 56), fil = Color(240, 106, 90, 230), filFin = Color(240, 106, 90, 0) },
	convocation = { fond = C.jaune, icone = "megaphone", couleurIcone = C.contour, dist = C.jaune, fleche = C.contour,
		halo = Color(255, 209, 102, 56), fil = Color(255, 209, 102, 230), filFin = Color(255, 209, 102, 0) },
}

local function base(yHaut, lh, style, css) return yHaut + H.LigneDeBase(style, css, lh) end





local function largeurEtiquette(nom, dist, css)
	local pad = css == 14 and 10 or 12
	return pad + H.Largeur(nom, "gras", css) + 8 + H.Largeur(dist, "titre", 14) + pad
end

local function etiquette(x, y, u, nom, dist, couleur, css, fond)
	local pad = css == 14 and 10 or 12
	local w = largeurEtiquette(nom, dist, css)
	local h = 4 + H.Normale("gras", css) + 4
	H.Boite(x, y, w * u, h * u, pad * u, fond)
	local ligne = y + base(4, H.Normale("gras", css), "gras", css) * u
	local wn = H.Texte(nom, "gras", css, x + pad * u, ligne, C.craie, 0, u)
	H.Texte(dist, "titre", 14, x + pad * u + wn + 8 * u, ligne, couleur, 0, u)
end


local function dessinerRepere(ox, oy, u, d)
	local g = GENRES[d.type] or GENRES.mission
	local cx = ox + d.w / 2 * u
	local cy = oy + 29 * u
	H.Cercle(cx, cy, 37 * u, g.halo)
	H.Cercle(cx, cy + 4 * u, 29 * u, C.contour)
	H.Cercle(cx, cy, 29 * u, C.contour)
	H.Cercle(cx, cy, 25 * u, g.fond)
	H.Icone(g.icone, cx - 12 * u, cy - 12 * u, 24 * u, 24 * u, g.couleurIcone)
	etiquette(cx - d.we / 2 * u, oy + (58 + 6) * u, u, d.nom, d.dist, g.dist, 15, C.contour)
	H.RectDegrade(cx - 1.5 * u, oy + (58 + 6 + d.he + 6) * u, 3 * u, 34 * u, g.fil, g.filFin)
end


local function dessinerDisque(ox, oy, u, d)
	local g = GENRES[d.type] or GENRES.mission
	local cx, cy = ox + 25 * u, oy + 25 * u
	H.Cercle(cx, cy + 3 * u, 25 * u, C.contour)
	H.Cercle(cx, cy, 25 * u, C.contour)
	H.Cercle(cx, cy, 22 * u, g.fond)
	if H.Apercu then

		H.Icone("fleche", cx - 11 * u, cy - 11 * u, 22 * u, 22 * u, g.fleche, d.rot or 0)
	end
end

local function dessinerFleche(ox, oy, u, g)
	H.Icone("fleche", ox, oy, 22 * u, 22 * u, g.fleche)
end

local function dessinerEtiquette(ox, oy, u, d)
	local g = GENRES[d.type] or GENRES.mission
	etiquette(ox, oy, u, d.nom, d.dist, g.dist, 14, ETIQUETTE)
end



local MAX = 6
local NOMS_REPERE, NOMS_ETIQ, NOMS_DISQUE = {}, {}, {}
for i = 1, MAX do
	NOMS_REPERE[i], NOMS_ETIQ[i], NOMS_DISQUE[i] = "repere_" .. i, "fleche_etiquette_" .. i, "fleche_disque_" .. i
end
local NOMS_FLECHE = { mission = "fleche_claire", braquage = "fleche_sombre", convocation = "fleche_sombre" }
local MG_REPERE, MG_DISQUE, MG_FLECHE, MG_ETIQ = { 10, 10, 10, 8 }, { 2, 2, 2, 5 }, { 2, 2, 2, 2 }, { 2, 2, 2, 2 }

local etats = {}
local function etat(i)
	local e = etats[i]
	if not e then e = {} etats[i] = e end
	return e
end


local ZX0, ZX1, ZY0, ZY1 = 480, 1440, 150, 860
local RAYON = 340

local function poserRepere(i, t, pos, distU, k, oeil, av, dr, ha, cx, cy)
	local e = etat(i)
	local dist = H.Distance(distU)
	if e.nomSource ~= t.nom or e.dist ~= dist or e.type ~= t.type then
		e.nomSource, e.dist, e.type = t.nom, dist, t.type
		e.nom = H.Tronquer(t.nom or "", "gras", 15, 240)
		e.version = (e.version or 0) + 1
		e.we = largeurEtiquette(e.nom, dist, 15)
		e.he = 4 + H.Normale("gras", 15) + 4
		e.w = math.max(74, e.we)
		e.haut = 58 + 6 + e.he + 6 + 34
		e.we14 = largeurEtiquette(e.nom, dist, 14)
		e.he14 = 4 + H.Normale("gras", 14) + 4
	end
	local ecran = pos:ToScreen()
	local sx, sy = ecran.x / k, ecran.y / k
	if ecran.visible and sx >= ZX0 and sx <= ZX1 and sy >= ZY0 and sy <= ZY1 then
		local sp = H.Sprite(NOMS_REPERE[i], e, e.version, e.w, e.haut, MG_REPERE, dessinerRepere, e)
		H.Poser(sp, ecran.x - e.w / 2 * k, ecran.y - e.haut * k, 1)
		return
	end

	local dir = pos - oeil
	local x, y, z = dir:Dot(dr), -dir:Dot(ha), dir:Dot(av)
	if z < 0 and math.abs(x) < 1 and math.abs(y) < 1 then y = 1 end
	local theta = math.atan2(y, x)
	local ca, sa = math.cos(theta), math.sin(theta)
	local dx, dy = cx + ca * RAYON * k, cy + sa * RAYON * k
	e.rot = math.deg(theta)
	local g = GENRES[e.type] or GENRES.mission
	local spd = H.Sprite(NOMS_DISQUE[i], e.type, H.Apercu and math.floor(e.rot) or 0, 50, 50, MG_DISQUE, dessinerDisque, e)
	H.Poser(spd, dx - 25 * k, dy - 25 * k, 1)
	if not H.Apercu then
		local spf = H.Sprite(NOMS_FLECHE[e.type] or "fleche_sombre", g, 0, 22, 22, MG_FLECHE, dessinerFleche, g)
		H.PoserTourne(spf, dx - 11 * k, dy - 11 * k, 1, dx, dy, e.rot)
	end

	local we, he = e.we14, e.he14
	local ex, ey
	if math.abs(ca) >= 0.35 then
		ex = ca >= 0 and (dx + (25 + 10) * k) or (dx - (25 + 10 + we) * k)
		ey = dy - he / 2 * k
	else
		ex = dx - we / 2 * k
		ey = sa > 0 and (dy + (25 + 8) * k) or (dy - (25 + 8 + he) * k)
	end
	local spe = H.Sprite(NOMS_ETIQ[i], e, e.version, we, he, MG_ETIQ, dessinerEtiquette, e)
	H.Poser(spe, ex, ey, 1)
end

H.Couche("monde", 15, function(maintenant)
	if not H.EnService() then return end
	local cibles = H.Cibles()
	if #cibles == 0 then return end
	local p = LocalPlayer()
	if not IsValid(p) then return end
	local k = H.k
	local oeil = EyePos()
	local ang = EyeAngles()
	local av, dr, ha = ang:Forward(), ang:Right(), ang:Up()
	local moi = p:GetPos()
	local cx, cy = H.W / 2, H.Hh / 2
	for i, t in ipairs(cibles) do
		if i > MAX then break end
		local distU = moi:Distance(t.pos)

		if distU >= 150 or t.type == "convocation" then
			poserRepere(i, t, t.pos, distU, k, oeil, av, dr, ha, cx, cy)
		end
	end
end)

