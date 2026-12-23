-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_scn_planque.lua









local G = KvnGangs
local S = G.Scn
local P = S.Geo.planque
local T = P.trappe

local C = {}
S.Client = S.Client or {}
S.Client.planque = C

local DETAILS = 2600
local OUVRE = 0.9
local ANGLE_ABATTANT = 97
local SAC = "models/sterling/ajr_backpack.mdl"
local LIASSE = "models/props/cs_assault/money.mdl"
local SACS = { { 1.5, -10.5, 4 }, { 2.5, 10.8, -6 } }



local SONS = {
	metal = { "physics/metal/metal_box_scrape_rough_loop1.wav", "physics/metal/metal_box_impact_soft2.wav" },
	bois = { "physics/wood/wood_box_scrape_rough_loop1.wav", "physics/wood/wood_furniture_impact_soft1.wav" },
}

local function preparerEtagere(ent)
	if ent.kvnPret then return true end
	if ent:GetNW2Int("Graine", -1) < 0 then return false end
	local e = P.etageres[ent:GetNW2Int("Etagere", 1)] or P.etageres[1]
	ent.kvnGenre = e.metal and SONS.metal or SONS.bois
	ent.kvnEtape = ent:GetNW2Int("Etape", 0)

	local p = ent:GetPos()
	for _, t in ipairs(ents.FindByClass("kvn_casse_trappe")) do
		if t:GetPos():DistToSqr(p) < 80 * 80 then ent.kvnTrappe = t end
	end
	ent.kvnPret = true
	return true
end


local function glissade(u)
	u = math.Clamp(u, 0, 1)
	return math.Clamp(S.Lisse(u) + 0.014 * math.sin(u * 38) * math.sin(u * math.pi), 0, 1)
end

function C.PenserEtagere(ent)
	if not preparerEtagere(ent) then return end
	local et = ent:GetNW2Int("Etape", 0)
	if et == ent.kvnEtape then return end
	local avant = ent.kvnEtape
	ent.kvnEtape = et
	local recent = not S.Loin(ent, 2000)
	local s = S.Boucle(ent, "frotte", ent.kvnGenre[1], 72)
	if et == 1 and recent then
		if s then s:PlayEx(0.85, 92) end
	elseif et == 2 then
		if s then s:FadeOut(0.25) end
		if avant == 1 and recent then S.Son(ent, ent.kvnGenre[2], 74, 90, 1) end

		S.Oublier(ent)
	end
end

local vTmp, aTmp = Vector(), Angle()
function C.DessinerEtagere(ent)
	if not preparerEtagere(ent) or ent.kvnEtape ~= 1 then ent:DrawModel() return end
	local r = S.Fige(ent)
	local u = (CurTime() - ent:GetNW2Float("T0", CurTime())) / P.glisse
	local f = glissade(u)

	local d = -ent:GetNW2Int("Cote", 1) * ent:GetNW2Float("Glisse", 60) * f
	ent:SetRenderOrigin(S.VersMonde(r, 0, d, 0, vTmp))
	aTmp:SetUnpacked(r.ang.p, r.ang.y, r.ang.r + 1.2 * math.sin(u * 23) * math.sin(math.Clamp(u, 0, 1) * math.pi))
	ent:SetRenderAngles(aTmp)
	ent:DrawModel()
	ent:SetRenderOrigin(nil)
	ent:SetRenderAngles(nil)
end

local TXT_POUSSER, TXT_REPRENDRE = "Pousser l'étagère", "Reprendre la planque"
function C.InviteEtagere(ent, tr, e)
	if not ent.kvnPret then return nil end
	if ent.kvnEtape == 0 then return TXT_POUSSER, S.DUREES.pousser, true end
	local t = ent.kvnTrappe
	if ent.kvnEtape == 2 and IsValid(t) and t:GetNW2Float("Ouverte", 0) > 0 and e.action and not e.nous then
		return TXT_REPRENDRE, S.DureeReprise(), true
	end
	return nil
end



local ACIER = Color(70, 72, 76)
local ACIER_CLAIR = Color(140, 142, 146)
local BOIS_HAUT = Color(92, 70, 50)
local BOIS_BAS = Color(38, 29, 22)

local mg
local function construire()
	local g = {}
	local p2, l2 = T.p / 2, T.l / 2

	local c = S.Maillage()
	c:Boite(Vector(-p2 - 1.5, -l2 - 1.5, 0), Vector(p2 + 1.5, -l2, 0.5), ACIER)
	c:Boite(Vector(-p2 - 1.5, l2, 0), Vector(p2 + 1.5, l2 + 1.5, 0.5), ACIER)
	c:Boite(Vector(-p2 - 1.5, -l2, 0), Vector(-p2, l2, 0.5), ACIER)
	c:Boite(Vector(p2, -l2, 0), Vector(p2 + 1.5, l2, 0.5), ACIER)
	g.cadre = c:Fin()

	local a = S.Maillage()
	a:Boite(Vector(0, -l2, -0.6), Vector(T.p, l2, 0.6), color_white, nil, function(face)
		if face == "z+" then return { { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } } end
		return { { 0.01, 0.5 }, { 0.03, 0.5 }, { 0.03, 0.52 }, { 0.01, 0.52 } }
	end)
	g.abattant = a:Fin()

	local f = S.Maillage()
	for _, y in ipairs({ -l2 + 7, l2 - 9 }) do
		f:Boite(Vector(-0.8, y, 0.6), Vector(9, y + 2.2, 0.95), ACIER)
		f:Cylindre(Vector(0, y - 0.3, 0), Vector(0, 2.8, 0), 0.9, 8, ACIER_CLAIR, true)
	end
	local cx = T.p - 5
	f:Boite(Vector(cx - 1.6, -1.6, 0.6), Vector(cx + 1.6, 1.6, 0.9), ACIER)
	for i = 0, 9 do
		local a0, a1 = i / 10 * math.pi * 2, (i + 1) / 10 * math.pi * 2
		local p0 = Vector(cx + math.cos(a0) * 2.6, math.sin(a0) * 2.6, 1.25)
		local p1 = Vector(cx + math.cos(a1) * 2.6, math.sin(a1) * 2.6, 1.25)
		f:Cylindre(p0, p1 - p0, 0.33, 6, ACIER_CLAIR, false)
	end
	g.ferrures = f:Fin()

	local x0, x1, y0, y1, zh, zb = -p2, p2, -l2, l2, 0.3, -T.fond
	local zm = zb * 0.45
	local fo = S.Maillage(true)
	for _, bande in ipairs({ { zh, zm, BOIS_HAUT }, { zm, zb, BOIS_BAS } }) do
		local za, zz, col = bande[1], bande[2], bande[3]
		fo:Quad(Vector(x0, y0, za), Vector(x1, y0, za), Vector(x1, y0, zz), Vector(x0, y0, zz), Vector(0, 1, 0), col)
		fo:Quad(Vector(x1, y1, za), Vector(x0, y1, za), Vector(x0, y1, zz), Vector(x1, y1, zz), Vector(0, -1, 0), col)
		fo:Quad(Vector(x0, y1, za), Vector(x0, y0, za), Vector(x0, y0, zz), Vector(x0, y1, zz), Vector(1, 0, 0), col)
		fo:Quad(Vector(x1, y0, za), Vector(x1, y1, za), Vector(x1, y1, zz), Vector(x1, y0, zz), Vector(-1, 0, 0), col)
	end
	fo:Quad(Vector(x0, y0, zb), Vector(x1, y0, zb), Vector(x1, y1, zb), Vector(x0, y1, zb), Vector(0, 0, 1), Color(26, 21, 17))
	g.fosse = fo:Fin()

	local o = S.Maillage(true)
	o:Quad(Vector(x0, y0, zh), Vector(x1, y0, zh), Vector(x1, y1, zh), Vector(x0, y1, zh), Vector(0, 0, 1), color_white)
	g.ouverture = o:Fin()
	return g
end



local CLES_LIASSE, CLES_SAC = {}, {}
for i = 1, 2 * 10 do CLES_LIASSE[i] = "liasse" .. i end
for i = 1, 2 do CLES_SAC[i] = "sac" .. i end
local CHUTES = {}
for i = 1, 3 do CHUTES[i] = "physics/cardboard/cardboard_box_impact_soft" .. i .. ".wav" end

local function preparerTrappe(ent)
	if ent.kvnPret then return true end
	local graine = ent:GetNW2Int("Graine", -1)
	if graine < 0 then return false end
	mg = mg or construire()
	local r = S.Fige(ent)
	local h = S.Hasard(graine + 53)
	ent.kvnMatBois = S.Matiere("plancher", "de_cbble/woodfloor01")
	ent.kvnMatUni = S.Matiere("uni")
	ent.kvnMatFosse = S.Matiere("fosse")
	ent:SetRenderBounds(Vector(-60, -40, -T.fond - 4), Vector(30, 40, T.p + 6))
	ent.kvnPosLum = S.VersMonde(r, 0, 0, 24, Vector())
	ent.kvnCharniere = Vector(-T.p / 2, 0, 0.6)

	ent.kvnLiasses = {}
	local n = 0
	local fond = -T.fond
	for s, sac in ipairs(SACS) do
		local m = S.Modele(ent, CLES_SAC[s], SAC)
		if IsValid(m) then
			m:SetBodygroup(0, 1)
			S.Placer(ent, m, Vector(sac[1], sac[2], fond + 10.5), Angle(0, sac[3], 0))
		end
		for j = 0, P.liasses - 1 do
			n = n + 1
			local lx = sac[1] - 1.5 + (j % 2) * 3.4
			local ly = sac[2] + S.Entre(h, -0.8, 0.8)
			local lz = fond + 10.5 + 8 + math.floor(j / 2) * 2.1
			local liasse = S.Modele(ent, CLES_LIASSE[n], LIASSE)
			local pos = S.VersMonde(r, lx, ly, lz, Vector())
			if IsValid(liasse) then
				liasse:SetPos(pos)
				liasse:SetAngles(Angle(0, r.ang.y + sac[3] + S.Entre(h, -12, 12), 0))
			end
			ent.kvnLiasses[n] = { m = liasse, pos = pos, debut = 0 }
		end
	end
	ent.kvnRemplis = ent:GetNW2Int("Remplis", 0)
	ent.kvnOuverte = ent:GetNW2Float("Ouverte", 0)
	ent.kvnPret = true
	return true
end

function C.PenserTrappe(ent)
	if not preparerTrappe(ent) then return end
	local maintenant = CurTime()
	local o = ent:GetNW2Float("Ouverte", 0)
	if o ~= ent.kvnOuverte then
		ent.kvnOuverte = o
		if o > 0 and maintenant - o < 1 and not S.Loin(ent, 2000) then
			S.Son(ent, "doors/wood_move1.wav", 72, 105, 1)
			ent.kvnClaque = o + OUVRE * 0.82
		end
	end
	if ent.kvnClaque and maintenant >= ent.kvnClaque then
		ent.kvnClaque = nil
		S.Son(ent, "physics/wood/wood_plank_impact_hard1.wav", 72, 100, 0.9)
	end
	local n = ent:GetNW2Int("Remplis", 0)
	if n ~= ent.kvnRemplis then
		local t0 = ent:GetNW2Float("RemplisT", maintenant)
		for i = ent.kvnRemplis + 1, math.min(n, #ent.kvnLiasses) do
			ent.kvnLiasses[i].debut = (i == n and maintenant - t0 < 1) and t0 or 0
		end
		if n > ent.kvnRemplis and maintenant - t0 < 1 then S.Son(ent, CHUTES[math.random(#CHUTES)], 62, 110, 0.6) end
		ent.kvnRemplis = n
	end
end



local mAbattant = Matrix()



local function dessinerFosse(ent, r, lum, maintenant)
	render.ClearStencil()
	render.SetStencilEnable(true)
	render.SetStencilWriteMask(255)
	render.SetStencilTestMask(255)
	render.SetStencilReferenceValue(1)
	render.SetStencilCompareFunction(STENCIL_ALWAYS)
	render.SetStencilPassOperation(STENCIL_REPLACE)
	render.SetStencilFailOperation(STENCIL_KEEP)
	render.SetStencilZFailOperation(STENCIL_KEEP)
	render.OverrideColorWriteEnable(true, false)
	render.OverrideDepthEnable(true, false)
	S.Dessiner(mg.ouverture, ent.kvnMatUni, r.m, 1)
	render.OverrideDepthEnable(false)
	render.OverrideColorWriteEnable(false)
	render.SetStencilCompareFunction(STENCIL_EQUAL)
	render.SetStencilPassOperation(STENCIL_KEEP)
	render.ClearBuffersObeyStencil(8, 6, 5, 255, true)
	S.Dessiner(mg.fosse, ent.kvnMatFosse, r.m, lum * 0.8)
	local l = ent.kvnModeles
	if l then
		for i = 1, 2 do
			local m = l[CLES_SAC[i]]
			if IsValid(m) then m:DrawModel() end
		end
		for i = 1, math.min(ent.kvnRemplis, #ent.kvnLiasses) do
			local q = ent.kvnLiasses[i]
			if IsValid(q.m) then
				if q.debut > 0 then
					local u = (maintenant - q.debut) / 0.35
					if u < 1 then
						vTmp:SetUnpacked(q.pos.x, q.pos.y, q.pos.z + 14 * (1 - u * u))
						q.m:SetPos(vTmp)
					else
						q.debut = 0
						q.m:SetPos(q.pos)
					end
				end
				q.m:DrawModel()
			end
		end
	end
	render.SetStencilEnable(false)
	render.ClearStencil()
end

function C.DessinerTrappe(ent)
	if not preparerTrappe(ent) or S.Loin(ent, DETAILS) then return end
	local r = S.Fige(ent)
	local maintenant = CurTime()
	local lum = S.Lumiere(ent, ent.kvnPosLum)
	S.Dessiner(mg.cadre, ent.kvnMatUni, r.m, lum)
	local o = ent.kvnOuverte
	local angle = 0
	if o > 0 then
		angle = ANGLE_ABATTANT * S.Rebond((maintenant - o) / OUVRE)
		if angle > 1 then dessinerFosse(ent, r, lum, maintenant) end
	end
	mAbattant:Set(r.m)
	mAbattant:Translate(ent.kvnCharniere)
	aTmp:SetUnpacked(-angle, 0, 0)
	mAbattant:Rotate(aTmp)
	S.Dessiner(mg.abattant, ent.kvnMatBois, mAbattant, lum)
	S.Dessiner(mg.ferrures, ent.kvnMatUni, mAbattant, lum)
end

local TXT_OUVRIR = "Ouvrir la trappe"
function C.InviteTrappe(ent, tr, e)
	if not ent.kvnPret or ent:GetNW2Int("Libre", 0) ~= 1 then return nil end
	if ent.kvnOuverte <= 0 then
		if e.action then return nil end
		return TXT_OUVRIR, S.DUREES.trappe, true
	end
	if e.action and not e.nous then return TXT_REPRENDRE, S.DureeReprise(), true end
	return nil
end

