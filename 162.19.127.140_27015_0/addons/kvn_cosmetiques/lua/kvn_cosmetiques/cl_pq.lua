-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_pq.lua














local Q = KvnCosm.PQ
local CL = KvnCosm.Client
local Pe = KvnCosm.Peau


local D = {
	rayon = 2.733,
	largeur = 4.1,
}




local R = {
	seg = 3,
	base = 40,
	max = 93,
	feuille = 6,
	gravite = 520,
	air = 0.985,
	sol = 0.25,
	frottement = 0.55,
	jambes = 8,
	courseMin = 190,
	deroule = 0.6,
	arret = 2,
	tracesParImage = 8,
	enfonce = 0.42,
}




local places = {}
Q.Places = places

local function mesurer(mdl, corps, os, os1, b4)
	local L = Pe.Os(mdl, corps, os, os1)
	local r = Pe.Repere(mdl, b4, os)
	if not (L and r) or #L < 40 then return nil end

	local haut = Vector(r[4], r[7], r[10])
	local arriere = Vector(-r[5], -r[8], -r[11])
	local gauche = Vector(r[6], r[9], r[12])

	local hmin, hmax = math.huge, -math.huge
	for i = 1, #L, 4 do
		if L[i + 3] > 0.2 then
			local h = L[i] * haut.x + L[i + 1] * haut.y + L[i + 2] * haut.z
			hmin, hmax = math.min(hmin, h), math.max(hmax, h)
		end
	end
	if hmin == math.huge then return nil end


	local cand = {}
	for i = 1, #L, 4 do
		if L[i + 3] > 0.2 then
			local v = Vector(L[i], L[i + 1], L[i + 2])
			local h, l = v:Dot(haut), v:Dot(gauche)
			if h < hmin + 0.4 * (hmax - hmin) and math.abs(l) < 3 then cand[#cand + 1] = { v:Dot(arriere), v } end
		end
		if i % 400 == 1 then Pe.Pause() end
	end
	if #cand == 0 then return nil end
	table.sort(cand, function(x, y) return x[1] > y[1] end)
	local best = cand[math.min(3, #cand)][2]
	local o = best + arriere * (D.rayon * (1 - 2 * R.enfonce)) + haut * (D.rayon * 0.25)
	return { o.x, o.y, o.z, arriere.x, arriere.y, arriere.z, haut.x, haut.y, haut.z, gauche.x, gauche.y, gauche.z }
end

local function place(ent, os)
	local mdl = ent:GetModel() or ""
	local corps = Pe.Corps(ent)
	local cle = mdl .. "|" .. corps
	local p = places[cle]
	if p ~= nil then return p or nil end
	places[cle] = false
	local os1 = ent:LookupBone("ValveBiped.Bip01_Spine1")
	local b4 = ent:LookupBone("ValveBiped.Bip01_Spine4")
	Pe.Executer(function() return mesurer(mdl, corps, os, os1, b4) end, function(res)
		places[cle] = res or { 0, -5.5, 0, 0, -1, 0, 1, 0, 0, 0, 0, 1 }
	end, "pq " .. cle)
	return nil
end



if Q.CS and IsValid(Q.CS) then Q.CS:Remove() end
Q.CS = nil
local function rouleau()
	if IsValid(Q.CS) then return Q.CS end
	if Q.absent and RealTime() < Q.absent then return nil end
	if not file.Exists(Q.Modele, "GAME") then Q.absent = RealTime() + 30 return nil end
	local m = ClientsideModel(Q.Modele, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	Q.CS = m
	return m
end



local MAT = Material(Q.Bande)
local UP = Vector(0, 0, 1)
local TR = { mask = MASK_SOLID_BRUSHONLY }
local TRR = {}
TR.output = TRR


local function nouvelle(depart, droite)
	local c = { P = {}, A = {}, S = {}, W = {}, G = {}, n = R.base, rr = 0, sdeb = 0 }
	for i = 1, R.base do

		local p = depart - Vector(0, 0, math.min((i - 1) * R.seg, 30))

		if (i - 1) * R.seg > 30 then p = p + (droite:Cross(UP)) * ((i - 1) * R.seg - 30) end
		c.P[i], c.A[i], c.S[i], c.W[i], c.G[i] = p, Vector(p), (i - 1) * R.seg, Vector(droite), -math.huge
	end
	return c
end

local function simuler(c, ancre, droite, dt, porteurPos, ceinture, solDefaut)
	local P, A, n = c.P, c.A, c.n
	local air = R.air ^ (dt * 60)
	local g = R.gravite * dt * dt
	local i0 = ancre and 2 or 1
	for i = i0, n do
		local p, a = P[i], A[i]
		local vx, vy, vz = (p.x - a.x) * air, (p.y - a.y) * air, (p.z - a.z) * air
		a:Set(p)
		p:SetUnpacked(p.x + vx, p.y + vy, p.z + vz - g)
	end
	if ancre then P[1]:Set(ancre) A[1]:Set(ancre) end

	local L = R.seg
	for _ = 1, 6 do
		for i = 1, n - 1 do
			local p, q = P[i], P[i + 1]
			local dx, dy, dz = q.x - p.x, q.y - p.y, q.z - p.z
			local d = math.sqrt(dx * dx + dy * dy + dz * dz)
			if d > L then
				local k = (d - L) / d
				if i == 1 and ancre then
					q:SetUnpacked(q.x - dx * k, q.y - dy * k, q.z - dz * k)
				else
					k = k * 0.5
					p:SetUnpacked(p.x + dx * k, p.y + dy * k, p.z + dz * k)
					q:SetUnpacked(q.x - dx * k, q.y - dy * k, q.z - dz * k)
				end
			end
		end

		for i = i0, n do
			local p = P[i]
			local gz = c.G[i]


			if gz == -math.huge and solDefaut then gz = solDefaut end
			if p.z < gz + R.sol then
				p.z = gz + R.sol
				local a = A[i]
				a.x = a.x + (p.x - a.x) * R.frottement
				a.y = a.y + (p.y - a.y) * R.frottement
			end
			if porteurPos and p.z < ceinture then
				local dx, dy = p.x - porteurPos.x, p.y - porteurPos.y
				local d2 = dx * dx + dy * dy
				if d2 < R.jambes * R.jambes and d2 > 0.01 then
					local k = R.jambes / math.sqrt(d2)
					p.x, p.y = porteurPos.x + dx * k, porteurPos.y + dy * k
				end



				local J = c.jambesSeg
				if J then
					for s = 1, #J do
						local g = J[s]
						local ax, ay, az = g[1].x, g[1].y, g[1].z
						local bx, by, bz = g[2].x - ax, g[2].y - ay, g[2].z - az
						local l2 = bx * bx + by * by + bz * bz
						local u = l2 > 0 and math.Clamp(((p.x - ax) * bx + (p.y - ay) * by + (p.z - az) * bz) / l2, 0, 1) or 0
						local cx, cy, cz = ax + bx * u, ay + by * u, az + bz * u
						local ex, ey, ez = p.x - cx, p.y - cy, p.z - cz
						local e2 = ex * ex + ey * ey + ez * ez
						local r = g[3]
						if e2 < r * r and e2 > 1e-4 then
							local k = r / math.sqrt(e2)
							p:SetUnpacked(cx + ex * k, cy + ey * k, cz + ez * k)
						end
					end
				end
			end
		end
		if ancre then P[1]:Set(ancre) end
	end

	for _ = 1, R.tracesParImage do
		c.rr = c.rr % n + 1
		local p = P[c.rr]


		local h = math.max(p.z, ancre and ancre.z or p.z) + 12
		TR.start = Vector(p.x, p.y, h)
		TR.endpos = Vector(p.x, p.y, math.min(p.z, h - 12) - 40)
		util.TraceLine(TR)
		c.G[c.rr] = TRR.Hit and TRR.HitPos.z or -math.huge
	end

	for i = 1, n do
		local t = (i < n) and (P[i + 1] - P[i]) or (P[i] - P[i - 1])
		local l = t:Length()
		if l > 0.01 then t:Div(l) end
		local w = c.W[i]
		if P[i].z < c.G[i] + R.sol + 0.6 then
			local plat = UP:Cross(t)
			if plat:Dot(w) < 0 then plat:Mul(-1) end
			w:Set(w * 0.7 + plat * 0.3)
		elseif i == 1 and droite then
			w:Set(droite)
		end
		w:Sub(t * w:Dot(t))
		if w:LengthSqr() < 0.01 then w:Set(UP:Cross(t)) end
		w:Normalize()
		if i > 1 and w:Dot(c.W[i - 1]) < 0 then w:Mul(-1) end
	end
end


local OS_JAMBES = { { "ValveBiped.Bip01_L_Thigh", "ValveBiped.Bip01_L_Calf", 6.5 }, { "ValveBiped.Bip01_L_Calf", "ValveBiped.Bip01_L_Foot", 5 },
	{ "ValveBiped.Bip01_L_Foot", "ValveBiped.Bip01_L_Toe0", 4 }, { "ValveBiped.Bip01_R_Thigh", "ValveBiped.Bip01_R_Calf", 6.5 },
	{ "ValveBiped.Bip01_R_Calf", "ValveBiped.Bip01_R_Foot", 5 }, { "ValveBiped.Bip01_R_Foot", "ValveBiped.Bip01_R_Toe0", 4 } }
local idsJambes = {}
local function jambes(porteur)
	local mdl = porteur:GetModel()
	local ids = idsJambes[mdl]
	if not ids then
		ids = {}
		for i, j in ipairs(OS_JAMBES) do
			local a, b = porteur:LookupBone(j[1]), porteur:LookupBone(j[2])
			if a and b then ids[#ids + 1] = { a, b, j[3] } end
		end
		idsJambes[mdl] = ids
	end
	local out = porteur.kvnPqJambes or {}
	porteur.kvnPqJambes = out
	local n = 0
	for _, g in ipairs(ids) do
		local pa, pb = porteur:GetBonePosition(g[1]), porteur:GetBonePosition(g[2])
		if pa and pb then
			n = n + 1
			out[n] = out[n] or {}
			out[n][1], out[n][2], out[n][3] = pa, pb, g[3]
		end
	end
	for k = n + 1, #out do out[k] = nil end
	return out
end

local function dessinerBande(c, alpha)
	if not MAT or MAT:IsError() then return end
	local P, W, S, n = c.P, c.W, c.S, c.n
	if n < 2 then return end
	local hw = D.largeur * 0.5

	local col = {}
	for i = 1, n, 2 do
		local l = render.GetLightColor(P[i])



		local t = (i < n) and (P[i + 1] - P[i]) or (P[i] - P[i - 1])
		local nrm = W[i]:Cross(t)
		local ln = nrm:Length()
		local face = ln > 1e-4 and math.abs(nrm.z / ln * 0.75 + nrm.x / ln * 0.25) or 1
		local sol = (P[i].z < c.G[i] + R.sol + 0.8) and 0.86 or 1
		local k = 255 * 1.12 * (0.72 + 0.28 * face) * sol
		col[i] = { math.min(240, 14 + k * l.x ^ 0.42), math.min(240, 14 + k * l.y ^ 0.42), math.min(234, 14 + k * l.z ^ 0.42) }
	end
	for i = 2, n, 2 do col[i] = col[i - 1] end
	render.SetMaterial(MAT)
	mesh.Begin(MATERIAL_QUADS, n - 1)
	for i = 1, n - 1 do
		local p, q, w, x = P[i], P[i + 1], W[i] * hw, W[i + 1] * hw
		local v0, v1 = S[i] / R.feuille, S[i + 1] / R.feuille
		local a, b = col[i], col[i + 1]
		mesh.Position(p - w) mesh.TexCoord(0, 0, v0) mesh.Color(a[1], a[2], a[3], alpha) mesh.AdvanceVertex()
		mesh.Position(p + w) mesh.TexCoord(0, 1, v0) mesh.Color(a[1], a[2], a[3], alpha) mesh.AdvanceVertex()
		mesh.Position(q + x) mesh.TexCoord(0, 1, v1) mesh.Color(b[1], b[2], b[3], alpha) mesh.AdvanceVertex()
		mesh.Position(q - x) mesh.TexCoord(0, 0, v1) mesh.Color(b[1], b[2], b[3], alpha) mesh.AdvanceVertex()
	end
	mesh.End()
end



local morceaux = {}
Q.Morceaux = morceaux
local function dechirer(c, ancre)
	local garde = R.base
	if c.n <= garde then return end
	local m = { P = {}, A = {}, S = {}, W = {}, G = {}, n = c.n - garde + 1, rr = 0 }
	for i = garde, c.n do
		local k = i - garde + 1
		m.P[k], m.A[k], m.S[k], m.W[k], m.G[k] = c.P[i], c.A[i], c.S[i], c.W[i], c.G[i]
		if i > garde then c.P[i], c.A[i], c.S[i], c.W[i], c.G[i] = nil, nil, nil, nil, nil end
	end
	m.P[1] = Vector(c.P[garde]) m.A[1] = Vector(c.A[garde]) m.W[1] = Vector(c.W[garde])
	c.n = garde
	morceaux[#morceaux + 1] = { c = m, t0 = RealTime() }
	sound.Play(Q.SonDechire, c.P[garde], 62, math.random(95, 108), 0.8)
end




local sons = setmetatable({}, { __mode = "k" })
timer.Create("KvnCosm_PQSons", 0.5, 0, function()
	local now = RealTime()
	for e in pairs(sons) do
		if now - (e.vu or 0) > 0.5 then
			if e.son then e.son:Stop() end
			sons[e] = nil
		end
	end
end)

local function dessinerPQ(ent, e, porteur, sansRouleau)
	local os = e.os
	if not os or e.mdl ~= ent:GetModel() then
		os = ent:LookupBone("ValveBiped.Bip01_Spine")
		e.os, e.mdl = os, ent:GetModel()
	end
	if not os then return end
	local now = RealTime()
	local dt = math.Clamp(now - (e.t or now), 0, 1 / 20)
	e.t = now
	local o, arriere, haut, gauche, s, ancre



	local fp = porteur == LocalPlayer() and not porteur:ShouldDrawLocalPlayer() and ent == porteur
	if fp then
		local a = Angle(0, porteur:EyeAngles().y, 0)
		local f = a:Forward()
		arriere, haut, gauche, s = -f, Vector(0, 0, 1), -a:Right(), 1
		ancre = porteur:GetPos() - f * (e.fpRecul or 7) + Vector(0, 0, e.fpHaut or 38)
		o = ancre
	else
		local m = ent:GetBoneMatrix(os)
		if not m then return end
		local p = place(ent, os)
		if not p then return end
		s = m:GetForward():Length()
		o = m * Vector(p[1], p[2], p[3])
		local function dir(x, y, z)
			local v = m * Vector(x, y, z) - m:GetTranslation()
			v:Normalize()
			return v
		end
		arriere, haut, gauche = dir(p[4], p[5], p[6]), dir(p[7], p[8], p[9]), dir(p[10], p[11], p[12])

		local rr = D.rayon * s
		ancre = o - haut * (rr * 0.92) + arriere * (rr * 0.25)
		if porteur == LocalPlayer() and ent == porteur then
			local f = Angle(0, porteur:EyeAngles().y, 0):Forward()
			local d = ancre - porteur:GetPos()
			e.fpRecul, e.fpHaut = -d:Dot(f), d.z
		end
	end
	local r = D.rayon * s
	local c = e.chaine
	if not c or (c.P[1] and c.P[1]:DistToSqr(ancre) > 200 * 200) then
		c = nouvelle(ancre, -gauche)
		e.chaine, e.rot, e.arret = c, 0, 0
	end

	local v = porteur:IsPlayer() and porteur:GetVelocity():Length2D() or 0
	if v > R.courseMin and c.n < R.max then
		e.libre = (e.libre or 0) + (v - R.courseMin) * R.deroule * dt
		while e.libre >= R.seg and c.n < R.max do
			e.libre = e.libre - R.seg
			table.insert(c.P, 2, Vector(ancre)) table.insert(c.A, 2, Vector(ancre))
			c.sdeb = c.sdeb - R.seg
			table.insert(c.S, 2, c.sdeb) table.insert(c.W, 2, Vector(-gauche)) table.insert(c.G, 2, -math.huge)
			c.n = c.n + 1
			e.rot = (e.rot or 0) + math.deg(R.seg / math.max(r, 0.5))
		end
	end
	if v < 50 then e.arret = (e.arret or 0) + dt else e.arret = 0 end
	if e.arret > R.arret and c.n > R.base then dechirer(c, ancre) end

	local sonne = v > 150 and porteur:IsPlayer() and porteur:IsOnGround()
	e.vu = now
	sons[e] = true
	if sonne then
		if not e.son then e.son = CreateSound(porteur, Q.SonFroisse) end
		if not e.son:IsPlaying() then e.son:PlayEx(0, 100) end
		e.son:ChangeVolume(math.Clamp((v - 150) / 250, 0.15, 0.55), 0.2)
		e.son:ChangePitch(math.Clamp(85 + v / 12, 90, 120), 0.2)
	elseif e.son and e.son:IsPlaying() then
		e.son:FadeOut(0.3)
	end


	local pp = KvnCosm.EstPorteur(porteur) and porteur:GetPos() or nil
	c.jambesSeg = pp and jambes(porteur) or nil
	simuler(c, ancre, -gauche, dt, pp, o.z, pp and (porteur.KvnSol or (porteur:IsOnGround() and pp.z)) or nil)

	if not sansRouleau then
		local md = rouleau()
		if md then
			local L = Matrix()
			L:SetForward(arriere) L:SetRight(-gauche) L:SetUp(haut)
			L:SetTranslation(o)
			L:Rotate(Angle(0, 0, 0))
			local Rt = Matrix() Rt:Rotate(Angle(-(e.rot or 0), 0, 0))
			L:Mul(Rt)
			if md.kvnEch ~= s then md:SetModelScale(s, 0) md.kvnEch = s end
			md:SetPos(L:GetTranslation()) md:SetAngles(L:GetAngles()) md:SetupBones() md:DrawModel()
		end
	end
	dessinerBande(c, 255)
end

CL.pq = {
	distance = 1500,
	dessiner = function(ply, e) dessinerPQ(ply, e, ply, false) end,
	ragdoll = function(rag, ply, e) dessinerPQ(rag, e, rag, false) end,
}




hook.Add("PostDrawTranslucentRenderables", "KvnCosm_PQ", function(profondeur, ciel)
	if profondeur or ciel then return end
	local moi = LocalPlayer()
	if IsValid(moi) and moi:Alive() and not moi:ShouldDrawLocalPlayer() and KvnCosm.Porte(moi, "pq") and KvnCosm.Visible(moi) then
		dessinerPQ(moi, KvnCosm.Etat(moi, "pq"), moi, true)
	end
	if #morceaux == 0 then return end
	local now = RealTime()
	for i = #morceaux, 1, -1 do
		local k = morceaux[i]
		local t = now - k.t0
		if t > 10 then
			table.remove(morceaux, i)
		else
			local c = k.c

			local dt = math.Clamp(now - (k.t or now), 0, 1 / 20)
			k.t = now
			if t < 4 then simuler(c, nil, nil, dt, nil, -math.huge) end
			dessinerBande(c, t > 8 and 255 * (1 - (t - 8) / 2) or 255)
		end
	end
end)

