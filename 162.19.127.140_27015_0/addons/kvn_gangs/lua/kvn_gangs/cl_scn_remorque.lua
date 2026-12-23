-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_scn_remorque.lua












local G = KvnGangs
local S = G.Scn
local R = S.Geo.remorque

local C = {}
S.Client = S.Client or {}
S.Client.remorque = C

local LOIN, DETAILS = 7000, 3000



local CH_G = Vector(-64.9, -190.6, 0)
local CH_D = Vector(64.4, -190.6, 0)
local Z0, Z1 = -55, 61
local EP = 2.2
local OUVERTURE = 255
local BARRES_G = { 30.7, 55.9 }
local BARRES_D = { -55.7, -30.8 }
local LEVIER_Z = -13
local PNEU = "models/props_vehicles/tire001b_truck.mdl"
local PNEUS = {
	Vector(-44, -140, -93.5), Vector(-57.5, -140, -93.5), Vector(44, -140, -93.5), Vector(57.5, -140, -93.5),
	Vector(-44, -90, -93.5), Vector(-57.5, -90, -93.5), Vector(44, -90, -93.5), Vector(57.5, -90, -93.5),
}
local CADENAS = "models/props_wasteland/prison_padlock001a.mdl"
local CADENAS_OUVERT = "models/props_wasteland/prison_padlock001b.mdl"
local CAISSE = "models/props_junk/wood_crate001a.mdl"
local CAISSE_DEMI = 20.2
local PLANCHER = -50
local VOL = 1.7


local ORDRE = { { 0, 1, -1 }, { 0, 1, 1 }, { 0, 0, -1 }, { 0, 0, 1 }, { 1, 1, -1 }, { 1, 1, 1 }, { 1, 0, -1 }, { 1, 0, 1 } }


local function uvPorte(xM, z)
	return 0.010 + (xM + 64.3) / 128 * 0.433, 0.537 + (67.7 - z) / 128 * 0.448
end



local GRIS = Color(58, 61, 66)
local GRIS_CLAIR = Color(140, 144, 150)
local NOIR = Color(24, 25, 27)
local ROUGE = Color(196, 38, 32)
local BLANC = Color(226, 228, 230)
local FEU = Color(255, 40, 28)
local ACIER = Color(168, 172, 178)

local mg
local function construire()
	local g = { panneau = {}, ferrures = {} }

	for _, cote in ipairs({ "g", "d" }) do
		local ch = cote == "g" and CH_G or CH_D
		local x0, x1
		if cote == "g" then x0, x1 = 0.5, -0.3 - ch.x else x0, x1 = 0.3 - ch.x, -0.5 end
		local p = S.Maillage()
		p:Boite(Vector(x0, -EP, Z0), Vector(x1, 0, Z1), color_white, nil, function(face, a, b, c, d)
			if face == "y-" or face == "y+" then
				local t = {}
				for i, q in ipairs({ a, b, c, d }) do
					local u, v = uvPorte(ch.x + q.x, q.z)
					t[i] = { u, v }
				end
				return t
			end
			return { { 0.2, 0.7 }, { 0.21, 0.7 }, { 0.21, 0.71 }, { 0.2, 0.71 } }
		end)
		g.panneau[cote] = p:Fin()

		local f = S.Maillage()
		for _, bx in ipairs(cote == "g" and BARRES_G or BARRES_D) do
			f:Cylindre(Vector(bx, -EP - 1.3, Z0 + 2), Vector(0, 0, Z1 - Z0 - 4), 0.95, 10, ACIER, true)
			for _, z in ipairs({ Z0 + 10, 4, Z1 - 10 }) do
				f:Boite(Vector(bx - 1.8, -EP - 2.6, z - 1.2), Vector(bx + 1.8, -EP, z + 1.2), GRIS_CLAIR)
			end
			f:Boite(Vector(bx - 2.2, -EP - 2.2, Z1 - 1), Vector(bx + 2.2, -EP + 0.2, Z1 + 2.5), GRIS)
			f:Boite(Vector(bx - 2.2, -EP - 2.2, Z0 - 2.5), Vector(bx + 2.2, -EP + 0.2, Z0 + 1), GRIS)
		end
		for _, z in ipairs({ -46, -16, 14, 44 }) do
			f:Cylindre(Vector(0, -1.1, z), Vector(0, 0, 7), 1.6, 10, GRIS_CLAIR, true)
		end
		g.ferrures[cote] = f:Fin()
	end

	local l = S.Maillage()
	l:Cylindre(Vector(0, 0, -2.2), Vector(0, 0, 4.4), 1.9, 10, GRIS_CLAIR, true)
	l:Boite(Vector(0, -0.6, -1.0), Vector(12.5, 0.6, 1.0), ACIER)
	l:Cylindre(Vector(12.5, 0, -2.6), Vector(0, 0, 5.2), 0.9, 8, NOIR, true)
	g.levier = l:Fin()

	local c = S.Maillage()
	for _, s in ipairs({ -1, 1 }) do
		c:Boite(Vector(s > 0 and 26 or -34, -188, -72.3), Vector(s > 0 and 34 or -26, 194, -60.3), GRIS)

		c:Boite(Vector(s > 0 and 38 or -64, -172, -66.5), Vector(s > 0 and 64 or -38, -60, -64.5), NOIR)
		c:Boite(Vector(s > 0 and 40 or -63, -173.2, -110), Vector(s > 0 and 63 or -40, -172, -66.5), NOIR)

		c:Boite(Vector(s > 0 and 58 or -60, -52, -92), Vector(s > 0 and 60 or -58, 104, -86), GRIS_CLAIR)
		for _, y in ipairs({ -40, 30, 98 }) do
			c:Boite(Vector(s > 0 and 34 or -59, y - 1, -88), Vector(s > 0 and 59 or -34, y + 1, -72), GRIS)
		end

		c:Boite(Vector(s > 0 and 35 or -40, 118, -108), Vector(s > 0 and 40 or -35, 123, -72.3), GRIS)
		c:Boite(Vector(s > 0 and 32 or -43, 114, -111), Vector(s > 0 and 43 or -32, 127, -108), NOIR)

		c:Boite(Vector(s > 0 and 44 or -54, -191, -88), Vector(s > 0 and 54 or -44, -188.5, -81), FEU)
	end
	for y = -170, 190, 48 do
		c:Boite(Vector(-26, y - 1.5, -70.3), Vector(26, y + 1.5, -62.3), GRIS)
	end

	for i = 0, 6 do
		local xa = -56 + i * 16
		c:Boite(Vector(xa, -190, -101), Vector(xa + 16, -186, -93), i % 2 == 0 and ROUGE or BLANC)
	end
	for _, x in ipairs({ -40, 36 }) do
		c:Boite(Vector(x, -189, -93), Vector(x + 4, -185, -72.3), GRIS)
	end
	g.chassis = c:Fin()
	return g
end



local CLES_CAISSE, CLES_PNEU = {}, {}
for i = 1, 8 do CLES_CAISSE[i] = "caisse" .. i CLES_PNEU[i] = "pneu" .. i end
local CHOCS = {}
for i = 1, 6 do CHOCS[i] = "physics/wood/wood_box_impact_hard" .. i .. ".wav" end

local function preparer(ent)
	if ent.kvnPret then return true end
	local graine = ent:GetNW2Int("Graine", -1)
	if graine < 0 then return false end
	mg = mg or construire()
	local r = S.Fige(ent)
	local v = S.VarianteRemorque(graine)
	ent.kvnV = v
	ent:SetRenderBounds(Vector(-150, -440, -125), Vector(150, 330, 125))
	ent.kvnPosLum = S.VersMonde(r, 0, -205, -30, Vector())
	ent.kvnMatPorte = S.Matiere("conteneur" .. v.conteneur, "models/props_wasteland/cargo_container0" .. (v.conteneur + 1))
	ent.kvnMatUni = S.Matiere("uni")

	local c = R.camions[v.camion]
	local cab = S.Modele(ent, "cabine", c.modele, v.peau)
	if IsValid(cab) then
		S.Placer(ent, cab, Vector(0, c.y, R.sol), angle_zero)
		for i, b in pairs(v.groupes) do cab:SetBodygroup(i, b) end
	end

	for i, p in ipairs(PNEUS) do
		local m = S.Modele(ent, CLES_PNEU[i], PNEU)
		if IsValid(m) then S.Placer(ent, m, p, angle_zero) end
	end

	local cad = S.Modele(ent, "cadenas", CADENAS)
	if IsValid(cad) then
		S.Placer(ent, cad, R.cadenas, Angle(0, 90, 0))
		ent.kvnCadenasAng = cad:GetAngles()
	end

	ent.kvnCaisses = {}
	for i, o in ipairs(ORDRE) do
		local cv = v.caisses[i]
		local dx, dy, dz = o[3] * 29 + cv.dx * 0.3, -166 + o[1] * 43, PLANCHER + CAISSE_DEMI + o[2] * 40.6
		local ox, oy = o[3] * 70 + cv.dx, -224 - math.floor((i - 1) / 2) * 38 + cv.dy
		local dehors = S.VersMonde(r, ox, oy, R.sol + CAISSE_DEMI, Vector())
		local tr = util.TraceLine({ start = dehors + Vector(0, 0, 40), endpos = dehors - Vector(0, 0, 60), mask = MASK_SOLID_BRUSHONLY })
		if tr.Hit and not tr.StartSolid then dehors.z = tr.HitPos.z + CAISSE_DEMI end
		local m = S.Modele(ent, CLES_CAISSE[i], CAISSE, cv.peau)
		ent.kvnCaisses[i] = {
			m = m, etat = "dedans", debut = -1,
			pDedans = S.VersMonde(r, dx, dy, dz, Vector()),
			pBord = S.VersMonde(r, dx, R.bout - 24, dz, Vector()),
			pDehors = dehors,
			lacet0 = r.ang.y, lacet = r.ang.y + cv.lacet,
		}
		if IsValid(m) then
			m:SetPos(ent.kvnCaisses[i].pDedans)
			m:SetAngles(Angle(0, r.ang.y, 0))
		end
	end
	ent.kvnSorties = ent:GetNW2Int("Sorties", 0)
	for i = 1, math.min(ent.kvnSorties, #ORDRE) do
		local cs = ent.kvnCaisses[i]
		cs.etat = "pose"
		if IsValid(cs.m) then cs.m:SetPos(cs.pDehors) cs.m:SetAngles(Angle(0, cs.lacet, 0)) end
	end
	ent.kvnImpacts = ent:GetNW2Int("Impacts", 0)

	ent.kvnEtape = ent:GetNW2Int("Etape", 0)
	ent.kvnEvenement = ent.kvnEtape == 1 and 99 or 1
	ent.kvnPret = true
	return true
end




local EVENEMENTS = {
	{ 0.0, "physics/metal/metal_box_break1.wav", 82, 108 },
	{ 0.22, "doors/latchunlocked1.wav", 76, 92 },
	{ 0.42, "doors/latchunlocked1.wav", 76, 80 },
	{ 0.6, "doors/heavy_metal_move1.wav", 82, 96 },
	{ 1.0, "doors/door_metal_rusty_move1.wav", 80, 88 },
	{ 2.78, "doors/heavy_metal_stop1.wav", 82, 102 },
	{ 3.18, "physics/metal/metal_box_impact_hard2.wav", 80, 88 },
}
local PORTE_D = { 0.6, 2.4 }
local PORTE_G = { 1.0, 2.4 }
local LEVIERS_D = { 0.18, 0.4 }
local LEVIERS_G = { 0.36, 0.4 }

local function angles(t)
	local d = S.Rebond((t - PORTE_D[1]) / PORTE_D[2]) * OUVERTURE
	local g = S.Rebond((t - PORTE_G[1]) / PORTE_G[2]) * OUVERTURE
	local ld = S.Lisse((t - LEVIERS_D[1]) / LEVIERS_D[2]) * 88
	local lg = S.Lisse((t - LEVIERS_G[1]) / LEVIERS_G[2]) * 88
	return g, d, lg, ld
end

local function briser(ent)

	local r = ent.kvnFige
	local p = S.VersMonde(r, R.cadenas.x, R.cadenas.y, R.cadenas.z, Vector())

	S.Etincelles(ent, p, Vector(-r.lx, -r.ly, 0.25), 18, 120)
	local pr = ents.CreateClientProp(CADENAS_OUVERT)
	if IsValid(pr) then
		pr:SetPos(p)
		pr:SetAngles(ent.kvnCadenasAng or Angle())
		pr:Spawn()
		pr:SetCollisionGroup(COLLISION_GROUP_DEBRIS)
		local ph = pr:GetPhysicsObject()
		if IsValid(ph) then

			local dirX, dirY = -r.lx, -r.ly
			ph:SetVelocity(Vector(dirX * 60 + math.Rand(-25, 25), dirY * 60 + math.Rand(-25, 25), 70))
			ph:AddAngleVelocity(Vector(math.Rand(-400, 400), math.Rand(-400, 400), math.Rand(-200, 200)))
		end
		ent.kvnProps = ent.kvnProps or {}
		ent.kvnProps[#ent.kvnProps + 1] = pr
		timer.Simple(8, function() if IsValid(pr) then pr:Remove() end end)
	end
end



function C.Penser(ent)
	if not preparer(ent) then return end
	local etape = ent:GetNW2Int("Etape", 0)
	local maintenant = CurTime()

	local imp = ent:GetNW2Int("Impacts", 0)
	if imp ~= ent.kvnImpacts then
		if imp > ent.kvnImpacts and etape == 0 and not S.Loin(ent, 2000) then
			ent.kvnSecousse = maintenant
			local r = ent.kvnFige
			S.Etincelles(ent, S.VersMonde(r, R.cadenas.x, R.cadenas.y - 2, R.cadenas.z, Vector()), Vector(-r.lx, -r.ly, 0.3), 8, 90)
		end
		ent.kvnImpacts = imp
	end

	local o = ent:GetNW2Float("Ouverte", -1)
	if o > 0 then ent.kvnOuverte = o end
	if etape ~= ent.kvnEtape then
		ent.kvnEtape = etape
		if etape == 1 then
			ent.kvnOuverte = ent.kvnOuverte or maintenant
			local t = maintenant - ent.kvnOuverte
			ent.kvnEvenement = t < 1.5 and 1 or 99
			if t < 1.5 and not S.Loin(ent, 2600) then briser(ent) end
		end
	end
	if etape == 1 and ent.kvnEvenement <= #EVENEMENTS then
		local t = maintenant - (ent.kvnOuverte or maintenant)
		local e = EVENEMENTS[ent.kvnEvenement]
		while e and t >= e[1] do
			S.Son(ent, e[2], e[3], e[4], 1)
			ent.kvnEvenement = ent.kvnEvenement + 1
			e = EVENEMENTS[ent.kvnEvenement]
		end
	end

	local n = ent:GetNW2Int("Sorties", 0)
	if n ~= ent.kvnSorties then
		local t0 = ent:GetNW2Float("SortieT", maintenant)
		for i = ent.kvnSorties + 1, math.min(n, #ORDRE) do
			local cs = ent.kvnCaisses[i]
			if i == n and maintenant - t0 < VOL then
				cs.etat, cs.debut, cs.bruit = "vol", t0, false
			else
				cs.etat = "pose"
				if IsValid(cs.m) then cs.m:SetPos(cs.pDehors) cs.m:SetAngles(Angle(0, cs.lacet, 0)) end
			end
		end
		ent.kvnSorties = n
	end
end



local mPorte, mLevier = Matrix(), Matrix()
local aTmp, vTmp = Angle(), Vector()
local vCh = { g = CH_G, d = CH_D }

local function dessinerPorte(ent, r, cote, angle, levier, lum)
	mPorte:Set(r.m)
	mPorte:Translate(vCh[cote])
	aTmp:SetUnpacked(0, cote == "g" and -angle or angle, 0)
	mPorte:Rotate(aTmp)
	S.Dessiner(mg.panneau[cote], ent.kvnMatPorte, mPorte, lum)
	S.Dessiner(mg.ferrures[cote], ent.kvnMatUni, mPorte, lum)

	local barres = cote == "g" and BARRES_G or BARRES_D
	for i = 1, 2 do
		mLevier:Set(mPorte)
		vTmp:SetUnpacked(barres[i], -EP - 1.3, LEVIER_Z)
		mLevier:Translate(vTmp)

		if cote == "g" then aTmp:SetUnpacked(0, 180 + levier, 0) else aTmp:SetUnpacked(0, -levier, 0) end
		mLevier:Rotate(aTmp)
		S.Dessiner(mg.levier, ent.kvnMatUni, mLevier, lum)
	end
end

local function caisseEnVol(cs, maintenant)
	local u = (maintenant - cs.debut) / VOL
	local m = cs.m
	if u >= 1.12 then
		cs.etat = "pose"
		m:SetPos(cs.pDehors)
		aTmp:SetUnpacked(0, cs.lacet, 0)
		m:SetAngles(aTmp)
		return
	end
	local a, b, c = cs.pDedans, cs.pBord, cs.pDehors
	local tangage, lacet = 0, cs.lacet0
	if u < 0.45 then

		local w = S.Lisse(u / 0.45)
		vTmp:SetUnpacked(a.x + (b.x - a.x) * w, a.y + (b.y - a.y) * w, a.z + (b.z - a.z) * w)
	elseif u < 1 then

		local w = (u - 0.45) / 0.55
		vTmp:SetUnpacked(b.x + (c.x - b.x) * w, b.y + (c.y - b.y) * w, b.z + (c.z - b.z) * w * w + 7 * math.sin(w * math.pi))
		tangage = 24 * math.sin(w * math.pi)
		lacet = cs.lacet0 + (cs.lacet - cs.lacet0) * w
	else
		local w = (u - 1) / 0.12
		vTmp:SetUnpacked(c.x, c.y, c.z + 2.5 * math.sin(w * math.pi))
		if not cs.bruit then
			cs.bruit = true
			m:EmitSound(CHOCS[math.random(#CHOCS)], 75, math.random(92, 108), 0.9)
		end
	end
	m:SetPos(vTmp)
	aTmp:SetUnpacked(tangage, lacet, 0)
	m:SetAngles(aTmp)
end

function C.Dessiner(ent)
	if not preparer(ent) then ent:DrawModel() return end
	if S.Loin(ent, LOIN) then return end
	local r = ent.kvnFige
	ent:DrawModel()
	local l = ent.kvnModeles
	if IsValid(l.cabine) then l.cabine:DrawModel() end
	if S.Loin(ent, DETAILS) then return end
	local lum = S.Lumiere(ent, ent.kvnPosLum)
	S.Dessiner(mg.chassis, ent.kvnMatUni, r.m, lum)
	for i = 1, 8 do
		local m = l[CLES_PNEU[i]]
		if IsValid(m) then m:DrawModel() end
	end
	local maintenant = CurTime()
	local etape = ent.kvnEtape
	local g, d, lg, ld = 0, 0, 0, 0
	if etape == 1 then g, d, lg, ld = angles(maintenant - (ent.kvnOuverte or 0)) end
	dessinerPorte(ent, r, "g", g, lg, lum)
	dessinerPorte(ent, r, "d", d, ld, lum)

	if etape == 0 and IsValid(l.cadenas) then
		local s = maintenant - (ent.kvnSecousse or -10)
		if s < 0.35 then
			local f = (1 - s / 0.35) * math.sin(s * 60)
			local a = ent.kvnCadenasAng
			aTmp:SetUnpacked(a.p + 14 * f, a.y + 9 * f, a.r)
			l.cadenas:SetAngles(aTmp)
		elseif ent.kvnSecousse then
			ent.kvnSecousse = nil
			l.cadenas:SetAngles(ent.kvnCadenasAng)
		end
		l.cadenas:DrawModel()
	end

	for i = 1, #ORDRE do
		local cs = ent.kvnCaisses[i]
		if IsValid(cs.m) then
			if cs.etat == "vol" then caisseEnVol(cs, maintenant) end
			cs.m:DrawModel()
		end
	end
end



local TXT_TIRER, TXT_REPRENDRE = "Tire dans le cadenas", "Reprendre la remorque"
function C.Invite(ent, tr, e)
	local r = ent.kvnFige
	if not r or not ent.kvnPret then return nil end
	local x, y, z = S.VersLocal(r, tr.HitPos)
	if ent.kvnEtape == 0 then
		local dx, dy, dz = x - R.cadenas.x, y - R.cadenas.y, z - R.cadenas.z
		if dx * dx + dy * dy + dz * dz < 40 * 40 and not e.action then return TXT_TIRER, 0, false end
		return nil
	end
	if e.action and not e.nous and y < R.bout + 70 then return TXT_REPRENDRE, S.DureeReprise(), true end
	return nil
end

