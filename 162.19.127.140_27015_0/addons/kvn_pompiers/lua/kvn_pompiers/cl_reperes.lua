-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_reperes.lua











local C = KvnPompiers.Config
local D = KvnPompiers.Dessin

local function H() return KvnPolice and KvnPolice.Hud end

local CRAIE = Color(244, 247, 243)
local CLAIR = Color(255, 154, 139)
local ETIQUETTE = Color(7, 17, 27, 224)
local CONTOUR = Color(7, 17, 27)

local MG_REPERE, MG_DISQUE, MG_ETIQ = { 10, 10, 10, 8 }, { 4, 4, 4, 6 }, { 2, 2, 2, 2 }
local ZX0, ZX1, ZY0, ZY1 = 480, 1440, 150, 860
local RAYON = 340
local MAX = 4




local cibles = {}
local prochaine = 0
local function majCibles(maintenant)
	if maintenant < prochaine then return cibles end
	prochaine = maintenant + 0.25
	for k in pairs(cibles) do cibles[k] = nil end
	for ent in pairs(KvnPompiers.Feux or {}) do
		if IsValid(ent) and ent:GetNW2Int("kvnp_fin", 0) == 0 then
			local voiture = ent:GetNW2Int("kvnp_genre", 1) == 2
			local pos, nom
			if voiture then
				local v = ent:GetNW2Entity("kvnp_veh")
				pos = IsValid(v) and (v:WorldSpaceCenter() + Vector(0, 0, 70)) or (ent:GetPos() + Vector(0, 0, 70))
				nom = "Voiture en feu"
			else
				local lieu = KvnPompiers.Lieu(ent:GetNW2String("kvnp_lieu", ""))
				pos = lieu and (lieu.repere + Vector(0, 0, 40)) or ent:GetPos()
				nom = lieu and lieu.nom or "Incendie"
			end
			cibles[#cibles + 1] = { ent = ent, pos = pos, nom = nom, icone = voiture and "ic_voiture" or "ic_flamme" }
		end
	end
	local moi = LocalPlayer():GetPos()
	table.sort(cibles, function(a, b) return a.pos:DistToSqr(moi) < b.pos:DistToSqr(moi) end)
	return cibles
end



local function largeurEtiquette(h, nom, dist, css)
	return 12 + h.Largeur(nom, "gras", css) + 8 + h.Largeur(dist, "titre", 14) + 12
end

local function etiquette(h, x, y, u, nom, dist, css)
	local w = largeurEtiquette(h, nom, dist, css)
	local ht = 4 + h.Normale("gras", css) + 4
	h.Boite(x, y, w * u, ht * u, 12 * u, ETIQUETTE)
	local ligne = y + (4 + h.LigneDeBase("gras", css, h.Normale("gras", css))) * u
	local wn = h.Texte(nom, "gras", css, x + 12 * u, ligne, CRAIE, 0, u)
	h.Texte(dist, "titre", 14, x + 12 * u + wn + 8 * u, ligne, CLAIR, 0, u)
end


local function dessinerRepere(ox, oy, u, d)
	local h = H()
	local cx = ox + d.w / 2 * u
	h.Cercle(cx, oy + 23 * u + 4 * u, 23 * u, Color(0, 0, 0, 90))
	local m = D.Mat.pastille
	if m then
		surface.SetMaterial(m)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(cx - 23 * u, oy, 46 * u, 46 * u)
	end
	local ic = D.Mat[d.icone]
	if ic then
		surface.SetMaterial(ic)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(cx - 13 * u, oy + 10 * u, 26 * u, 26 * u)
	end
	etiquette(h, cx - d.we / 2 * u, oy + (46 + 9) * u, u, d.nom, d.dist, 15)
	h.RectDegrade(cx - 1.5 * u, oy + (46 + 9 + d.he + 5) * u, 3 * u, 30 * u, Color(255, 110, 80, 230), Color(255, 110, 80, 0))
end

local function dessinerDisque(ox, oy, u, d)
	local h = H()
	h.Cercle(ox + 25 * u, oy + 28 * u, 25 * u, CONTOUR)
	local m = D.Mat.disque_rouge
	if m then
		surface.SetMaterial(m)
		surface.SetDrawColor(255, 255, 255, 255)
		surface.DrawTexturedRect(ox, oy, 50 * u, 50 * u)
	end
end

local function dessinerFleche(ox, oy, u)
	local m = D.Mat.ic_fleche
	if not m then return end
	surface.SetMaterial(m)
	surface.SetDrawColor(255, 255, 255, 255)
	surface.DrawTexturedRect(ox, oy, 26 * u, 26 * u)
end

local function dessinerEtiquette(ox, oy, u, d)
	etiquette(H(), ox, oy, u, d.nom, d.dist, 14)
end



local etats = {}
local function etat(i)
	local e = etats[i]
	if not e then e = {} etats[i] = e end
	return e
end
local NOMS = {}
for i = 1, MAX do NOMS[i] = { r = "pomp_repere_" .. i, d = "pomp_fl_disque_" .. i, e = "pomp_fl_etiq_" .. i } end
local FLECHE = {}


local function ondes(x, y, k, maintenant, alpha)
	local m = D.Mat.anneau
	if not m then return end
	surface.SetMaterial(m)
	for j = 0, 1 do
		local t = ((maintenant * 0.75) + j * 0.5) % 1
		local r = (24 + 26 * t) * k
		surface.SetDrawColor(255, 100, 70, (1 - t) * (1 - t) * 150 * alpha)
		surface.DrawTexturedRect(x - r, y - r, r * 2, r * 2)
	end
end

local function poser(h, i, t, distU, k, oeil, av, dr, ha, cx, cy, maintenant)
	local e = etat(i)
	local dist = KvnPompiers.Distance(distU)
	if e.nomSource ~= t.nom or e.dist ~= dist or e.icone ~= t.icone then
		e.nomSource, e.dist, e.icone = t.nom, dist, t.icone
		e.nom = h.Tronquer(t.nom or "", "gras", 15, 240)
		e.version = (e.version or 0) + 1
		e.we = largeurEtiquette(h, e.nom, dist, 15)
		e.he = 4 + h.Normale("gras", 15) + 4
		e.w = math.max(80, e.we)
		e.haut = 46 + 9 + e.he + 5 + 30
		e.we14 = largeurEtiquette(h, e.nom, dist, 14)
		e.he14 = 4 + h.Normale("gras", 14) + 4
	end

	local alpha = math.Clamp((distU - C.Repere.procheMasque) / 340, 0, 1)
	if alpha <= 0 then return end
	local ecran = t.pos:ToScreen()
	local sx, sy = ecran.x / k, ecran.y / k
	if ecran.visible and sx >= ZX0 and sx <= ZX1 and sy >= ZY0 and sy <= ZY1 then
		ondes(ecran.x, ecran.y - (e.haut - 23) * k, k, maintenant, alpha)
		local sp = h.Sprite(NOMS[i].r, e, e.version, e.w, e.haut, MG_REPERE, dessinerRepere, e)
		h.Poser(sp, ecran.x - e.w / 2 * k, ecran.y - e.haut * k, alpha)
		return
	end

	local dir = t.pos - oeil
	local x, y, z = dir:Dot(dr), -dir:Dot(ha), dir:Dot(av)
	if z < 0 and math.abs(x) < 1 and math.abs(y) < 1 then y = 1 end
	local theta = math.atan2(y, x)
	local ca, sa = math.cos(theta), math.sin(theta)
	local dx, dy = cx + ca * RAYON * k, cy + sa * RAYON * k
	local spd = h.Sprite(NOMS[i].d, "d", 0, 50, 50, MG_DISQUE, dessinerDisque, e)
	h.Poser(spd, dx - 25 * k, dy - 25 * k, alpha)
	local spf = h.Sprite("pomp_fleche", FLECHE, 0, 26, 26, MG_ETIQ, dessinerFleche, FLECHE)
	h.PoserTourne(spf, dx - 13 * k, dy - 13 * k, alpha, dx, dy, math.deg(theta))
	local we, he = e.we14, e.he14
	local ex, ey
	if math.abs(ca) >= 0.35 then
		ex = ca >= 0 and (dx + (25 + 10) * k) or (dx - (25 + 10 + we) * k)
		ey = dy - he / 2 * k
	else
		ex = dx - we / 2 * k
		ey = sa > 0 and (dy + (25 + 8) * k) or (dy - (25 + 8 + he) * k)
	end
	local spe = h.Sprite(NOMS[i].e, e, e.version, we, he, MG_ETIQ, dessinerEtiquette, e)
	h.Poser(spe, ex, ey, alpha)
end

local function couche(maintenant)
	if not KvnPompiers.EnService() then return end
	if next(KvnPompiers.Feux or {}) == nil then return end
	local h = H()
	local p = LocalPlayer()
	if not IsValid(p) then return end
	local liste = majCibles(maintenant)
	if #liste == 0 then return end
	local k = h.k
	local oeil = EyePos()
	local ang = EyeAngles()
	local av, dr, ha = ang:Forward(), ang:Right(), ang:Up()
	local moi = p:GetPos()
	local cx, cy = h.W / 2, h.Hh / 2
	for i, t in ipairs(liste) do
		if i > MAX then break end
		poser(h, i, t, moi:Distance(t.pos), k, oeil, av, dr, ha, cx, cy, maintenant)
	end
end

local function brancher()
	local h = H()
	if not (h and h.Couche) then return false end
	h.Couche("pompiers_reperes", 16, couche)
	return true
end
if not brancher() then hook.Add("InitPostEntity", "KvnPompiers_Reperes", function() brancher() end) end

