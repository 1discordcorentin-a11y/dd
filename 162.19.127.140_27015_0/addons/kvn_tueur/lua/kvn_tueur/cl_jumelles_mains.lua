-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_jumelles_mains.lua




























KvnTueur = KvnTueur or {}
KvnTueur.JumellesMains = KvnTueur.JumellesMains or {}
local MN = KvnTueur.JumellesMains
local ARME = "kvn_tueur_jumelles"

local sqrt, abs, max, min, cos, sin, rad, deg = math.sqrt, math.abs, math.max, math.min, math.cos, math.sin, math.rad, math.deg
local atan2 = math.atan2
local Clamp = math.Clamp





local function mul(o, a, b)
	local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12 = a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12]
	local b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11, b12 = b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12]
	o[1] = a1 * b1 + a2 * b5 + a3 * b9
	o[2] = a1 * b2 + a2 * b6 + a3 * b10
	o[3] = a1 * b3 + a2 * b7 + a3 * b11
	o[4] = a1 * b4 + a2 * b8 + a3 * b12 + a4
	o[5] = a5 * b1 + a6 * b5 + a7 * b9
	o[6] = a5 * b2 + a6 * b6 + a7 * b10
	o[7] = a5 * b3 + a6 * b7 + a7 * b11
	o[8] = a5 * b4 + a6 * b8 + a7 * b12 + a8
	o[9] = a9 * b1 + a10 * b5 + a11 * b9
	o[10] = a9 * b2 + a10 * b6 + a11 * b10
	o[11] = a9 * b3 + a10 * b7 + a11 * b11
	o[12] = a9 * b4 + a10 * b8 + a11 * b12 + a12
	return o
end


local function mulInv(o, a, b)
	local r1, r2, r3, r4, r5, r6, r7, r8, r9 = a[1], a[5], a[9], a[2], a[6], a[10], a[3], a[7], a[11]
	local tx, ty, tz = -(a[1] * a[4] + a[5] * a[8] + a[9] * a[12]), -(a[2] * a[4] + a[6] * a[8] + a[10] * a[12]), -(a[3] * a[4] + a[7] * a[8] + a[11] * a[12])
	local b1, b2, b3, b4, b5, b6, b7, b8, b9, b10, b11, b12 = b[1], b[2], b[3], b[4], b[5], b[6], b[7], b[8], b[9], b[10], b[11], b[12]
	o[1] = r1 * b1 + r2 * b5 + r3 * b9
	o[2] = r1 * b2 + r2 * b6 + r3 * b10
	o[3] = r1 * b3 + r2 * b7 + r3 * b11
	o[4] = r1 * b4 + r2 * b8 + r3 * b12 + tx
	o[5] = r4 * b1 + r5 * b5 + r6 * b9
	o[6] = r4 * b2 + r5 * b6 + r6 * b10
	o[7] = r4 * b3 + r5 * b7 + r6 * b11
	o[8] = r4 * b4 + r5 * b8 + r6 * b12 + ty
	o[9] = r7 * b1 + r8 * b5 + r9 * b9
	o[10] = r7 * b2 + r8 * b6 + r9 * b10
	o[11] = r7 * b3 + r8 * b7 + r9 * b11
	o[12] = r7 * b4 + r8 * b8 + r9 * b12 + tz
	return o
end

local function depuis(o, vm)
	local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12 = vm:Unpack()
	o[1], o[2], o[3], o[4], o[5], o[6], o[7], o[8], o[9], o[10], o[11], o[12] = a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12
	return o
end

local function vers(vm, a)
	vm:SetUnpacked(a[1], a[2], a[3], a[4], a[5], a[6], a[7], a[8], a[9], a[10], a[11], a[12], 0, 0, 0, 1)
	return vm
end

local function nouvelle() return { 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 0 } end

local function rotation(a)
	local m = Matrix()
	m:Rotate(a)
	return depuis(nouvelle(), m)
end


local function repere(o, xx, xy, xz, yx, yy, yz, px, py, pz)
	local l = sqrt(xx * xx + xy * xy + xz * xz)
	xx, xy, xz = xx / l, xy / l, xz / l
	local k = yx * xx + yy * xy + yz * xz
	yx, yy, yz = yx - k * xx, yy - k * xy, yz - k * xz
	l = sqrt(yx * yx + yy * yy + yz * yz)
	if l < 1e-6 then yx, yy, yz = -xy, xx, 0 l = sqrt(yx * yx + yy * yy) + 1e-9 end
	yx, yy, yz = yx / l, yy / l, yz / l
	local zx, zy, zz = xy * yz - xz * yy, xz * yx - xx * yz, xx * yy - xy * yx
	o[1], o[2], o[3], o[4] = xx, yx, zx, px
	o[5], o[6], o[7], o[8] = xy, yy, zy, py
	o[9], o[10], o[11], o[12] = xz, yz, zz, pz
	return o
end


local function angles(o, p, y, r, px, py, pz)
	local sp, cp, sy, cy, sr, cr = sin(rad(p)), cos(rad(p)), sin(rad(y)), cos(rad(y)), sin(rad(r)), cos(rad(r))

	local fx, fy, fz = cp * cy, cp * sy, -sp
	local rx, ry, rz = -sr * sp * cy + cr * sy, -sr * sp * sy - cr * cy, -sr * cp
	local ux, uy, uz = cr * sp * cy + sr * sy, cr * sp * sy - sr * cy, cr * cp
	o[1], o[2], o[3], o[4] = fx, -rx, ux, px
	o[5], o[6], o[7], o[8] = fy, -ry, uy, py
	o[9], o[10], o[11], o[12] = fz, -rz, uz, pz
	return o
end


local squelettes = {}
local function squelette(modele, sequence)
	local cle = modele .. "|" .. (sequence or "")
	if squelettes[cle] ~= nil then return squelettes[cle] or nil end
	squelettes[cle] = false
	local e = ClientsideModel(modele, RENDERGROUP_OTHER)
	if not IsValid(e) then return nil end
	e:SetNoDraw(true)
	e:SetPos(Vector(0, 0, 0))
	e:SetAngles(Angle(0, 0, 0))
	if sequence then
		local s = e:LookupSequence(sequence)
		if s and s >= 0 then e:ResetSequence(s) e:SetCycle(0) end
	end
	e:InvalidateBoneCache()
	e:SetupBones()
	local t = { n = e:GetBoneCount(), nom = {}, parent = {}, abs = {}, loc = {}, idx = {} }
	for i = 0, t.n - 1 do
		local nom = e:GetBoneName(i)
		t.nom[i], t.idx[nom], t.parent[i] = nom, i, e:GetBoneParent(i)
		local m = e:GetBoneMatrix(i)
		if m then t.abs[i] = depuis(nouvelle(), m) end
	end
	for i = 0, t.n - 1 do
		local p = t.parent[i]
		if t.abs[i] then
			t.loc[i] = (p >= 0 and t.abs[p]) and mulInv(nouvelle(), t.abs[p], t.abs[i]) or depuis(nouvelle(), vers(Matrix(), t.abs[i]))
		end
	end
	e:Remove()
	squelettes[cle] = t
	return t
end





MN.Cotes = { L = 5.71, l = 5.63, h = 2.20, ecart = 1.55, rayon = 1.05, z = 0 }
local CT = MN.Cotes





MN.Reglages = {


	prise = { pos = Vector(0.3, -4.02, -2.40), doigts = Vector(0, 0.35, 0.94), dos = Vector(0, -0.94, 0.35) },


	doigts = { { -56, -75, -10 }, { -60, -65, -30 }, { -68, -35, -60 }, { -56, -50, -10 } },
	pouce = { Angle(-20, -20, 0), Angle(0, 15, 0), Angle(0, 10, 0) },

	epaule = Vector(2.2, -7.2, -10.6), pole = Vector(-0.25, -0.7, -1),



	bas = { o = Vector(18, -0.3, -6.5), a = Angle(-8, 0, 0) },
	yeux = { o = Vector(5.7, 0, -0.9), a = Angle(-2, 0, 0) },
	sortie = { o = Vector(-2, 0, -8), a = Angle(25, 0, 0) },

	main = { pos = Vector(1.9, -2.0, 0), x = Vector(0, 0, -1), z = Vector(-1, 0, 0) },
	oeil = { avant = 3.0, haut = -0.35 },
	distance = 1300,
	echelle = 1,
}
local RG = MN.Reglages

local prises = {}
local plis = {}
local function calculerPrise()
	local p, x, y = RG.prise.pos, RG.prise.doigts, RG.prise.dos
	prises[1] = repere(nouvelle(), x.x, x.y, x.z, y.x, y.y, y.z, p.x, p.y, p.z)
	prises[2] = repere(nouvelle(), x.x, -x.y, x.z, y.x, -y.y, y.z, p.x, -p.y, p.z)
	for cote = 1, 2 do
		local s = cote == 1 and 1 or -1
		local t = {}
		for d = 1, 4 do
			for j = 1, 3 do
				t["Finger" .. d .. (j == 1 and "" or tostring(j - 1))] = rotation(Angle(0, RG.doigts[d][j], 0))
			end
		end
		for j, suffixe in ipairs({ "0", "01", "02" }) do
			local a = RG.pouce[j]
			t["Finger" .. suffixe] = rotation(Angle(a.p * s, a.y, a.r * s))
		end
		plis[cote] = t
	end
end
calculerPrise()

local echelleMat
function MN.Regler(r)
	for k, v in pairs(r or {}) do RG[k] = v end
	calculerPrise()
	echelleMat = nil
end
function MN.Lire() return RG end



local function bras(haut, avant, sx, sy, sz, wx, wy, wz, px, py, pz, l1, l2)
	local dx, dy, dz = wx - sx, wy - sy, wz - sz
	local d = sqrt(dx * dx + dy * dy + dz * dz)
	if d < 1e-4 then d, dx, dy, dz = 1e-4, 1, 0, 0 end
	dx, dy, dz = dx / d, dy / d, dz / d
	local dd = Clamp(d, abs(l1 - l2) + 0.05, (l1 + l2) * 0.999)
	local k = px * dx + py * dy + pz * dz
	local qx, qy, qz = px - k * dx, py - k * dy, pz - k * dz
	local ql = sqrt(qx * qx + qy * qy + qz * qz)
	if ql < 1e-5 then qx, qy, qz, ql = -dy, dx, 0, sqrt(dx * dx + dy * dy) + 1e-9 end
	qx, qy, qz = qx / ql, qy / ql, qz / ql
	local a = (l1 * l1 - l2 * l2 + dd * dd) / (2 * dd)
	local h = sqrt(max(l1 * l1 - a * a, 0))
	local ex, ey, ez = sx + dx * a + qx * h, sy + dy * a + qy * h, sz + dz * a + qz * h
	local ux, uy, uz = ex - sx, ey - sy, ez - sz
	local ul = sqrt(ux * ux + uy * uy + uz * uz)
	ux, uy, uz = ux / ul, uy / ul, uz / ul
	local fx, fy, fz = wx - ex, wy - ey, wz - ez
	local fl = sqrt(fx * fx + fy * fy + fz * fz)
	if fl < 1e-6 then fx, fy, fz, fl = dx, dy, dz, 1 end
	fx, fy, fz = fx / fl, fy / fl, fz / fl
	local zx, zy, zz = fy * uz - fz * uy, fz * ux - fx * uz, fx * uy - fy * ux
	local zl = sqrt(zx * zx + zy * zy + zz * zz)
	if zl < 1e-4 then
		zx, zy, zz = qy * dz - qz * dy, qz * dx - qx * dz, qx * dy - qy * dx
		zl = sqrt(zx * zx + zy * zy + zz * zz) + 1e-9
	end
	zx, zy, zz = zx / zl, zy / zl, zz / zl
	local yx, yy, yz = zy * uz - zz * uy, zz * ux - zx * uz, zx * uy - zy * ux
	haut[1], haut[2], haut[3], haut[4] = ux, yx, zx, sx
	haut[5], haut[6], haut[7], haut[8] = uy, yy, zy, sy
	haut[9], haut[10], haut[11], haut[12] = uz, yz, zz, sz
	yx, yy, yz = zy * fz - zz * fy, zz * fx - zx * fz, zx * fy - zy * fx
	avant[1], avant[2], avant[3], avant[4] = fx, yx, zx, ex
	avant[5], avant[6], avant[7], avant[8] = fy, yy, zy, ey
	avant[9], avant[10], avant[11], avant[12] = fz, yz, zz, ez
end


local COTES = { "R", "L" }
local function planBras(sq, cible)
	local plan = { cotes = {} }
	for c, lettre in ipairs(COTES) do
		local p = "ValveBiped.Bip01_" .. lettre .. "_"
		local haut, avant, main = cible:LookupBone(p .. "UpperArm"), cible:LookupBone(p .. "Forearm"), cible:LookupBone(p .. "Hand")
		local rh, ra, rm = sq.idx[p .. "UpperArm"], sq.idx[p .. "Forearm"], sq.idx[p .. "Hand"]
		if not (haut and avant and main and rh and ra and rm and sq.abs[rh] and sq.abs[ra] and sq.abs[rm]) then return nil end
		local function dist(i, j) local a, b = sq.abs[i], sq.abs[j] return sqrt((a[4] - b[4]) ^ 2 + (a[8] - b[8]) ^ 2 + (a[12] - b[12]) ^ 2) end
		local cote = { haut = haut, avant = avant, main = main, l1 = dist(rh, ra), l2 = dist(ra, rm),
			mHaut = nouvelle(), mAvant = nouvelle(), mMain = nouvelle(), enfants = {} }
		local matrice = { [rh] = cote.mHaut, [ra] = cote.mAvant, [rm] = cote.mMain }
		for i = 0, sq.n - 1 do
			local pr = sq.parent[i]
			if not matrice[i] and pr >= 0 and matrice[pr] and sq.loc[i] then
				local ci = cible:LookupBone(sq.nom[i])
				local suffixe = string.match(sq.nom[i], "_(Finger%d+)$")


				local absolu = suffixe ~= nil and string.match(suffixe, "^Finger[1-4]") ~= nil
				local e = { os = ci, pm = matrice[pr], loc = sq.loc[i], m = nouvelle(), doigt = suffixe, absolu = absolu, tmp = suffixe and nouvelle() or nil }
				matrice[i] = e.m
				cote.enfants[#cote.enfants + 1] = e
			end
		end
		plan.cotes[c] = cote
	end
	return plan
end

local scratch = Matrix()
local IDENTITE = nouvelle()
local ATTENTE = 15
local UTILISE = BONE_USED_BY_ANYTHING or 524032

local function ecrire(ent, os, m)
	if not ent:BoneHasFlag(os, UTILISE) then return false end
	vers(scratch, m)
	ent:SetBoneMatrix(os, scratch)
	return true
end

local function poserCote(ent, cote, c)
	if not ecrire(ent, cote.haut, cote.mHaut) then return end
	ecrire(ent, cote.avant, cote.mAvant)
	ecrire(ent, cote.main, cote.mMain)
	local pl = plis[c]
	for _, e in ipairs(cote.enfants) do
		local pli = e.doigt and pl[e.doigt]
		if e.absolu then
			local r, t, l = pli or IDENTITE, e.tmp, e.loc
			t[1], t[2], t[3], t[4] = r[1], r[2], r[3], l[4]
			t[5], t[6], t[7], t[8] = r[5], r[6], r[7], l[8]
			t[9], t[10], t[11], t[12] = r[9], r[10], r[11], l[12]
			mul(e.m, e.pm, t)
		elseif pli then
			mul(e.tmp, e.loc, pli)
			mul(e.m, e.pm, e.tmp)
		else
			mul(e.m, e.pm, e.loc)
		end
		if e.os then ecrire(ent, e.os, e.m) end
	end
end

local function enMain(ply)
	local w = IsValid(ply) and ply:GetActiveWeapon()
	return IsValid(w) and w:GetClass() == ARME and w or nil
end


MN.MODELE = "models/kaven/tueur/jumelles.mdl"
local modeleOk


local csm = MN.csm

local function modele()


	if modeleOk == nil then modeleOk = file.Exists(MN.MODELE, "GAME") end
	if not modeleOk then return nil end
	if not IsValid(csm) then
		csm = ClientsideModel(MN.MODELE, RENDERGROUP_OPAQUE)
		MN.csm = csm
		if not IsValid(csm) then modeleOk = false return nil end
		csm:SetNoDraw(true)
		csm:DrawShadow(false)
		echelleMat = nil
	end
	if echelleMat == nil then
		local k = tonumber(RG.echelle) or 1
		if abs(k - 1) > 0.001 then
			local m = Matrix()
			m:Scale(Vector(k, k, k))
			csm:EnableMatrix("RenderMultiply", m)
		else
			csm:DisableMatrix("RenderMultiply")
		end
		echelleMat = true
	end
	return csm
end
function MN.ModeleMonte() modele() return modeleOk == true end



local repli = MN.Repli or {}
MN.Repli = repli
local function construireRepli()
	if repli.mesh then return repli.mesh end
	repli.mat = CreateMaterial("kvn_tueur_jumelles_repli", "UnlitGeneric", {
		["$basetexture"] = "color/white", ["$vertexcolor"] = 1, ["$color"] = "[1 1 1]", ["$color2"] = "[1 1 1]",
	})
	local tris = {}
	local LX, LY, LZ = -0.45, 0.35, 0.82
	local ll = sqrt(LX * LX + LY * LY + LZ * LZ)
	LX, LY, LZ = LX / ll, LY / ll, LZ / ll
	local function sommet(x, y, z, nx, ny, nz, c)
		local d = max(0, nx * LX + ny * LY + nz * LZ)
		local k = 0.38 + 0.62 * d
		local spec = d ^ 24 * 0.55
		return { pos = Vector(x, y, z), normal = Vector(nx, ny, nz), u = 0, v = 0,
			color = Color(min(255, c[1] * k + 255 * spec * c[4]), min(255, c[2] * k + 255 * spec * c[4]), min(255, c[3] * k + 255 * spec * c[4]), 255) }
	end
	local function tri(a, b, c) tris[#tris + 1] = a tris[#tris + 1] = b tris[#tris + 1] = c end
	local CAOUT, METAL, VERRE, OEIL = { 22, 22, 24, 0.25 }, { 44, 45, 48, 0.8 }, { 10, 18, 22, 1 }, { 14, 14, 15, 0.15 }

	local function tube(x0, x1, cy, cz, r, n, c, bouchon0, bouchon1, cb0, cb1)
		for i = 0, n - 1 do
			local a0, a1 = i / n * math.pi * 2, (i + 1) / n * math.pi * 2
			local y0, z0, y1, z1 = cos(a0), sin(a0), cos(a1), sin(a1)
			local p00 = sommet(x0, cy + y0 * r, cz + z0 * r, 0, y0, z0, c)
			local p01 = sommet(x1, cy + y0 * r, cz + z0 * r, 0, y0, z0, c)
			local p10 = sommet(x0, cy + y1 * r, cz + z1 * r, 0, y1, z1, c)
			local p11 = sommet(x1, cy + y1 * r, cz + z1 * r, 0, y1, z1, c)
			tri(p00, p11, p01) tri(p00, p10, p11)
			if bouchon0 then tri(sommet(x0, cy, cz, -1, 0, 0, cb0), sommet(x0, cy + y0 * r, cz + z0 * r, -1, 0, 0, cb0), sommet(x0, cy + y1 * r, cz + z1 * r, -1, 0, 0, cb0)) end
			if bouchon1 then tri(sommet(x1, cy, cz, 1, 0, 0, cb1), sommet(x1, cy + y1 * r, cz + z1 * r, 1, 0, 0, cb1), sommet(x1, cy + y0 * r, cz + z0 * r, 1, 0, 0, cb1)) end
		end
	end
	local L, e, r, z = CT.L, CT.ecart, CT.rayon, CT.z or 0
	for s = -1, 1, 2 do
		local y = s * e
		tube(-L / 2 + 0.55, L / 2 - 0.12, y, z, r, 20, CAOUT)
		tube(L / 2 - 0.12, L / 2, y, z, r * 0.98, 20, METAL, false, true, nil, VERRE)
		tube(-L / 2, -L / 2 + 0.55, y, z, r * 0.74, 18, OEIL, true, false, VERRE)
	end

	local function boite(x0, x1, y0, y1, z0, z1, c)
		local P = { { x0, y0, z0 }, { x1, y0, z0 }, { x1, y1, z0 }, { x0, y1, z0 }, { x0, y0, z1 }, { x1, y0, z1 }, { x1, y1, z1 }, { x0, y1, z1 } }
		local F = { { 1, 2, 3, 4, 0, 0, -1 }, { 5, 8, 7, 6, 0, 0, 1 }, { 1, 5, 6, 2, 0, -1, 0 }, { 4, 3, 7, 8, 0, 1, 0 }, { 1, 4, 8, 5, -1, 0, 0 }, { 2, 6, 7, 3, 1, 0, 0 } }
		for _, f in ipairs(F) do
			local function v(i) local p = P[f[i]] return sommet(p[1], p[2], p[3], f[5], f[6], f[7], c) end
			tri(v(1), v(3), v(2)) tri(v(1), v(4), v(3))
		end
	end
	boite(-L / 2 + 0.7, L / 2 - 0.6, -e, e, -0.25, 0.42, CAOUT)
	tube(-L / 2 + 0.75, -L / 2 + 1.45, 0, 0.62, 0.42, 16, METAL, true, true, METAL, METAL)
	repli.mesh = Mesh(repli.mat)
	repli.mesh:BuildFromTriangles(tris)
	return repli.mesh
end

local mRepli, vRepli = Matrix(), Vector()
local vecTeinte = Vector(1, 1, 1)
local aObj, pObj = Angle(), Vector()


function MN.DessinerJumelles(o)
	local e = modele()
	if e then

		local fx, fy, fz, lx, ly, lz, uz = o[1], o[5], o[9], o[2], o[6], o[10], o[11]
		local xy = sqrt(fx * fx + fy * fy)
		if xy > 0.001 then
			aObj:SetUnpacked(deg(atan2(-fz, xy)), deg(atan2(fy, fx)), deg(atan2(lz, uz)))
		else
			aObj:SetUnpacked(deg(atan2(-fz, xy)), deg(atan2(-lx, ly)), 0)
		end
		pObj:SetUnpacked(o[4], o[8], o[12])
		e:SetPos(pObj)
		e:SetAngles(aObj)
		e:InvalidateBoneCache()
		e:SetupBones()
		e:DrawModel()
		return
	end
	local m = construireRepli()
	if not m then return end
	local t = RealTime()
	if t - (repli.t or 0) > 0.2 then
		repli.t = t
		vRepli:SetUnpacked(o[4], o[8], o[12])
		local c = render.GetLightColor(vRepli)
		local k = Clamp(0.3 + (c.x * 0.3 + c.y * 0.59 + c.z * 0.11) * 1.6, 0.32, 1.25)
		vecTeinte:SetUnpacked(k, k, k)
		repli.mat:SetVector("$color", vecTeinte)
	end
	local k = tonumber(RG.echelle) or 1
	vers(mRepli, o)
	if abs(k - 1) > 0.001 then mRepli:Scale(Vector(k, k, k)) end
	render.SetMaterial(repli.mat)
	cam.PushModelMatrix(mRepli)
	m:Draw()
	cam.PopModelMatrix()
end



local DUREE_MONTEE, DUREE_DESCENTE = 0.30, 0.24
MN.SEUIL_CACHE = 0.79
local PR = MN.PR or { p = 0, image = -1, t = 0 }
MN.PR = PR
local function lisse(x) return x * x * (3 - 2 * x) end

function MN.MajProgression()
	local f = FrameNumber()
	if PR.image == f then return PR.e end
	PR.image = f
	local w = enMain(LocalPlayer())
	local cible = (w and w:GetVise()) and 1 or 0
	local t = RealTime()
	local dt = Clamp(t - PR.t, 0, 0.1)
	PR.t = t
	if cible > PR.p then
		PR.p = min(1, PR.p + dt / DUREE_MONTEE)
	elseif cible < PR.p then
		PR.p = max(0, PR.p - dt / DUREE_DESCENTE)
	end
	if not w then PR.p = 0 end
	PR.e = lisse(PR.p)

	if PR.p > 0 or cible > 0 then
		local J = KvnTueur.Jumelles
		if J and J.Brancher then J.Brancher() end
	end
	return PR.e
end
function MN.Progression() return MN.MajProgression() end


local VM_MODELE = "models/weapons/c_arms.mdl"
local DUREE_SORTIE = 0.35
local P = MN.P or {}
MN.P = P
P.objLoc, P.vmW, P.objW = P.objLoc or nouvelle(), P.vmW or nouvelle(), P.objW or nouvelle()
P.vit = P.vit or 0
local tmpA, tmpH, tmpF, tmpC = nouvelle(), nouvelle(), nouvelle(), nouvelle()

local function preparerVue(vm)
	local ref = squelette(VM_MODELE, "reference")
	local idle = squelette(VM_MODELE, "fists_idle_01")
	if not ref or not idle then return end
	P.plan = planBras(ref, vm)
	P.tronc = {}
	local i, o = idle.idx["ValveBiped.Bip01_Spine4"], vm:LookupBone("ValveBiped.Bip01_Spine4")
	if i and o and idle.abs[i] then P.tronc[1] = { os = o, abs = idle.abs[i], m = nouvelle() } end
	P.clav = {}
	for c, lettre in ipairs(COTES) do
		local nom = "ValveBiped.Bip01_" .. lettre .. "_Clavicle"
		local ii, oo = idle.idx[nom], vm:LookupBone(nom)
		if ii and oo and idle.abs[ii] then P.clav[c] = { os = oo, abs = idle.abs[ii], m = nouvelle() } end
	end
end

local function retirerRappelVue()
	if not P.cb or P.retrait then return end
	P.retrait = true
	local vm, cb = P.vm, P.cb
	timer.Simple(0, function()
		if IsValid(vm) then vm:RemoveCallback("BuildBonePositions", cb) end
		if P.cb == cb then P.cb, P.vm = nil, nil end
		P.retrait = false
	end)
end


local function poserVue(ent, W, objLoc)
	if not P.plan or not P.tronc or not P.clav then return end
	for _, o in ipairs(P.tronc) do
		mul(o.m, W, o.abs)
		ecrire(ent, o.os, o.m)
	end
	local ep, po = RG.epaule, RG.pole
	for c, cote in ipairs(P.plan.cotes) do
		local s = c == 1 and 1 or -1
		local sx, sy, sz = ep.x, ep.y * s, ep.z
		local cl = P.clav[c]
		if cl then
			local a = cl.abs
			repere(tmpC, sx - a[4], sy - a[8], sz - a[12], a[2], a[6], a[10], a[4], a[8], a[12])
			mul(cl.m, W, tmpC)
			ecrire(ent, cl.os, cl.m)
		end
		mul(tmpA, objLoc, prises[c])
		bras(tmpH, tmpF, sx, sy, sz, tmpA[4], tmpA[8], tmpA[12], po.x, po.y * s, po.z, cote.l1, cote.l2)
		mul(cote.mHaut, W, tmpH)
		mul(cote.mAvant, W, tmpF)
		mul(cote.mMain, W, tmpA)
		poserCote(ent, cote, c)
	end
end

local function rappelVue(ent)
	if not enMain(LocalPlayer()) or ent:GetModel() ~= VM_MODELE then retirerRappelVue() return end
	if not P.ecrire or P.frame ~= FrameNumber() or not P.plan then return end
	poserVue(ent, P.vmW, P.objLoc)
end
MN.RappelVue = rappelVue

function MN.Deploiement(w)
	P.arme = w
	P.sortieA = RealTime()
	PR.p, PR.e = 0, 0


	local J = KvnTueur.Jumelles
	if J and J.Preparation then J.Preparation() end
end





local rtChauffe
local vChauffe, aChauffe = Vector(-9, 0, 0), Angle(0, 0, 0)
function MN.Preparer(etape)
	if etape == 1 then
		local e = modele()
		if not e then construireRepli() return end
		rtChauffe = rtChauffe or GetRenderTargetEx("kvn_tueur_jum_chauffe", 64, 64, RT_SIZE_LITERAL,
			MATERIAL_RT_DEPTH_SEPARATE, 0, 0, IMAGE_FORMAT_RGBA8888)
		render.PushRenderTarget(rtChauffe)
		render.Clear(0, 0, 0, 0, true, true)
		cam.Start3D(vChauffe, aChauffe, 45, 0, 0, 64, 64)
		e:SetPos(vector_origin)
		e:SetAngles(angle_zero)
		e:InvalidateBoneCache()
		e:SetupBones()
		e:DrawModel()
		cam.End3D()
		render.PopRenderTarget()
	elseif etape == 2 then
		squelette(VM_MODELE, "reference")
	elseif etape == 3 then
		squelette(VM_MODELE, "fists_idle_01")
	end
end

function MN.Rangement(w)
	if w and P.arme ~= w then return end
	retirerRappelVue()
	P.arme = nil
	PR.p, PR.e = 0, 0
end


local function poseLocale(o)
	local rt = RealTime()
	local e = MN.MajProgression()
	local b, y, so = RG.bas, RG.yeux, RG.sortie
	local ox, oy, oz = b.o.x + (y.o.x - b.o.x) * e, b.o.y + (y.o.y - b.o.y) * e, b.o.z + (y.o.z - b.o.z) * e
	local ap, ay, ar = b.a.p + (y.a.p - b.a.p) * e, b.a.y + (y.a.y - b.a.y) * e, b.a.r + (y.a.r - b.a.r) * e
	local s = 1 - lisse(Clamp((rt - (P.sortieA or 0)) / DUREE_SORTIE, 0, 1))
	if s > 0 then
		ox, oy, oz = ox + so.o.x * s, oy + so.o.y * s, oz + so.o.z * s
		ap, ay, ar = ap + so.a.p * s, ay + so.a.y * s, ar + so.a.r * s
	end
	local ply = LocalPlayer()
	if rt - (P.vitA or 0) > 0.1 and IsValid(ply) then
		P.vitA = rt
		P.vitCible = min(ply:GetVelocity():Length2D() / 220, 1) * (ply:IsOnGround() and 1 or 0.4)
	end
	P.vit = P.vit + ((P.vitCible or 0) - P.vit) * min(FrameTime() * 7, 1)
	local v, ct = P.vit * (1 - e), CurTime()
	oy = oy + cos(ct * 5.6) * 0.30 * v
	oz = oz - abs(sin(ct * 5.6)) * 0.36 * v + sin(rt * 1.7) * 0.045 * (1 - e)
	ar = ar + sin(ct * 5.6) * 0.9 * v
	ay = ay + cos(ct * 5.6) * 0.6 * v
	return angles(o, ap, ay, ar, ox, oy, oz)
end

function MN.PositionVue(w, pos, ang)


	if P.arme ~= w then
		MN.Deploiement(w)
	elseif FrameNumber() - (P.frame or -100) > 30 and PR.p <= 0 then
		P.sortieA = RealTime()
	end


	angles(P.vmW, ang.p, ang.y, ang.r, pos.x, pos.y, pos.z)
	poseLocale(P.objLoc)
	mul(P.objW, P.vmW, P.objLoc)
	P.frame = FrameNumber()
	return pos, ang
end



function MN.PreVue(w, vm)
	if P.arme ~= w then MN.Deploiement(w) end
	if MN.MajProgression() >= MN.SEUIL_CACHE then return true end
	if vm:GetModel() ~= VM_MODELE then return end
	if P.vm ~= vm or not P.cb then
		if IsValid(P.vm) and P.cb then P.vm:RemoveCallback("BuildBonePositions", P.cb) end
		P.vm = vm
		P.cb = vm:AddCallback("BuildBonePositions", function(e) MN.RappelVue(e) end)
		P.cbImage = FrameNumber()
		P.retrait = false
	end
	if not P.plan then preparerVue(vm) end
end



local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local lumMains = { t = -1, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 } }
local function dessinerMains(ply)
	local h = ply:GetHands()
	if not IsValid(h) or not IsValid(h:GetParent()) then return end
	local rt = RealTime()
	if rt - lumMains.t > 0.1 then
		lumMains.t = rt
		local o = EyePos()
		for i = 1, 6 do
			local l = render.ComputeLighting(o, DIRS[i])
			local c = lumMains[i]
			c[1], c[2], c[3] = max(l.x, 0.035), max(l.y, 0.035), max(l.z, 0.035)
		end
	end
	render.SuppressEngineLighting(true)
	for i = 1, 6 do
		local c = lumMains[i]
		render.SetModelLighting(i - 1, c[1], c[2], c[3])
	end
	h:DrawModel()
	render.SuppressEngineLighting(false)
end

function MN.PostVue(w, vm)
	if P.frame ~= FrameNumber() then return end
	MN.DessinerJumelles(P.objW)


	local ply = LocalPlayer()
	local h = ply:GetHands()
	local mdl = IsValid(h) and h:GetModel() or ""
	local f = FrameNumber()
	if h ~= P.mains or mdl ~= P.mainsModele then P.mains, P.mainsModele, P.mainsImage = h, mdl, f end
	if P.cb and P.plan and f - (P.mainsImage or 0) >= ATTENTE and f - (P.cbImage or 0) >= ATTENTE then
		P.ecrire = true
		vm:InvalidateBoneCache()
		vm:SetupBones()
		P.ecrire = false
		dessinerMains(ply)
	end
end




local DUREE_MONDE = 0.3
local oMain, oOeil, oMonde = nouvelle(), nouvelle(), nouvelle()
local accroches = setmetatable({}, { __mode = "k" })

local function repereMain(ply, d)
	if not d.main or d.main < 0 then return false end
	local m = ply:GetBoneMatrix(d.main)
	if not m then return false end
	local a1, a2, a3, a4, a5, a6, a7, a8, a9, a10, a11, a12 = m:Unpack()
	local M = RG.main

	local function axe(v) return a1 * v.x + a2 * v.y + a3 * v.z, a5 * v.x + a6 * v.y + a7 * v.z, a9 * v.x + a10 * v.y + a11 * v.z end
	local xx, xy, xz = axe(M.x)
	local zx, zy, zz = axe(M.z)
	local px, py, pz = axe(M.pos)

	repere(oMain, xx, xy, xz, zy * xz - zz * xy, zz * xx - zx * xz, zx * xy - zy * xx, a4 + px, a8 + py, a12 + pz)
	return true
end

local function repereOeil(ply, d)
	local a = d.oeil and d.oeil > 0 and ply:GetAttachment(d.oeil)
	local pos, ang
	if a then pos, ang = a.Pos, ply:EyeAngles() else pos, ang = ply:EyePos(), ply:EyeAngles() end
	local O = RG.oeil
	angles(oOeil, ang.p, ang.y, 0, 0, 0, 0)
	local av = CT.L / 2 + O.avant
	oOeil[4] = pos.x + oOeil[1] * av + oOeil[3] * O.haut
	oOeil[8] = pos.y + oOeil[5] * av + oOeil[7] * O.haut
	oOeil[12] = pos.z + oOeil[9] * av + oOeil[11] * O.haut
	return true
end

local oSol = nouvelle()
function MN.DessinerMonde(w)
	local ply = w:GetOwner()
	if not (IsValid(ply) and ply:IsPlayer()) then

		local p, a = w:GetPos(), w:GetAngles()
		angles(oSol, 0, a.y, 0, p.x, p.y, p.z + CT.h / 2)
		MN.DessinerJumelles(oSol)
		return
	end
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
	if not ply:Alive() or ply:InVehicle() then return end
	local dmax = RG.distance
	if EyePos():DistToSqr(ply:GetPos()) > dmax * dmax then return end
	local mdl = ply:GetModel()
	local d = accroches[ply]
	if not d or d.modele ~= mdl then
		d = { modele = mdl, main = ply:LookupBone("ValveBiped.Bip01_R_Hand") or -1, oeil = ply:LookupAttachment("eyes") or 0 }
		accroches[ply] = d
	end
	local t = Clamp((CurTime() - w:GetViseT()) / DUREE_MONDE, 0, 1)
	local k = lisse(w:GetVise() and t or 1 - t)
	local okMain = k < 0.999 and repereMain(ply, d)
	if k > 0.001 or not okMain then repereOeil(ply, d) end
	if not okMain then
		MN.DessinerJumelles(oOeil)
		return
	end
	if k <= 0.001 then
		MN.DessinerJumelles(oMain)
		return
	end

	local j = 1 - k
	repere(oMonde,
		oMain[1] * j + oOeil[1] * k, oMain[5] * j + oOeil[5] * k, oMain[9] * j + oOeil[9] * k,
		oMain[2] * j + oOeil[2] * k, oMain[6] * j + oOeil[6] * k, oMain[10] * j + oOeil[10] * k,
		oMain[4] * j + oOeil[4] * k, oMain[8] * j + oOeil[8] * k, oMain[12] * j + oOeil[12] * k)
	MN.DessinerJumelles(oMonde)
end



hook.Add("ShutDown", "KvnTueur_JumellesMains", function()
	if IsValid(MN.csm) then MN.csm:Remove() end
end)

