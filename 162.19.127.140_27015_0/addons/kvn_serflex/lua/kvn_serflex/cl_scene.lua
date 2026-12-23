-- oink.industries
-- lua source: addons/kvn_serflex/lua/kvn_serflex/cl_scene.lua











local S = KvnSerflex
local V = "ValveBiped.Bip01_"
local lisse = S.Lisse
local PENCHE = 95
local CHAMP = 64

local function dansTete(o, v)
	local b = o:LookupBone(V .. "Head1")
	local m = b and o:GetBoneMatrix(b)
	if not m then return o:EyePos() end
	return (LocalToWorld(v, angle_zero, m:GetTranslation(), m:GetAngles()))
end

local TETE, CRANE = Vector(2.6, -1.2, 0), Vector(6.5, -0.6, 0)

function S.Cible(g)
	local d = S.Gestes[g.nom]
	if d.cible == "mur" then return g.mur end
	local o = g.autre
	if not IsValid(o) then return nil end
	if d.cible == "tete" then return dansTete(o, TETE) end
	if d.cible == "crane" then return dansTete(o, CRANE) end
	if d.cible == "mains" then return S.PoignetsJoints(o) or o:GetPos() + Vector(0, 0, 38) end
	if d.cible == "bras" then

		local p = g.qui
		local cote = IsValid(p) and p:EyeAngles():Right() or Vector(0, -1, 0)
		local mieux, ou = math.huge, nil
		for _, c in ipairs({ "L", "R" }) do
			local u, f = o:LookupBone(V .. c .. "_UpperArm"), o:LookupBone(V .. c .. "_Forearm")
			local mu, mf = u and o:GetBoneMatrix(u), f and o:GetBoneMatrix(f)
			if mu and mf then
				local q = LerpVector(0.62, mu:GetTranslation(), mf:GetTranslation())
				local x = q:Dot(cote)
				if x < mieux then mieux, ou = x, q end
			end
		end
		return ou or o:GetPos() + Vector(0, 0, 50)
	end
	local b = o:LookupBone(V .. "Spine2") or o:LookupBone(V .. "Spine4")
	local m = b and o:GetBoneMatrix(b)
	local T = m and m:GetTranslation() or o:GetPos() + Vector(0, 0, 48)
	if g.face then T = T + Angle(0, o:EyeAngles().y, 0):Forward() * 3.2 end
	return T
end


function S.Scene(p, g)
	local d = S.Gestes[g.nom]
	if not d.cible then return nil end
	local t = RealTime()
	if g.sceneT == t then return g.sceneP, g.sceneA end

	local assis = g.sceneC and IsValid(g.autre) and g.autre:InVehicle()
	local T = assis and g.sceneC or S.Cible(g)
	if not T then return nil end
	local oeil = p:EyePos()
	local dx, dy = T.x - oeil.x, T.y - oeil.y
	local yaw = p:EyeAngles().y
	if dx * dx + dy * dy > 36 then yaw = math.deg(math.atan2(dy, dx)) end

	local k = g.sceneC and math.min((t - g.sceneT) * 11, 1) or 1
	if g.sceneC and g.sceneC:DistToSqr(T) > 900 then k = 1 end
	g.sceneC = g.sceneC and LerpVector(k, g.sceneC, T) or T * 1
	g.sceneY = g.sceneY and g.sceneY + math.AngleDifference(yaw, g.sceneY) * k or yaw
	local a = Angle(d.tangage or 8, g.sceneY, 0)
	local K = d.contact
	g.sceneP = g.sceneC - a:Forward() * K.x + a:Right() * K.y - a:Up() * K.z
	g.sceneA, g.sceneT = a, t
	return g.sceneP, g.sceneA
end



local M = S.Moi or {}
S.Moi = M


local function secousses(d, t)
	local p, y, r = 0, 0, 0
	for _, s in ipairs(d.camera or {}) do
		local x = (t - s[1]) / (s[3] or 0.07)
		if x > 0 and x < 9 then
			local k = x * math.exp(1 - x) * math.cos(x * 0.9)
			p, y, r = p + s[2].p * k, y + s[2].y * k, r + s[2].r * k
		end
	end
	return p, y, r
end


function S.CameraGeste() return M.camP, M.camA, M.cadre or 0 end

local function melange(a, b, k)
	return Angle(a.p + math.AngleDifference(b.p, a.p) * k, a.y + math.AngleDifference(b.y, a.y) * k, a.r * (1 - k))
end

local crochet
local function vue(p, pos, ang, fov, zn, zf)
	if S.CadreErreur then return end
	local g = S.Fait[p:UserID()]
	if g and (g.arret or S.Gestes[g.nom].cible == nil) then g = nil end
	local d = g and S.Gestes[g.nom]
	local t = g and S.Temps(g) or 0
	local but = 0
	if g and not g.annule and (d.boucle or g.nom == "ligoter" or t < d.duree - (d.revient or 0.30)) then but = 1 end
	local dt = math.min(RealFrameTime(), 0.05)
	M.lin = math.Approach(M.lin or 0, but, dt / (but == 1 and 0.34 or 0.42))
	if M.lin <= 0 and not g then
		M.cadre, M.camP, M.camA, M.fP, M.fA = 0, nil, nil, nil, nil
		hook.Remove("CalcView", "KvnSerflex_Scene")
		crochet = nil
		return
	end
	if not p:Alive() or p:ShouldDrawLocalPlayer() or GetViewEntity() ~= p or p:InVehicle() then
		M.cadre, M.camP, M.camA = 0, nil, nil
		return
	end

	local base = GAMEMODE.CalcView and GAMEMODE:CalcView(p, pos, ang, fov, zn, zf) or {}
	local bp, ba, bf = base.origin or pos, base.angles or ang, base.fov or fov
	if g then
		M.sur = g.autre
		local sp, sa = S.Scene(p, g)
		if sp then M.fP, M.fA = sp * 1, Angle(sa.p, sa.y, sa.r) end
	end
	local k = lisse(M.lin, 0, 1)
	M.cadre = k
	if not M.fP then return base.origin and base or nil end

	local D = M.fP - bp
	local l = D:Length()
	M.reste = nil
	if l > PENCHE then
		M.reste = D * (1 - PENCHE / l)
		D:Mul(PENCHE / l)
	end
	local cp, ca = bp + D * k, melange(ba, M.fA, k)
	M.camP, M.camA = cp, ca
	local sp, sy, sr = 0, 0, 0
	if g then sp, sy, sr = secousses(d, t) end
	local x = RealTime()
	local a = Angle(ca.p + (sp + math.sin(x * 1.7) * 0.25) * k, ca.y + (sy + math.sin(x * 1.1) * 0.2) * k, ca.r + sr * k)
	M.vueF = bf + (CHAMP - bf) * k
	base.origin, base.angles, base.fov, base.znear, base.drawviewer = cp, a, M.vueF, 2, false
	return base
end


function S.CadreActif()
	if crochet then return end
	crochet = true

	hook.Add("CalcView", "KvnSerflex_Scene", function(p, pos, ang, fov, zn, zf)
		local ok, r = pcall(vue, p, pos, ang, fov, zn, zf)
		if ok then return r end
		if not S.CadreErreur then
			S.CadreErreur = true
			M.cadre, M.camP, M.camA = 0, nil, nil
			ErrorNoHalt("[Kaven Serflex] camera : " .. tostring(r) .. "\n")
		end
	end)
end


function S.Voile(ply)
	local c = M.cadre or 0
	if c <= 0.2 or M.sur ~= ply then return 1 end
	return 1 - lisse(c, 0.2, 0.6)
end


hook.Add("HUDShouldDraw", "KvnSerflex_Scene", function(n)
	if n == "CHudCrosshair" and (M.cadre or 0) > 0.25 then return false end
end)

