-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_helico.lua














local H = KvnCosm.Helico
local CL = KvnCosm.Client
local recherche


local R = {
	cote = 18, avant = 2, haut = 9,

	vue = { cote = 17, avant = 28, haut = 8 },
	ressort = 5.5,
	tangage = 0.09, roulis = 0.11,
	flotte = 0.9,
	tours = 1500,
	vrille = 1.1,
	orbite = { rayon = 22, haut = 11, vitesse = 140 },
	orbiteVue = { rayon = 30, haut = 9 },


	mat = Vector(0.68, 0.03, 2.94), rayon = 4.2,

}
H.Reglages = R


local function modeles()
	local M = H.M
	if M and IsValid(M.c) and IsValid(M.r) then return M end
	if H.absent and RealTime() < H.absent then return nil end
	if not file.Exists(H.Modele, "GAME") or not file.Exists(H.ModeleRotor, "GAME") then
		H.absent = RealTime() + 30
		return nil
	end
	M = { c = ClientsideModel(H.Modele, RENDERGROUP_OPAQUE), r = ClientsideModel(H.ModeleRotor, RENDERGROUP_TRANSLUCENT) }
	if not (IsValid(M.c) and IsValid(M.r)) then return nil end
	M.c:SetNoDraw(true)
	M.r:SetNoDraw(true)
	H.M = M
	return M
end

local sons = setmetatable({}, { __mode = "k" })
local function bourdon(ply, e, vitesse)
	local s = sons[ply]
	if not s then
		local cs = CreateSound(ply, H.SonRotor)
		if not cs then return end
		cs:SetSoundLevel(62)
		cs:PlayEx(0.32, 100)
		s = { cs }
		sons[ply] = s
	end
	s[2] = RealTime()
	local p = 100 + math.min(vitesse * 0.05, 25) + ((e.vrilleFin or 0) > CurTime() and 30 or 0)
	s[1]:ChangePitch(p, 0.15)
end
timer.Create("KvnCosm_HelicoSons", 0.5, 0, function()
	local t = RealTime()
	for ply, s in pairs(sons) do
		if not IsValid(ply) or t - s[2] > 0.6 then
			s[1]:Stop()
			sons[ply] = nil
		end
	end
end)


local POS, ANG = Vector(), Angle()


local function voler(e, o, yaw, decal, ply, orbite)
	local t, dt = CurTime(), math.min(FrameTime(), 0.1)
	local ry = math.rad(yaw)
	local fx, fy = math.cos(ry), math.sin(ry)
	local rx, ry2 = fy, -fx
	local f = (e.graine or 0)
	local bob = math.sin(t * 2.1 + f) * R.flotte + math.sin(t * 1.27 + f * 2) * R.flotte * 0.45
	local tx = o.x + fx * decal.avant + rx * decal.cote
	local ty = o.y + fy * decal.avant + ry2 * decal.cote
	local tz = o.z + decal.haut + bob
	if orbite then

		if not e.orb then e.orb = -90 end
		e.orb = e.orb + dt * R.orbite.vitesse
		local a = math.rad(yaw + e.orb)
		tx, ty, tz = o.x + math.cos(a) * orbite.rayon, o.y + math.sin(a) * orbite.rayon, o.z + orbite.haut + bob
		yaw = yaw + e.orb + 90
	else
		e.orb = nil
	end
	if not e.x or (e.x - tx) ^ 2 + (e.y - ty) ^ 2 + (e.z - tz) ^ 2 > 300 * 300 then
		e.x, e.y, e.z, e.yaw = tx, ty, tz, yaw
		e.vx, e.vy, e.vz = 0, 0, 0
		e.graine = e.graine or math.random() * 10
	end
	local k = 1 - math.exp(-dt * R.ressort)
	local nx, ny, nz = e.x + (tx - e.x) * k, e.y + (ty - e.y) * k, e.z + (tz - e.z) * k
	if dt > 0 then
		local a = 1 - math.exp(-dt * 8)
		e.vx = e.vx + ((nx - e.x) / dt - e.vx) * a
		e.vy = e.vy + ((ny - e.y) / dt - e.vy) * a
		e.vz = e.vz + ((nz - e.z) / dt - e.vz) * a
	end
	e.x, e.y, e.z = nx, ny, nz
	e.yaw = e.yaw + math.NormalizeAngle(yaw - e.yaw) * (1 - math.exp(-dt * 3.5))

	local hy = math.rad(e.yaw)
	local av = e.vx * math.cos(hy) + e.vy * math.sin(hy)
	local co = e.vx * math.sin(hy) - e.vy * math.cos(hy)
	local p = math.Clamp(av * R.tangage, -22, 22)
	local r = math.Clamp(co * R.roulis, -28, 28)
	local y = e.yaw

	local reste = (e.vrilleFin or 0) - t
	if reste > 0 then
		e.vrilleCap = (e.vrilleCap or 0) + dt * 900 * (reste / R.vrille)
		y = y + e.vrilleCap
		r = r + math.sin(t * 25) * 18 * (reste / R.vrille)
	else
		e.vrilleCap = 0
	end
	POS:SetUnpacked(e.x, e.y, e.z)
	ANG:SetUnpacked(p, y, r)
	return math.sqrt(e.vx * e.vx + e.vy * e.vy + e.vz * e.vz)
end



local GYRO = Material("sprites/light_glow02_add")
local ROUGE, BLEU = Color(255, 40, 40), Color(40, 90, 255)
local function dessinerHelico(M, e, gyro)
	if gyro then

		local m = Matrix() m:SetAngles(ANG) m:SetTranslation(POS)
		local rouge = (CurTime() * 4) % 2 < 1
		render.SetMaterial(GYRO)
		render.DrawSprite(m * Vector(0.6, 1.2, 0.2), rouge and 15 or 5, rouge and 15 or 5, ROUGE)
		render.DrawSprite(m * Vector(0.6, -1.2, 0.2), rouge and 5 or 15, rouge and 5 or 15, BLEU)
	end
	M.c:SetPos(POS)
	M.c:SetAngles(ANG)
	M.c:InvalidateBoneCache() M.c:SetupBones()
	M.c:DrawModel()

	e.rotor = ((e.rotor or 0) + FrameTime() * R.tours) % 360
	local m = Matrix()
	m:SetAngles(ANG)
	m:SetTranslation(POS)
	m:Translate(R.mat)
	m:Rotate(Angle(0, e.rotor, 0))
	M.r:SetPos(m:GetTranslation())
	M.r:SetAngles(m:GetAngles())
	M.r:InvalidateBoneCache() M.r:SetupBones()
	M.r:DrawModel()
end


local function touche(ply, e)
	local pv = ply:Health() + ply:Armor()
	if e.pv and pv < e.pv and ply:Alive() then
		e.vrilleFin = CurTime() + R.vrille
		sound.Play(H.SonBip, POS, 68, 100, 0.55)
	end
	e.pv = pv
end


local function ecraser(e, rag)
	local c = e.crash
	if not c then
		local p = e.x and Vector(e.x, e.y, e.z) or rag:GetPos() + Vector(0, 0, 60)
		c = { t = CurTime(), x = p.x, y = p.y, z = p.z, vx = math.Rand(-40, 40), vy = math.Rand(-40, 40), vz = 60,
			yaw = e.yaw or 0, tourne = math.Rand(400, 700), pose = false }
		e.crash = c
		sound.Play(H.SonCrash, p, 70, 100, 0.7)
	end
	local t, dt = CurTime(), math.min(FrameTime(), 0.05)
	if t - c.t > 8 then return false end
	if not c.pose then
		c.vz = c.vz - 600 * dt
		local nx, ny, nz = c.x + c.vx * dt, c.y + c.vy * dt, c.z + c.vz * dt
		local tr = util.TraceLine({ start = Vector(c.x, c.y, c.z), endpos = Vector(nx, ny, nz - 3), mask = MASK_SOLID_BRUSHONLY })
		if tr.Hit then
			c.x, c.y, c.z = tr.HitPos.x, tr.HitPos.y, tr.HitPos.z + 2.5
			c.pose = true
			c.poseT = t
		else
			c.x, c.y, c.z = nx, ny, nz
			c.yaw = c.yaw + c.tourne * dt
		end
	end
	POS:SetUnpacked(c.x, c.y, c.z)
	if c.pose then
		ANG:SetUnpacked(10, c.yaw, 75)

		if t - c.poseT < 5 and (c.fumee or 0) < t then
			c.fumee = t + 0.12
			local em = ParticleEmitter(POS)
			if em then
				local pa = em:Add("particle/smokesprites_000" .. math.random(1, 9), POS + VectorRand() * 1.5)
				if pa then
					pa:SetVelocity(Vector(math.Rand(-6, 6), math.Rand(-6, 6), math.Rand(18, 30)))
					pa:SetDieTime(math.Rand(1.2, 2))
					pa:SetStartAlpha(110)
					pa:SetEndAlpha(0)
					pa:SetStartSize(2)
					pa:SetEndSize(math.Rand(9, 14))
					pa:SetColor(70, 70, 72)
					pa:SetRoll(math.Rand(0, 360))
				end
				em:Finish()
			end
		end
	else
		ANG:SetUnpacked(25, c.yaw, math.sin(t * 20) * 30)
	end
	return true
end



recherche = function(ply)
	if ply.isWanted then return ply:isWanted() == true end
	return ply.getDarkRPVar and ply:getDarkRPVar("wanted") == true or false
end
local DECAL = { cote = R.cote, avant = R.avant, haut = R.haut }

CL.helico = {
	distance = 1800,
	dessiner = function(ply, e)
		local M = modeles()
		if not M then return end
		if e.crash then e.crash = nil e.x = nil end
		local mdl = ply:GetModel()
		if e.osMdl ~= mdl then e.os = ply:LookupBone("ValveBiped.Bip01_Head1") or false e.osMdl = mdl end
		local b = e.os
		local o = b and ply:GetBonePosition(b) or ply:EyePos()


		local cap = ply:EyeAngles().y
		if cap == 0 and ply:IsBot() then cap = ply:GetAngles().y end
		local rech = recherche(ply)
		local v = voler(e, o, cap, DECAL, ply, rech and R.orbite or nil)
		touche(ply, e)
		dessinerHelico(M, e, rech)
		bourdon(ply, e, v)
	end,
	ragdoll = function(rag, ply, e)
		local M = modeles()
		if not M then return end
		if not ecraser(e, rag) then return end
		M.c:SetPos(POS) M.c:SetAngles(ANG) M.c:InvalidateBoneCache() M.c:SetupBones() M.c:DrawModel()
		if not e.crash.pose then
			e.rotor = ((e.rotor or 0) + FrameTime() * R.tours * 0.5) % 360
			local m = Matrix() m:SetAngles(ANG) m:SetTranslation(POS) m:Translate(R.mat) m:Rotate(Angle(0, e.rotor, 0))
			M.r:SetPos(m:GetTranslation()) M.r:SetAngles(m:GetAngles()) M.r:InvalidateBoneCache() M.r:SetupBones() M.r:DrawModel()
		end
	end,
}




hook.Add("PostDrawTranslucentRenderables", "KvnCosm_HelicoVue", function(profondeur, ciel)
	if profondeur or ciel then return end
	local moi = LocalPlayer()
	if not IsValid(moi) or moi:ShouldDrawLocalPlayer() or not moi:Alive() then return end

	if EyePos():DistToSqr(moi:EyePos()) > 100 then return end
	if not KvnCosm.Porte(moi, "helico") then return end
	local M = modeles()
	if not M then return end
	local e = KvnCosm.Etat(moi, "helico")
	e.crash = nil
	local rech = recherche(moi)
	local v = voler(e, EyePos(), EyeAngles().y, R.vue, moi, rech and R.orbiteVue or nil)
	touche(moi, e)
	dessinerHelico(M, e, rech)
	bourdon(moi, e, v)
end)

