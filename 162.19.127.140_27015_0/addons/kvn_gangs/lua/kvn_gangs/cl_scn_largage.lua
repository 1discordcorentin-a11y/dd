-- oink.industries
-- lua source: addons/kvn_gangs/lua/kvn_gangs/cl_scn_largage.lua











local G = KvnGangs
local S = G.Scn
local L = S.Geo.largage

local C = {}
S.Client = S.Client or {}
S.Client.largage = C

local LOIN, DETAILS, FUMEE = 9000, 2600, 6500



local R_VOILE, H_VOILE, PHI = 92, 50, math.rad(80)
local SUSPENTES = 95
local ELINGUES = 35
local HAUT_CAISSE = 17.8 * L.echelle
local D = SUSPENTES + ELINGUES + HAUT_CAISSE
local BALANCE = { 7, 3.6, 4, 4.9 }
local AFFAISSE, FONDU = 2.6, 2.0
local FUSEE = "models/items/flare.mdl"
local SAC = "models/sterling/ajr_backpack.mdl"
local LIASSE = "models/props/cs_assault/money.mdl"
local SACS = { { -16, 52, 18 }, { 12, 60, -12 }, { 40, 50, 25 } }
local SAC_Z = L.mins.z + 10.5
local COULEURS = {
	{ Color(234, 112, 34), Color(238, 236, 228) },
	{ Color(104, 112, 62), Color(176, 166, 120) },
	{ Color(198, 42, 38), Color(236, 234, 226) },
	{ Color(62, 126, 196), Color(234, 236, 238) },
}



local FUSEAUX, SOUS, ANNEAUX = 16, 4, 7
local function pointVoile(az, t, bombe)
	local phi = t * PHI
	local r = R_VOILE * math.sin(phi) / math.sin(PHI) * bombe
	local z = H_VOILE * (math.cos(phi) - math.cos(PHI)) / (1 - math.cos(PHI))
	return Vector(math.cos(az) * r, math.sin(az) * r, z)
end

local CENTRE = Vector(0, 0, -40)
local voilures = {}
local function voilure(i)
	if voilures[i] then return voilures[i] end
	local cols = COULEURS[i] or COULEURS[1]
	local m = S.Maillage()
	for g = 0, FUSEAUX - 1 do
		local base = cols[g % 2 + 1]
		for s = 0, SOUS - 1 do
			local az0 = (g + s / SOUS) / FUSEAUX * math.pi * 2
			local az1 = (g + (s + 1) / SOUS) / FUSEAUX * math.pi * 2
			local b0 = 0.045 * math.sin(math.pi * s / SOUS)
			local b1 = 0.045 * math.sin(math.pi * (s + 1) / SOUS)
			for j = 0, ANNEAUX - 1 do
				local t0, t1 = j / ANNEAUX, (j + 1) / ANNEAUX
				local p00, p01 = pointVoile(az0, t0, 1 + b0 * t0), pointVoile(az1, t0, 1 + b1 * t0)
				local p10, p11 = pointVoile(az0, t1, 1 + b0 * t1), pointVoile(az1, t1, 1 + b1 * t1)
				local n = ((p00 + p11) * 0.5 - CENTRE):GetNormalized()
				local col = base
				if j == ANNEAUX - 1 or j == 0 then col = Color(base.r * 0.72, base.g * 0.72, base.b * 0.72) end
				m:Quad(p00, p01, p11, p10, n, col)
			end
		end
	end
	voilures[i] = m:Fin()
	return voilures[i]
end


local JUPE = {}
for g = 0, FUSEAUX - 1 do
	local az = g / FUSEAUX * math.pi * 2
	JUPE[g + 1] = { math.cos(az) * R_VOILE, math.sin(az) * R_VOILE, 0 }
end

local COINS = {
	{ L.maxs.x - 3, L.maxs.y - 3 }, { L.mins.x + 3, L.maxs.y - 3 }, { L.mins.x + 3, L.mins.y + 3 }, { L.maxs.x - 3, L.mins.y + 3 },
}



local CLES_LIASSE, CLES_SAC = {}, {}
for i = 1, 3 * 8 do CLES_LIASSE[i] = "liasse" .. i end
for i = 1, 3 do CLES_SAC[i] = "sac" .. i end
local COUPS_SONS = { "weapons/crowbar/crowbar_impact1.wav", "weapons/crowbar/crowbar_impact2.wav" }
local EFFORTS = {}
for i = 1, 4 do EFFORTS[i] = "physics/metal/metal_box_strain" .. i .. ".wav" end
local CHUTES = {}
for i = 1, 3 do CHUTES[i] = "physics/cardboard/cardboard_box_impact_soft" .. i .. ".wav" end

local function preparer(ent)
	if ent.kvnPret then return true end
	local graine = ent:GetNW2Int("Graine", -1)
	if graine < 0 then return false end
	local r = S.Fige(ent)
	local h = S.Hasard(graine + 31)
	ent.kvnCouleur = h(#COULEURS)
	local vent = math.rad(S.Entre(h, 0, 360))
	ent.kvnVent = { math.cos(vent), math.sin(vent) }
	ent.kvnTourne = S.Entre(h, -3, 3)
	ent.kvnPhase = S.Entre(h, 0, 6.28)
	ent.kvnMat = S.Matiere("voile", nil, { ["$nocull"] = 1 })
	ent.kvnMatFondu = S.Matiere("voile_fondu", nil, { ["$nocull"] = 1, ["$translucent"] = 1, ["$vertexalpha"] = 1 })
	ent.kvnSol = r.pos + Vector(0, 0, L.mins.z)
	ent.kvnFumigene = ent:GetNW2Vector("Fumigene", ent.kvnSol)
	ent.kvnHauteur = ent:GetNW2Float("Hauteur", 1500)
	ent:SetRenderBounds(Vector(-260, -260, -40), Vector(260, 260, ent.kvnHauteur + D + 120))

	local f = S.Modele(ent, "fusee", FUSEE)
	if IsValid(f) then
		f:SetPos(ent.kvnFumigene + Vector(0, 0, 1.6))
		f:SetAngles(Angle(0, math.deg(vent), 0))
	end
	ent.kvnLueurPos = ent.kvnFumigene + Vector(0, 0, 3)

	ent.kvnLiasses = {}
	local n = 0
	for s, sac in ipairs(SACS) do
		local m = S.Modele(ent, CLES_SAC[s], SAC)
		if IsValid(m) then
			m:SetBodygroup(0, 1)
			S.Placer(ent, m, Vector(sac[1], sac[2], SAC_Z), Angle(0, sac[3], 0))
		end
		for j = 0, L.liasses - 1 do
			n = n + 1
			local lx, ly = sac[1] - 1.5 + (j % 2) * 3.4, sac[2] + S.Entre(h, -0.8, 0.8)
			local lz = SAC_Z + 9 + math.floor(j / 2) * 2.1
			local liasse = S.Modele(ent, CLES_LIASSE[n], LIASSE)
			local pos = S.VersMonde(r, lx, ly, lz, Vector())
			if IsValid(liasse) then
				liasse:SetPos(pos)
				liasse:SetAngles(Angle(0, r.ang.y + sac[3] + S.Entre(h, -12, 12), 0))
			end
			ent.kvnLiasses[n] = { m = liasse, pos = pos, debut = -1 }
		end
	end
	ent.kvnRemplis = ent:GetNW2Int("Remplis", 0)
	ent.kvnCoups = ent:GetNW2Int("Coups", 0)
	ent.kvnLargue = ent:GetNW2Float("Largue", 0)
	ent.kvnPret = true
	return true
end



local vFumee, vVitesse, vMonte = Vector(), Vector(), Vector(0, 0, 9)

local function fumer(ent, maintenant)
	local cadence = (ent:GetNW2Float("Pose", 0) > 0 and maintenant > ent:GetNW2Float("Pose", 0) + 60) and 0.3 or 0.12
	if (ent.kvnBouffee or 0) > maintenant then return end
	ent.kvnBouffee = maintenant + cadence
	local em = S.Emetteur(ent, ent.kvnFumigene)
	if not em then return end
	local p = ent.kvnFumigene
	vFumee:SetUnpacked(p.x + math.Rand(-3, 3), p.y + math.Rand(-3, 3), p.z + 4)
	local q = em:Add("particle/smokesprites_0001", vFumee)
	if not q then return end
	local v = ent.kvnVent
	vVitesse:SetUnpacked(v[1] * 26 + math.Rand(-10, 10), v[2] * 26 + math.Rand(-10, 10), 42 + math.Rand(-8, 12))
	q:SetVelocity(vVitesse)
	q:SetGravity(vMonte)
	q:SetAirResistance(14)
	q:SetDieTime(math.Rand(5.5, 7))
	q:SetStartAlpha(205)
	q:SetEndAlpha(0)
	q:SetStartSize(math.Rand(8, 12))
	q:SetEndSize(math.Rand(70, 95))
	q:SetRoll(math.Rand(0, 360))
	q:SetRollDelta(math.Rand(-0.5, 0.5))
	q:SetColor(math.random(200, 225), math.random(30, 46), math.random(24, 36))
end

function C.Penser(ent)
	if not preparer(ent) then return end
	local maintenant = CurTime()
	local loin = S.Loin(ent, FUMEE)
	if not loin then fumer(ent, maintenant) end

	local s = S.Boucle(ent, "fusee", "weapons/flaregun/burn.wav", 68)
	if s then
		local proche = not S.Loin(ent, 1800)
		if proche and not s:IsPlaying() then s:PlayEx(0.45, 100) elseif not proche and s:IsPlaying() then s:Stop() end
	end
	if not S.Loin(ent, 2200) then
		local dl = DynamicLight(ent:EntIndex())
		if dl then
			dl.pos = ent.kvnLueurPos
			dl.r, dl.g, dl.b = 255, 40, 30
			dl.brightness = math.Rand(1.6, 2.4)
			dl.size = 200
			dl.decay = 600
			dl.dietime = maintenant + 0.1
		end
	end

	local largue = ent:GetNW2Float("Largue", 0)
	if largue ~= ent.kvnLargue then
		ent.kvnLargue = largue
		if largue > 0 and maintenant - largue < 3 then
			local v = ent.kvnVent
			local p = ent.kvnSol
			sound.Play("ambient/machines/aircraft_distant_flyby3.wav",
				Vector(p.x - v[2] * 600, p.y + v[1] * 600, p.z + math.min(ent.kvnHauteur + 400, 3000)), 120, 100, 1)
		end
	end

	local coups = ent:GetNW2Int("Coups", 0)
	if coups ~= ent.kvnCoups then
		if coups > ent.kvnCoups and maintenant - ent:GetNW2Float("CoupT", 0) < 1 then
			ent.kvnSecousse = maintenant
			S.Son(ent, COUPS_SONS[math.random(#COUPS_SONS)], 76, math.random(92, 104), 1)
			S.Son(ent, EFFORTS[math.random(#EFFORTS)], 72, 100, 0.8)
		end
		ent.kvnCoups = coups
	end

	local n = ent:GetNW2Int("Remplis", 0)
	if n ~= ent.kvnRemplis then
		local t0 = ent:GetNW2Float("RemplisT", maintenant)
		for i = ent.kvnRemplis + 1, math.min(n, #ent.kvnLiasses) do
			ent.kvnLiasses[i].debut = (i == n and maintenant - t0 < 1) and t0 or 0
		end
		if n > ent.kvnRemplis and maintenant - t0 < 1 then S.Son(ent, CHUTES[math.random(#CHUTES)], 65, 110, 0.6) end
		ent.kvnRemplis = n
	end

	local pose = ent:GetNW2Float("Pose", 0)
	if pose > 0 and not ent.kvnAtterri and maintenant >= pose then
		ent.kvnAtterri = true
		if maintenant - pose < 1 and not S.Loin(ent, 2400) then
			S.Son(ent, "physics/metal/metal_box_impact_hard2.wav", 82, 82, 1)
			local em = S.Emetteur(ent, ent.kvnSol)
			for i = 1, 10 do
				local a = i / 10 * math.pi * 2
				vFumee:SetUnpacked(ent.kvnSol.x + math.cos(a) * 30, ent.kvnSol.y + math.sin(a) * 30, ent.kvnSol.z + 4)
				local q = em and em:Add("particle/smokesprites_0001", vFumee)
				if q then
					vVitesse:SetUnpacked(math.cos(a) * 70, math.sin(a) * 70, 12)
					q:SetVelocity(vVitesse)
					q:SetAirResistance(60)
					q:SetDieTime(math.Rand(1.6, 2.4))
					q:SetStartAlpha(110)
					q:SetEndAlpha(0)
					q:SetStartSize(10)
					q:SetEndSize(42)
					q:SetRoll(math.Rand(0, 360))
					q:SetColor(150, 132, 108)
				end
			end
		end
	end

	if not ent.kvnBornes and pose > 0 and maintenant > pose + AFFAISSE + FONDU + 0.5 then
		ent.kvnBornes = true
		ent:SetRenderBounds(Vector(-260, -260, -40), Vector(260, 260, 220))
	end
end



local mA, mV = Matrix(), Matrix()
local aTmp, vTmp, vPivot, vCaisse, vEchelle = Angle(), Vector(), Vector(), Vector(), Vector(1, 1, 1)
local vA, vB = Vector(), Vector()
local MAT_LIGNE = Material("cable/cable2")
local LIGNE = Color(214, 212, 198)


local function attelage(ent, maintenant, largue, pose)
	local r = ent.kvnFige
	local u = math.Clamp((maintenant - largue) / math.max(0.1, pose - largue), 0, 1)
	local hauteur = ent.kvnHauteur * (1 - u)

	local amorti = math.Clamp((pose - maintenant) / 2, 0, 1)
	local t = maintenant + ent.kvnPhase
	local roulis = BALANCE[1] * math.sin(t * math.pi * 2 / BALANCE[2]) * amorti
	local tangage = BALANCE[3] * math.sin(t * math.pi * 2 / BALANCE[4]) * amorti
	local lacet = r.ang.y + ent.kvnTourne * (maintenant - largue) * amorti
	aTmp:SetUnpacked(tangage, lacet, roulis)
	vPivot:SetUnpacked(r.ox, r.oy, r.oz + hauteur + D)
	mA:SetTranslation(vPivot)
	mA:SetAngles(aTmp)

	local _, _, e13, _, _, _, e23, _, _, _, e33 = mA:Unpack()
	vCaisse:SetUnpacked(vPivot.x - D * e13, vPivot.y - D * e23, vPivot.z - D * e33)
	return hauteur
end


local function versMonde(m, x, y, z, v)
	local e11, e12, e13, e14, e21, e22, e23, e24, e31, e32, e33, e34 = m:Unpack()
	v:SetUnpacked(e11 * x + e12 * y + e13 * z + e14, e21 * x + e22 * y + e23 * z + e24, e31 * x + e32 * y + e33 * z + e34)
	return v
end

local function suspentes(alpha)
	render.SetMaterial(MAT_LIGNE)
	LIGNE.a = alpha

	local rx, ry, rz = 0, 0, -SUSPENTES
	versMonde(mA, rx, ry, rz, vB)
	for i = 1, #JUPE do
		local j = JUPE[i]
		versMonde(mA, j[1], j[2], j[3] + 1, vA)
		render.DrawBeam(vA, vB, 0.45, 0, 1, LIGNE)
	end

	for i = 1, 4 do
		local c = COINS[i]
		versMonde(mA, c[1], c[2], -D + HAUT_CAISSE, vA)
		render.DrawBeam(vB, vA, 0.7, 0, 1, LIGNE)
	end
end

local function dessinerVoile(ent, maintenant, pose, lum)
	local r = ent.kvnFige
	local apres = maintenant - pose
	if apres < 0 then
		S.Dessiner(voilure(ent.kvnCouleur), ent.kvnMat, mA, lum)
		suspentes(255)
		return
	end
	if apres > AFFAISSE + FONDU then return end

	local w = S.Sortie(apres / AFFAISSE)
	local v = ent.kvnVent
	vPivot:SetUnpacked(r.ox + v[1] * 70 * w, r.oy + v[2] * 70 * w, r.oz + D * (1 - w) + (L.mins.z + 3) * w)
	aTmp:SetUnpacked(0, math.deg(math.atan2(v[2], v[1])), 0)
	mV:SetTranslation(vPivot)
	mV:SetAngles(aTmp)
	aTmp:SetUnpacked(62 * w, 0, 0)
	mV:Rotate(aTmp)
	vEchelle:SetUnpacked(1 + 0.3 * w, 1 + 0.3 * w, 1 - 0.85 * w)
	mV:Scale(vEchelle)
	if apres < AFFAISSE then
		S.Dessiner(voilure(ent.kvnCouleur), ent.kvnMat, mV, lum)
		if apres < 0.35 then suspentes(255 * (1 - apres / 0.35)) end
	else
		local a = 1 - (apres - AFFAISSE) / FONDU
		ent.kvnMatFondu:SetFloat("$alpha", math.Clamp(a, 0, 1))
		S.Dessiner(voilure(ent.kvnCouleur), ent.kvnMatFondu, mV, lum)
	end
end

local function couvercle(ent, maintenant)
	local seq = ent.kvnSeq or ent:LookupSequence("Open")
	ent.kvnSeq = seq
	if not seq or seq < 0 then return end
	local ouverte = ent:GetNW2Float("Ouverte", 0)
	local c = 0
	if ouverte > 0 then
		ent.kvnSeqDuree = ent.kvnSeqDuree or math.max(0.4, ent:SequenceDuration(seq))
		c = math.Clamp((maintenant - ouverte) / ent.kvnSeqDuree, 0, 1)
	elseif ent.kvnSecousse then

		local u = (maintenant - ent.kvnSecousse) / 0.4
		if u < 1 then c = 0.08 * math.sin(u * math.pi) else ent.kvnSecousse = nil end
	end
	if c ~= ent.kvnCycle then
		ent.kvnCycle = c
		ent:SetSequence(seq)
		ent:SetCycle(c)
		ent:InvalidateBoneCache()
	end
end

function C.Dessiner(ent)
	if not preparer(ent) then return end
	if S.Loin(ent, LOIN) then return end
	local r = ent.kvnFige
	local maintenant = CurTime()
	local largue = ent:GetNW2Float("Largue", 0)
	local pose = ent:GetNW2Float("Pose", 0)
	local details = not S.Loin(ent, DETAILS)
	if details and IsValid(ent.kvnModeles.fusee) then ent.kvnModeles.fusee:DrawModel() end
	if largue <= 0 or pose <= 0 then return end
	local lum = S.Lumiere(ent, ent.kvnFumigene, 0.4)
	if maintenant < pose then

		attelage(ent, maintenant, largue, pose)
		ent:SetRenderOrigin(vCaisse)
		ent:SetRenderAngles(aTmp)
		ent:DrawModel()
		ent:SetRenderOrigin(nil)
		ent:SetRenderAngles(nil)
		dessinerVoile(ent, maintenant, pose, lum)
		return
	end
	couvercle(ent, maintenant)
	ent:DrawModel()
	dessinerVoile(ent, maintenant, pose, lum)
	if not details or ent:GetNW2Float("Ouverte", 0) <= 0 then return end

	local l = ent.kvnModeles
	for i = 1, 3 do
		local m = l[CLES_SAC[i]]
		if IsValid(m) then m:DrawModel() end
	end
	for i = 1, ent.kvnRemplis do
		local q = ent.kvnLiasses[i]
		if q and IsValid(q.m) then
			if q.debut > 0 then
				local u = (maintenant - q.debut) / 0.35
				if u < 1 then
					vTmp:SetUnpacked(q.pos.x, q.pos.y, q.pos.z + 12 * (1 - u * u))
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

local lueur = Material("sprites/light_glow02_add")
local ROUGE = Color(255, 60, 40)
function C.DessinerLueurs(ent)
	if not ent.kvnPret or S.Loin(ent, 5000) then return end
	render.SetMaterial(lueur)
	local s = math.Rand(22, 30)
	render.DrawSprite(ent.kvnLueurPos, s, s, ROUGE)
end



local TXT_FORCER = {}
for i = 1, S.COUPS do TXT_FORCER[i] = "Forcer la caisse (" .. i .. "/" .. S.COUPS .. ")" end
local TXT_REPRENDRE = "Reprendre la caisse"
function C.Invite(ent, tr, e)
	if not ent.kvnPret or not ent:Posee() then return nil end
	if ent:GetNW2Float("Ouverte", 0) <= 0 then
		if e.action then return nil end
		return TXT_FORCER[math.Clamp(ent.kvnCoups + 1, 1, S.COUPS)], S.DUREES.forcer, true
	end
	if e.action and not e.nous then return TXT_REPRENDRE, S.DureeReprise(), true end
	return nil
end

