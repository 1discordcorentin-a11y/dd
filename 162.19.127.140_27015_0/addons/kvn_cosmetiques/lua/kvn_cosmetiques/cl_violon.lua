-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_violon.lua











local V = KvnCosm.Violon
local CL = KvnCosm.Client
local Pe = KvnCosm.Peau


local D = {

	coude = { 0.875, -1.781, 1.079 },
	axe = { 0.403, -0.465, 0.788 },
	archet = { -0.191, 0.8, 0.569 },
	main = { 1.832, -1.13, 0.975 },
	tete = { 1.33, 0, 1.905 },
	forme = {
		{ 1.411, -1.164, -1.067 }, { -0.055, -0.054, 0.345 }, { 1.52, 0.07, -0.019 }, { 0.728, -1.445, 0.348 },
		{ 0.747, 0.145, -1.285 }, { 1.741, -0.024, -1.444 }, { -0.071, -0.98, -0.056 }, { 1.405, -0.902, -0.122 },
		{ 0.701, -0.324, -0.117 }, { 1.277, -0.333, -0.775 }, { 0.665, -0.869, -1.258 }, { 0.808, -1.261, -0.534 },
		{ 0.651, 0.304, 0.347 }, { 0.961, 0.276, -0.487 }, { 0.936, -0.76, 0.349 }, { 1.181, -1.483, -0.089 },
		{ 0.54, -0.908, -0.128 }, { 1.307, 0.197, -1.087 }, { 0.134, -0.434, -0.052 }, { 1.189, -0.241, 0.345 },
		{ 0.728, -0.164, -0.774 }, { 0.167, -1.31, 0.349 }, { 1.01, -0.358, -1.278 }, { 0.945, -1.349, -1.311 },
		{ 0.955, -0.784, -0.769 }, { 1.374, -1.197, 0.341 }, { -0.169, -0.633, 0.35 }, { 1.386, -1.263, -0.538 },
		{ 1.221, -0.328, -0.236 }, { 0.34, 0.057, -0.004 }, { 1.072, 0.327, 0.04 }, { 1.725, -1.204, -1.474 },
		{ 1.42, 0.068, -0.508 }, { 1.14, -0.821, -1.256 }, { 0.974, -0.83, -0.284 }, { 0.756, -1.302, -0.084 },
		{ 1.453, -0.275, -1.207 }, { 0.74, -1.185, -0.961 }, { 1.359, -1.427, -1.411 }, { 1.098, -1.399, -0.825 },
		{ 1.303, -0.852, -0.546 }, { 1.315, 0.158, 0.343 }, { 0.762, 0.089, -0.119 }, { 1.371, 0.151, -1.493 },
		{ 0.935, 0.162, -0.917 }, { 1.529, -0.88, -1.336 }, { 0.371, -1.239, 0.011 }, { 0.663, -0.22, -1.158 },
		{ 0.252, 0.202, 0.349 }, { 0.904, -0.319, -0.463 }, { -0.087, -1.019, 0.34 }, { 1.498, -1.27, -0.018 },
		{ 0.957, -0.444, 0.135 }, { 1.271, -0.859, 0.224 }, { 1.102, -1.436, 0.272 }, { 1.082, 0, -1.331 },
		{ 1.289, 0.273, -0.244 }, { 0.019, -0.099, -0.003 }, { 1.099, -1.448, -0.433 }, { 0.213, -0.774, -0.078 },
		{ 1.394, -0.256, 0.063 }, { -0.141, -0.635, 0.002 }, { 1.208, 0.239, -0.723 }, { 1.274, -1.095, -1.415 },
	},
}




local R = {


	z = { 5.0, 7.5, 0.5 },
	y = { -1.0, 3.0, 0.5 },
	zIdeal = 6.0,
	yIdeal = 1.0,
	echelle = 1.25,
	marge = 0.2,
	coupArchet = 22,
	balance = 7,
}



local places = {}
V.Places = places
local DEFAUT = { 4.0, 0.5, 6.5 }

local function mesurer(mdl, corps, b4, tete, cou, bras)
	local T, n = Pe.Lire(mdl, corps, b4, tete, cou, false, bras)
	if not T or n == 0 then return nil end
	local G = Pe.Grille(T, n)
	local function haut(y, z)
		local d = Pe.Impact(30, y, z, -1, 0, 0, T, G, 40)
		return d and d < 39 and 30 - d or nil
	end

	local function dedans(x, y, z)
		local d1 = Pe.Impact(x, y + 25, z, 0, -1, 0, T, G, 25 + R.marge)
		if not d1 or d1 > 25 + R.marge then return false end
		local d2 = Pe.Impact(x + 25, y, z, -1, 0, 0, T, G, 25 + R.marge)
		return d2 ~= nil and d2 <= 25 + R.marge
	end
	local best, bp = math.huge, nil
	for z = R.z[1], R.z[2] + 1e-6, R.z[3] do
		for y = R.y[1], R.y[2] + 1e-6, R.y[3] do
			local h = haut(y, z)
			if h then

				local x = h
				for _ = 1, 30 do
					local ok = true
					for _, f in ipairs(D.forme) do


						local k = R.echelle
						if dedans(x + k * f[3], y + k * f[1], z + k * f[2]) then ok = false break end
					end
					Pe.Pause()
					if ok then break end
					x = x + 0.25
				end
				local s = (x - h) + 0.4 * math.abs(z - R.zIdeal) + 0.3 * math.abs(y - R.yIdeal)
				if s < best then best, bp = s, { x, y, z } end
			end
		end
	end
	return bp
end

local function place(ent, b4)
	local mdl = ent:GetModel() or ""
	local corps = Pe.Corps(ent)
	local cle = mdl .. "|" .. corps
	local p = places[cle]
	if p then return p end
	if p == nil then
		places[cle] = false
		local tete, cou = ent:LookupBone("ValveBiped.Bip01_Head1"), ent:LookupBone("ValveBiped.Bip01_Neck1")
		local bras = ent:LookupBone("ValveBiped.Bip01_L_UpperArm")
		Pe.Executer(function() return mesurer(mdl, corps, b4, tete, cou, bras) end, function(res)
			places[cle] = res or DEFAUT
		end, "violon " .. cle)
	end
	return DEFAUT
end






if V.CS and IsValid(V.CS.md) then V.CS.md:Remove() end
V.CS = nil
local function axeLocal(m, v)
	local f, l, u = m:GetForward(), -m:GetRight(), m:GetUp()
	return Vector(v:Dot(f), v:Dot(l), v:Dot(u))
end
local function modeles()
	local M = V.CS
	if M and IsValid(M.md) then return M end
	if V.absent and RealTime() < V.absent then return nil end
	if not file.Exists(V.Modele, "GAME") then V.absent = RealTime() + 30 return nil end
	local md = ClientsideModel(V.Modele, RENDERGROUP_OPAQUE)
	if not IsValid(md) then return nil end
	md:SetNoDraw(true)
	M = { md = md }
	V.CS = M
	return M
end



local function relever(M)
	local md = M.md
	local mw = md:GetWorldTransformMatrix()
	local inv = mw and mw:GetInverse()
	local m1, m2 = md:GetBoneMatrix(1), md:GetBoneMatrix(2)
	if not (inv and m1 and m2) then return false end
	local r1, r2 = inv * m1, inv * m2
	local k = Vector(D.axe[1], D.axe[2], D.axe[3])
	local b = Vector(D.archet[1], D.archet[2], D.archet[3])

	local eh = Vector(D.main[1] - D.coude[1], D.main[2] - D.coude[2], D.main[3] - D.coude[3])
	local function n(v) local l = v:Length() return l > 0 and v / l or v end
	M.k1 = n(axeLocal(r1, k))
	M.b2 = n(axeLocal(r2, b))
	M.glisse = k:Cross(eh):Dot(b)
	M.o1, M.o2 = r1:GetTranslation(), r2:GetTranslation()
	return true
end



local jeux = setmetatable({}, { __mode = "k" })
V.Jeux = jeux


local function archet(t)
	local u = (t / 0.58) % 2
	local v = u < 1 and u or 2 - u
	return (v * v * (3 - 2 * v)) * 2 - 1
end

local W, L, A = Matrix(), Matrix(), Matrix()
local ANG0 = Angle()
local function dessinerViolon(ent, e, porteur, mort)
	local M = modeles()
	if not M then return end
	local md = M.md
	local b4 = e.b4
	if not b4 or e.mdl ~= ent:GetModel() then
		b4 = ent:LookupBone("ValveBiped.Bip01_Spine4")
		e.b4, e.mdl = b4, ent:GetModel()
	end
	if not b4 then return end
	local m = ent:GetBoneMatrix(b4)
	if not m then return end
	local p = place(ent, b4)
	local s = m:GetForward():Length()
	local now = RealTime()
	local j = jeux[porteur]
	local joue = j and now - j.t0 < V.Duree
	local t = joue and now - j.t0 or now

	local X, Y, Z = -m:GetRight(), m:GetUp(), m:GetForward()
	if s > 0 then X:Div(s) Y:Div(s) Z:Div(s) end
	local o = m:GetTranslation() + Z * (p[1] * s) + X * (p[2] * s) + Y * (p[3] * s)
	if mort then

		local vise = j and IsValid(j.auteur) and j.auteur ~= porteur and j.auteur:EyePos() or EyePos()
		local d = vise - o
		d.z = 0
		if d:LengthSqr() < 1 then d = Vector(X.x, X.y, 0) end
		d:Normalize()
		X = d
		Z = Vector(0, 0, 1)
		Y = Z:Cross(X)
		o = o + Z * 1.0
		e.posMort, e.faceMort = o, X
	end

	local roulis = joue and R.balance * math.sin(t * 2 * math.pi / 2.3) or 0.8 * math.sin(now * 1.7)
	local tangage = joue and (4 + 3 * math.sin(t * 2 * math.pi / 4.6)) or 0.5 * math.sin(now * 1.7 + 1)
	L:Identity()
	L:SetForward(X) L:SetRight(-Y) L:SetUp(Z)
	L:SetTranslation(o)
	A:Identity()
	A:Rotate(Angle(tangage, 0, roulis))
	W:Set(L) W:Mul(A)
	local ws = s * R.echelle
	if md.kvnEch ~= ws then md:SetModelScale(ws, 0) md.kvnEch = ws end

	md:SetPos(W:GetTranslation()) md:SetAngles(W:GetAngles())
	if not M.k1 then
		md:ManipulateBoneAngles(1, ANG0) md:ManipulateBonePosition(2, vector_origin)
		md:SetupBones()
		if not relever(M) then md:DrawModel() return end
	end
	local a = joue and R.coupArchet * archet(t) or 0
	local ang = Angle()
	if a ~= 0 then ang:RotateAroundAxis(M.k1, a) end
	md:ManipulateBoneAngles(1, ang)
	md:ManipulateBonePosition(2, M.b2 * (math.rad(a) * M.glisse))
	md:SetupBones()
	md:DrawModel()
	e.tetePos = W * Vector(D.tete[1] * ws, D.tete[2] * ws, D.tete[3] * ws)
	e.vu = now
end

CL.violon = {
	distance = 1500,
	dessiner = function(ply, e) dessinerViolon(ply, e, ply, false) end,
	ragdoll = function(rag, ply, e) dessinerViolon(rag, e, ply, true) end,
}



local NOTES = { "♪", "♫", "♩", "♬" }
surface.CreateFont("KvnCosm.Note", { font = "Arial", size = 96, weight = 800, antialias = true, extended = true })
local envol = {}

net.Receive("kvn_cosm_violon", function()
	local ply = net.ReadEntity()
	net.ReadUInt(2)
	local auteur = net.ReadEntity()
	if not IsValid(ply) then return end
	jeux[ply] = { t0 = RealTime(), auteur = auteur }
	local e = KvnCosm.Etat(ply, "violon")
	local pos = e.tetePos or ply:EyePos()

	local niveau = (auteur == LocalPlayer()) and 85 or 75
	sound.Play(V.Son, pos, niveau, 100, 1)
end)

local ANG3D = Angle()
hook.Add("PostDrawTranslucentRenderables", "KvnCosm_ViolonNotes", function(profondeur, ciel)
	if profondeur or ciel then return end
	local now = RealTime()

	for ply, j in pairs(jeux) do
		if not IsValid(ply) or now - j.t0 > V.Duree then
			jeux[ply] = nil
		else
			local e = KvnCosm.Etat(ply, "violon")
			if e.tetePos and now - (e.vu or 0) < 0.3 and now - (j.der or 0) > 0.6 then
				j.der = now
				envol[#envol + 1] = { pos = e.tetePos + Vector(0, 0, 2), vit = Vector(math.Rand(-4, 4), math.Rand(-4, 4), math.Rand(9, 13)),
					t0 = now, txt = NOTES[math.random(#NOTES)], rot = math.Rand(-20, 20) }
			end
		end
	end
	if #envol == 0 then return end
	local oeil = EyePos()
	for i = #envol, 1, -1 do
		local n = envol[i]
		local t = now - n.t0
		if t > 2.2 then
			table.remove(envol, i)
		else
			local p = n.pos + n.vit * t + Vector(math.sin(t * 5) * 1.5, 0, 0)
			local d = oeil - p
			d.z = 0
			ANG3D:Set(d:Angle())
			ANG3D:RotateAroundAxis(ANG3D:Up(), 90)
			ANG3D:RotateAroundAxis(ANG3D:Forward(), 90)
			ANG3D:RotateAroundAxis(ANG3D:Up(), n.rot + 10 * math.sin(t * 4))
			local al = t < 0.2 and t / 0.2 or (t > 1.6 and math.max(0, 1 - (t - 1.6) / 0.6) or 1)
			cam.Start3D2D(p, ANG3D, 0.035)
				draw.SimpleTextOutlined(n.txt, "KvnCosm.Note", 0, 0, Color(60, 60, 70, 255 * al), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 3, Color(255, 255, 255, 200 * al))
			cam.End3D2D()
		end
	end
end)

