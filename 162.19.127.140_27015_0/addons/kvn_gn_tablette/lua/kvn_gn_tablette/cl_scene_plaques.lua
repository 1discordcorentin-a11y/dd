-- oink.industries
-- lua source: addons/kvn_gn_tablette/lua/kvn_gn_tablette/cl_scene_plaques.lua









KvnGnTab = KvnGnTab or {}
KvnGnTab.Scene = KvnGnTab.Scene or {}
local S = KvnGnTab.Scene
S.Plaques = S.Plaques or {}
local Pl = S.Plaques

local C
local function calcul()
	C = C or KvnGnTab.SceneCalcul
	return C
end







local INTER = { fort = { "Inter SemiBold", 400 }, gras = { "Inter", 700 }, moyen = { "Inter Medium", 400 } }
local SEGOE = { fort = { "Segoe UI Semibold", 400 }, gras = { "Segoe UI Bold", 400 }, moyen = { "Segoe UI", 400 } }
local POLICES = {}
local jeu, cellule



local function choisir()
	if jeu then return end
	local essai = "Intervention 0123456789 mwMW"
	surface.CreateFont("KvnGnTabScene_essai_inter", { font = "Inter SemiBold", size = 40, weight = 400, antialias = true, extended = true })
	surface.CreateFont("KvnGnTabScene_essai_rien", { font = "Kvn Police Absente", size = 40, weight = 400, antialias = true, extended = true })
	surface.SetFont("KvnGnTabScene_essai_inter")
	local a = surface.GetTextSize(essai)
	surface.SetFont("KvnGnTabScene_essai_rien")
	local b = surface.GetTextSize(essai)
	if a ~= b then jeu, cellule = INTER, 1.21 else jeu, cellule = SEGOE, 1.33 end
	S.PoliceNom = (jeu == INTER) and "Inter" or "Segoe UI"
end


function S.FamillePolice(famille)
	choisir()
	local f = jeu[famille] or jeu.fort
	return f[1], f[2], cellule
end


function S.Police(famille, px)
	px = math.max(8, math.floor(px + 0.5))
	local t = POLICES[famille]
	if not t then t = {} POLICES[famille] = t end
	local nom = t[px]
	if nom then return nom end
	local f, graisse, c = S.FamillePolice(famille)
	nom = "KvnGnTabScene_" .. famille .. "_" .. px
	surface.CreateFont(nom, { font = f, size = math.floor(px * c + 0.5), weight = graisse, antialias = true, extended = true })
	t[px] = nom
	return nom
end


function S.PolicesVider()
	jeu, cellule, POLICES = nil, nil, {}
end


local function CELLULE()
	choisir()
	return cellule
end

local function K(r, g, b, a) return S.Corrigee(r, g, b, a) end
local FOND_PLAQUE = K(10, 16, 30, 240)
local BORD_PLAQUE = K(54, 70, 104, 255)
local BLANC = K(255, 255, 255, 255)
local ENCRE = K(8, 13, 24, 255)
local GRIS = K(178, 190, 212, 255)
local VERT = K(84, 214, 140, 255)
local AMBRE = K(255, 196, 92, 255)
local LIBRE = K(132, 150, 184, 255)
local TRAIT = K(255, 255, 255, 70)
local COUL, COUL_DOUCE = {}, {}
local function couleurs()
	if COUL[1] then return end
	for i, k in ipairs(S.COULEURS) do
		COUL[i] = K(k[1], k[2], k[3], 255)
		COUL_DOUCE[i] = K(k[1], k[2], k[3], 120)
	end
end

local ROLES_REPLI = { chef_colonne = "Chef de colonne", bouclier = "Bouclier", belier = "Bélier", assaut = "Assaut",
	appui = "Appui", tireur = "Tireur d'élite", medecin = "Médecin" }

local function libelleRole(id)
	if id == nil or id == "" then return "" end
	local cfg = KvnGnTab.Config
	local roles = cfg and (cfg.Roles or cfg.roles)
	if istable(roles) then
		for _, r in pairs(roles) do
			if istable(r) and r.id == id and r.nom then return tostring(r.nom) end
		end
		if isstring(roles[id]) then return roles[id] end
	end
	return ROLES_REPLI[id] or tostring(id)
end

local function rogner(s, n)
	s = tostring(s or "")
	if utf8 and utf8.len and (utf8.len(s) or 0) > n then
		local fin = utf8.offset(s, n) or #s
		return string.sub(s, 1, fin - 1) .. "…"
	end
	return s
end



local kTextes = -1
local function largeur(police, t)
	if t == "" then return 0 end
	surface.SetFont(police)
	return (surface.GetTextSize(t))
end

local RANGS = { "1", "2", "3", "4", "5", "6", "7", "8" }

local function mesurer(p, k)
	p.nom = p.nom or "Agent"
	p.w1 = largeur(S.Police("fort", 14 * k), p.nom)
	p.w2 = largeur(S.Police("moyen", 11.5 * k), p.ligne2)
	local vous = p.estMoi and (largeur(S.Police("gras", 10 * k), "VOUS") + 14 * k) or 0
	p.wVous = vous
	p.w = math.floor(42 * k + math.max(p.w1 + (vous > 0 and (vous + 6 * k) or 0), p.w2) + 12 * k)
	p.h = math.floor(40 * k)
end

local function ligne2(p)
	local role = p.roleNom or ""
	if p.enPlace then
		p.ligne2 = (role ~= "" and (role .. " · ") or "") .. "en place"
	elseif p.dM and p.dM >= 0 then
		p.ligne2 = (role ~= "" and (role .. " · ") or "") .. p.dM .. " m"
	else
		p.ligne2 = role ~= "" and role or "Affecté"
	end
end


function Pl.Textes()
	local E = S.E
	couleurs()
	local k = E.k
	kTextes = k
	for i = 1, E.nPersos do
		local p = E.persos[i]
		local a = p.agent
		local nom = a and ((isstring(a.code) and a.code ~= "" and a.code) or a.nom) or nil
		p.nom = rogner(nom or "Agent", 18)
		p.roleNom = libelleRole(p.role)
		p.rangTexte = RANGS[p.rang] or tostring(p.rang)
		p.dM = nil
		ligne2(p)
		mesurer(p, k)
	end
	for i = 1, E.nColonnes do
		local col = E.colonnes[i]
		col.titre = string.upper(col.nom)
		col.wTitre = largeur(S.Police("gras", 11 * k), col.titre)
	end
	for i = 1, E.nEntrees do
		local e = E.entrees[i]
		e.wNom = largeur(S.Police("fort", 12.5 * k), e.nom)
	end
end



local DIRECT = {}
local places = {}
local function positionDe(sid, moi)
	if sid == moi then
		local ply = LocalPlayer()
		if IsValid(ply) then
			local pos = ply:GetPos()
			return pos.x, pos.y, pos.z
		end
	end
	local t = KvnGnTab.Positions
	local p = t and t[sid]
	if not p then return nil end
	return tonumber(p.x or p[1]), tonumber(p.y or p[2]), tonumber(p.z or p[3])
end

local function suivreDirect(sid, moi, kl)
	local x, y, z = positionDe(sid, moi)
	local d = DIRECT[sid]
	if not x or not y or not z then
		if d then d.vu = false end
		return nil
	end
	if not d then
		d = { x = x, y = y, z = z, vu = true }
		DIRECT[sid] = d
		return d
	end
	if not d.vu or math.abs(x - d.x) > 600 or math.abs(y - d.y) > 600 then
		d.x, d.y, d.z = x, y, z
	else
		d.x, d.y, d.z = d.x + (x - d.x) * kl, d.y + (y - d.y) * kl, d.z + (z - d.z) * kl
	end
	d.vu = true
	return d
end



local function boite(r, x, y, w, h, c)
	draw.RoundedBox(r, math.floor(x), math.floor(y), math.floor(w), math.floor(h), c)
end

local function rond(cx, cy, d, c)
	local r = math.floor(d / 2)
	draw.RoundedBox(r, math.floor(cx - r), math.floor(cy - r), r * 2, r * 2, c)
end

local function texte(t, police, x, y, c)
	surface.SetFont(police)
	surface.SetTextColor(c.r, c.g, c.b, c.a)
	surface.SetTextPos(math.floor(x), math.floor(y))
	surface.DrawText(t)
end

local function texteCentre(t, police, cx, cy, c)
	surface.SetFont(police)
	local w, h = surface.GetTextSize(t)
	surface.SetTextColor(c.r, c.g, c.b, c.a)
	surface.SetTextPos(math.floor(cx - w / 2), math.floor(cy - h / 2))
	surface.DrawText(t)
end

local ordre = {}
local function trier(n)

	for i = 2, n do
		local p = ordre[i]
		local j = i - 1
		while j >= 1 and ordre[j].cle > p.cle do
			ordre[j + 1] = ordre[j]
			j = j - 1
		end
		ordre[j + 1] = p
	end
end

local function dessinerEntrees(c, ox, oy, k)
	local E = S.E
	local policeLettre = S.Police("gras", 15 * k)
	local n = E.nEntrees
	for i = 1, n do
		local e = E.entrees[i]
		e.visible = false

		if C.EntreeVisible(E.etage, e) then

			local sx, sy, prof = C.Projeter(c, e.x, e.y, e.z + 132)
			if prof > 1 and sx > -40 and sx < E.zw + 40 and sy > -40 and sy < E.zh + 40 then
				e.sx, e.sy, e.visible = sx, sy, true
				e.bx, e.by = C.Projeter(c, e.x, e.y, e.z + 60)

				local vx, vy = c.px - e.x, c.py - e.y
				local l = math.sqrt(vx * vx + vy * vy)
				e.derriere = l > 1 and ((math.cos(math.rad(e.cap)) * vx + math.sin(math.rad(e.cap)) * vy) / l) < -0.2
			end
		end
	end

	C.Ecarter(E.entrees, n, 38 * k, E.zw, E.zh)
	for i = 1, n do
		local e = E.entrees[i]
		if e.visible then
			local sx, sy = e.sx, e.sy
			local survol = (E.survol == i)
			local d = (survol and 40 or 32) * k
			local alpha = e.derriere and not survol and 120 or 255
			surface.SetDrawColor(255, 255, 255, e.derriere and 40 or 110)
			surface.DrawLine(math.floor(ox + sx), math.floor(oy + sy), math.floor(ox + e.bx), math.floor(oy + e.by))
			local fond = e.couleur and COUL[e.couleur] or BLANC
			surface.SetAlphaMultiplier(alpha / 255)
			rond(ox + sx, oy + sy, d + 4 * k, ENCRE)
			rond(ox + sx, oy + sy, d, fond)
			texteCentre(e.id, policeLettre, ox + sx, oy + sy, ENCRE)
			if survol then
				local pn = S.Police("fort", 12.5 * k)
				local w = (e.wNom or 60) + 20 * k
				boite(8, ox + sx + d / 2 + 8 * k, oy + sy - 14 * k, w, 28 * k, FOND_PLAQUE)
				texte(e.nom, pn, ox + sx + d / 2 + 18 * k, oy + sy - 14 * k + (28 * k - 12.5 * k * CELLULE()) / 2, BLANC)
			end
			surface.SetAlphaMultiplier(1)
		end
	end
end


local function dessinerColonnes(c, ox, oy, k)
	local E = S.E
	local police = S.Police("gras", 11 * k)
	for i = 1, E.nColonnes do
		local col = E.colonnes[i]
		if col.valide and col.titre and not col.cache then
			local a = col.ancre
			local x, y, z = a.x, a.y, a.z
			if not a.libre then x, y, z = C.Place(a, 1) end
			local sx, sy, prof = C.Projeter(c, x, y, z - 6)
			if prof > 1 and sx > 0 and sx < E.zw and sy > 0 and sy < E.zh then
				local w, h = (col.wTitre or 40) + 16 * k, 20 * k
				local choisie = col.id == E.colonneChoisie
				if choisie then boite(6, ox + sx - w / 2 - 2, oy + sy + 6 * k - 2, w + 4, h + 4, BLANC) end
				boite(6, ox + sx - w / 2, oy + sy + 6 * k, w, h, COUL[col.couleur])
				texteCentre(col.titre, police, ox + sx, oy + sy + 6 * k + h / 2, ENCRE)
			end
		end
	end
end

local function dessinerPlaque(p, ox, oy, k)
	local x, y = ox + p.plx, oy + p.ply
	local coul = COUL[p.col.couleur]
	if p.reduite then
		rond(ox + p.ax, oy + p.ay - 12 * k, 24 * k, ENCRE)
		rond(ox + p.ax, oy + p.ay - 12 * k, 20 * k, coul)
		texteCentre(p.rangTexte, S.Police("gras", 11 * k), ox + p.ax, oy + p.ay - 12 * k, ENCRE)
		return
	end
	local w, h = p.w, p.h
	boite(9, x - 1, y - 1, w + 2, h + 2, p.estMoi and BLANC or BORD_PLAQUE)
	boite(8, x, y, w, h, FOND_PLAQUE)
	rond(x + 21 * k, y + h / 2, 24 * k, coul)
	texteCentre(p.rangTexte, S.Police("gras", 12.5 * k), x + 21 * k, y + h / 2, ENCRE)
	local tx = x + 40 * k
	texte(p.nom, S.Police("fort", 14 * k), tx, y + 4 * k, BLANC)
	if p.estMoi then
		local vx = tx + p.w1 + 6 * k
		boite(5, vx, y + 7 * k, p.wVous, 14 * k, BLANC)
		texte("VOUS", S.Police("gras", 10 * k), vx + 7 * k, y + 7 * k + (14 * k - 10 * k * CELLULE()) / 2, ENCRE)
	end
	texte(p.ligne2, S.Police("moyen", 11.5 * k), tx, y + 21 * k, p.enPlace and VERT or GRIS)
end


function Pl.Dessiner()
	calcul()
	local E = S.E
	local c = E.camR
	if not c then return end
	couleurs()
	local k = E.k
	if k ~= kTextes then Pl.Textes() end
	local ox, oy = E.zx, E.zy
	render.SetScissorRect(ox, oy, ox + E.zw, oy + E.zh, true)

	dessinerEntrees(c, ox, oy, k)
	dessinerColonnes(c, ox, oy, k)


	local kl = 1 - math.exp(-10 * math.min(RealFrameTime(), 0.1))
	local change = false
	local n = 0
	for i = 1, E.nPersos do
		local p = E.persos[i]
		local d = suivreDirect(p.sid, E.moi, kl)
		local enPlace, dM = false, nil
		if d then
			enPlace = C.EnPlace(d.x, d.y, d.z, p.x, p.y, p.z)
			local dx, dy = d.x - p.x, d.y - p.y
			local m = C.Metres(math.sqrt(dx * dx + dy * dy))
			dM = m < 30 and math.floor(m + 0.5) or math.floor(m / 5 + 0.5) * 5
		end
		if enPlace ~= p.enPlace or dM ~= p.dM then
			if enPlace ~= p.enPlace then change = true end
			p.enPlace, p.dM = enPlace, dM
			ligne2(p)
			mesurer(p, k)
		end
		p.visible = false
		if not p.cache then
			local ax, ay, prof = C.Projeter(c, p.x, p.y, p.z + 84)
			local _, py = C.Projeter(c, p.x, p.y, p.z)
			if prof > 1 and ax > -60 and ax < E.zw + 60 and ay > -40 and ay < E.zh + 60 then
				p.ax, p.ay, p.prof, p.haut, p.visible = ax, ay, prof, py - ay, true
				p.sx, p.sy = ax, ay + (py - ay) * 0.35
				p.cle = (p.estMoi and 0 or ((p.col.id == E.colonneChoisie) and 1 or 2)) + math.min(prof, 90000) / 100000
				n = n + 1
				ordre[n] = p
			end

			if d and not enPlace then
				local lx, ly, lprof = C.Projeter(c, d.x, d.y, d.z + 36)
				if lprof > 1 then
					local hors
					lx, ly, hors = C.Ramener(lx, ly, E.zw, E.zh, 12 * k)
					if p.visible and not hors then
						surface.SetDrawColor(TRAIT.r, TRAIT.g, TRAIT.b, TRAIT.a)
						surface.DrawLine(math.floor(ox + lx), math.floor(oy + ly), math.floor(ox + ax), math.floor(oy + py))
					end
					rond(ox + lx, oy + ly, (hors and 12 or 16) * k, ENCRE)
					rond(ox + lx, oy + ly, (hors and 8 or 11) * k, COUL[p.col.couleur])
				end
			end
		end
	end
	for i = n + 1, #ordre do ordre[i] = nil end


	if E.mode == "inter" and istable(E.interVue) and istable(E.interVue.agents) then
		for cle, a in pairs(E.interVue.agents) do
			local sid = istable(a) and tostring(a.sid or cle) or nil
			if sid and not C.Affectation(E.interVue, sid) then
				local d = suivreDirect(sid, E.moi, kl)
				if d then
					local lx, ly, lprof = C.Projeter(c, d.x, d.y, d.z + 36)
					if lprof > 1 and lx > 0 and lx < E.zw and ly > 0 and ly < E.zh then
						rond(ox + lx, oy + ly, 12 * k, ENCRE)
						rond(ox + lx, oy + ly, 8 * k, LIBRE)
					end
				end
			end
		end
	end


	if n > 0 then
		trier(n)
		for i = 1, n do
			local p = ordre[i]

			p.petite = p.haut < 34 * k and not p.estMoi
		end
		C.Ranger(ordre, n, 4 * k, 3, E.zw, E.zh)
		for i = n, 1, -1 do dessinerPlaque(ordre[i], ox, oy, k) end
	end

	render.SetScissorRect(0, 0, 0, 0, false)

	if change then
		local t = {}
		for i = 1, E.nPersos do
			if E.persos[i].enPlace then t[E.persos[i].sid] = true end
		end
		places = t
		local P = KvnGnTab.Page
		if P and P.Evenement then P.Evenement("scene.places", { places = t }) end
	end
end


function Pl.AgentSous(mx, my)
	local E = S.E
	local k = E.k
	for i = 1, E.nPersos do
		local p = E.persos[i]
		if p.visible then
			if not p.reduite and p.plx and mx >= p.plx and mx <= p.plx + p.w and my >= p.ply and my <= p.ply + p.h then return p.sid end
			local dx, dy = mx - p.sx, my - p.sy
			if dx * dx + dy * dy <= (20 * k) * (20 * k) then return p.sid end
		end
	end
	return nil
end


function Pl.Places() return places end

