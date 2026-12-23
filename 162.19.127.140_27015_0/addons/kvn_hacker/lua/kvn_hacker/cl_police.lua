-- oink.industries
-- lua source: addons/kvn_hacker/lua/kvn_hacker/cl_police.lua








KvnHacker = KvnHacker or {}
local K = KvnHacker
local C = K.Config
local OP = K.OP
K.UI = K.UI or {}
local U = K.UI

local traces = {}
U.Traces = traces

local function versTelephone(tr)
	local Tel = KvnTel
	if not (Tel and Tel.VersPageSeul) then return end
	if tr and not tr.perdue then
		Tel.VersPageSeul("hacker_trace", { actif = true, x = math.Round(tr.b.x), y = math.Round(tr.b.y), reste = tr.reste })
	else
		Tel.VersPageSeul("hacker_trace", { actif = false })
	end
end

U.Recevoir[OP.TRACE] = function()
	local idx, pos, reste = net.ReadUInt(8), net.ReadVector(), net.ReadUInt(8)
	local tr = traces[idx]
	local t = RealTime()
	if not tr or tr.perdue then
		tr = { a = pos, b = pos, t = t }
		traces[idx] = tr
		if U.BrancherPolice then U.BrancherPolice() end
	else
		tr.a = U.PositionTrace(tr, t)
		tr.b, tr.t = pos, t
	end
	tr.reste = reste


	tr.fin = t + reste + 2

	if not tr.tel or t - tr.tel >= 0.9 then
		tr.tel = t
		versTelephone(tr)
	end
end

U.Recevoir[OP.TRACE_FIN] = function()
	local tr = traces[net.ReadUInt(8)]
	if tr and not tr.perdue then
		tr.perdue = RealTime()
		versTelephone(nil)
	end
end

local lerp = Vector(0, 0, 0)

function U.PositionTrace(tr, t)
	local f = math.Clamp((t - tr.t) * C.TraceHz, 0, 1)
	lerp:SetUnpacked(tr.a.x + (tr.b.x - tr.a.x) * f, tr.a.y + (tr.b.y - tr.a.y) * f, tr.a.z + (tr.b.z - tr.a.z) * f)
	return Vector(lerp.x, lerp.y, lerp.z)
end




local branche = false
function U.BrancherPolice()
	if branche then return end
	local P = KvnPolice
	local H = P and P.Hud
	if not (H and H.Couche and H.Sprite and H.Poser and H.C and H.Normale and H.LigneDeBase) then return end
	branche = true
	local Cp = H.C
	local G = {
		fond = Cp.corail, icone = "telephone", couleurIcone = Cp.contour, dist = Cp.corailClair, fleche = Cp.contour,
		halo = Color(240, 106, 90, 56), fil = Color(240, 106, 90, 230), filFin = Color(240, 106, 90, 0),
	}
	local ETIQUETTE = Color(7, 17, 27, 224)
	local function base(yHaut, lh, style, css) return yHaut + H.LigneDeBase(style, css, lh) end
	local function largeurEtiquette(nom, dist, css)
		local pad = css == 14 and 10 or 12
		return pad + H.Largeur(nom, "gras", css) + (dist ~= "" and (8 + H.Largeur(dist, "titre", 14)) or 0) + pad
	end
	local function etiquette(x, y, u, nom, dist, css, fond)
		local pad = css == 14 and 10 or 12
		local w = largeurEtiquette(nom, dist, css)
		local h = 4 + H.Normale("gras", css) + 4
		H.Boite(x, y, w * u, h * u, pad * u, fond)
		local ligne = y + base(4, H.Normale("gras", css), "gras", css) * u
		local wn = H.Texte(nom, "gras", css, x + pad * u, ligne, Cp.craie, 0, u)
		if dist ~= "" then H.Texte(dist, "titre", 14, x + pad * u + wn + 8 * u, ligne, G.dist, 0, u) end
	end
	local function repere(ox, oy, u, d)
		local cx, cy = ox + d.w / 2 * u, oy + 29 * u
		H.Cercle(cx, cy, 37 * u, G.halo)
		H.Cercle(cx, cy + 4 * u, 29 * u, Cp.contour)
		H.Cercle(cx, cy, 29 * u, Cp.contour)
		H.Cercle(cx, cy, 25 * u, G.fond)
		H.Icone(G.icone, cx - 12 * u, cy - 12 * u, 24 * u, 24 * u, G.couleurIcone)
		etiquette(cx - d.we / 2 * u, oy + (58 + 6) * u, u, d.nom, d.dist, 15, Cp.contour)
		H.RectDegrade(cx - 1.5 * u, oy + (58 + 6 + d.he + 6) * u, 3 * u, 34 * u, G.fil, G.filFin)
	end
	local function disque(ox, oy, u)
		local cx, cy = ox + 25 * u, oy + 25 * u
		H.Cercle(cx, cy + 3 * u, 25 * u, Cp.contour)
		H.Cercle(cx, cy, 25 * u, Cp.contour)
		H.Cercle(cx, cy, 22 * u, G.fond)
	end
	local function fleche(ox, oy, u) H.Icone("fleche", ox, oy, 22 * u, 22 * u, G.fleche) end
	local function etiq(ox, oy, u, d) etiquette(ox, oy, u, d.nom, d.dist, 14, ETIQUETTE) end

	local ZX0, ZX1, ZY0, ZY1, RAYON = 480, 1440, 150, 860, 340
	local MG_REPERE, MG_DISQUE, MG_FLECHE, MG_ETIQ = { 10, 10, 10, 8 }, { 2, 2, 2, 5 }, { 2, 2, 2, 2 }, { 2, 2, 2, 2 }
	local etats = {}

	local function poser(idx, nom, pos, distU, alpha, k, oeil, av, dr, ha, cx, cy)
		local e = etats[idx]
		if not e then e = {} etats[idx] = e end
		local dist = distU and H.Distance(distU) or ""
		if e.nomSource ~= nom or e.dist ~= dist then
			e.nomSource, e.dist, e.nom = nom, dist, nom
			e.version = (e.version or 0) + 1
			e.we, e.he = largeurEtiquette(nom, dist, 15), 4 + H.Normale("gras", 15) + 4
			e.w = math.max(74, e.we)
			e.haut = 58 + 6 + e.he + 6 + 34
			e.we14, e.he14 = largeurEtiquette(nom, dist, 14), 4 + H.Normale("gras", 14) + 4
		end
		local ecran = pos:ToScreen()
		local sx, sy = ecran.x / k, ecran.y / k
		if ecran.visible and sx >= ZX0 and sx <= ZX1 and sy >= ZY0 and sy <= ZY1 then
			H.Poser(H.Sprite("kvnhack_repere_" .. idx, e, e.version, e.w, e.haut, MG_REPERE, repere, e), ecran.x - e.w / 2 * k, ecran.y - e.haut * k, alpha)
			return
		end
		local dir = pos - oeil
		local x, y, z = dir:Dot(dr), -dir:Dot(ha), dir:Dot(av)
		if z < 0 and math.abs(x) < 1 and math.abs(y) < 1 then y = 1 end
		local theta = math.atan2(y, x)
		local ca, sa = math.cos(theta), math.sin(theta)
		local dx, dy = cx + ca * RAYON * k, cy + sa * RAYON * k
		H.Poser(H.Sprite("kvnhack_disque", "piratage", 0, 50, 50, MG_DISQUE, disque, e), dx - 25 * k, dy - 25 * k, alpha)
		if H.PoserTourne then
			H.PoserTourne(H.Sprite("kvnhack_fleche", G, 0, 22, 22, MG_FLECHE, fleche, G), dx - 11 * k, dy - 11 * k, alpha, dx, dy, math.deg(theta))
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
		H.Poser(H.Sprite("kvnhack_etiq_" .. idx, e, e.version, we, he, MG_ETIQ, etiq, e), ex, ey, alpha)
	end

	H.Couche("hacker_trace", 16, function()
		if next(traces) == nil or not H.EnService() then return end
		local p = LocalPlayer()
		if not IsValid(p) then return end
		local t = RealTime()
		local ang = EyeAngles()
		local moi = p:GetPos()
		for idx, tr in pairs(traces) do
			local alpha = 1
			if not tr.perdue and tr.fin and t > tr.fin then
				tr.perdue = t
				versTelephone(nil)
			end
			if tr.perdue then
				alpha = 1 - (t - tr.perdue) / 3
				if alpha <= 0 then traces[idx] = nil end
			end
			if alpha > 0 then
				local pos = U.PositionTrace(tr, t)
				local nom = tr.perdue and "Trace perdue" or ("Trace · " .. (tr.reste or 0) .. " s")
				poser(idx, nom, pos + Vector(0, 0, 40), not tr.perdue and moi:Distance(pos) or nil, alpha, H.k, EyePos(), ang:Forward(),
					ang:Right(), ang:Up(), H.W / 2, H.Hh / 2)
			end
		end
	end)
end

hook.Add("InitPostEntity", "KvnHacker_Police", function() timer.Simple(5, function() U.BrancherPolice() end) end)

