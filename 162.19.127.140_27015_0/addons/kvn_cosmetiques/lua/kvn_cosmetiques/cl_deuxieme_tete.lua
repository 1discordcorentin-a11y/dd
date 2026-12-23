-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_deuxieme_tete.lua












local CL = KvnCosm.Client
local Pe = KvnCosm.Peau

local R = {
	z = 6.4, y = 1.2,
	cou = 1.2,
	basCou = 4,
	taille = 0.92,
	vue = 600,
	tourne = 75,
}



local places = {}
local function mesurer(mdl, corps, b4, tete, cou)
	local T, n = Pe.Lire(mdl, corps, b4, tete, cou, false)
	if not T or n == 0 then return nil end
	local G = Pe.Grille(T, n)
	local best = -math.huge
	for _, dz in ipairs({ -0.8, 0, 0.8 }) do
		for _, dy in ipairs({ -0.8, 0, 0.8 }) do
			local d = Pe.Impact(30, R.y + dy, R.z + dz, -1, 0, 0, T, G, 40)
			if d and d < 39 then best = math.max(best, 30 - d) end
			Pe.Pause()
		end
	end
	if best == -math.huge then return nil end
	return { best, R.y, R.z }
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
		Pe.Executer(function() return mesurer(mdl, corps, b4, tete, cou) end, function(res)
			places[cle] = res or { 5, R.y, R.z }
		end, "tete " .. cle)
	end
	return { 5, R.y, R.z }
end



local copies = setmetatable({}, { __mode = "k" })
local RIEN, UN = Vector(0, 0, 0), Vector(1, 1, 1)

local function preparer(c, ply)
	local mdl = ply:GetModel()
	if c.kvnMdl ~= mdl then
		c:SetModel(mdl)
		c.kvnMdl = mdl
		c.kvnTete = c:LookupBone("ValveBiped.Bip01_Head1")
		c.kvnBlink = c:GetFlexIDByName("blink")
		c.kvnJaw = c:GetFlexIDByName("jaw_drop")

		local garde = {}
		if c.kvnTete then
			garde[c.kvnTete] = true
			for b = 0, c:GetBoneCount() - 1 do
				local p = c:GetBoneParent(b)
				if p >= 0 and garde[p] then garde[b] = true end
			end
		end
		c.kvnAutres = {}


		c:SetLOD(0)
		for b = 0, c:GetBoneCount() - 1 do
			c:ManipulateBoneScale(b, garde[b] and UN or RIEN)
			if not garde[b] and c:BoneHasFlag(b, BONE_USED_BY_ANYTHING) then c.kvnAutres[#c.kvnAutres + 1] = b end
		end




		if not c.kvnRappel then
			c.kvnRappel = c:AddCallback("BuildBonePositions", function(e)
				local h = e.kvnTete and e:GetBoneMatrix(e.kvnTete)
				if not h or not e.kvnAutres then return end
				local haut = h:GetForward()
				haut:Normalize()
				local m = Matrix(h)
				m:SetTranslation(h:GetTranslation() - haut * (R.basCou * e:GetModelScale()))
				m:Scale(Vector(0.01, 0.01, 0.01))


				local ecrire = e.SetBoneMatrix
				for _, o in ipairs(e.kvnAutres) do pcall(ecrire, e, o, m) end
			end)
		end
		local q = c:LookupSequence("idle_all_01")
		if q and q >= 0 then c:ResetSequence(q) c:SetCycle(0) end
	end
	c:SetSkin(ply:GetSkin())
	for _, g in ipairs(ply:GetBodyGroups() or {}) do
		local v = ply:GetBodygroup(g.id)
		if c:GetBodygroup(g.id) ~= v then c:SetBodygroup(g.id, v) end
	end
	c.GetPlayerColor = function() return IsValid(ply) and ply.GetPlayerColor and ply:GetPlayerColor() or Vector(1, 1, 1) end
end

local function copie(ply)
	local c = copies[ply]
	if IsValid(c) then return c end
	c = ClientsideModel(ply:GetModel(), RENDERGROUP_OPAQUE)
	if not IsValid(c) then return nil end
	c:SetNoDraw(true)
	copies[ply] = c
	return c
end

timer.Create("KvnCosm_TeteMenage", 5, 0, function()
	for ply, c in pairs(copies) do
		if not IsValid(ply) or RealTime() - (c.kvnVu or 0) > 5 then
			if IsValid(c) then c:Remove() end
			copies[ply] = nil
		end
	end
end)



local function cible(ply, o)


	local moi = LocalPlayer()
	if IsValid(moi) and moi ~= ply and moi:Alive() and moi:EyePos():DistToSqr(o) < R.vue * R.vue then return moi end
	local best, bd = nil, R.vue * R.vue
	for _, p in player.Iterator() do
		if p ~= ply and p:Alive() and not p:IsDormant() then
			local d = p:EyePos():DistToSqr(o)
			if d < bd then best, bd = p, d end
		end
	end
	return best
end



local function dessinerTete(ent, e, porteur)
	if not IsValid(porteur) then return end
	local b4 = e.b4
	if not b4 or e.mdl ~= ent:GetModel() then
		b4 = ent:LookupBone("ValveBiped.Bip01_Spine4")
		e.b4, e.mdl = b4, ent:GetModel()
	end
	if not b4 then return end
	local m = ent:GetBoneMatrix(b4)
	if not m then return end
	local c = copie(porteur)
	if not c then return end
	preparer(c, porteur)
	if not c.kvnTete then return end
	local p = place(ent, b4)
	local s = m:GetForward():Length()
	local now = RealTime()
	local Fs, Ls, Us = -m:GetRight(), m:GetUp(), m:GetForward()
	if s > 0 then Fs:Div(s) Ls:Div(s) Us:Div(s) end
	local epaule = m:GetTranslation() + Us * (p[1] * s) + Fs * (p[2] * s) + Ls * (p[3] * s)
	local vise = epaule + Us * (R.cou * s)

	if now > (e.cherche or 0) then
		e.cherche = now + 0.2
		e.cible = cible(porteur, epaule)
	end
	local devant = Fs:Angle().y
	local voulu = devant + 30 * math.sin(now * 0.4) + 10 * math.sin(now * 1.3)
	local cp = IsValid(e.cible) and e.cible:EyePos() or nil
	if cp then voulu = (cp - vise):Angle().y end



	local ecart = math.AngleDifference(voulu, devant)
	if not cp then ecart = math.Clamp(ecart, -R.tourne, R.tourne) end
	e.yaw = math.ApproachAngle(e.yaw or devant, devant + ecart, FrameTime() * 330)

	local ech = s * R.taille
	if c.kvnEch ~= ech then c:SetModelScale(ech, 0) c.kvnEch = ech end
	local a = Angle(0, e.yaw, 0)
	c:SetAngles(a)
	c:SetPos(vise)
	c:SetupBones()
	local hm = c:GetBoneMatrix(c.kvnTete)
	if not hm then return end
	c:SetPos(vise + (vise - hm:GetTranslation()))
	c:SetupBones()

	c:SetEyeTarget(cp or (vise + a:Forward() * 200))
	if c.kvnBlink then
		if now > (e.cligne or 0) then e.cligne = now + math.Rand(2, 5) e.ferme = now end
		local t = now - (e.ferme or -10)
		c:SetFlexWeight(c.kvnBlink, t < 0.14 and math.sin(t / 0.14 * math.pi) or 0)
	end
	if c.kvnJaw then
		local parle = porteur:IsPlayer() and porteur:IsSpeaking()
		local v = parle and math.Clamp(porteur:VoiceVolume() * 2.5, 0, 0.8) * (0.6 + 0.4 * math.abs(math.sin(now * 14))) or 0
		e.bouche = (e.bouche or 0) + (v - (e.bouche or 0)) * math.min(1, FrameTime() * 18)
		c:SetFlexWeight(c.kvnJaw, e.bouche)
	end
	c:DrawModel()
	c.kvnVu = now
end

CL.deuxieme_tete = {
	distance = 1200,
	dessiner = function(ply, e) dessinerTete(ply, e, ply) end,
	ragdoll = function(rag, ply, e) dessinerTete(rag, e, ply) end,
}

