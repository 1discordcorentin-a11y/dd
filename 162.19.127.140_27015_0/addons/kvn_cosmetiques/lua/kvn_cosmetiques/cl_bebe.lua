-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_bebe.lua











local B = KvnCosm.Bebe
local CL = KvnCosm.Client
local Pe = KvnCosm.Peau

local R = {
	x = -2.5,

	taille = 12,
	demiL = 3.4, demiH = 5.2,
	marge = 0.3,
}
B.Hauteur = B.Hauteur or 6.5

local places = {}
B.Places = places
local function mesurer(mdl, corps, b4, tete, cou)
	local T, n = Pe.Lire(mdl, corps, b4, tete, cou, false)
	if not T or n == 0 then return nil end
	local G = Pe.Grille(T, n)
	local function devant(x, z)
		local d = Pe.Impact(x, 30, z, 0, -1, 0, T, G, 40)
		if d and d < 39 then return 30 - d end
	end




	local pts = {}
	for _, v in ipairs({ -1, -0.66, -0.33, 0, 0.33, 0.66, 1 }) do
		for _, u in ipairs({ -1, -0.5, 0, 0.5, 1 }) do
			local x = R.x + v * R.demiH
			local y = devant(x, u * R.demiL)
			if y then pts[#pts + 1] = { x, y } end
			Pe.Pause()
		end
	end
	if #pts < 6 then return nil end
	local best, bk, by = math.huge
	for k = -0.9, 0.3001, 0.05 do
		local y0 = -math.huge
		for _, q in ipairs(pts) do y0 = math.max(y0, q[2] - k * (q[1] - R.x)) end
		local vide = 0
		for _, q in ipairs(pts) do vide = vide + (y0 + k * (q[1] - R.x) - q[2]) end
		if vide < best then best, bk, by = vide, k, y0 end
	end
	local l = math.sqrt(1 + bk * bk)

	return { R.x, by + R.marge, 0, 1 / l, bk / l, -bk / l, 1 / l }
end

local DEFAUT = { R.x, 7.5, 0, 1, 0, 0, 1 }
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
		end, "bebe " .. cle)
	end
	return DEFAUT
end

if B.CS then for _, m in pairs(B.CS) do if IsValid(m) then m:Remove() end end end
B.CS = nil
local function modeles()
	local M = B.CS
	if M and IsValid(M.calme) and IsValid(M.oreilles) then return M end
	if B.absent and RealTime() < B.absent then return nil end
	if not (file.Exists(B.Modele, "GAME") and file.Exists(B.ModeleOreilles, "GAME")) then B.absent = RealTime() + 30 return nil end
	M = { calme = ClientsideModel(B.Modele, RENDERGROUP_OPAQUE), oreilles = ClientsideModel(B.ModeleOreilles, RENDERGROUP_OPAQUE) }
	if not (IsValid(M.calme) and IsValid(M.oreilles)) then return nil end
	M.calme:SetNoDraw(true) M.oreilles:SetNoDraw(true)
	B.CS = M
	return M
end

local tirs = setmetatable({}, { __mode = "k" })
B.Tirs = tirs
local function tir(ply)
	local t = RealTime()
	local x = tirs[ply]
	if not x or t - x[1] > B.Garde then tirs[ply] = { t, t } else x[1] = t end
end
net.Receive("kvn_cosm_bebe", function() local p = net.ReadEntity() if IsValid(p) then tir(p) end end)

hook.Add("EntityFireBullets", "KvnCosm_Bebe", function(ent)
	if ent == LocalPlayer() and IsFirstTimePredicted() and KvnCosm.Porte(ent, "bebe") then tir(ent) end
end)

local L = Matrix()

local Repos = {}
B.Repos = Repos
local function dessinerBebe(ent, e, porteur)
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
	local now = RealTime()
	local x = tirs[porteur]
	local bouche = x and now - x[1] < B.Garde

	local sursaut = 0
	if bouche then
		local u = (now - x[2]) / 0.18
		if u < 1 then sursaut = math.sin(u * math.pi) end
	end
	local Fs, Ls, Us = -m:GetRight(), m:GetUp(), m:GetForward()
	if s > 0 then Fs:Div(s) Ls:Div(s) Us:Div(s) end
	local o = m:GetTranslation() + Us * (p[1] * s) + Fs * (p[2] * s) + Ls * (p[3] * s)

	local Z = Us * p[4] + Fs * p[5]
	local X = Us * p[6] + Fs * p[7]
	local Y = Ls




	local b2 = e.b2
	if b2 == nil or e.mdl2 ~= e.mdl then b2 = ent:LookupBone("ValveBiped.Bip01_Spine2") or false e.b2, e.mdl2 = b2, e.mdl end
	local m2 = b2 and ent:GetBoneMatrix(b2)
	if m2 then
		local demi = 0.5 * R.taille * s
		local haut, bas = o + Z * demi, o - Z * demi
		local repos = Repos[e.mdl]
		if not repos and porteur:IsPlayer() and ent == porteur and porteur:IsOnGround() and not porteur:Crouching()
			and math.abs(math.NormalizeAngle(porteur:EyeAngles().p)) < 12 then
			local inv = m2:GetInverseTR()
			repos = inv * bas
			Repos[e.mdl] = repos
		end
		if repos then
			local basVu = m2 * repos
			local nz = haut - basVu
			local l = nz:Length()
			if l > demi then
				nz:Div(l)
				X = X - nz * X:Dot(nz) X:Normalize()
				Z = nz
				Y = Z:Cross(X)
				o = (haut + basVu) * 0.5
			end
		end
	end
	L:Identity()
	L:SetForward(X) L:SetRight(-Y) L:SetUp(Z)
	L:SetTranslation(o)

	local balance = bouche and 0 or 2.5 * math.sin(now * 1.3)
	L:Rotate(Angle(0, balance, 0))
	local ech = s * R.taille / B.Hauteur * (1 - 0.06 * sursaut)
	local md = bouche and M.oreilles or M.calme
	if md.kvnEch ~= ech then md:SetModelScale(ech, 0) md.kvnEch = ech end
	md:SetPos(L:GetTranslation() - Z * (0.4 * sursaut * s)) md:SetAngles(L:GetAngles())
	md:SetupBones() md:DrawModel()
end

CL.bebe = {
	distance = 1500,
	dessiner = function(ply, e) dessinerBebe(ply, e, ply) end,
	ragdoll = function(rag, ply, e) dessinerBebe(rag, e, ply) end,
}

