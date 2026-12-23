-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_gants_boxe.lua


















local G = KvnCosm.Gants
local CL = KvnCosm.Client





local R = {
	mainX = 0.0, mainY = 0.0, mainZ = 0.0,
	mainLong = 3.3,
	echMin = 0.86, echMax = 1.15,
}
G.Reglages = R



local function modeles()
	local M = G.M
	if M and IsValid(M.d) and IsValid(M.g) then return M end
	if G.absent and RealTime() < G.absent then return nil end



	if not file.Exists(G.ModeleD, "GAME") or not file.Exists(G.ModeleG, "GAME") then
		G.absent = RealTime() + 30
		return nil
	end
	if M then
		if IsValid(M.d) then M.d:Remove() end
		if IsValid(M.g) then M.g:Remove() end
	end
	M = { d = ClientsideModel(G.ModeleD, RENDERGROUP_OPAQUE), g = ClientsideModel(G.ModeleG, RENDERGROUP_OPAQUE) }
	if not (IsValid(M.d) and IsValid(M.g)) then return nil end
	M.d:SetNoDraw(true)
	M.g:SetNoDraw(true)
	G.M = M
	return M
end



local NOMS = {
	d = { main = "ValveBiped.Bip01_R_Hand", f1 = "ValveBiped.Bip01_R_Finger1", f2 = "ValveBiped.Bip01_R_Finger2",
		f4 = "ValveBiped.Bip01_R_Finger4", f3 = "ValveBiped.Bip01_R_Finger3", avb = "ValveBiped.Bip01_R_Forearm" },
	g = { main = "ValveBiped.Bip01_L_Hand", f1 = "ValveBiped.Bip01_L_Finger1", f2 = "ValveBiped.Bip01_L_Finger2",
		f4 = "ValveBiped.Bip01_L_Finger4", f3 = "ValveBiped.Bip01_L_Finger3", avb = "ValveBiped.Bip01_L_Forearm" },
}

local infos = {}
local function info(ent, mdl)
	if not mdl then return nil end
	local i = infos[mdl]
	if i then return i end
	if i == false then return nil end
	local function os(n) return ent:LookupBone(n) end
	local d, g = NOMS.d, NOMS.g
	i = { rep = {},
		d = { main = os(d.main), f1 = os(d.f1), f2 = os(d.f2), f4 = os(d.f4) or os(d.f3), avb = os(d.avb) },
		g = { main = os(g.main), f1 = os(g.f1), f2 = os(g.f2), f4 = os(g.f4) or os(g.f3), avb = os(g.avb) } }
	if not i.d.main or not i.g.main then

		ent.kvnCosmEssais = (ent.kvnCosmEssais or 0) + 1
		if ent.kvnCosmEssais > 20 then infos[mdl] = false end
		return nil
	end
	infos[mdl] = i
	return i
end


local function colonnes(m)
	local m11, m12, m13, m14, m21, m22, m23, m24, m31, m32, m33, m34 = m:Unpack()
	local x, y, z = Vector(m11, m21, m31), Vector(m12, m22, m32), Vector(m13, m23, m33)
	x:Normalize() y:Normalize() z:Normalize()
	return Vector(m14, m24, m34), x, y, z
end




local POS, ANG = Vector(), Angle()
local ROT_MANCHETTE


G.RotManchetteVue = G.RotManchetteVue or { defaut = { d = { 18, 0 }, g = { 0, 0 } } }

local BX, BY, BZ, AV = { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }, { 0, 0, 0 }
local sqrt, asin, atan2, deg = math.sqrt, math.asin, math.atan2, math.deg






local function repereMain(ent, i, c, dz, vue)
	local idx = i[c]
	local m = ent:GetBoneMatrix(idx.main)
	if not m then return nil end
	local r = i.rep[c]
	if r == nil and idx.f1 and idx.f2 and idx.f4 then

		local o, bx, by, bz = colonnes(m)
		local m1, m2, m4 = ent:GetBoneMatrix(idx.f1), ent:GetBoneMatrix(idx.f2), ent:GetBoneMatrix(idx.f4)
		if m1 and m2 and m4 then


			local sc = vue and m:GetScale().x or 1
			if sc < 0.05 then sc = 1 end
			local function loc(v)
				local d = v - o
				return Vector(d:Dot(bx), d:Dot(by), d:Dot(bz)) / sc
			end
			local p2 = loc(m2:GetTranslation())
			local L = p2:Length()
			local t = loc(m1:GetTranslation()) - loc(m4:GetTranslation())
			r = false
			if L > 1.5 and L < 9 and t:Length() > 0.3 then
				local xl = p2:GetNormalized()
				t = t - xl * t:Dot(xl)
				t:Normalize()
				r = { x = xl, t = t, L = L }
			end
			i.rep[c] = r
		end
	end

	local m11, m12, m13, ox, m21, m22, m23, oy, m31, m32, m33, oz = m:Unpack()
	local l = 1 / sqrt(m11 * m11 + m21 * m21 + m31 * m31)
	local bxx, bxy, bxz = m11 * l, m21 * l, m31 * l
	l = 1 / sqrt(m12 * m12 + m22 * m22 + m32 * m32)
	local byx, byy, byz = m12 * l, m22 * l, m32 * l
	l = 1 / sqrt(m13 * m13 + m23 * m23 + m33 * m33)
	local bzx, bzy, bzz = m13 * l, m23 * l, m33 * l

	local xx, xy, xz, tx, ty, tz, L
	if r then
		local a, b, d = r.x.x, r.x.y, r.x.z
		xx, xy, xz = bxx * a + byx * b + bzx * d, bxy * a + byy * b + bzy * d, bxz * a + byz * b + bzz * d
		a, b, d = r.t.x, r.t.y, r.t.z
		tx, ty, tz = bxx * a + byx * b + bzx * d, bxy * a + byy * b + bzy * d, bxz * a + byz * b + bzz * d
		L = r.L
	else
		xx, xy, xz = bxx, bxy, bxz
		if c == "d" then tx, ty, tz = -bzx, -bzy, -bzz else tx, ty, tz = bzx, bzy, bzz end
		L = R.mainLong
	end
	local sy = (c == "d") and 1 or -1
	local yx, yy, yz = tx * sy, ty * sy, tz * sy

	local zx, zy, zz = xy * yz - xz * yy, xz * yx - xx * yz, xx * yy - xy * yx
	l = 1 / sqrt(zx * zx + zy * zy + zz * zz)
	zx, zy, zz = zx * l, zy * l, zz * l
	yx, yy, yz = zy * xz - zz * xy, zz * xx - zx * xz, zx * xy - zy * xx
	local s = math.Clamp(L / R.mainLong, R.echMin, R.echMax)
	BX[1], BX[2], BX[3], BY[1], BY[2], BY[3], BZ[1], BZ[2], BZ[3] = xx, xy, xz, yx, yy, yz, zx, zy, zz
	AV[1] = nil
	local ma = idx.avb and ent:GetBoneMatrix(idx.avb)
	if ma then
		local ex, ey, ez = ma:GetTranslation():Unpack()
		local dx, dy, dz2 = ox - ex, oy - ey, oz - ez
		local n = sqrt(dx * dx + dy * dy + dz2 * dz2)
		if n > 0.5 then AV[1], AV[2], AV[3] = dx / n, dy / n, dz2 / n end
	end
	local ax, ay, az = R.mainX * s, R.mainY * s * sy, (R.mainZ + (dz or 0)) * s
	POS:SetUnpacked(ox + xx * ax + yx * ay + zx * az, oy + xy * ax + yy * ay + zy * az, oz + xz * ax + yz * ay + zz * az)

	if xz > 0.9999 or xz < -0.9999 then
		ANG:Set(Vector(xx, xy, xz):AngleEx(Vector(zx, zy, zz)))
	else
		ANG:SetUnpacked(-deg(asin(xz)), deg(atan2(xy, xx)), deg(atan2(-(xx * zy - xy * zx), zz)))
	end
	return s
end








local function repos(mdl)
	local r = mdl.kvnRepos
	if r ~= nil then return r end
	mdl:SetPos(vector_origin) mdl:SetAngles(angle_zero) mdl:SetModelScale(1, 0)
	mdl:InvalidateBoneCache() mdl:SetupBones()
	local a, b = mdl:GetBoneMatrix(0), mdl:GetBoneMatrix(1)
	r = (a and b) and { a, b } or false
	mdl.kvnRepos = r
	if r then
		mdl.kvnB0, mdl.kvnB1 = Matrix(), Matrix()
		mdl:AddCallback("BuildBonePositions", function(e)
			if e.kvnPret then e:SetBoneMatrix(0, e.kvnB0) e:SetBoneMatrix(1, e.kvnB1) end
		end)
	end
	return r
end


local function remplir(m, rep, s, sr, x1, x2, x3, y1, y2, y3, z1, z2, z3)
	m:SetUnpacked(x1 * s, y1 * sr, z1 * sr, POS.x, x2 * s, y2 * sr, z2 * sr, POS.y, x3 * s, y3 * sr, z3 * sr, POS.z, 0, 0, 0, 1)
	m:Mul(rep)
end



local function poser(mdl, s, s1, s1r)
	local r = mdl:GetBoneCount() >= 2 and repos(mdl)
	mdl:SetPos(POS)
	mdl:SetAngles(ANG)
	if not r then
		if mdl.kvnEch ~= s then
			mdl:SetModelScale(s, 0)
			mdl.kvnEch = s
		end
		mdl:SetupBones()
		mdl:DrawModel()
		return
	end
	if mdl.kvnEch ~= 1 then mdl:SetModelScale(1, 0) mdl.kvnEch = 1 end
	local x1, x2, x3, y1, y2, y3, z1, z2, z3 = BX[1], BX[2], BX[3], BY[1], BY[2], BY[3], BZ[1], BZ[2], BZ[3]
	remplir(mdl.kvnB0, r[1], s, s, x1, x2, x3, y1, y2, y3, z1, z2, z3)

	local d1, d2, d3 = AV[1], AV[2], AV[3]
	local c = d1 and (x1 * d1 + x2 * d2 + x3 * d3) or 1
	if d1 and c > 0.2 and c < 0.99999 then
		local k1, k2, k3 = x2 * d3 - x3 * d2, x3 * d1 - x1 * d3, x1 * d2 - x2 * d1
		local sn = sqrt(k1 * k1 + k2 * k2 + k3 * k3)
		k1, k2, k3 = k1 / sn, k2 / sn, k3 / sn
		local function tourner(v1, v2, v3)
			local kv = k1 * v1 + k2 * v2 + k3 * v3
			local w1, w2, w3 = k2 * v3 - k3 * v2, k3 * v1 - k1 * v3, k1 * v2 - k2 * v1
			return v1 * c + w1 * sn + k1 * kv * (1 - c), v2 * c + w2 * sn + k2 * kv * (1 - c), v3 * c + w3 * sn + k3 * kv * (1 - c)
		end
		y1, y2, y3 = tourner(y1, y2, y3)
		z1, z2, z3 = tourner(z1, z2, z3)
		x1, x2, x3 = d1, d2, d3
	end



	if ROT_MANCHETTE then
		local function autour(k1, k2, k3, deg_, v1, v2, v3)
			local a = math.rad(deg_)
			local c_, s_ = math.cos(a), math.sin(a)
			local kv = k1 * v1 + k2 * v2 + k3 * v3
			local w1, w2, w3 = k2 * v3 - k3 * v2, k3 * v1 - k1 * v3, k1 * v2 - k2 * v1
			return v1 * c_ + w1 * s_ + k1 * kv * (1 - c_), v2 * c_ + w2 * s_ + k2 * kv * (1 - c_), v3 * c_ + w3 * s_ + k3 * kv * (1 - c_)
		end
		local ay, az = ROT_MANCHETTE[1], ROT_MANCHETTE[2]
		if ay ~= 0 then
			x1, x2, x3 = autour(y1, y2, y3, ay, x1, x2, x3)
			z1, z2, z3 = autour(y1, y2, y3, ay, z1, z2, z3)
		end
		if az ~= 0 then
			x1, x2, x3 = autour(z1, z2, z3, az, x1, x2, x3)
			y1, y2, y3 = autour(z1, z2, z3, az, y1, y2, y3)
		end
	end
	remplir(mdl.kvnB1, r[2], s1 or s, s1r or s1 or s, x1, x2, x3, y1, y2, y3, z1, z2, z3)
	mdl.kvnPret = true
	mdl:InvalidateBoneCache()
	mdl:SetupBones()
	mdl:DrawModel()
end










local UN, REDUIT = Vector(1, 1, 1), Vector(0.35, 0.35, 0.35)
local POUCE, MINI = Vector(0.06, 0.06, 0.06), Vector(0.04, 0.04, 0.04)
local OS_DOIGTS = {}
for _, c in ipairs({ "R", "L" }) do
	for k = 0, 4 do
		local n = "ValveBiped.Bip01_" .. c .. "_Finger" .. k
		OS_DOIGTS[#OS_DOIGTS + 1] = { n, 0, k == 0 }
		OS_DOIGTS[#OS_DOIGTS + 1] = { n .. "1", 1, k == 0 }
		OS_DOIGTS[#OS_DOIGTS + 1] = { n .. "2", 1, k == 0 }
	end
end
local MAINS = { "ValveBiped.Bip01_R_Hand", "ValveBiped.Bip01_L_Hand" }


local POIGNETS = { { "ValveBiped.Bip01_R_Wrist", -2 }, { "ValveBiped.Bip01_L_Wrist", -2 }, { "ValveBiped.Bip01_R_Ulna", -3 },
	{ "ValveBiped.Bip01_L_Ulna", -3 }, { "ValveBiped.Bip01_R_Forearm", -4 }, { "ValveBiped.Bip01_L_Forearm", -4 } }
G.PoignetVue = G.PoignetVue or 0.3
G.CubitusVue = G.CubitusVue or 0.85


G.AvantBrasVue = G.AvantBrasVue or 1


G.AvantBrasEpVue = G.AvantBrasEpVue or 0.85


G.EpParBras = G.EpParBras or { ["models/atuvi/arms/nypd_swat_chandswh.mdl"] = 0.55 }



G.EpBrasModele = G.EpBrasModele or 0.5
local EP_COURANT = 1
local replies = setmetatable({}, { __mode = "k" })




G.MainTP = G.MainTP or 0.3
G.PoignetTP = G.PoignetTP or 0.6





G.AvantBrasTP = G.AvantBrasTP or 0.6

G.AvantBrasTPParModele = G.AvantBrasTPParModele or { ["models/player/eliot/gendmod_"] = 0.5 }
local TP_COURANT = G.AvantBrasTP

local function echelle(rang, pouce, k, kh)
	if rang == -2 then local v = kh < 1 and G.PoignetVue or G.PoignetTP return Vector(v, v, v) end
	if rang == -3 then local v = G.CubitusVue return kh < 1 and Vector(v, v, v) or UN end
	if rang == -4 then

		if kh < 1 then local v, e = G.AvantBrasVue, EP_COURANT return Vector(v, e, e) end
		return Vector(1, TP_COURANT, TP_COURANT)
	end
	if rang < 0 then local v = kh < 1 and kh or G.MainTP return Vector(v, v, v) end
	if kh < 1 then return MINI end



	if k == 0.35 then return (pouce or rang > 0) and POUCE or REDUIT end
	if rang > 0 then return UN end
	return Vector(k, k, k)
end











local function doigtsAuPoing(ent)
	local par = ent:GetParent()
	if ent:IsEffectActive(EF_BONEMERGE) and IsValid(par) then ent = par end
	ent.kvnDoigtsPoing = FrameNumber()
	if ent.kvnMdlDoigts ~= ent:GetModel() then
		local paires = {}
		for _, c in ipairs({ "R", "L" }) do
			local mb = ent:LookupBone("ValveBiped.Bip01_" .. c .. "_Hand")
			for k = 0, 4 do
				for _, s in ipairs({ "", "1", "2" }) do
					local b = ent:LookupBone("ValveBiped.Bip01_" .. c .. "_Finger" .. k .. s)

					if b and mb and ent:BoneHasFlag(b, BONE_USED_BY_ANYTHING) then paires[#paires + 1] = { b, mb } end
				end
			end
		end
		ent.kvnPairesDoigts, ent.kvnMdlDoigts = paires, ent:GetModel()
	end
	if ent.kvnRappelDoigts then return end
	ent.kvnRappelDoigts = ent:AddCallback("BuildBonePositions", function(e)
		if not e.kvnDoigtsPoing or FrameNumber() - e.kvnDoigtsPoing > 3 or not e.kvnPairesDoigts then return end


		if e:GetModel() ~= e.kvnMdlDoigts then return end
		for _, p in ipairs(e.kvnPairesDoigts) do
			local m = e:GetBoneMatrix(p[2])
			if m then e:SetBoneMatrix(p[1], m) end
		end
	end)
end

local function rendre(ent, l)
	if not IsValid(ent) then return end
	ent.kvnDoigtsPoing = nil
	local par = ent:GetParent()
	if IsValid(par) and ent:IsEffectActive(EF_BONEMERGE) then par.kvnDoigtsPoing = nil end
	for b in pairs(l.os) do ent:ManipulateBoneScale(b, UN) end
	for b in pairs(l.ramene) do ent:ManipulateBonePosition(b, vector_origin) end
	l.ramene = {}
end






local function ramener(ent, l, kh)
	local oui = kh < 1
	for _, e in ipairs(l.idx) do
		local b, rang = e[1], e[2]
		if rang >= 0 then
			if oui then
				local v = l.base[b]
				if not v then
					local pm, cm = ent:GetBoneMatrix(ent:GetBoneParent(b)), ent:GetBoneMatrix(b)
					if pm and cm then
						local o, x, y, z = colonnes(pm)
						local d = cm:GetTranslation() - o
						v = Vector(d:Dot(x), d:Dot(y), d:Dot(z))
						l.base[b] = v
					end
				end
				if v then
					ent:ManipulateBonePosition(b, v * -(rang == 0 and (1 - kh) or 1))
					l.ramene[b] = true
				end
			elseif l.ramene[b] then
				ent:ManipulateBonePosition(b, vector_origin)
			end
		end
	end
	if not oui then l.ramene = {} end
end



local function replier(ent, oui, mdl, k, kh)
	if not oui then
		local l = replies[ent]
		if l then rendre(ent, l) replies[ent] = nil end
		return
	end
	k, kh = k or 0.35, kh or 1
	EP_COURANT = kh < 1 and (G.EpParBras[ent:GetModel() or ""] or (ent.kvnBrasModele and G.EpBrasModele) or G.AvantBrasEpVue) or 1
	TP_COURANT = G.AvantBrasTP
	for debut, v in pairs(G.AvantBrasTPParModele) do
		if string.sub(mdl or "", 1, #debut) == debut then TP_COURANT = v break end
	end
	local cle = k * 1000 + kh + (kh < 1 and (G.PoignetVue * 1e-3 + G.CubitusVue * 1e-6 + G.AvantBrasVue * 1e-9 + EP_COURANT * 1e-11)
		or (G.MainTP * 1e-3 + G.PoignetTP * 1e-6 + TP_COURANT * 1e-9))
	local l = replies[ent]

	if l and l.mdl ~= mdl then rendre(ent, l) l = nil end
	if l and l.cle == cle then
		if kh < 1 then doigtsAuPoing(ent) end

		if FrameNumber() % 10 ~= 0 then return end
		for b, v in pairs(l.os) do
			if ent:GetManipulateBoneScale(b) ~= v then ent:ManipulateBoneScale(b, v) end
		end
		return
	end
	if not l then
		l = { mdl = mdl, idx = {}, os = {}, ramene = {}, base = {} }
		for _, d in ipairs(OS_DOIGTS) do
			local b = ent:LookupBone(d[1])
			if b then l.idx[#l.idx + 1] = { b, d[2], d[3] } end
		end
		for _, n in ipairs(MAINS) do
			local b = ent:LookupBone(n)
			if b then l.idx[#l.idx + 1] = { b, -1, false } end
		end
		for _, d in ipairs(POIGNETS) do
			local b = ent:LookupBone(d[1])
			if b then l.idx[#l.idx + 1] = { b, d[2], false } end
		end
		replies[ent] = l
	end



	ramener(ent, l, kh < 1 and kh or G.MainTP)
	if kh < 1 then doigtsAuPoing(ent) else ent.kvnDoigtsPoing = nil end
	for _, e in ipairs(l.idx) do
		local v = echelle(e[2], e[3], k, kh)
		l.os[e[1]] = v
		ent:ManipulateBoneScale(e[1], v)
	end
	l.cle = cle
end

timer.Create("KvnCosm_GantsDoigts", 0.5, 0, function()
	local t = RealTime()
	for ent in pairs(replies) do
		if not IsValid(ent) then
			replies[ent] = nil
		else
			local porteur = ent:IsPlayer() and ent or (IsValid(ent:GetOwner()) and ent:GetOwner()) or nil
			local encore = (ent.kvnCosmGantsVu or 0) > t - 0.6
			if porteur and porteur:IsPlayer() and not KvnCosm.Porte(porteur, "gants_boxe") then encore = false end
			if not encore then replier(ent, false) end
		end
	end
end)


local ARMES = { kvn_mains = true, keys = true, weapon_fists = true, surrender = true }
G.Armes = ARMES
local function gantsAvec(arme)
	return not IsValid(arme) or ARMES[arme:GetClass()] == true
end





function KvnCosm.GantsBoxeAuxMains(ply)
	return IsValid(ply) and KvnCosm.Porte(ply, "gants_boxe") and gantsAvec(ply:GetActiveWeapon()) or false
end

local function dessinerGants(ent, reduction, doigts, dz, kh, redManchette, epManchette)
	local M = modeles()
	if not M then return end
	local mdl = ent:GetModel()
	local i = info(ent, mdl)
	if not i then return end
	ent.kvnCosmGantsVu = RealTime()
	replier(ent, true, mdl, doigts, kh)
	reduction = reduction or 1
	if reduction < 0.03 then return end
	local rm, re = redManchette or reduction, epManchette or redManchette or reduction
	local vue = kh ~= nil and kh < 1
	local rv = vue and (G.RotManchetteVue[mdl] or G.RotManchetteVue.defaut) or nil
	ROT_MANCHETTE = rv and rv.d
	local s = repereMain(ent, i, "d", dz, vue)
	if s then poser(M.d, s * reduction, s * rm, s * re) end
	ROT_MANCHETTE = rv and rv.g
	s = repereMain(ent, i, "g", dz, vue)
	if s then poser(M.g, s * reduction, s * rm, s * re) end
	ROT_MANCHETTE = nil
end





local DECAL_VUE = -0.5


G.EchelleVue = G.EchelleVue or 0.7





G.ManchetteVue = G.ManchetteVue or 0.5
G.ManchetteEpVue = G.ManchetteEpVue or 0.95
G.MainVue = G.MainVue or 0.05




G.EcartBras = G.EcartBras or 7
local ecartes = setmetatable({}, { __mode = "k" })
local function ecarter(ply, oui)
	local e = ecartes[ply]
	if not oui then
		if e then
			if IsValid(ply) then
				if e.d then ply:ManipulateBoneAngles(e.d, angle_zero) end
				if e.g then ply:ManipulateBoneAngles(e.g, angle_zero) end
			end
			ecartes[ply] = nil
		end
		return
	end
	local mdl = ply:GetModel()
	if e and e.mdl ~= mdl then ecarter(ply, false) e = nil end
	if not e then
		e = { mdl = mdl, d = ply:LookupBone("ValveBiped.Bip01_R_UpperArm"), g = ply:LookupBone("ValveBiped.Bip01_L_UpperArm") }
		ecartes[ply] = e
	end
	e.vu = RealTime()
	local a = G.EcartBras
	if e.d and ply:GetManipulateBoneAngles(e.d).p ~= a then ply:ManipulateBoneAngles(e.d, Angle(a, 0, 0)) end
	if e.g and ply:GetManipulateBoneAngles(e.g).p ~= -a then ply:ManipulateBoneAngles(e.g, Angle(-a, 0, 0)) end
end
G.Ecarter = ecarter

timer.Create("KvnCosm_GantsBras", 0.5, 0, function()
	local t = RealTime()
	for ply, e in pairs(ecartes) do
		if not IsValid(ply) then
			ecartes[ply] = nil
		elseif (e.vu or 0) < t - 0.6 or not KvnCosm.Porte(ply, "gants_boxe") then
			ecarter(ply, false)
		end
	end
end)








G.ManchetteTP = G.ManchetteTP or 0.6
G.ManchetteEpTP = G.ManchetteEpTP or 1.25

CL.gants_boxe = {
	distance = 1500,
	dessiner = function(ply)
		if gantsAvec(ply:GetActiveWeapon()) then
			dessinerGants(ply, 1, nil, nil, nil, G.ManchetteTP, G.ManchetteEpTP)
			ecarter(ply, true)
		else
			replier(ply, false)
			ecarter(ply, false)
		end
	end,
	ragdoll = function(rag) dessinerGants(rag, 1, nil, nil, nil, G.ManchetteTP, G.ManchetteEpTP) end,
	mains = function(hands, ply, _, arme)
		if not IsValid(hands) then return end



		local KB = KAVEN and KAVEN.Bras
		local bras = KB and KB.Actifs and KB.Actifs(ply, hands) and KB.ent or nil
		if not IsValid(bras) then bras = nil end
		if not gantsAvec(arme) then
			replier(hands, false)
			if bras then replier(bras, false) end
			return
		end
		if bras then
			bras.kvnCosmGantsVu = RealTime()
			bras.kvnBrasModele = true
			replier(bras, true, bras:GetModel(), 0.35, G.MainVue)
		end

		local M = G.M
		if M and IsValid(M.d) and M.d:GetBoneCount() >= 2 then
			dessinerGants(hands, G.EchelleVue, 0.35, DECAL_VUE, G.MainVue, G.ManchetteVue, G.ManchetteEpVue)
		else
			dessinerGants(hands, 1, 0.35, DECAL_VUE)
		end
	end,
}



surface.CreateFont("KvnCosm.Pow", { font = "Kaven Titre", size = 150, weight = 400, antialias = true, extended = true })
surface.CreateFont("KvnCosm.KO", { font = "Kaven Titre", size = 190, weight = 400, antialias = true, extended = true })


local MOTS = { "POW!", "BAM!", "PAF!", "BOUM!", "VLAN!" }
local NOIR = Color(18, 14, 20)
local BLANC = Color(255, 255, 255)
local JAUNE = Color(255, 214, 30)
local ORANGE = Color(255, 120, 18)
local ROUGE = Color(232, 30, 38)

local effets = {}
local SONS_COUP = { "physics/body/body_medium_impact_hard1.wav", "physics/body/body_medium_impact_hard2.wav",
	"physics/body/body_medium_impact_hard3.wav", "physics/body/body_medium_impact_hard4.wav",
	"physics/body/body_medium_impact_hard5.wav", "physics/body/body_medium_impact_hard6.wav" }


local function eclat(n, graine)
	local pts = {}
	local r0 = (graine % 360)
	for k = 0, 2 * n - 1 do
		local a = math.rad(r0 + k * 180 / n + ((graine * (k + 3) * 7919) % 17 - 8))
		local r = (k % 2 == 0) and (1 + ((graine * (k + 1) * 104729) % 23) / 100) or 0.68
		pts[#pts + 1] = { math.cos(a) * r, math.sin(a) * r }
	end
	return pts
end

net.Receive("kvn_cosm_effet", function()
	local genre = net.ReadUInt(3)
	local pos = net.ReadVector()
	local auteur = net.ReadEntity()
	local oeil = EyePos()
	if pos:DistToSqr(oeil) > 1400 * 1400 then return end
	local e = { pos = pos, t0 = RealTime(), genre = genre, graine = math.random(1, 100000),
		rot = math.Rand(-14, 14), dx = math.Rand(-1, 1) }
	if genre == G.EFFET_KO then
		e.mot, e.duree, e.taille, e.police = "K.O.", 1.5, 0.050, "KvnCosm.KO"
		e.fond, e.coeur, e.texte = JAUNE, ROUGE, BLANC
		sound.Play("buttons/bell1.wav", pos, 82, 100, 1)
		timer.Simple(0.32, function() sound.Play("buttons/bell1.wav", pos, 82, 100, 1) end)
		timer.Simple(0.64, function() sound.Play("buttons/bell1.wav", pos, 82, 100, 1) end)
	elseif genre == G.EFFET_CROCHET then
		e.mot, e.duree, e.taille, e.police = "KRAK!", 0.9, 0.032, "KvnCosm.Pow"
		e.fond, e.coeur, e.texte = JAUNE, ORANGE, BLANC
		sound.Play(SONS_COUP[math.random(#SONS_COUP)], pos, 75, math.random(78, 86), 0.9)
	else
		e.mot, e.duree, e.taille, e.police = MOTS[math.random(#MOTS)], 0.75, 0.024, "KvnCosm.Pow"
		e.fond, e.coeur, e.texte = (math.random() < 0.5) and JAUNE or BLANC, (math.random() < 0.5) and ORANGE or ROUGE, BLANC
		if e.fond == BLANC then e.texte = ROUGE end
		sound.Play(SONS_COUP[math.random(#SONS_COUP)], pos, 70, math.random(92, 104), 0.55)
	end
	e.pts = eclat(genre == G.EFFET_KO and 13 or 10, e.graine)

	surface.SetFont(e.police)
	local larg = surface.GetTextSize(e.mot)
	local rf = math.max(170, 0.58 * larg + 30)
	e.R = { rf * 1.12, rf, rf * 0.72 }

	local tr = util.TraceLine({ start = oeil, endpos = pos, mask = MASK_VISIBLE, filter = { LocalPlayer(), auteur } })
	e.vu = not tr.Hit or tr.Fraction > 0.97
	if not e.vu then return end
	effets[#effets + 1] = e
	if #effets > 24 then table.remove(effets, 1) end
end)

local tri = { {}, {}, {} }
local function polyEclat(pts, ech, couleur)
	surface.SetDrawColor(couleur)
	local n = #pts
	for k = 1, n do
		local a, b = pts[k], pts[k % n + 1]
		tri[1].x, tri[1].y = 0, 0
		tri[2].x, tri[2].y = a[1] * ech, a[2] * ech
		tri[3].x, tri[3].y = b[1] * ech, b[2] * ech
		surface.DrawPoly(tri)
	end
end

local CONTOUR = {}
for k = 0, 11 do CONTOUR[#CONTOUR + 1] = { math.cos(k * math.pi / 6), math.sin(k * math.pi / 6) } end

local function texte(mot, police, couleur, ep)

	for _, d in ipairs(CONTOUR) do
		draw.SimpleText(mot, police, 7 + d[1] * ep, 9 + d[2] * ep, NOIR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	for _, d in ipairs(CONTOUR) do
		draw.SimpleText(mot, police, d[1] * ep, d[2] * ep, NOIR, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	draw.SimpleText(mot, police, 0, 0, couleur, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

hook.Add("PostDrawTranslucentRenderables", "KvnCosm_Pow", function(profondeur, ciel)
	if profondeur or ciel or #effets == 0 then return end
	local t = RealTime()
	local vue = EyeAngles()
	local avant, droite, haut = vue:Forward(), vue:Right(), vue:Up()
	local i = 1
	while i <= #effets do
		local e = effets[i]
		local age = t - e.t0
		if age > e.duree then
			table.remove(effets, i)
		else

			local ech
			if age < 0.07 then ech = age / 0.07 * 1.25
			elseif age < 0.14 then ech = 1.25 - (age - 0.07) / 0.07 * 0.25
			else ech = 1 + (age - 0.14) * 0.12 end
			local fin = e.duree - 0.22
			local alpha = age < fin and 1 or math.max(0, 1 - (age - fin) / 0.22)
			local pos = e.pos + haut * (age * 6) + droite * (e.dx * age * 3)

			local ang = droite:AngleEx(-avant)
			ang:RotateAroundAxis(-avant, e.rot)
			cam.IgnoreZ(true)
			cam.Start3D2D(pos, ang, e.taille * ech)
				surface.SetAlphaMultiplier(alpha)
				draw.NoTexture()
				polyEclat(e.pts, e.R[1], NOIR)
				polyEclat(e.pts, e.R[2], e.fond)
				polyEclat(e.pts, e.R[3], e.coeur)
				texte(e.mot, e.police, e.texte, 10)
				surface.SetAlphaMultiplier(1)
			cam.End3D2D()
			cam.IgnoreZ(false)
			i = i + 1
		end
	end
end)

