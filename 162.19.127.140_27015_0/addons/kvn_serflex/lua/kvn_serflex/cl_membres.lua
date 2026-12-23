-- oink.industries
-- lua source: addons/kvn_serflex/lua/kvn_serflex/cl_membres.lua









local S = KvnSerflex
local V = "ValveBiped.Bip01_"




local FICHES = {}
local function fiche(ent)
	local m = ent:GetModel() or ""
	local f = FICHES[m]
	if f ~= nil then return f or nil end
	f = { L = {}, R = {} }
	local function os_(n) return ent:LookupBone(V .. n) end
	f.bassin, f.cg, f.cd = os_("Pelvis"), os_("L_Thigh"), os_("R_Thigh")
	f.haut, f.tete, f.cou = os_("Spine4") or os_("Neck1"), os_("Head1"), os_("Neck1")
	f.buste = os_("Spine") or os_("Spine1") or os_("Spine2")
	local ok = f.bassin and f.cg and f.cd and f.haut and f.tete
	for _, c in ipairs({ "L", "R" }) do
		local b = f[c]
		b.u, b.f, b.h = os_(c .. "_UpperArm"), os_(c .. "_Forearm"), os_(c .. "_Hand")
		ok = ok and b.u and b.f and b.h
	end
	if not ok then
		FICHES[m] = false
		return nil
	end
	local n = ent:GetBoneCount() or 0
	local parent = {}
	for i = 0, n - 1 do parent[i] = ent:GetBoneParent(i) end
	local function sous(i, racine)
		while i and i >= 0 do
			if i == racine then return true end
			i = parent[i]
		end
		return false
	end
	for _, c in ipairs({ "L", "R" }) do
		local b = f[c]
		b.gu, b.gf, b.gh = {}, {}, {}
		for i = 0, n - 1 do
			if i ~= b.u and i ~= b.f and i ~= b.h then
				if sous(i, b.h) then b.gh[#b.gh + 1] = i
				elseif sous(i, b.f) then b.gf[#b.gf + 1] = i
				elseif sous(i, b.u) then b.gu[#b.gu + 1] = i end
			end
		end
		b.doigts = {}
		for d = 0, 4 do
			local l = {}
			for _, s in ipairs({ "", "1", "2" }) do l[#l + 1] = os_(c .. "_Finger" .. d .. s) end
			if #l == 3 then b.doigts[d] = l end
		end
	end
	f.gtete, f.gbuste, f.tous = {}, {}, {}
	for i = 0, n - 1 do
		f.tous[#f.tous + 1] = i
		if sous(i, f.cou or f.tete) then f.gtete[#f.gtete + 1] = i end
		if f.buste and sous(i, f.buste) then f.gbuste[#f.gbuste + 1] = i end
	end
	FICHES[m] = f
	return f
end
S.FicheOs = fiche



local function repere(x, z, pos)
	local m = Matrix()
	m:SetAngles(x:AngleEx(z))
	m:SetTranslation(pos)
	return m
end
S.Repere = repere

local function axeX(m) return m:GetAngles():Forward() end
local function axeZ(m) return m:GetAngles():Up() end

local function orthogonal(v, x)
	v = v - x * v:Dot(x)
	if v:LengthSqr() < 1e-6 then return nil end
	v:Normalize()
	return v
end

local function deplacer(ent, liste, d)
	for i = 1, #liste do
		local b = liste[i]
		local m = ent:GetBoneMatrix(b)
		if m then ent:SetBoneMatrix(b, d * m) end
	end
end





function S.PoserBras(ent, f, c, pos, vers, paume, coude, w, doigts)
	local b = f[c]
	local mu, mf, mh = ent:GetBoneMatrix(b.u), ent:GetBoneMatrix(b.f), ent:GetBoneMatrix(b.h)
	if not (mu and mf and mh) then return end
	local ep, co, ma = mu:GetTranslation(), mf:GetTranslation(), mh:GetTranslation()
	local l1, l2 = ep:Distance(co), co:Distance(ma)
	if l1 < 1 or l2 < 1 then return end
	local but = LerpVector(w, ma, pos)
	local d = but - ep
	local l = d:Length()
	if l < 1 then return end
	d:Mul(1 / l)
	local lm = math.Clamp(l, math.abs(l1 - l2) + 0.5, (l1 + l2) * 0.985)
	if lm ~= l then
		l = lm
		but = ep + d * l
	end

	local p1 = orthogonal(coude, d) or orthogonal(Vector(0, 0, -1), d)
	local p0 = orthogonal(co - ep, d) or p1
	local p = orthogonal(LerpVector(w, p0, p1), d) or p1
	local a = (l1 * l1 - l2 * l2 + l * l) / (2 * l)
	local h = math.sqrt(math.max(l1 * l1 - a * a, 0))
	co = ep + d * a + p * h
	local zb = d:Cross(p)

	vers = vers:GetNormalized()
	local y = orthogonal(paume * -1, vers) or orthogonal(Vector(0, 0, 1), vers)
	local z = vers:Cross(y)
	local hx = LerpVector(w, axeX(mh), vers)
	if hx:LengthSqr() < 0.01 then hx = vers end
	hx:Normalize()
	local hz = orthogonal(LerpVector(w, axeZ(mh), z), hx) or z

	local fx = (but - co):GetNormalized()
	local t = 0
	local zp = orthogonal(hz, fx)
	if zp then t = math.atan2(fx:Dot(zb:Cross(zp)), zb:Dot(zp)) end
	local zf = zb * math.cos(t * 0.5) + fx:Cross(zb) * math.sin(t * 0.5)
	local nu, nf, nh = repere((co - ep):GetNormalized(), zb, ep), repere(fx, zf, co), repere(hx, hz, but)
	local du, df, dh = nu * mu:GetInverseTR(), nf * mf:GetInverseTR(), nh * mh:GetInverseTR()
	deplacer(ent, b.gu, du)
	deplacer(ent, b.gf, df)

	if doigts and w > 0.02 then
		for k, l3 in pairs(b.doigts) do
			local parent, ancien = nh, mh
			for j = 1, 3 do
				local m = ent:GetBoneMatrix(l3[j])
				local r = doigts[k] and doigts[k][j]
				if not m or not r then break end
				local loc = ancien:GetInverseTR() * m
				local n = Matrix()
				n:SetTranslation(loc:GetTranslation())
				n:SetAngles(LerpAngle(w, loc:GetAngles(), r))
				n = parent * n
				ent:SetBoneMatrix(l3[j], n)
				parent, ancien = n, m
			end
		end
	else
		deplacer(ent, b.gh, dh)
	end
	ent:SetBoneMatrix(b.u, nu)
	ent:SetBoneMatrix(b.f, nf)
	ent:SetBoneMatrix(b.h, nh)
end




local function corps(ent, f)
	local b, g, d, h = ent:GetBoneMatrix(f.bassin), ent:GetBoneMatrix(f.cg), ent:GetBoneMatrix(f.cd), ent:GetBoneMatrix(f.haut)
	if not (b and g and d and h) then return end
	local o = b:GetTranslation()
	local haut = h:GetTranslation() - o
	if haut:LengthSqr() < 4 then return end
	haut:Normalize()
	local gauche = orthogonal(g:GetTranslation() - d:GetTranslation(), haut)
	if not gauche then return end
	return o, gauche:Cross(haut), gauche, haut
end

S.CorpsRepere = corps


local function place(e, ep, devant, gauche, haut, L, s)
	local arr, lat = (e.dos or 7.2) + 2.1, s * 2.05
	local dx, dy = ep:Dot(devant) + arr, ep:Dot(gauche) - lat
	return arr, lat, ep:Dot(haut) - math.sqrt(math.max((L * 0.93) ^ 2 - dx * dx - dy * dy, 16))
end


function S.PoignetsJoints(ent)
	local f = fiche(ent)
	if not f then return nil end
	local o, devant, gauche, haut = corps(ent, f)
	if not o then return nil end
	local m = S.MesuresLues[string.lower(ent:GetModel() or "")]
	local e = { dos = m and m.dos or nil }
	local T = Vector(0, 0, 0)
	for _, c in ipairs({ "L", "R" }) do
		local mu, mf, mh = ent:GetBoneMatrix(f[c].u), ent:GetBoneMatrix(f[c].f), ent:GetBoneMatrix(f[c].h)
		if not (mu and mf and mh) then return nil end
		local L = mu:GetTranslation():Distance(mf:GetTranslation()) + mf:GetTranslation():Distance(mh:GetTranslation())
		local arr, lat, z = place(e, mu:GetTranslation() - o, devant, gauche, haut, L, c == "L" and 1 or -1)
		T = T + (o - devant * arr + gauche * lat + haut * z) * 0.5
	end
	return T, devant, gauche, haut
end



S.Corps = S.Corps or {}

local function poser(ent)
	local e = S.Corps[ent.KvnSerflexId]
	if not e or not ent:IsPlayer() then return end
	local f = fiche(ent)
	if not f then return end

	local r = e.reaction

	local pas = e.geste and e.geste.pas
	if pas then
		local T = Matrix()
		T:SetTranslation(pas * (e.geste.w or 1))
		deplacer(ent, f.tous, T)
	end
	local pen = e.geste and e.geste.penche
	if pen and pen > 0.2 then r = { buste = { pen * (e.geste.w or 1), 0, 0 }, tete = { -pen * 0.55 * (e.geste.w or 1), 0, 0 } } end
	if r and (r.buste or r.tete) then
		local o, devant, gauche, haut = corps(ent, f)
		if o then
			for _, q in ipairs({ { r.buste, f.gbuste, f.buste }, { r.tete, f.gtete, f.cou or f.tete } }) do
				local a, l, pivot = q[1], q[2], q[3]
				local m = a and pivot and ent:GetBoneMatrix(pivot)
				if m then
					local ang = Angle(0, 0, 0)
					ang:RotateAroundAxis(gauche, a[1])
					ang:RotateAroundAxis(haut, a[2])
					ang:RotateAroundAxis(devant, a[3] or 0)
					local R, T, Ti = Matrix(), Matrix(), Matrix()
					local c = m:GetTranslation()
					R:SetAngles(ang)
					T:SetTranslation(c)
					Ti:SetTranslation(c * -1)
					deplacer(ent, l, T * R * Ti)
				end
			end
		end
	end
	local w = e.w or 0
	local fr = e.frotte
	if w > 0.003 or fr then
		local o, devant, gauche, haut = corps(ent, f)
		if o then
			for _, c in ipairs({ "L", "R" }) do
				local s = c == "L" and 1 or -1
				local mu, mf, mh = ent:GetBoneMatrix(f[c].u), ent:GetBoneMatrix(f[c].f), ent:GetBoneMatrix(f[c].h)
				if mu and mf and mh then
					local L = mu:GetTranslation():Distance(mf:GetTranslation()) + mf:GetTranslation():Distance(mh:GetTranslation())
					local ep = mu:GetTranslation() - o
					local w = c == "L" and (e.wg or w) or c == "R" and (e.wd or w) or w
					if w > 0.003 then

						local arr, lat, z = place(e, ep, devant, gauche, haut, L, s)
						local F = e.force
						if F then arr, lat, z = arr + F[1], lat + F[2], z + F[3] end

						local arc = math.sin(math.min(w, 1) * math.pi)
						local but = o - devant * (arr - arc * 4) + gauche * (lat + s * arc * 7) + haut * z
						S.PoserBras(ent, f, c, but, haut * -0.95 - devant * 0.22 - gauche * (s * 0.20), devant * -0.90 + gauche * (s * 0.38),
							devant * -0.75 + gauche * (s * 0.95) - haut * 0.1, w)
					elseif fr then

						local k = math.sin(fr.t * 15) * 1.1
						local but = o + devant * ((e.dos or 7.2) + 4.5) + gauche * (s * 2.1 + k * 0.4) + haut * (ep:Dot(haut) - L * 0.60 + s * (0.9 + k))
						S.PoserBras(ent, f, c, but, devant * 0.45 - gauche * (s * 0.85) + haut * 0.25, devant * -0.55 + haut * (s * 0.35) - gauche * (s * 0.2),
							gauche * s - haut * 0.9 - devant * 0.2, fr.w)
					end
				end
			end
		end
	end

	local g = e.geste
	if g then
		for _, c in ipairs({ "L", "R" }) do
			local m = g[c]
			if m and g.w > 0.003 then S.PoserBras(ent, f, c, m.pos, m.vers, m.paume, m.coude, g.w, m.doigts) end
		end
	end
end

local function rappel(ent)
	if S.MembresErreur then return end
	local ok, err = pcall(poser, ent)
	if not ok then
		S.MembresErreur = true
		ErrorNoHalt("[Kaven Serflex] bras : " .. tostring(err) .. "\n")
	end
end


function S.CorpsDe(p)
	local id = p:UserID()
	local e = S.Corps[id]
	if not e then
		e = { w = 0 }
		S.Corps[id] = e
	end
	if e.ent ~= p then
		e.ent = p
		p.KvnSerflexId = id
		if p.KvnSerflexRappel then p:RemoveCallback("BuildBonePositions", p.KvnSerflexRappel) end
		p.KvnSerflexRappel = p:AddCallback("BuildBonePositions", rappel)
	end
	return e
end

function S.CorpsRange(id)
	local e = S.Corps[id]
	S.Corps[id] = nil
	for _, cle in ipairs({ "serflex", "baillon", "bandeau", "anneau" }) do
		if e and IsValid(e[cle]) then e[cle]:Remove() end
	end
	local p = e and e.ent
	if IsValid(p) and e.arc9 then p.ARC9_HoldingProp = nil end
	if IsValid(p) and p.KvnSerflexRappel then
		p:RemoveCallback("BuildBonePositions", p.KvnSerflexRappel)
		p.KvnSerflexRappel = nil
	end
end

