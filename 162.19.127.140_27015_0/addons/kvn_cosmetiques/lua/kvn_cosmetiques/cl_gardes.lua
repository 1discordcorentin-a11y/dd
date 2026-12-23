-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_gardes.lua


















local G = KvnCosm.Gardes
local CL = KvnCosm.Client

local R = {
	cote = 20,
	recul = 6,
	rappel = 3.2,
	accel = 1100,
	vmin = 330,
	teleporte = 260,
	marche = 30,
	tourneArret = 55,
	bord = 9,
	libre = 22,
	cote3q = 50,
	cadenceMax = 6.5,
}
local SANS_ARME = { kvn_mains = true, keys = true, weapon_fists = true, surrender = true }

local function arme(ply)
	local w = ply:GetActiveWeapon()
	if not IsValid(w) or SANS_ARME[w:GetClass()] then return false end
	local h = w.GetHoldType and w:GetHoldType() or ""
	return h ~= "normal" and h ~= "fist" and h ~= "passive" and h ~= ""
end




local SEQ = {
	[false] = { debout = { "idle_all_01", "walk_all", "run_all_01" }, accroupi = { "cidle_all", "cwalk_all", "cwalk_all" } },
	[true] = { debout = { "idle_pistol", "walk_pistol", "run_pistol" }, accroupi = { "cidle_pistol", "cwalk_pistol", "cwalk_pistol" } },
}

if G.CS then for _, m in pairs(G.CS) do if IsValid(m) then m:Remove() end end end
G.CS = nil
local function modeles()
	local M = G.CS
	if M and IsValid(M[1]) and IsValid(M[2]) and IsValid(M.a1) and IsValid(M.a2) then return M end
	if G.absent and RealTime() < G.absent then return nil end
	for _, m in ipairs(G.Modeles) do if not file.Exists(m, "GAME") then G.absent = RealTime() + 30 return nil end end
	M = {}
	for k = 1, 2 do
		local e = ClientsideModel(G.Modeles[k], RENDERGROUP_OPAQUE)
		if not IsValid(e) then return nil end
		e:SetNoDraw(true)
		e:SetModelScale(G.Echelle, 0)
		local a = ClientsideModel(G.Arme, RENDERGROUP_OPAQUE)
		a:SetNoDraw(true)
		a:SetParent(e)
		a:AddEffects(EF_BONEMERGE)
		a:SetModelScale(G.Echelle, 0)
		M[k], M["a" .. k] = e, a

		e:SetPoseParameter("move_x", 1)
		e:SetPoseParameter("move_y", 0)
		local s = {}
		for _, t in pairs(SEQ) do
			for _, l in pairs(t) do
				for _, n in ipairs(l) do
					local q = e:LookupSequence(n)
					if q >= 0 then s[n] = { q, e:GetSequenceGroundSpeed(q), math.max(e:SequenceDuration(q), 0.05) } end
				end
			end
		end
		M["s" .. k] = s
	end
	G.CS = M
	return M
end



local TR = { mask = MASK_SOLID_BRUSHONLY }
local TRR = {}
TR.output = TRR
local HAUT = Vector(0, 0, 30)
local BAS = Vector(0, 0, 80)
local MI = Vector(0, 0, 18)

local function sol(p, defaut)
	TR.start = p + HAUT
	TR.endpos = p - BAS
	util.TraceLine(TR)
	return TRR.Hit and not TRR.StartSolid and TRR.HitPos.z or defaut
end



local function horsDuMur(base, place)
	TR.start = base + MI
	TR.endpos = place + MI
	util.TraceLine(TR)
	if not TRR.Hit or TRR.StartSolid then return place, true end
	local d = place - base
	d.z = 0
	local l = d:Length()
	if l < 1 then return place, true end
	local r = math.max(0, l * TRR.Fraction - R.bord)
	return base + d * (r / l), r >= R.libre
end



local function dessinerGarde(M, k, g, ply, dt, now, arme_, accroupi)
	local md, a, s = M[k], M["a" .. k], M["s" .. k]
	local v = g.vit:Length2D()
	local l = SEQ[arme_ and true or false][accroupi and "accroupi" or "debout"]
	local ech = G.Echelle

	local marche = s[l[2]] and s[l[2]][2] * ech or 19
	local allure = g.allure or 1
	if v < 1.5 then allure = 1
	elseif allure == 3 then if v < marche * 1.25 then allure = 2 end
	elseif v > marche * 1.55 then allure = 3
	else allure = 2 end
	g.allure = allure
	local sq = s[l[allure]] or s[l[1]] or s.idle_all_01
	if not sq then return end
	if g.seq ~= sq[1] then g.seq = sq[1] md:ResetSequence(sq[1]) end
	md:SetSequence(sq[1])

	local rate = 1
	if allure > 1 and sq[2] > 0 then rate = math.Clamp(v / (sq[2] * ech), 0.25, R.cadenceMax) end
	g.cycle = ((g.cycle or 0) + dt / sq[3] * rate) % 1
	md:SetCycle(g.cycle)
	md:SetPoseParameter("move_x", allure > 1 and 1 or 0)
	md:SetPoseParameter("move_y", 0)

	g.tete = math.Approach(g.tete or 0, allure == 1 and (25 * math.sin(now * 0.7 + k * 2) + (g.cote < 0 and 15 or -15)) or 0, dt * 90)
	md:SetPoseParameter("head_yaw", g.tete)
	md:SetPoseParameter("aim_yaw", 0)
	md:SetPos(g.pos)
	md:SetAngles(Angle(0, g.yaw, 0))
	md:InvalidateBoneCache()
	md:SetupBones()
	md:DrawModel()
	if arme_ then
		a:SetPos(g.pos) a:SetAngles(Angle(0, g.yaw, 0))
		a:SetupBones()
		a:DrawModel()
	end
end

local function simuler(ply, e, now)
	local dt = math.Clamp(now - (e.t or now), 0, 0.2)
	e.t = now
	e.dt = dt
	local base = ply:GetPos()



	if e.avant and dt > 0 and base:DistToSqr(e.avant) < 300 * 300 then
		local brute = (base - e.avant) / dt
		brute.z = 0
		e.vel = e.vel + (brute - e.vel) * math.min(1, dt * 12)
	elseif not e.vel or dt > 0 then
		e.vel = Vector()
	end
	e.avant = Vector(base)
	local vel = Vector(e.vel)
	local vp = vel:Length()

	local corps = (ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer()) and ply:EyeAngles().y or (ply:GetRenderAngles() or ply:GetAngles()).y

	if not e.cap then e.cap = corps end
	if vp > R.marche then


		local c = vel:Angle().y
		if math.abs(math.AngleDifference(c, corps)) > R.cote3q then c = corps end
		if math.abs(math.AngleDifference(c, e.cap)) > 120 then e.cap = c
		else e.cap = math.ApproachAngle(e.cap, c, dt * (90 + 6 * math.abs(math.AngleDifference(c, e.cap)))) end
	else

		local c = corps
		if math.abs(math.AngleDifference(c, e.cap)) > 90 then c = c + 180 end
		if math.abs(math.AngleDifference(c, e.cap)) > R.tourneArret then e.tourne = true end
		if e.tourne then
			e.cap = math.ApproachAngle(e.cap, c, dt * 120)
			if math.abs(math.AngleDifference(c, e.cap)) < 3 then e.tourne = nil end
		end
	end
	local a = Angle(0, e.cap, 0)
	local f, d = a:Forward(), a:Right()
	local p1, ok1 = horsDuMur(base, base - d * R.cote - f * R.recul)
	local p2, ok2 = horsDuMur(base, base + d * R.cote - f * R.recul)


	if not ok1 or not ok2 then
		local derriere = horsDuMur(base, base - f * 26)
		if not ok1 and not ok2 then p1, p2 = derriere, horsDuMur(base, base - f * 46)
		elseif not ok1 then p1 = derriere
		else p2 = derriere end
	end
	local places = { p1, p2 }
	e.arme = arme(ply)
	e.accroupi = ply:Crouching()
	e.g = e.g or {}
	for k = 1, 2 do
		local g = e.g[k]
		if not g or not g.place or g.pos:DistToSqr(base) > R.teleporte * R.teleporte then
			g = { pos = Vector(places[k]), vit = Vector(), yaw = corps, place = k }
			e.g[k] = g
		end
	end

	local g1, g2 = e.g[1], e.g[2]
	local garde = g1.pos:DistToSqr(places[g1.place]) + g2.pos:DistToSqr(places[g2.place])
	local echange = g1.pos:DistToSqr(places[3 - g1.place]) + g2.pos:DistToSqr(places[3 - g2.place])
	if echange < garde * 0.5 and garde > 400 then g1.place, g2.place = g2.place, g1.place end
	local lim = math.max(R.vmin, vp + 60)
	for k = 1, 2 do
		local g = e.g[k]
		local cible = places[g.place]
		g.cote = g.place == 1 and -1 or 1

		local dx = cible - g.pos
		dx.z = 0
		local voulu = vel + dx * R.rappel
		if voulu:Length() > lim then voulu:Normalize() voulu:Mul(lim) end
		if vp < 5 and dx:Length() < 1.5 then voulu:Mul(0) end

		local dv = voulu - g.vit
		local m = dv:Length()
		local mx = R.accel * dt
		if m > mx then dv:Mul(mx / m) end
		g.vit = g.vit + dv
		g.pos = g.pos + g.vit * dt
		g.pos.z = sol(g.pos, base.z)

		local v = g.vit:Length2D()
		local cy = v > 10 and g.vit:Angle().y or corps
		g.yaw = math.ApproachAngle(g.yaw, cy, dt * (v > 10 and 720 or 240))
	end
end

local function dessinerGardes(ply, e)
	local M = modeles()
	if not M then return end
	local now = RealTime()

	local dt = 0
	if e.t ~= now then simuler(ply, e, now) dt = e.dt end
	for k = 1, 2 do dessinerGarde(M, k, e.g[k], ply, dt, now, e.arme, e.accroupi) end
end


CL.gardes = { distance = 1000, apercu = function(ent, e) dessinerGardes(ent, e) end }







local porteurs = {}
local branche = false
local D2 = CL.gardes.distance ^ 2

local function dessinerTout(profondeur, ciel)
	if profondeur or ciel then return end
	for ply in pairs(porteurs) do
		if IsValid(ply) and ply:Alive() then dessinerGardes(ply, KvnCosm.Etat(ply, "gardes")) end
	end
end

hook.Remove("PostDrawTranslucentRenderables", "KvnCosm_Gardes")
timer.Create("KvnCosm_Gardes", 0.2, 0, function()
	local moi = LocalPlayer()
	if not IsValid(moi) then return end
	local oeil, ici = EyePos(), moi:GetPos()
	for p in pairs(porteurs) do porteurs[p] = nil end
	local n = 0
	for _, ply in player.Iterator() do
		if KvnCosm.Porte(ply, "gardes") and not ply:IsDormant() and ply:Alive()
			and ply:GetObserverMode() == OBS_MODE_NONE and KvnCosm.Visible(ply) then
			local p = ply:GetPos()
			if p:DistToSqr(oeil) < D2 or p:DistToSqr(ici) < D2 then porteurs[ply] = true n = n + 1 end
		end
	end

	for m in pairs(KvnCosm.Mannequins or {}) do
		if IsValid(m) and KvnCosm.Porte(m, "gardes") and not m:IsDormant() and m:Alive() and KvnCosm.Visible(m) then
			local p = m:GetPos()
			if p:DistToSqr(oeil) < D2 or p:DistToSqr(ici) < D2 then porteurs[m] = true n = n + 1 end
		end
	end
	if n > 0 and not branche then
		hook.Add("PostDrawTranslucentRenderables", "KvnCosm_Gardes", dessinerTout)
		branche = true
	elseif n == 0 and branche then
		hook.Remove("PostDrawTranslucentRenderables", "KvnCosm_Gardes")
		branche = false
	end
end)

