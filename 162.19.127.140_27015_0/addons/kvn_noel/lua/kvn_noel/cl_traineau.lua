-- oink.industries
-- lua source: addons/kvn_noel/lua/kvn_noel/cl_traineau.lua


















local N = KVN_NOEL

hook.Remove("PostDraw2DSkyBox", "kvn_noel_traineau")
hook.Remove("RenderScene", "kvn_noel_traineau")
timer.Remove("kvn_noel_traineau_son")
if N.TraineauSon and IsValid(N.TraineauSon) then N.TraineauSon:Stop() end
N.TraineauSon = nil

local CV = CreateClientConVar("kvn_noel_traineau", "1", true, false, "Noël : le traîneau du Père Noël dans le ciel (0 = jamais)", 0, 1)

local T = {
	Periode = 420,
	Duree = 60,
	Longueur = 42000,
	Altitude = 5600,
	Centre = Vector(-2000, 0, 0),
	Ecart = 7000,


	Echelle = 2.3,
	Traine = 6.0,
	Points = 36,
	Eclats = 110,
	VolumeMax = 0.22,
	ProcheSon = 6000, LoinSon = 16000,
	Traineau = "models/kaven/noel/jeu/traineau.mdl",
	Renne = "models/kaven/noel/jeu/renne.mdl",
	Son = "sound/kaven/noel/jeu/grelots.wav",
}
N.Traineau = T
local S = 1 / 16



local RENNES = {
	{ 180, -36 }, { 180, 36 }, { 292, -36 }, { 292, 36 }, { 404, -36 }, { 404, 36 }, { 516, -36 }, { 516, 36 }, { 630, 0 },
}



local function alea(k, n)
	local x = math.sin(k * 12.9898 + n * 78.233) * 43758.5453
	return x - math.floor(x)
end

local force


local function passage(t)
	if force then
		if t - force <= T.Duree + T.Traine then return -1, (t - force) / T.Duree, force end
		force = nil
	end
	local k = math.floor(t / T.Periode)
	local debut = k * T.Periode + alea(k, 1) * (T.Periode - T.Duree - T.Traine - 10)
	if t >= debut and t <= debut + T.Duree + T.Traine then return k, (t - debut) / T.Duree, debut end
	return nil
end

local routes = {}
local function route(k)
	local r = routes[k]
	if r then return r end
	local a = alea(k, 2) * math.pi * 2
	local dir = Vector(math.cos(a), math.sin(a), 0)
	local cote = Vector(-dir.y, dir.x, 0)
	local centre = T.Centre + cote * ((alea(k, 3) - 0.5) * 2 * T.Ecart)
	r = { dir = dir, cote = cote, depart = centre - dir * (T.Longueur / 2), ondule = 0.6 + alea(k, 4) * 0.8,
		sens = alea(k, 5) < 0.5 and -1 or 1, haut = T.Altitude + alea(k, 6) * 900 }


	r.dx, r.dy = r.depart.x, r.depart.y
	r.ux, r.uy = dir.x, dir.y
	r.cx, r.cy = cote.x, cote.y
	routes = { [k] = r }
	return r
end

local sin, min, max, floor, sqrt, PI = math.sin, math.min, math.max, math.floor, math.sqrt, math.pi






local function ou(r, f)
	local w = r.sens * 1400 * sin(f * PI * 2 * r.ondule)
	local l = T.Longueur * f
	return r.dx + r.ux * l + r.cx * w, r.dy + r.uy * l + r.cy * w,
		r.haut + 260 * sin(f * PI * 3.0) + 900 * sin(f * PI)
end


local function pos(r, f)
	return Vector(ou(r, f))
end



local modeles = N.TraineauModeles or {}
N.TraineauModeles = modeles
local present
local function charger()
	if present == nil then present = file.Exists(T.Traineau, "GAME") and file.Exists(T.Renne, "GAME") end
	if not present then return false end
	if not IsValid(modeles.traineau) then
		modeles.traineau = ClientsideModel(T.Traineau, RENDERGROUP_OPAQUE)
		if IsValid(modeles.traineau) then
			modeles.traineau:SetNoDraw(true)
			modeles.traineau:SetModelScale(T.Echelle * S, 0)
		end
	end
	if not IsValid(modeles.renne) then
		modeles.renne = ClientsideModel(T.Renne, RENDERGROUP_OPAQUE)
		if IsValid(modeles.renne) then
			modeles.renne:SetNoDraw(true)
			modeles.renne:SetModelScale(T.Echelle * S, 0)
		end
	end
	return IsValid(modeles.traineau) and IsValid(modeles.renne)
end



local OEIL = Vector()
local LUEUR = Material("sprites/light_glow02_add")
local BANDE = Material("trails/plasma")
local VOILE = Material("trails/smoke")
local C_BANDE = Color(255, 196, 96)
local C_VOILE = Color(255, 192, 84)


local ETOILE = Material("kaven/noel/jeu/eclat")
if ETOILE:IsError() then ETOILE = LUEUR end
local C_ECLAT = Color(255, 196, 80)
local C_COEUR = Color(255, 250, 225)
local C_NEZ = Color(255, 40, 30)
local C_RENES = Color(40, 26, 16)



local LUMIERE = {
	[BOX_TOP] = { 0.95, 0.86, 0.70 }, [BOX_BOTTOM] = { 0.16, 0.20, 0.28 },
	[BOX_FRONT] = { 0.55, 0.50, 0.44 }, [BOX_BACK] = { 0.30, 0.34, 0.42 },
	[BOX_LEFT] = { 0.42, 0.40, 0.38 }, [BOX_RIGHT] = { 0.34, 0.38, 0.46 },
}



local etat = { image = -1, p = Vector(), dir = Vector() }
N.TraineauEtat = etat



local AX, AY, AZ = 1, 0, 0
local function dedans(qx, qy, qz)
	local vx, vy, vz = qx - OEIL.x, qy - OEIL.y, qz - OEIL.z
	return vx * AX + vy * AY + vz * AZ > sqrt(vx * vx + vy * vy + vz * vz) * 0.35
end

local function calculer()
	local fn = FrameNumber()
	if etat.image == fn then return etat.vu end
	etat.image = fn
	etat.vu = false
	if not (CV:GetBool() and N.CV:GetBool() and N.CarteOk()) then return false end
	local t = CurTime()
	local k, f = passage(t)
	if not k then return false end
	local r = route(k)
	etat.k, etat.f, etat.r, etat.t = k, f, r, t

	local px, py, pz = ou(r, min(f, 1))
	local x2, y2, z2 = ou(r, min(f, 1) + 0.002)
	etat.p:SetUnpacked(px, py, pz)
	etat.dir:SetUnpacked(x2 - px, y2 - py, z2 - pz)
	etat.dir:Normalize()

	AX, AY, AZ = EyeAngles():Forward():Unpack()
	local qx, qy, qz = ou(r, min(f, 1) - T.Traine / T.Duree)
	etat.vu = dedans(px, py, pz) or dedans(qx, qy, qz) or dedans((px + qx) * 0.5, (py + qy) * 0.5, (pz + qz) * 0.5)
	etat.volant = f <= 1
	return etat.vu
end

local ORIGINE = Vector(0, 0, 0)



local W, CENTRE, MAINS, ANG = Vector(), Vector(), Vector(), Angle()
local BX, BY, BZ = {}, {}, {}
local EX, EY, EZ, ES, EV, EC = {}, {}, {}, {}, {}, {}
local function dessiner(o)
	if not calculer() then return end
	o = o or ORIGINE
	etat.dessins = (etat.dessins or 0) + 1
	local r, f, t = etat.r, etat.f, etat.t

	local brume = render.GetFogMode()
	render.FogMode(MATERIAL_FOG_NONE)









	local ox, oy, oz = o:Unpack()
	local ex, ey, ez = OEIL:Unpack()
	local fv = min(f, 1)
	local dt = T.Traine / T.Duree
	local vie = (f > 1) and max(0, 1 - (f - 1) / dt) or 1
	local e = T.Echelle / 2

	local np = T.Points
	for i = 0, np - 1 do
		local a = i / (np - 1)
		local qx, qy, qz = ou(r, fv - 0.005 - a * dt)
		qz = qz - a * a * 380
		BX[i], BY[i], BZ[i] = ox + (qx - ex) * S, oy + (qy - ey) * S, oz + (qz - ez) * S
	end
	for passe = 1, 2 do
		render.SetMaterial(passe == 1 and VOILE or BANDE)
		render.StartBeam(np)
		for i = 0, np - 1 do
			local a = i / (np - 1)
			W:SetUnpacked(BX[i], BY[i], BZ[i])
			if passe == 1 then
				C_VOILE.a = 225 * (1 - a) ^ 1.1 * min(1, a * 12) * vie
				render.AddBeam(W, (140 + 980 * a) * e * S, a * 2, C_VOILE)
			else
				C_BANDE.a = 255 * (1 - a) ^ 2.2 * vie
				render.AddBeam(W, (70 + 220 * a) * e * S, a * 4, C_BANDE)
			end
		end
		render.EndBeam()
	end


	local pas = T.Traine / T.Eclats
	local base = floor(t / pas)
	local m = 0
	for j = 0, T.Eclats - 1 do
		local n = base - j
		local ne = n * pas
		local fe = (ne - (t - f * T.Duree)) / T.Duree
		local age = (t - ne) / T.Traine
		if fe >= 0 and fe <= 1 and age < 1 then
			local scint = max(0, sin(t * 6 + n * 1.7)) ^ 2
			local qx, qy, qz = ou(r, fe - 0.005)
			local k = 220 + 1000 * age
			qx = qx + (alea(n, 7) - 0.5) * k * e
			qy = qy + (alea(n, 8) - 0.5) * k * e
			qz = qz + (alea(n, 9) - 0.5) * k * e - age * age * 380
			m = m + 1
			EX[m], EY[m], EZ[m] = ox + (qx - ex) * S, oy + (qy - ey) * S, oz + (qz - ez) * S
			EV[m], EC[m] = (1 - age) ^ 0.9, scint
			ES[m] = (170 + 190 * alea(n, 10)) * (0.7 + 0.8 * scint) * e * S
		end
	end


	render.SetMaterial(ETOILE)
	for j = 1, m do
		local s = ES[j]
		C_ECLAT.a = 255 * EV[j] * (0.55 + 0.45 * EC[j])
		W:SetUnpacked(EX[j], EY[j], EZ[j])
		render.DrawSprite(W, s, s, C_ECLAT)
	end
	render.SetMaterial(LUEUR)
	for j = 1, m do
		local scint = EC[j]
		if scint > 0.35 then
			local s = ES[j] * 0.4
			C_COEUR.a = 255 * EV[j] * scint
			W:SetUnpacked(EX[j], EY[j], EZ[j])
			render.DrawSprite(W, s, s, C_COEUR)
		end
	end


	if etat.volant then
		local ang = etat.dir:Angle()
		local roulis = -r.sens * 9 * math.cos(fv * math.pi * 2 * r.ondule)
		ang:RotateAroundAxis(ang:Forward(), roulis)
		local px, py, pz = etat.p:Unpack()
		local cx, cy, cz = ox + (px - ex) * S, oy + (py - ey) * S, oz + (pz - ez) * S
		CENTRE:SetUnpacked(cx, cy, cz)
		if charger() then
			render.SuppressEngineLighting(true)
			render.ResetModelLighting(0.3, 0.32, 0.38)
			for dirb, c in pairs(LUMIERE) do render.SetModelLighting(dirb, c[1], c[2], c[3]) end
			local mt = modeles.traineau
			mt:SetPos(CENTRE)
			mt:SetAngles(ang)
			mt:SetupBones()
			mt:DrawModel()
			local mr = modeles.renne
			local avx, avy, avz = ang:Forward():Unpack()
			local drx, dry, drz = ang:Right():Unpack()
			local hax, hay, haz = ang:Up():Unpack()
			local ap, ay, ar = ang:Unpack()
			local em = T.Echelle * S
			local nr = #RENNES
			for i = 1, nr do
				local rp = RENNES[i]
				local ph = t * 5.2 + i * 0.85
				local x, y = rp[1] * em, rp[2] * em
				local z = (12 + 8 * sin(ph)) * em
				local rx, ry, rz = cx + avx * x - drx * y + hax * z, cy + avy * x - dry * y + hay * z,
					cz + avz * x - drz * y + haz * z
				W:SetUnpacked(rx, ry, rz)
				ANG:SetUnpacked(ap - 7 * math.cos(ph), ay, ar)
				mr:SetPos(W)
				mr:SetAngles(ANG)
				mr:SetupBones()
				mr:DrawModel()
				if i == nr then

					render.SetMaterial(LUEUR)
					W:SetUnpacked(rx + avx * 47 * em + hax * 18 * em, ry + avy * 47 * em + hay * 18 * em,
						rz + avz * 47 * em + haz * 18 * em)
					render.DrawSprite(W, 22 * em, 22 * em, C_NEZ)
				end
			end
			render.SuppressEngineLighting(false)

			render.SetColorMaterial()
			MAINS:SetUnpacked(cx + avx * 22 * em + hax * 10 * em, cy + avy * 22 * em + hay * 10 * em,
				cz + avz * 22 * em + haz * 10 * em)
			for i = 1, nr - 1 do
				local rp = RENNES[i]
				local x, y = (rp[1] - 22) * em, rp[2] * em
				W:SetUnpacked(cx + avx * x - drx * y + hax * 16 * em, cy + avy * x - dry * y + hay * 16 * em,
					cz + avz * x - drz * y + haz * 16 * em)
				render.DrawLine(MAINS, W, C_RENES, true)
			end
		else

			render.SetMaterial(LUEUR)
			render.DrawSprite(CENTRE, 220 * S, 220 * S, C_BANDE)
		end
	end

	render.FogMode(brume)
end

hook.Add("RenderScene", "kvn_noel_traineau", function(origine) OEIL:Set(origine) end)
N.TraineauDessiner = dessiner
hook.Add("PostDraw2DSkyBox", "kvn_noel_traineau", function()
	etat.ciel = (etat.ciel or 0) + 1
	if not calculer() then return end
	cam.Start3D(ORIGINE, EyeAngles())
	dessiner(ORIGINE)
	cam.End3D()
end)





local essaiSon = 0
local function son()
	local canal = N.TraineauSon
	local lp = LocalPlayer()
	local actif = CV:GetBool() and N.CV:GetBool() and N.CarteOk() and IsValid(lp) and lp:GetPos().z > -2000
	local t = CurTime()
	local k, f = nil, nil
	if actif then k, f = passage(t) end
	if not k or f > 1 then
		if canal and IsValid(canal) then canal:Stop() end
		N.TraineauSon = nil
		return
	end
	local r = route(k)
	local p = pos(r, f)
	local v = p - OEIL
	local d = v:Length()
	local vol = T.VolumeMax * math.Clamp((T.LoinSon - d) / (T.LoinSon - T.ProcheSon), 0, 1)
	vol = vol * math.Clamp(f / 0.08, 0, 1) * math.Clamp((1 - f) / 0.08, 0, 1)
	if not (canal and IsValid(canal)) then
		if RealTime() < essaiSon then return end
		essaiSon = RealTime() + 5
		if not file.Exists(T.Son, "GAME") then return end
		N.TraineauSon = false
		sound.PlayFile(T.Son, "3d noplay", function(c)
			if not IsValid(c) then N.TraineauSon = nil return end
			if N.TraineauSon ~= false then c:Stop() return end
			c:EnableLooping(true)
			c:SetVolume(0)
			c:Set3DFadeDistance(200, 1000000)
			c:Play()
			N.TraineauSon = c
		end)
		return
	end
	canal:SetPos(OEIL + v:GetNormalized() * 300)
	canal:SetVolume(vol)
end
timer.Create("kvn_noel_traineau_son", 0.1, 0, son)

concommand.Add("kvn_noel_traineau_voir", function()
	force = CurTime()
	MsgN("[KAVEN] Noël : le traîneau passe maintenant (chez toi seulement)")
end)


function N.TraineauOu(f)
	local k, fc = passage(CurTime())
	if not k then return nil end
	return pos(route(k), f or math.min(fc, 1))
end

