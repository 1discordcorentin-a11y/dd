-- oink.industries
-- lua source: addons/kvn_tueur/lua/kvn_tueur/cl_prise.lua
























KvnTueur = KvnTueur or {}
KvnTueur.Prise = KvnTueur.Prise or {}
local PR = KvnTueur.Prise
PR.Tenues = PR.Tenues or {}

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
	for c = 1, 2 do
		local p = "ValveBiped.Bip01_" .. COTES[c] .. "_"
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


local function poserCote(ent, cote, pl)
	if not ecrire(ent, cote.haut, cote.mHaut) then return end
	ecrire(ent, cote.avant, cote.mAvant)
	ecrire(ent, cote.main, cote.mMain)
	for _, e in ipairs(cote.enfants) do
		local pli = e.doigt and pl and pl[e.doigt]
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













local function vecMiroir(v) return Vector(v.x, -v.y, v.z) end
local function angMiroir(a) return Angle(a.p, -a.y, -a.r) end

local function jeuDePlis(doigts, pouce, s)
	local t = {}
	local m = Matrix()
	local function rot(a)
		m:Identity()
		m:Rotate(a)
		return depuis(nouvelle(), m)
	end
	for d = 1, 4 do
		for j = 1, 3 do
			t["Finger" .. d .. (j == 1 and "" or tostring(j - 1))] = rot(Angle(0, doigts[d][j], 0))
		end
	end
	if pouce then
		for j, suffixe in ipairs({ "0", "01", "02" }) do
			local a = pouce[j]
			t["Finger" .. suffixe] = rot(Angle(a.p * s, a.y, a.r * s))
		end
	end
	return t
end



local ETAPES = 5
local function preparerTenue(T)
	T.prises, T.plis = {}, {}
	local d = T.mains[1]
	for c = 1, 2 do
		local m = T.mains[c]
		if m and m.miroir then
			m = { objet = m.objet or 2, pos = vecMiroir(d.pos), doigts = vecMiroir(d.doigts), dos = vecMiroir(d.dos),
				plis = d.plis, pouce = d.pouce, plisAction = d.plisAction, pouceAction = d.pouceAction, gauche = true }
		end
		if m then
			local p, x, y = m.pos, m.doigts, m.dos
			T.prises[c] = repere(nouvelle(), x.x, x.y, x.z, y.x, y.y, y.z, p.x, p.y, p.z)
			T.prises[c].objet = m.objet or 1
			local s = (c == 1) and 1 or -1
			local etapes = {}
			for e = 0, ETAPES - 1 do
				local k = e / (ETAPES - 1)
				local pa, ua = m.plisAction or m.plis, m.pouceAction or m.pouce
				local doigts, pouce = {}, {}
				for f = 1, 4 do
					doigts[f] = {}
					for j = 1, 3 do doigts[f][j] = Lerp(k, m.plis[f][j], pa[f][j]) end
				end
				for j = 1, 3 do pouce[j] = LerpAngle(k, m.pouce[j], ua[j]) end
				etapes[e + 1] = jeuDePlis(doigts, pouce, s)
			end
			T.plis[c] = etapes
		end
	end

	local function miroirPose(src)
		return { bas = { o = vecMiroir(src.bas.o), a = angMiroir(src.bas.a) }, action = { o = vecMiroir(src.action.o), a = angMiroir(src.action.a) } }
	end
	if T.vue[2] and T.vue[2].miroir then T.vueCalc2 = miroirPose(T.vue[1]) else T.vueCalc2 = T.vue[2] end
end

local function plisDe(T, c, k)
	local et = T.plis[c]
	if not et then return nil end
	return et[math.floor(Clamp(k, 0, 1) * (ETAPES - 1) + 0.5) + 1]
end


local function completer(T)
	T.distance = T.distance or 800
	T.epaule = T.epaule or Vector(2.2, -7.2, -10.6)
	T.pole = T.pole or Vector(-0.25, -0.75, -1)
	T.gauche = T.gauche or Vector(-1, 9.5, -33)
	T.poleMonde = T.poleMonde or Vector(-0.3, 0.7, -1)
	T.sortie = T.sortie or { o = Vector(-2, 0, -9), a = Angle(25, 0, 0) }
	T.decalMonde = T.decalMonde or { bas = Vector(-6, -1.5, -14), action = Vector(-3, 0, -6) }
	T.decalMonde.bas2 = vecMiroir(T.decalMonde.bas)
	T.decalMonde.action2 = vecMiroir(T.decalMonde.action)
	preparerTenue(T)
end

function PR.Definir(classe, T)
	T.classe = classe
	completer(T)
	PR.Tenues[classe] = T
end


function PR.Regler(classe, r)
	local T = PR.Tenues[classe]
	if not T then return "tenue inconnue" end
	for k, v in pairs(r or {}) do
		if istable(v) and istable(T[k]) and not isvector(v) and not isangle(v) then
			for k2, v2 in pairs(v) do T[k][k2] = v2 end
		else
			T[k] = v
		end
	end
	completer(T)
	return "ok"
end

local function tenueDe(w)
	return IsValid(w) and PR.Tenues[w:GetClass()] or nil
end



PR.csm = PR.csm or {}
local modeleOk = {}
local function modele(chemin, n)


	if modeleOk[chemin] == nil then modeleOk[chemin] = file.Exists(chemin, "GAME") end
	if not modeleOk[chemin] then return nil end
	local cle = chemin .. "#" .. n
	local e = PR.csm[cle]
	if not IsValid(e) then
		e = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
		if not IsValid(e) then modeleOk[chemin] = false return nil end
		e:SetNoDraw(true)
		e:DrawShadow(false)
		PR.csm[cle] = e
	end
	return e
end

local aObj, pObj = Angle(), Vector()

local function dessinerObjet(T, i, o)
	local def = T.objets[i] or T.objets[1]
	local e = modele(def.modele, i)
	if not e then return end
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
end
PR.DessinerObjet = dessinerObjet

function PR.ModelesPrets(T)
	for i, def in ipairs(T.objets) do
		if not modele(def.modele, i) then return false end
	end
	return true
end



local CABLE = Material("cable/cable2")
local COULEUR_FIL = Color(70, 72, 76)
local pFil = Vector()
function PR.Fil(ax, ay, az, bx, by, bz, fleche, largeur)
	render.SetMaterial(CABLE)
	local n = fleche > 0.05 and 10 or 1
	render.StartBeam(n + 1)
	for i = 0, n do
		local t = i / n
		pFil:SetUnpacked(ax + (bx - ax) * t, ay + (by - ay) * t, az + (bz - az) * t - fleche * 4 * t * (1 - t))
		render.AddBeam(pFil, largeur or 0.1, t * 3, COULEUR_FIL)
	end
	render.EndBeam()
end



local VM_MODELE = "models/weapons/c_arms.mdl"
PR.VM_MODELE = VM_MODELE
local P = PR.P or {}
PR.P = P
P.vmW = P.vmW or nouvelle()
P.objLoc = P.objLoc or { nouvelle(), nouvelle() }
P.objW = P.objW or { nouvelle(), nouvelle() }
P.vit = P.vit or 0
local tmpA, tmpH, tmpF, tmpC = nouvelle(), nouvelle(), nouvelle(), nouvelle()

local function lisse(x) return x * x * (3 - 2 * x) end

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
		if IsValid(vm) and cb then vm:RemoveCallback("BuildBonePositions", cb) end
		if P.cb == cb then P.cb, P.vm = nil, nil end
		P.retrait = false
	end)
end


local function poserVue(ent, T, W, k)
	if not P.plan or not P.tronc or not P.clav then return end
	for _, o in ipairs(P.tronc) do
		mul(o.m, W, o.abs)
		ecrire(ent, o.os, o.m)
	end
	local ep, po, g = T.epaule, T.pole, T.gauche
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
		local pr = T.prises[c]
		if pr and P.objVisible then
			mul(tmpA, P.objLoc[pr.objet], pr)
		else

			repere(tmpA, 0.05, 0.05 * s, -1, 0, -s, 0, g.x, g.y * s, g.z)
		end
		bras(tmpH, tmpF, sx, sy, sz, tmpA[4], tmpA[8], tmpA[12], po.x, po.y * s, po.z, cote.l1, cote.l2)
		mul(cote.mHaut, W, tmpH)
		mul(cote.mAvant, W, tmpF)
		mul(cote.mMain, W, tmpA)
		poserCote(ent, cote, (pr and P.objVisible) and plisDe(T, c, k) or (c == 2 and P.plisPendants or nil))
	end
end


P.plisPendants = P.plisPendants or jeuDePlis({ { -10, -20, -10 }, { -12, -22, -10 }, { -14, -24, -10 }, { -16, -24, -10 } }, nil, -1)

local function rappelVue(ent)
	local T = tenueDe(LocalPlayer():GetActiveWeapon())
	if not T or ent:GetModel() ~= VM_MODELE then retirerRappelVue() return end
	if not P.ecrire or P.frame ~= FrameNumber() or not P.plan then return end
	poserVue(ent, T, P.vmW, P.k or 0)
end
PR.RappelVue = rappelVue

function PR.Deploiement(w)
	P.arme = w
	P.sortieA = RealTime()
	P.k, P.kl = 0, 0
end

function PR.Rangement(w)
	if w and P.arme ~= w then return end
	retirerRappelVue()
	P.arme = nil
end


local function poseLocale(T, i, k, o)
	local V = (i == 2) and T.vueCalc2 or T.vue[1]
	local b, a = V.bas, V.action
	local ox, oy, oz = b.o.x + (a.o.x - b.o.x) * k, b.o.y + (a.o.y - b.o.y) * k, b.o.z + (a.o.z - b.o.z) * k
	local ap, ay, ar = b.a.p + (a.a.p - b.a.p) * k, b.a.y + (a.a.y - b.a.y) * k, b.a.r + (a.a.r - b.a.r) * k
	local rt = RealTime()
	local so = T.sortie
	local s = 1 - lisse(Clamp((rt - (P.sortieA or 0)) / 0.35, 0, 1))
	if s > 0 then
		ox, oy, oz = ox + so.o.x * s, oy + so.o.y * s, oz + so.o.z * s
		ap, ay, ar = ap + so.a.p * s, ay + so.a.y * s, ar + so.a.r * s
	end
	local v, ct = P.vit * (1 - k), CurTime()
	oy = oy + cos(ct * 5.6) * 0.30 * v
	oz = oz - abs(sin(ct * 5.6)) * 0.36 * v + sin(rt * 1.7) * 0.045 * (1 - k)
	ar = ar + sin(ct * 5.6) * 0.9 * v
	ay = ay + cos(ct * 5.6) * 0.6 * v
	return angles(o, ap, ay, ar, ox, oy, oz)
end

function PR.PositionVue(w, pos, ang)
	local T = tenueDe(w)
	if not T then return pos, ang end
	if P.arme ~= w then
		PR.Deploiement(w)
	elseif FrameNumber() - (P.frame or -100) > 30 then
		P.sortieA = RealTime()
	end
	local rt = RealTime()
	local ply = LocalPlayer()
	if rt - (P.vitA or 0) > 0.1 and IsValid(ply) then
		P.vitA = rt
		P.vitCible = min(ply:GetVelocity():Length2D() / 220, 1) * (ply:IsOnGround() and 1 or 0.4)
	end
	P.vit = P.vit + ((P.vitCible or 0) - P.vit) * min(FrameTime() * 7, 1)

	local cible = T.action and Clamp(T.action(w) or 0, 0, 1) or 0
	P.kl = math.Approach(P.kl or 0, cible, FrameTime() / (T.dureeAction or 0.2))
	local k = lisse(P.kl)
	P.k = k
	P.objVisible = (not T.visible) or T.visible(w) ~= false


	angles(P.vmW, ang.p, ang.y, ang.r, pos.x, pos.y, pos.z)
	for i = 1, #T.objets do
		poseLocale(T, i, k, P.objLoc[i])
		mul(P.objW[i], P.vmW, P.objLoc[i])
	end
	P.frame = FrameNumber()
	return pos, ang
end

local ANGLE_NUL, ECHELLE_UNE, DECALAGE_NUL = Angle(0, 0, 0), Vector(1, 1, 1), Vector(0, 0, 0)
function PR.PreVue(w, vm)
	if P.arme ~= w then PR.Deploiement(w) end
	if vm:GetModel() ~= VM_MODELE then return end


	if vm:HasBoneManipulations() then
		for i = 0, vm:GetBoneCount() - 1 do
			vm:ManipulateBoneAngles(i, ANGLE_NUL)
			vm:ManipulateBoneScale(i, ECHELLE_UNE)
			vm:ManipulateBonePosition(i, DECALAGE_NUL)
		end
	end
	if P.vm ~= vm or not P.cb then
		if IsValid(P.vm) and P.cb then P.vm:RemoveCallback("BuildBonePositions", P.cb) end
		P.vm = vm
		P.cb = vm:AddCallback("BuildBonePositions", function(e) PR.RappelVue(e) end)
		P.cbImage = FrameNumber()
		P.retrait = false
	end
	if not P.plan then preparerVue(vm) end
end



local DIRS = { Vector(1, 0, 0), Vector(-1, 0, 0), Vector(0, 1, 0), Vector(0, -1, 0), Vector(0, 0, 1), Vector(0, 0, -1) }
local lum = { t = -1, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 }, { 0.2, 0.2, 0.2 } }
local function dessinerMains(ply)
	local h = ply:GetHands()
	if not IsValid(h) or not IsValid(h:GetParent()) then return end
	local rt = RealTime()
	if rt - lum.t > 0.1 then
		lum.t = rt
		local o = EyePos()
		for i = 1, 6 do
			local l = render.ComputeLighting(o, DIRS[i])
			local c = lum[i]
			c[1], c[2], c[3] = max(l.x, 0.05), max(l.y, 0.05), max(l.z, 0.05)
		end
	end
	render.SuppressEngineLighting(true)
	for i = 1, 6 do
		local c = lum[i]
		render.SetModelLighting(i - 1, c[1], c[2], c[3])
	end
	h:DrawModel()
	render.SuppressEngineLighting(false)
end

function PR.PostVue(w, vm)
	local T = tenueDe(w)
	if not T or P.frame ~= FrameNumber() or vm:GetModel() ~= VM_MODELE then return end
	if P.objVisible then
		for i = 1, #T.objets do dessinerObjet(T, i, P.objW[i]) end
		if T.apres then T.apres(T, P.objW, P.k or 0, w, true) end
	end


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





local J = PR.J or setmetatable({}, { __mode = "k" })
PR.J = J

local function passeJoueur(ply)
	local d = J[ply]
	if not d or d.retrait or d.ecrire or not d.cb then return end
	d.ecrire = true
	ply:InvalidateBoneCache()
	ply:SetupBones()
	d.ecrire = false
end

local function surveillerDessins()
	if next(J) ~= nil then
		hook.Add("PrePlayerDraw", "KvnTueur_Prise_Pose", function(ply) passeJoueur(ply) end)
	else
		hook.Remove("PrePlayerDraw", "KvnTueur_Prise_Pose")
	end
end

local function retirerRappelJoueur(ply)
	local d = J[ply]
	if not d or d.retrait then return end
	d.retrait = true
	timer.Simple(0, function()
		if IsValid(ply) and d.cb then ply:RemoveCallback("BuildBonePositions", d.cb) end
		if J[ply] == d then J[ply] = nil end
		surveillerDessins()
	end)
end




local oYeux, oLoc = nouvelle(), nouvelle()
local function reperesMonde(d, ply, T)
	local e, ea = ply:EyePos(), ply:EyeAngles()
	angles(oYeux, Clamp(ea.p, -60, 60) * 0.6, ea.y, 0, e.x, e.y, e.z)
	local k = d.k or 0
	for i = 1, #T.objets do
		local V = (i == 2) and T.vueCalc2 or T.vue[1]
		local b, a = V.bas, V.action


		local db, da = T.decalMonde.bas, T.decalMonde.action
		if i == 2 then db, da = T.decalMonde.bas2, T.decalMonde.action2 end
		angles(oLoc, b.a.p + (a.a.p - b.a.p) * k, b.a.y + (a.a.y - b.a.y) * k, b.a.r + (a.a.r - b.a.r) * k,
			b.o.x + (a.o.x - b.o.x) * k + db.x + (da.x - db.x) * k,
			b.o.y + (a.o.y - b.o.y) * k + db.y + (da.y - db.y) * k,
			b.o.z + (a.o.z - b.o.z) * k + db.z + (da.z - db.z) * k)
		mul(d.obj[i], oYeux, oLoc)
	end
	local lr = rad(ea.y)
	d.fx, d.fy = cos(lr), sin(lr)
	d.frame = FrameNumber()
end

local function rappelJoueur(ply)
	local d = J[ply]
	if not d or d.retrait then return end
	local T = tenueDe(ply:GetActiveWeapon())
	if not T or T ~= d.T or not ply:Alive() or ply:InVehicle() then retirerRappelJoueur(ply) return end
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
	local mdl = ply:GetModel()
	if d.modele ~= mdl then
		d.modele, d.spine = mdl, nil
		local sq = squelette(mdl, "reference")
		d.plan = sq and planBras(sq, ply) or false
	end
	if not d.plan then return end
	if FrameNumber() - (d.cbImage or 0) < ATTENTE then return end
	if not d.ecrire then return end
	reperesMonde(d, ply, T)
	local po = T.poleMonde
	for c = 1, 2 do
		local pr = T.prises[c]
		if pr then
			local cote = d.plan.cotes[c]
			mul(cote.mMain, d.obj[pr.objet], pr)
			local mh = ply:GetBoneMatrix(cote.haut)
			if mh and ply:GetBoneMatrix(cote.main) then
				local _, _, _, sx, _, _, _, sy, _, _, _, sz = mh:Unpack()
				local s = c == 1 and 1 or -1

				local qx, qy = d.fx * po.x + d.fy * po.y * s, d.fy * po.x - d.fx * po.y * s
				bras(cote.mHaut, cote.mAvant, sx, sy, sz, cote.mMain[4], cote.mMain[8], cote.mMain[12], qx, qy, po.z, cote.l1, cote.l2)
				poserCote(ply, cote, plisDe(T, c, d.k or 0))
			end
		end
	end
end

local oSol = nouvelle()
function PR.DessinerMonde(w)
	local T = tenueDe(w)
	if not T then return end
	local ply = w:GetOwner()
	if not (IsValid(ply) and ply:IsPlayer()) then

		local p, a = w:GetPos(), w:GetAngles()
		for i = 1, #T.objets do
			angles(oSol, 0, a.y + (i - 1) * 20, 0, p.x, p.y + (i - 1) * 3, p.z + 1)
			dessinerObjet(T, i, oSol)
		end
		return
	end
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then return end
	if not ply:Alive() or ply:InVehicle() then return end
	local d = J[ply]
	if EyePos():DistToSqr(ply:GetPos()) > T.distance * T.distance then
		if d then retirerRappelJoueur(ply) end
		return
	end
	if not d or d.retrait or d.T ~= T then
		if d and not d.retrait then retirerRappelJoueur(ply) end
		d = { T = T, obj = { nouvelle(), nouvelle() }, cbImage = FrameNumber(), k = 0 }
		J[ply] = d
		d.cb = ply:AddCallback("BuildBonePositions", rappelJoueur)
		surveillerDessins()
	end
	local cible = T.action and Clamp(T.action(w) or 0, 0, 1) or 0
	d.kl = math.Approach(d.kl or 0, cible, FrameTime() / (T.dureeAction or 0.2))
	d.k = lisse(d.kl)
	if FrameNumber() - d.cbImage < ATTENTE then return end
	if d.frame ~= FrameNumber() then reperesMonde(d, ply, T) end
	for i = 1, #T.objets do dessinerObjet(T, i, d.obj[i]) end
	if T.apres then T.apres(T, d.obj, d.k, w, false) end
end



hook.Add("ShutDown", "KvnTueur_Prise", function()
	for _, e in pairs(PR.csm) do if IsValid(e) then e:Remove() end end
end)


for _, T in pairs(PR.Tenues) do completer(T) end

