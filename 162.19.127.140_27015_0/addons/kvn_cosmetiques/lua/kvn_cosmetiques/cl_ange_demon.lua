-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_ange_demon.lua












local A = KvnCosm.AngeDemon
local CL = KvnCosm.Client
local Pe = KvnCosm.Peau



local R = {
	z = 6.2,

	y = 2.0,
	taille = 4.6,
	marge = 0.15,
}
A.Hauteur = A.Hauteur or 6.5



local places = {}
A.Places = places

local function mesurer(mdl, corps, b4, tete, cou)
	local T, n = Pe.Lire(mdl, corps, b4, tete, cou, false)
	if not T or n == 0 then return nil end
	local G = Pe.Grille(T, n)
	local res = {}
	for k, cote in ipairs({ -1, 1 }) do
		local z = cote * R.z

		local best = -math.huge
		for _, dz in ipairs({ -0.8, 0, 0.8 }) do
			for _, dy in ipairs({ -0.8, 0, 0.8 }) do
				local d = Pe.Impact(30, R.y + dy, z + dz, -1, 0, 0, T, G, 40)
				if d and d < 39 then best = math.max(best, 30 - d) end
				Pe.Pause()
			end
		end
		if best == -math.huge then return nil end
		res[k] = { best + R.marge, R.y, z }
	end
	return res
end

local DEFAUT = { { 5.5, R.y, -R.z }, { 5.5, R.y, R.z } }
local function place(ent, b4)
	local mdl = ent:GetModel() or ""
	local corps = Pe.Corps(ent)
	local cle = mdl .. "|" .. corps
	local p = places[cle]
	if p then return p end
	if p == nil then
		places[cle] = false
		local tete, cou = ent:LookupBone("ValveBiped.Bip01_Head1"), ent:LookupBone("ValveBiped.Bip01_Neck1")
		Pe.Executer(function() return mesurer(mdl, corps, b4, tete, cou) end, function(res)
			places[cle] = res or DEFAUT
		end, "ange " .. cle)
	end
	return DEFAUT
end



if A.CS then for _, m in pairs(A.CS) do if IsValid(m) then m:Remove() end end end
A.CS = nil
local function modeles()
	local M = A.CS
	if M and IsValid(M.ange) and IsValid(M.demon) then return M end
	if A.absent and RealTime() < A.absent then return nil end
	if not (file.Exists(A.ModeleAnge, "GAME") and file.Exists(A.ModeleDemon, "GAME")) then A.absent = RealTime() + 30 return nil end
	M = { ange = ClientsideModel(A.ModeleAnge, RENDERGROUP_OPAQUE), demon = ClientsideModel(A.ModeleDemon, RENDERGROUP_OPAQUE) }
	if not (IsValid(M.ange) and IsValid(M.demon)) then return nil end
	M.ange:SetNoDraw(true) M.demon:SetNoDraw(true)
	A.CS = M
	return M
end



local fetes = setmetatable({}, { __mode = "k" })
A.Fetes = fetes
local GLOW = Material("sprites/light_glow02_add")
local L = Matrix()

local function echelles(ply, e)
	local score = ply:GetNWInt(A.NW, 0)

	if A.PlancherPolice and ply.isCP and ply:isCP() then score = math.max(score, A.PlancherPolice) end
	local cible = math.Clamp(score / 100, -1, 1)
	local now = RealTime()
	local dt = math.Clamp(now - (e.ts or now), 0, 0.1)
	e.ts = now
	e.s = e.s or cible
	e.s = e.s + (cible - e.s) * math.min(1, dt * 3)
	local lo, hi = A.Echelle[1], A.Echelle[2]
	local function k(u) return u >= 0 and 1 + (hi - 1) * u or 1 + (1 - lo) * u end
	return k(e.s), k(-e.s)
end

local function dessinerUn(md, m, s, pos, sc, haut, bond, roule, lacet)
	local X, Y, Z = -m:GetRight(), m:GetUp(), m:GetForward()
	if s > 0 then X:Div(s) Y:Div(s) Z:Div(s) end
	local o = m:GetTranslation() + Z * (pos[1] * s + bond) + X * (pos[2] * s) + Y * (pos[3] * s)
	L:Identity()
	L:SetForward(X) L:SetRight(-Y) L:SetUp(Z)
	L:SetTranslation(o)
	L:Rotate(Angle(0, lacet, roule))
	local ech = s * sc * R.taille / A.Hauteur
	if md.kvnEch ~= ech then md:SetModelScale(ech, 0) md.kvnEch = ech end
	md:SetPos(L:GetTranslation()) md:SetAngles(L:GetAngles())
	md:SetupBones() md:DrawModel()
	return o + Z * (haut * ech)
end

local function dessinerAD(ent, e, porteur)
	local M = modeles()
	if not M then return end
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
	local sa, sd = echelles(porteur, e)
	local now = RealTime()

	local f = fetes[porteur]
	local ba, bd, ra, rd = 0, 0, 0, 0
	if f then
		local t = now - f.t0
		if t > 0.9 then fetes[porteur] = nil
		else
			local saut = math.sin(math.min(t / 0.45, 1) * math.pi) * 2.2
			local tasse = -math.sin(math.min(t / 0.9, 1) * math.pi) * 0.6
			if f.d > 0 then ba, bd = saut, tasse else ba, bd = tasse, saut end
			ra = (f.d > 0) and 10 * math.sin(t * 25) * (1 - t) or 0
			rd = (f.d < 0) and 10 * math.sin(t * 25) * (1 - t) or 0
		end
	end

	local flotte = 0.35 + 0.35 * math.sin(now * 2.4)
	local sautille = math.abs(math.sin(now * 3.1)) * 0.3
	local ta = dessinerUn(M.ange, m, s, p[1], sa, 1, ba + flotte * s * sa, ra, 0)
	local td = dessinerUn(M.demon, m, s, p[2], sd, 1, bd + sautille * s * sd, rd, 6 * math.sin(now * 1.3))
	e.tA, e.tD = ta, td

	render.SetMaterial(GLOW)
	render.DrawSprite(ta + Vector(0, 0, 0.6 * s * sa), 3.2 * s * sa, 1.6 * s * sa, Color(255, 220, 110, 160))
end

CL.ange_demon = {
	distance = 1500,
	dessiner = function(ply, e) dessinerAD(ply, e, ply) end,
	ragdoll = function(rag, ply, e) dessinerAD(rag, e, ply) end,
}



net.Receive("kvn_cosm_ange", function()
	local ply = net.ReadEntity()
	local d = net.ReadInt(8)
	if not IsValid(ply) or d == 0 then return end
	fetes[ply] = { t0 = RealTime(), d = d }
	local e = KvnCosm.Etat(ply, "ange_demon")
	local o = d > 0 and e.tA or e.tD
	if not o or RealTime() - (e.ts or 0) > 0.5 then return end
	local em = ParticleEmitter(o)
	if not em then return end
	for _ = 1, 14 do
		local q = em:Add("sprites/light_glow02_add", o)
		if q then
			q:SetVelocity(VectorRand() * 28 + Vector(0, 0, 18))
			q:SetDieTime(math.Rand(0.5, 0.9))
			q:SetStartAlpha(255) q:SetEndAlpha(0)
			q:SetStartSize(math.Rand(1.5, 2.5)) q:SetEndSize(0)
			if d > 0 then q:SetColor(255, 215, 90) else q:SetColor(255, 50, 30) end
			q:SetGravity(Vector(0, 0, d > 0 and 20 or -60))
		end
	end
	em:Finish()
end)

