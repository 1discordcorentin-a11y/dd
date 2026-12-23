-- oink.industries
-- lua source: addons/kvn_serflex/lua/kvn_serflex/cl_corps.lua












local S = KvnSerflex

local SERFLEX = "models/kaven/serflex/serflex.mdl"
local ANNEAU = "models/kaven/serflex/anneau.mdl"
local PORTEE2 = 1800 * 1800
local TETE = "ValveBiped.Bip01_Head1"




local DEMI_EPAISSEUR = 1.1 / 25.4
local TUNNEL = 11.0 / 25.4
local RAYON_MIN, RAYON_MAX, RAYON_NOMINAL = 1.0, 3.0, 1.75
local DEMI_LARGEUR = 7.0 / 25.4
local PART_ROTATION = 0.5

local function bras(ply, mesure, gauche)
	local os_ = ply:LookupBone(gauche and "ValveBiped.Bip01_L_Forearm" or "ValveBiped.Bip01_R_Forearm")
	local main = ply:LookupBone(gauche and "ValveBiped.Bip01_L_Hand" or "ValveBiped.Bip01_R_Hand")
	if not os_ or not main then return end
	local m, mm = ply:GetBoneMatrix(os_), ply:GetBoneMatrix(main)
	if not m or not mm then return end
	local coude = m:GetTranslation()
	if mesure then
		return LocalToWorld(mesure.v, angle_zero, coude, m:GetAngles()), coude, math.Clamp(mesure.r, RAYON_MIN, RAYON_MAX)
	end
	local axe = coude - mm:GetTranslation()
	axe:Normalize()
	return mm:GetTranslation() + axe * 0.6, coude, RAYON_NOMINAL
end


local function tourner(v, k, a)
	local c, s = math.cos(a), math.sin(a)
	return v * c + k:Cross(v) * s + k * (k:Dot(v) * (1 - c))
end


local function rotationPartielle(x, z, f)
	local y = z:Cross(x)
	local ang = math.acos(math.Clamp((x.x + y.y + z.z - 1) / 2, -1, 1))
	if ang < 1e-6 then return Vector(1, 0, 0), Vector(0, 0, 1) end
	local k = Vector(y.z - z.y, z.x - x.z, x.y - y.x)
	k:Normalize()
	return tourner(Vector(1, 0, 0), k, ang * f), tourner(Vector(0, 0, 1), k, ang * f)
end

local function marge(rc, a) return rc * (1 / math.cos(a) - 1) + DEMI_LARGEUR * math.tan(a) end

local function calculer(Ag, Bd, coudeG, coudeD, rg, rd)
	local rcg, rcd = rg + DEMI_EPAISSEUR, rd + DEMI_EPAISSEUR
	local xr = Bd - Ag
	xr:Normalize()
	local zm = (coudeG - Ag):GetNormalized() + (coudeD - Bd):GetNormalized()
	zm = zm - xr * zm:Dot(xr)
	zm:Normalize()
	local y2 = zm:Cross(xr)
	local Z = xr:Cross(y2)
	local th = -math.atan2(rcd - rcg, 2 * TUNNEL + rcg + rcd)
	local X = xr * math.cos(th) + y2 * math.sin(th)
	local Y = y2 * math.cos(th) - xr * math.sin(th)
	local origine = (Ag + Bd) * 0.5 - X * ((rcd - rcg) * 0.5) - Y * ((rcg + rcd) * 0.5)
	local function dessin(v) return Vector(v:Dot(X), v:Dot(Y), v:Dot(Z)) end
	local function boucle(centre, coude, place, rc, sens)
		local zw = (coude - centre):GetNormalized()
		local xw = X - zw * X:Dot(zw)
		xw:Normalize()
		local zd = dessin(zw)
		local x1, z1 = rotationPartielle(dessin(xw), zd, PART_ROTATION)
		local y1 = z1:Cross(x1)
		local dec = dessin(centre - origine) - place
		dec = dec - z1 * ((-rc * y1.z + sens * rc * x1.z) / (2 * z1.z))
		return dec, x1:AngleEx(z1), math.acos(math.Clamp(z1:Dot(zd), -1, 1))
	end
	local dg, ag, pg = boucle(Ag, coudeG, Vector(-(TUNNEL + rcg), rcg, 0), rcg, 1)
	local dd, ad, pd = boucle(Bd, coudeD, Vector(TUNNEL + rcd, rcd, 0), rcd, -1)
	return origine, (-Y):AngleEx(Z), dg, ag, pg, dd, ad, pd
end


local function poseSerflex(ply, mesures)
	local Ag, cg, rg = bras(ply, mesures and mesures.g, true)
	local Bd, cd, rd = bras(ply, mesures and mesures.d, false)
	if not Ag or not Bd or Ag:DistToSqr(Bd) < 0.5 or Ag:DistToSqr(Bd) > 400 then return end
	local _, _, _, _, pg, _, _, pd = calculer(Ag, Bd, cg, cd, rg, rd)
	if pg > 1.1 or pd > 1.1 then return end
	rg = math.Clamp(rg + marge(rg + DEMI_EPAISSEUR, pg), RAYON_MIN, RAYON_MAX)
	rd = math.Clamp(rd + marge(rd + DEMI_EPAISSEUR, pd), RAYON_MIN, RAYON_MAX)
	local origine, angles, dg, ag, _, dd, ad = calculer(Ag, Bd, cg, cd, rg, rd)
	return { p = origine, a = angles, rg = rg, rd = rd, dg = dg, ag = ag, dd = dd, ad = ad }
end

local function regler(ent, q, k)
	ent:SetPoseParameter("rayon_g", q and q.rg or RAYON_NOMINAL)
	ent:SetPoseParameter("rayon_d", q and q.rd or RAYON_NOMINAL)
	if ent.KvnG == nil then ent.KvnG, ent.KvnD = ent:LookupBone("boucle_g") or false, ent:LookupBone("boucle_d") or false end
	for os_, l in pairs({ [ent.KvnG] = q and { q.dg, q.ag }, [ent.KvnD] = q and { q.dd, q.ad } }) do
		if os_ then
			ent:ManipulateBonePosition(os_, l and l[1] * k or Vector(0, 0, 0))
			ent:ManipulateBoneAngles(os_, l and Angle(math.NormalizeAngle(l[2].p) * k, math.NormalizeAngle(l[2].y) * k, math.NormalizeAngle(l[2].r) * k) or Angle(0, 0, 0))
		end
	end
end


local function poserSerflex(ent, ply, mesures)
	local q = poseSerflex(ply, mesures)
	if not q then return end
	ent:SetPos(q.p)
	ent:SetAngles(q.a)
	regler(ent, q, 1)
	ent:InvalidateBoneCache()
	return q.p
end


function S.PlacerSurPoignets(ent, o, k)
	local q = k > 0 and IsValid(o) and poseSerflex(o, S.MesuresLues[string.lower(o:GetModel() or "")]) or nil
	if q then
		local a = ent:GetAngles()
		ent:SetPos(LerpVector(k, ent:GetPos(), q.p))
		ent:SetAngles(Angle(a.p + math.AngleDifference(q.a.p, a.p) * k, a.y + math.AngleDifference(q.a.y, a.y) * k, a.r + math.AngleDifference(q.a.r, a.r) * k))
	end
	if q or ent.KvnRegle then regler(ent, q, k) end
	ent.KvnRegle = q ~= nil
end



local modele = S.Modele
local lisse = S.Lisse



local function pre(v) return Vector(v.y, -v.x, v.z) end

local function angleDe(r)
	local n = r:Length()
	if n < 1e-5 then return Angle(0, 0, 0) end
	local a = Angle(0, 0, 0)
	a:RotateAroundAxis(pre(r) * (1 / n), math.deg(n))
	return a
end




local AXE_Y = -1.2
local ACC = {
	baillon = { chemin = "models/kaven/serflex/baillon.mdl", nom = "g%02d_%d", rangs = 4, brins = { {}, {} } },
	bandeau = { chemin = "models/kaven/serflex/bandeau.mdl", nom = "b%02d_%d", rangs = 3, brins = { {}, {} } },
}
for _, A in pairs(ACC) do
	for i = 0, 12 do A.brins[1][i + 1] = i end
	for i = 0, 11 do A.brins[2][i + 1] = (24 - i) % 24 end
end


local function places(quoi, mesures)
	local repos, l = S.Repos[quoi], mesures and mesures[quoi]
	local P = {}
	for i, r in ipairs(repos) do
		local v = l and l[i]
		local t = v and (quoi == "baillon" and v.t or v) or nil
		P[i] = { r = Vector(r[1], r[2], r[3]), a = v and quoi == "baillon" and angleDe(v.r) or nil }
		P[i].p = t and P[i].r + t or P[i].r
	end
	return P
end



local function enrouler(ent, quoi, f, bout)
	if ent.KvnF == f and ent.KvnBout == bout then return end
	ent.KvnF, ent.KvnBout = f, bout
	local A, P, R = ACC[quoi], ent.KvnPlaces, ACC[quoi].rangs
	for _, brin in ipairs(A.brins) do
		local n = #brin
		local x = f * (n - 1)
		local i0 = math.min(math.floor(x), n - 2)
		local u = x - i0
		for i = 0, n - 1 do
			local k = brin[i + 1]
			for j = 1, R do
				local fiche = P[k * R + j]
				local but = fiche.p
				if f < 1 and i > i0 and i > x then
					local p0, p1 = P[brin[i0 + 1] * R + j].p, P[brin[i0 + 2] * R + j].p
					local bord = LerpVector(u, p0, p1)
					if i == i0 + 1 then
						local t = p1 - p0
						t.x = t.x * 0.3
						t:Normalize()
						but = bord + t * bout
					elseif i == i0 + 2 then
						but = Vector(bord.x, AXE_Y + (bord.y - AXE_Y) * 0.96, bord.z * 0.96)
					else
						but = Vector(fiche.p.x, AXE_Y, 0)
					end
				end
				local b = ent.KvnOs[k * R + j]
				if b then ent:ManipulateBonePosition(b, pre(but - fiche.r)) end
			end
		end
	end
end

local function retirer(c, cle)
	if IsValid(c[cle]) then c[cle]:Remove() end
	c[cle] = nil
end


local function accessoire(c, quoi, nomModele, mesures)
	local ent = c[quoi]
	if IsValid(ent) and ent.KvnModele == nomModele and ent.KvnMesures == mesures then return ent end
	retirer(c, quoi)
	ent = modele(ACC[quoi].chemin)
	if not ent then return nil end
	ent.KvnModele, ent.KvnMesures = nomModele, mesures
	ent.KvnPlaces = places(quoi, mesures)
	ent.KvnOs = {}
	local R = ACC[quoi].rangs
	for i, p in ipairs(ent.KvnPlaces) do
		local b = ent:LookupBone(string.format(ACC[quoi].nom, math.floor((i - 1) / R), (i - 1) % R))
		ent.KvnOs[i] = b or false
		if b and p.a then ent:ManipulateBoneAngles(b, p.a) end
	end
	c[quoi] = ent
	return ent
end



local GESTES = { baillon = { "ruban", "ruban_retirer" }, bandeau = { "foulard", "foulard_retirer" } }
local BOUTS = { baillon = { 4.2, 0.7 }, bandeau = { 4.6, 3.2 } }
local function progression(e, g, quoi)
	local mis = e and (quoi == "baillon" and e.baillon or quoi == "bandeau" and e.yeux)
	if g and not g.arret then
		local t = S.Temps(g)
		if g.nom == GESTES[quoi][1] then
			local q = S.Gestes[g.nom].pose
			if t < q[1] then return nil end
			local f = lisse(t, q[1], q[2])
			local l = BOUTS[quoi]
			local x = (g.face and 30 or 78) / 180
			local y = 150 / 180

			local fin = lisse(t, q[2], q[2] + 0.09)
			return (x + (y - x) * f) * (1 - fin) + fin, (l[1] + (l[2] - l[1]) * f) * (1 - fin)
		elseif g.nom == GESTES[quoi][2] then
			if t >= S.Gestes[g.nom].ote then return nil end
			return 1, 0
		end
	end
	if mis then return 1, 0 end
	return nil
end

local function dessinerTete(ent, ply, quoi, f, bout)
	local b = ply:LookupBone(TETE)
	local m = b and ply:GetBoneMatrix(b)
	if not m then return end
	enrouler(ent, quoi, f, bout or 0)
	ent:SetPos(m:GetTranslation())
	ent:SetAngles(m:GetAngles())
	ent:SetupBones()
	ent:DrawModel()
end




local CHUTES = {}
local function tomber(chemin, pos, ang, vitesse, regle)
	if #CHUTES > 11 or pos:DistToSqr(EyePos()) > PORTEE2 then return end
	local e = modele(chemin)
	if not e then return end
	if regle then regle(e) end
	local tr = util.TraceLine({ start = pos, endpos = pos - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
	CHUTES[#CHUTES + 1] = { e = e, pos = pos * 1, ang = Angle(ang.p, ang.y, ang.r), v = vitesse, t0 = CurTime(),
		sol = tr.Hit and tr.HitPos.z + 0.3 or pos.z - 400, tour = Vector(math.Rand(-260, 260), math.Rand(-160, 160), math.Rand(-260, 260)) }
end

hook.Add("PostDrawOpaqueRenderables", "KvnSerflex_Chutes", function(profondeur, ciel, ciel3d)
	if profondeur or ciel or ciel3d or #CHUTES == 0 then return end
	local dt = math.min(FrameTime(), 0.05)
	for i = #CHUTES, 1, -1 do
		local c = CHUTES[i]
		local age = CurTime() - c.t0
		if age > 7 or not IsValid(c.e) then
			if IsValid(c.e) then c.e:Remove() end
			table.remove(CHUTES, i)
		else
			if not c.pose then
				c.v.z = c.v.z - 620 * dt
				c.pos:Add(c.v * dt)
				c.ang = Angle(c.ang.p + c.tour.x * dt, c.ang.y + c.tour.y * dt, c.ang.r + c.tour.z * dt)
				if c.pos.z <= c.sol then
					c.pos.z = c.sol
					if c.v.z < -70 then
						c.v = Vector(c.v.x * 0.45, c.v.y * 0.45, -c.v.z * 0.22)
						c.tour = c.tour * 0.4
						sound.Play(S.Son.cran[1], c.pos, 58, math.random(84, 96), 0.4)
					else
						c.pose = true
						c.but = Angle(0, c.ang.y, 0)
					end
				end
			elseif c.but then
				c.ang = LerpAngle(math.min(dt * 16, 1), c.ang, c.but)
			end
			if age > 6.4 then c.e:SetModelScale(math.max(1 - (age - 6.4) / 0.6, 0.01)) end
			c.e:SetPos(c.pos)
			c.e:SetAngles(c.ang)
			c.e:InvalidateBoneCache()
			c.e:SetupBones()
			c.e:DrawModel()
		end
	end
end)

local function serflexTombe(e, pos, ang)
	if not pos then return end
	tomber(SERFLEX, pos, ang or angle_zero, VectorRand() * 22 - Vector(0, 0, 20), function(m)
		local q = m:LookupSequence("serrage")
		if q and q >= 0 then m:ResetSequence(q) m:SetCycle(0.45) end
		m:SetPoseParameter("rayon_g", 1.9)
		m:SetPoseParameter("rayon_d", 1.9)
	end)
end



local SANGLE = Material("kaven/serflex/sangle")
local PAS = 18

local function bande(depart, arrive, f, mou, normale, onde)
	local dist = depart:Distance(arrive)
	if dist < 1 then return end
	local l1, l2 = render.ComputeLighting(depart, vector_up), render.ComputeLighting(arrive, normale)
	local cote = (arrive - depart):Cross(vector_up)
	if cote:LengthSqr() > 0.01 then cote:Normalize() end
	render.SetMaterial(SANGLE)
	render.StartBeam(PAS + 1)
	for i = 0, PAS do
		local u = i / PAS * f
		local p = LerpVector(u, depart, arrive)
		p.z = p.z - mou * 4 * u * (1 - u)
		if onde ~= 0 then p = p + (cote * 0.7 + vector_up * 0.5) * (math.sin(u * math.pi * 3) * onde) end
		local l = LerpVector(u, l1, l2)
		render.AddBeam(p, 0.62, u * dist / 3.2, Color(math.min(60 + l.x * 320, 255), math.min(60 + l.y * 320, 255), math.min(60 + l.z * 320, 255)))
	end
	render.EndBeam()
end

local function arriveeDe(ancre, normale) return ancre + normale * 0.75 - Vector(0, 0, 2.1) end

local function dessinerSangle(e, c, depart)
	local t = CurTime() - (e.tAncre or 0)

	if not IsValid(c.anneau) then c.anneau = modele(ANNEAU) end
	if IsValid(c.anneau) then
		local a = e.normale:Angle()
		a:RotateAroundAxis(e.normale, 70 * (1 - lisse(t, 0, 0.22)))
		c.anneau:SetPos(e.ancre)
		c.anneau:SetAngles(a)
		c.anneau:SetupBones()
		c.anneau:DrawModel()
	end

	local f = math.Clamp(t / 0.24, 0, 1)
	f = 1 - (1 - f) * (1 - f)
	local arrive = arriveeDe(e.ancre, e.normale)
	local mou = math.Clamp((S.C.Corde + 26 - depart:Distance(arrive)) * 0.42, 1.5, 22)
	local x = t - 0.24
	local onde = x < 0 and 3.2 * f or 3.2 * math.exp(-x * 5) * math.cos(x * 38)
	if onde < 0.02 and onde > -0.02 then onde = 0 end
	mou = mou * (x < 0 and 1.2 or 1 + 0.2 * math.exp(-x * 5))
	bande(depart, arrive, f, mou, e.normale, onde)
	c.ancre, c.normale, c.finAncre = e.ancre, e.normale, nil
end


local function sangleRevient(c, depart)
	if not c.finAncre then c.finAncre = CurTime() end
	local t = (CurTime() - c.finAncre) / 0.20
	if t >= 1 then
		c.ancre, c.normale, c.finAncre = nil, nil, nil
		return
	end
	bande(depart, arriveeDe(c.ancre, c.normale), 1 - t * t, 6 + 10 * t, c.normale, 4 * t)
end



local function local_(p) return p == LocalPlayer() and not p:ShouldDrawLocalPlayer() end

local function dessiner(ply)
	local id = ply:UserID()
	local e, g = S.Lies[id], S.Subit[id]
	if not e and not g then return end
	if ply:GetPos():DistToSqr(EyePos()) > PORTEE2 then return end
	if g and (g.arret or g.annule) and not e then g = g.nom == "ligoter" and g or nil end

	local c = S.CorpsDe(ply)
	local nomModele = string.lower(ply:GetModel() or "")
	local mesures = S.MesuresLues[nomModele]
	ply:SetupBones()

	local serrage, voir
	if e then
		serrage, voir = 1, true
		if g and g.nom == "cutter" and not g.arret and S.Temps(g) >= S.Gestes.cutter.coupe then
			voir = false
			if not c.coupe and c.milieu then
				c.coupe = true
				serflexTombe(c, c.milieu, c.milieuAng)
			end
		end
	elseif g and g.nom == "ligoter_fin" then serrage, voir = 1, true
	elseif g and g.nom == "ligoter" then
		local t = S.Temps(g)
		if t >= S.Gestes.ligoter.passe then serrage, voir = S.Serrage(t), true end
	end
	local milieu
	if voir then
		if e and not (g and g.nom == "cutter") then c.coupe = nil end
		if not IsValid(c.serflex) then c.serflex = modele(SERFLEX) end
		local s = c.serflex
		if IsValid(s) then
			local seq = s:LookupSequence(serrage < 1 and "serrage" or "serre")
			if seq and seq >= 0 then
				if s:GetSequence() ~= seq then s:ResetSequence(seq) end
				if serrage < 1 then s:SetCycle(math.Clamp(serrage, 0, 0.9999)) end
			end
			milieu = poserSerflex(s, ply, mesures)
			if milieu then
				s:SetupBones()

				S.Lumiere(milieu, 0.75, 1.15, 1)
				s:DrawModel()
				render.SuppressEngineLighting(false)
				c.milieu, c.milieuAng, c.milieuT = milieu, s:GetAngles(), RealTime()
			end
		end
	else
		retirer(c, "serflex")
		local b = ply:LookupBone("ValveBiped.Bip01_R_Hand")
		local m = b and ply:GetBoneMatrix(b)
		if m and g then c.milieu, c.milieuT = m:GetTranslation(), RealTime() end
	end
	for _, quoi in ipairs({ "baillon", "bandeau" }) do
		local f, bout = progression(e, g, quoi)
		if f then
			local ent = accessoire(c, quoi, nomModele, mesures)
			if ent then dessinerTete(ent, ply, quoi, f, bout) end
		else
			retirer(c, quoi)
		end
	end
	local main = milieu or c.milieu or ply:WorldSpaceCenter()
	c.dessine = FrameNumber()
	if e and e.ancre then dessinerSangle(e, c, main)
	else
		if c.anneau then
			if IsValid(c.anneau) and c.ancre then tomber(ANNEAU, c.ancre + c.normale * 2, c.anneau:GetAngles(), c.normale * 40, nil) end
			retirer(c, "anneau")
		end
		if c.ancre then sangleRevient(c, main) end
	end
end

local function dessinerSur(ply)
	local ok, err = pcall(dessiner, ply)
	if not ok and not S.CorpsErreur then
		S.CorpsErreur = true
		ErrorNoHalt("[Kaven Serflex] dessin : " .. tostring(err) .. "\n")
	end
end


local function dessinerFait(ply, g)
	if local_(ply) or not IsValid(g.ent) then return end
	if ply:GetPos():DistToSqr(EyePos()) > PORTEE2 then return end
	if g.nom == "ligoter_fin" then return end

	local b, be = ply:LookupBone("ValveBiped.Bip01_R_Hand"), g.ent:LookupBone("ValveBiped.Bip01_R_Hand")
	local m, me = b and ply:GetBoneMatrix(b), be and g.ent:GetBoneMatrix(be)
	if m and me and m:GetTranslation():DistToSqr(me:GetTranslation()) > 0.5 then
		local base = Matrix()
		base:SetTranslation(g.ent:GetPos())
		base:SetAngles(g.ent:GetAngles())
		base = m * me:GetInverseTR() * base
		g.ent:SetPos(base:GetTranslation())
		g.ent:SetAngles(base:GetAngles())
		g.ent:InvalidateBoneCache()
		g.ent:SetupBones()
	end
	for objet in pairs(S.Vues[S.Suite(g)] or {}) do
		if objet ~= "duree" then g.ent:DrawModel() break end
	end
	local t = math.max(S.Temps(g), 0)
	if (g.nom == "ligoter" and t < S.Gestes.ligoter.passe) or (g.nom == "saisir" and g.enMain) then S.DessinerTenu(g, g.ent, g, t) end
end


local function sangles(profondeur, ciel, ciel3d)
	if profondeur or ciel or ciel3d or S.CorpsErreur then return end
	local image, oeil = FrameNumber(), EyePos()
	for id, e in pairs(S.Lies) do
		local p = e.ancre and e.ancre:DistToSqr(oeil) < PORTEE2 and Player(id)
		if IsValid(p) and not p:IsDormant() then
			local c = S.CorpsDe(p)
			if c.dessine ~= image then
				local ok, err = pcall(dessinerSangle, e, c, p:WorldSpaceCenter() - Vector(0, 0, 4))
				if not ok then
					S.CorpsErreur = true
					ErrorNoHalt("[Kaven Serflex] sangle : " .. tostring(err) .. "\n")
				end
			end
		end
	end
end


function S.CorpsActif()
	if next(S.Lies) == nil and next(S.Fait) == nil and next(S.Subit) == nil then
		hook.Remove("PostPlayerDraw", "KvnSerflex")
		hook.Remove("PostDrawTranslucentRenderables", "KvnSerflex_Sangles")
		return
	end
	hook.Add("PostDrawTranslucentRenderables", "KvnSerflex_Sangles", sangles)
	hook.Add("PostPlayerDraw", "KvnSerflex", function(ply)
		local id = ply:UserID()
		if S.Lies[id] or S.Subit[id] then dessinerSur(ply) end
		local g = S.Fait[id]
		if g then
			local ok, err = pcall(dessinerFait, ply, g)
			if not ok and not S.CorpsErreur then
				S.CorpsErreur = true
				ErrorNoHalt("[Kaven Serflex] objets : " .. tostring(err) .. "\n")
			end
		end
	end)
end


function S.CorpsFini(id, mort)
	local c = S.Corps[id]
	if c then
		if not c.coupe and c.milieu and RealTime() - (c.milieuT or 0) < 1 and not mort then serflexTombe(c, c.milieu, c.milieuAng) end
		c.coupe = nil
		for _, cle in ipairs({ "serflex", "baillon", "bandeau", "anneau" }) do retirer(c, cle) end
		c.ancre, c.normale, c.finAncre = nil, nil, nil
	end
	S.CorpsActif()
end


function S.DessinMonde(arme)
	local p = arme:GetOwner()
	if not IsValid(p) then return arme:DrawModel() end
	if S.Fait[p:UserID()] then return end
	local b = p:LookupBone("ValveBiped.Bip01_R_Hand")
	local m = b and p:GetBoneMatrix(b)
	if not m then return end
	if not IsValid(arme.KvnTenu) then
		arme.KvnTenu = modele(SERFLEX)
		if not IsValid(arme.KvnTenu) then return end
		local q = arme.KvnTenu:LookupSequence("ouvert")
		if q and q >= 0 then arme.KvnTenu:ResetSequence(q) end
		arme.KvnTenu:SetModelScale(0.85)
	end
	local pos, ang = LocalToWorld(S.Tenue[1], S.Tenue[2], m:GetTranslation(), m:GetAngles())
	arme.KvnTenu:SetPos(pos)
	arme.KvnTenu:SetAngles(ang)
	arme.KvnTenu:SetupBones()
	arme.KvnTenu:DrawModel()
end

