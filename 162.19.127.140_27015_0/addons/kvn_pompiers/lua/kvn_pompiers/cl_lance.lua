-- oink.industries
-- lua source: addons/kvn_pompiers/lua/kvn_pompiers/cl_lance.lua













local C = KvnPompiers.Config
local L = C.Lance
local OP = KvnPompiers.OP














local matTuyau, matJet, matBrume
local rtT, rtJ
local aRefaire, prochainRefait = false, 0
local function fabriquer()
	if matTuyau and not aRefaire then return end
	aRefaire = false
	rtT = rtT or GetRenderTargetEx("kvn_pompiers_tuyau", 64, 256, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 256, 0, IMAGE_FORMAT_RGBA8888)
	render.PushRenderTarget(rtT)
	render.Clear(0, 0, 0, 0)
	cam.Start2D()
	for x = 0, 63 do

		local u = (x + 0.5) / 64
		local n = math.sin(u * math.pi)
		local v = 0.42 + 0.58 * n ^ 0.7 + (u < 0.5 and 0.10 * n or 0)
		local c = math.Clamp(v * 236, 0, 255)
		surface.SetDrawColor(c, c * 0.985, c * 0.95, 255)
		surface.DrawRect(x, 0, 1, 256)
	end

	for y = 0, 255, 4 do
		surface.SetDrawColor(0, 0, 0, 22)
		surface.DrawRect(0, y, 64, 1)
	end
	cam.End2D()
	render.PopRenderTarget()
	matTuyau = matTuyau or CreateMaterial("kvn_pompiers_tuyau_m", "UnlitGeneric", { ["$basetexture"] = rtT:GetName(), ["$vertexcolor"] = "1", ["$nocull"] = "1" })

	rtJ = rtJ or GetRenderTargetEx("kvn_pompiers_jet", 128, 256, RT_SIZE_LITERAL, MATERIAL_RT_DEPTH_NONE, 4 + 256, 0, IMAGE_FORMAT_RGBA8888)
	render.PushRenderTarget(rtJ)
	render.Clear(0, 0, 0, 0)
	cam.Start2D()
	for x = 0, 127 do
		local u = math.abs((x + 0.5) / 128 - 0.5) * 2
		local a = (1 - u) ^ 1.6
		surface.SetDrawColor(230, 244, 255, a * 235)
		surface.DrawRect(x, 0, 1, 256)
	end

	math.randomseed(7)
	for _ = 1, 26 do
		local x = math.random(20, 107)
		local y = math.random(0, 255)
		local h = math.random(30, 110)
		surface.SetDrawColor(255, 255, 255, math.random(30, 90))
		surface.DrawRect(x, y, 1, h)
		surface.DrawRect(x, y - 256, 1, h)
	end
	math.randomseed(os.time())
	cam.End2D()
	render.PopRenderTarget()
	matJet = matJet or CreateMaterial("kvn_pompiers_jet_m", "UnlitGeneric", { ["$basetexture"] = rtJ:GetName(), ["$translucent"] = "1",
		["$vertexcolor"] = "1", ["$vertexalpha"] = "1", ["$nocull"] = "1" })
	matBrume = matBrume or Material("particle/particle_smokegrenade")
end
hook.Add("OnScreenSizeChanged", "KvnPompiers_Lance", function() aRefaire = true end)



local function viseArriere(ply, veh)
	if not IsValid(veh) or not KvnPompiers.Engin(veh) then return false end
	local sortie = KvnPompiers.Sortie(veh)
	if not sortie then return false end
	local tr = ply:GetEyeTrace()
	return tr.Entity == veh and tr.HitPos:DistToSqr(sortie) <= 75 * 75
		and ply:GetShootPos():DistToSqr(sortie) <= (L.usageArriere + 40) ^ 2
end
KvnPompiers.ViseArriere = viseArriere

local function borneVisee(ply)
	local tr = ply:GetEyeTrace()
	if not tr.HitWorld and IsValid(tr.Entity) then return nil end

	local h = tr.HitPos
	for n, b in ipairs(KvnPompiers.Bornes()) do
		local dx, dy, dz = h.x - b.x, h.y - b.y, h.z - b.z - 20
		if dx * dx + dy * dy + dz * dz <= 34 * 34 and ply:GetShootPos():DistToSqr(b) <= (C.Borne.usage + 40) ^ 2 then
			return n, b
		end
	end
	return nil
end





local function brancherSVMod()
	local t = hook.GetTable().PlayerBindPress
	local origine = t and t.SV_EnterExitVehicle
	if not origine or origine == KvnPompiers.SVModE then return end
	KvnPompiers.SVModE = function(ply, bind, presse, ...)
		if presse and bind == "+use" and not ply:InVehicle() and KvnPompiers.EnService() then
			local veh = ply:GetEyeTrace().Entity
			if IsValid(veh) and veh:IsVehicle() and viseArriere(ply, veh) then return end
		end
		return origine(ply, bind, presse, ...)
	end
	hook.Add("PlayerBindPress", "SV_EnterExitVehicle", KvnPompiers.SVModE)
end
hook.Add("InitPostEntity", "KvnPompiers_SVMod", function() timer.Simple(2, brancherSVMod) end)
brancherSVMod()


hook.Add("PlayerBindPress", "KvnPompiers_E", function(ply, bind, presse)
	if not presse or bind ~= "+use" or not KvnPompiers.EnService() or ply:InVehicle() or not ply:Alive() then return end
	brancherSVMod()
	local tr = ply:GetEyeTrace()
	local veh = tr.Entity
	if IsValid(veh) and veh:IsVehicle() and viseArriere(ply, veh) then
		KvnPompiers.Envoyer(OP.LANCE, { e = veh:EntIndex() })
		return true
	end
	local b = borneVisee(ply)
	if b then
		KvnPompiers.Envoyer(OP.BORNE, { b = b })
		return true
	end
end)


function KvnPompiers.ActionE()
	local ply = LocalPlayer()
	if not IsValid(ply) or not KvnPompiers.EnService() or ply:InVehicle() then return nil end
	local veh = ply:GetEyeTrace().Entity
	if IsValid(veh) and veh:IsVehicle() and viseArriere(ply, veh) then
		return ply:GetNW2Entity("kvnp_camion") == veh and "Ranger la lance" or "Prendre la lance", veh
	end
	local b = borneVisee(ply)
	if b then return "Brancher la borne", nil end
	return nil
end




local tenants, branches = {}, {}
local function relire()
	for k in pairs(tenants) do tenants[k] = nil end
	for _, p in ipairs(player.GetAll()) do
		local c = p:GetNW2Entity("kvnp_camion")
		if IsValid(c) then tenants[p] = c end
	end
	for k in pairs(branches) do branches[k] = nil end
	for e in pairs(KvnPompiers.CamionsVus or {}) do
		if IsValid(e) then
			local b = e:GetNW2Vector("kvnp_borne", vector_origin)
			if b ~= vector_origin then branches[e] = b end
		else
			KvnPompiers.CamionsVus[e] = nil
		end
	end
end
timer.Create("kvn_pompiers_tenants", 0.25, 0, relire)


KvnPompiers.CamionsVus = KvnPompiers.CamionsVus or {}
hook.Add("OnEntityCreated", "KvnPompiers_Camions", function(e)
	if not e:IsVehicle() then return end
	timer.Simple(0.3, function()
		if IsValid(e) and KvnPompiers.Engin(e) then KvnPompiers.CamionsVus[e] = true end
	end)
end)


hook.Add("EntityRemoved", "KvnPompiers_Camions", function(e, complete)
	if complete then return end
	KvnPompiers.CamionsVus[e] = nil
end)


local sols = {}
local nSols = 0
local traceSol = { mask = MASK_SOLID_BRUSHONLY }

local function cleCase(x, y, z) return (x + 50000) * 1e10 + (y + 50000) * 1e5 + (z + 50000) end
local function sol(x, y, z)
	local cle = cleCase(math.floor(x / 8), math.floor(y / 8), math.floor(z / 32))
	local s = sols[cle]
	if s then return s end
	traceSol.start = Vector(x, y, z + 24)
	traceSol.endpos = Vector(x, y, z - 140)
	local tr = util.TraceLine(traceSol)
	s = tr.Hit and (tr.HitPos.z + 1.6) or z
	if nSols > 4000 then sols, nSols = {}, 0 end
	sols[cle], nSols = s, nSols + 1
	return s
end



local lumieres, nLum = {}, 0
local function lumiere(p)
	local cle = cleCase(math.floor(p.x / 16), math.floor(p.y / 16), math.floor(p.z / 16))
	local l = lumieres[cle]
	if l then return l end
	local c = render.GetLightColor(p)
	l = math.Clamp((c.x + c.y + c.z) / 3 * 1.6 + 0.10, 0.12, 1)
	if nLum > 4000 then lumieres, nLum = {}, 0 end
	lumieres[cle], nLum = l, nLum + 1
	return l
end
local teinte = Color(250, 246, 236, 255)
local function teinteTuyau(l)
	teinte.r, teinte.g, teinte.b = 250 * l, 246 * l, 236 * l
	return teinte
end

local chemin = {}
local function pointChemin(k, x, y, z)
	local v = chemin[k]
	if not v then v = Vector() chemin[k] = v end
	v:SetUnpacked(x, y, z)
end


local function main(ply)
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
		local p = ply:GetPos()
		local a = ply:EyeAngles()
		a.p = 0
		return p + a:Forward() * 14 + a:Right() * 8 + Vector(0, 0, 30)
	end
	local os = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	if os then
		local m = ply:GetBoneMatrix(os)
		if m then return m:GetTranslation() end
	end
	return ply:GetPos() + Vector(0, 0, 36)
end

local LARGEUR = 3.2
local function dessinerTuyau(ply, camion)
	local sortie = KvnPompiers.Sortie(camion)
	if not sortie then return end
	local n = 0

	n = n + 1 pointChemin(n, sortie.x, sortie.y, sortie.z)
	local zs = sol(sortie.x, sortie.y, sortie.z)
	n = n + 1 pointChemin(n, sortie.x, sortie.y, (sortie.z + zs) * 0.5 - 4)
	local px, py, pz = sortie.x, sortie.y, zs
	local function poser(x, y, z)

		local dx, dy = x - px, y - py
		local d = math.sqrt(dx * dx + dy * dy)
		local k = math.max(1, math.ceil(d / 48))
		for j = 1, k do
			local t = j / k
			local qx, qy = px + dx * t, py + dy * t
			n = n + 1
			pointChemin(n, qx, qy, sol(qx, qy, pz + (z - pz) * t))
		end
		px, py, pz = x, y, z
	end
	for _, c in ipairs(KvnPompiers.Coins(ply)) do poser(c.x, c.y, c.z - 18) end
	local pieds = ply:GetPos()
	poser(pieds.x, pieds.y, pieds.z)
	local m = main(ply)
	n = n + 1 pointChemin(n, (pieds.x + m.x) * 0.5, (pieds.y + m.y) * 0.5, pieds.z + (m.z - pieds.z) * 0.35)
	n = n + 1 pointChemin(n, m.x, m.y, m.z)
	render.SetMaterial(matTuyau)
	render.StartBeam(n)
	local v = 0
	for k = 1, n do
		local p = chemin[k]
		if k > 1 then v = v + p:Distance(chemin[k - 1]) / 64 end
		render.AddBeam(p, LARGEUR, v, teinteTuyau(lumiere(p)))
	end
	render.EndBeam()
end

local function dessinerAlimentation(camion, b)
	local d = KvnPompiers.Engin(camion)
	local entree = camion:LocalToWorld(d and d.entree or camion:OBBCenter())
	local a = b + Vector(0, 0, 22)
	local zs = sol(a.x, a.y, a.z)
	render.SetMaterial(matTuyau)
	render.StartBeam(6)
	local pts = { a, Vector(a.x, a.y, zs + 2), LerpVector(0.33, Vector(a.x, a.y, zs), Vector(entree.x, entree.y, zs)),
		LerpVector(0.66, Vector(a.x, a.y, zs), Vector(entree.x, entree.y, zs)), Vector(entree.x, entree.y, zs + 2), entree }
	local v = 0
	for k, p in ipairs(pts) do
		if k > 1 then
			v = v + p:Distance(pts[k - 1]) / 64
			if k > 2 and k < 5 then p.z = sol(p.x, p.y, p.z + 20) end
		end
		render.AddBeam(p, LARGEUR, v, teinteTuyau(lumiere(p)))
	end
	render.EndBeam()
end

hook.Add("PostDrawOpaqueRenderables", "KvnPompiers_Tuyaux", function(profondeur, ciel, ciel3d)
	if profondeur or ciel or ciel3d or (next(tenants) == nil and next(branches) == nil) then return end
	local t = RealTime()
	if t >= prochainRefait then
		prochainRefait = t + 30
		if matTuyau then aRefaire = true end
	end
	fabriquer()
	local oeil = EyePos()
	for ply, camion in pairs(tenants) do
		if IsValid(ply) and IsValid(camion) and ply:Alive() and oeil:DistToSqr(ply:GetPos()) < 4000 * 4000 then
			local ok, err = pcall(dessinerTuyau, ply, camion)
			if not ok then ErrorNoHalt("[Kaven Pompiers] tuyau : " .. tostring(err) .. "\n") break end
		end
	end
	for camion, b in pairs(branches) do
		if IsValid(camion) and oeil:DistToSqr(b) < 3000 * 3000 then pcall(dessinerAlimentation, camion, b) end
	end
end)



local jets = setmetatable({}, { __mode = "k" })
local emetteur


local function cr(a, b, c, d, t, t2, t3)
	return 0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (3 * b - a - 3 * c + d) * t3)
end
local courbe = {}
local function lissePoint(m, p0, p1, p2, p3, t)
	local v = courbe[m]
	if not v then v = Vector() courbe[m] = v end
	local t2, t3 = t * t, t * t * t
	v:SetUnpacked(cr(p0.x, p1.x, p2.x, p3.x, t, t2, t3), cr(p0.y, p1.y, p2.y, p3.y, t, t2, t3), cr(p0.z, p1.z, p2.z, p3.z, t, t2, t3))
end
local couleurCoeur, couleurBrume = Color(225, 240, 255, 200), Color(214, 232, 246, 60)





local bout = Vector()
local function boutLance(ply)
	if ply == LocalPlayer() and not ply:ShouldDrawLocalPlayer() then
		local a = ply:EyeAngles()
		bout:Set(ply:EyePos())
		bout:Add(a:Forward() * 30)
		bout:Add(a:Right() * 8.5)
		bout:Add(a:Up() * -10.5)
		return bout
	end
	local os = ply:LookupBone("ValveBiped.Bip01_R_Hand")
	local m = os and ply:GetBoneMatrix(os)
	if not m then return nil end
	bout:Set(m:GetTranslation())
	bout:Add(ply:GetAimVector() * 14)
	return bout
end

local function dessinerJet(ply, w, j, t)

	local g = (ply == LocalPlayer() and KvnPompiers.Moi and KvnPompiers.Moi.grade) or math.max(1, ply:GetNW2Int("kvnp_grade", 1))
	local diffuse = w:GetDiffuse()
	if t - (j.t or 0) > 1 / 30 then
		j.t = t
		j.points = j.points or {}
		j.n, j.touche = KvnPompiers.TrajetJet(ply, KvnPompiers.VitesseJet(g, diffuse), j.points, 8, 0.06)
	end
	local n, P = j.n or 0, j.points
	if n < 2 then return end

	local m = 0
	for k = 1, n - 1 do
		local p0, p1, p2, p3 = P[math.max(1, k - 1)], P[k], P[k + 1], P[math.min(n, k + 2)]
		for s = 0, 3 do
			m = m + 1
			lissePoint(m, p0, p1, p2, p3, s / 4)
		end
	end
	m = m + 1
	courbe[m] = courbe[m] or Vector()
	courbe[m]:Set(P[n])

	local b = boutLance(ply)
	if b then
		local dx, dy, dz = b.x - P[1].x, b.y - P[1].y, b.z - P[1].z
		for k = 1, m do
			local f = (k - 1) / (m - 1)
			if f >= 0.34 then break end
			local p = 1 - f / 0.34
			p = p * p
			local v = courbe[k]
			v:SetUnpacked(v.x + dx * p, v.y + dy * p, v.z + dz * p)
		end
	end
	local defile = t * (diffuse and 2.2 or 3.4)
	local l0, l1 = diffuse and 4 or 1.8, diffuse and 70 or 12

	render.SetMaterial(matJet)
	render.StartBeam(m)
	for k = 1, m do
		local f = (k - 1) / (m - 1)
		couleurCoeur.a = (1 - f * 0.6) * (diffuse and 120 or 190)
		render.AddBeam(courbe[k], Lerp(f ^ 0.7, l0, l1 * 0.6), f * 2.6 - defile, couleurCoeur)
	end
	render.EndBeam()

	render.StartBeam(m)
	for k = 1, m do
		local f = (k - 1) / (m - 1)
		couleurBrume.a = 20 + 70 * math.sin(f * math.pi)
		render.AddBeam(courbe[k], Lerp(f, l0 * 2, l1 * 1.8), f * 1.3 - defile * 0.6, couleurBrume)
	end
	render.EndBeam()
	j.impact = j.impact or Vector()
	j.impact:Set(P[n])
	j.m = m
end



local function gouttes(j, t)
	if not j.m or j.m < 4 or (j.tGouttes or 0) > t then return end
	j.tGouttes = t + 0.05
	emetteur = emetteur or ParticleEmitter(j.impact or vector_origin, false)
	for _ = 1, 1 do
		local k = math.random(math.floor(j.m * 0.3), j.m - 1)
		local a, b = courbe[k], courbe[k + 1]
		if a and b then
			local p = emetteur:Add("effects/splash2", a)
			if p then
				local dir = b - a
				p:SetVelocity(dir * 6 + VectorRand() * 20)
				p:SetGravity(Vector(0, 0, -520))
				p:SetDieTime(math.Rand(0.4, 0.7))
				p:SetStartAlpha(110) p:SetEndAlpha(0)
				p:SetStartSize(math.Rand(1.5, 3)) p:SetEndSize(math.Rand(4, 7))
				p:SetColor(220, 235, 250)
				p:SetCollide(false)
			end
		end
	end
end


local function impacts(ply, j, t)
	if not j.impact or not j.touche or (j.tImpact or 0) > t then return end
	j.tImpact = t + 0.085
	emetteur = emetteur or ParticleEmitter(j.impact, false)
	emetteur:SetPos(j.impact)
	local normale = KvnPompiers.ImpactNormale or Vector(0, 0, 1)
	for _ = 1, 3 do
		local p = emetteur:Add("effects/splash4", j.impact + VectorRand() * 4)
		if p then
			p:SetVelocity(normale * math.Rand(60, 140) + VectorRand() * 70)
			p:SetGravity(Vector(0, 0, -400))
			p:SetDieTime(math.Rand(0.35, 0.6))
			p:SetStartAlpha(140) p:SetEndAlpha(0)
			p:SetStartSize(math.Rand(3, 6)) p:SetEndSize(math.Rand(10, 16))
			p:SetColor(225, 238, 250)
			p:SetCollide(false)
		end
	end

	for ent in pairs(KvnPompiers.Feux) do
		local e = KvnPompiers.EtatsFeux and KvnPompiers.EtatsFeux[ent]
		if e and e.foyers and not e.fini then
			for _, f in ipairs(e.foyers) do
				if f.i > 0 and f.pos:DistToSqr(j.impact) < 150 * 150 then
					local p = emetteur:Add("particle/particle_smokegrenade", f.pos + Vector(math.Rand(-20, 20), math.Rand(-20, 20), 20))
					if p then
						p:SetVelocity(Vector(math.Rand(-15, 15), math.Rand(-15, 15), math.Rand(70, 120)))
						p:SetDieTime(math.Rand(1.6, 2.4))
						p:SetStartAlpha(70) p:SetEndAlpha(0)
						p:SetStartSize(math.Rand(20, 30)) p:SetEndSize(math.Rand(70, 100))
						p:SetRoll(math.Rand(0, 360)) p:SetRollDelta(math.Rand(-0.6, 0.6))
						p:SetColor(235, 238, 240)
						p:SetAirResistance(40)
					end
					return
				end
			end
		end
	end
end

local sonsJet = setmetatable({}, { __mode = "k" })
hook.Add("PostDrawTranslucentRenderables", "KvnPompiers_Jets", function(profondeur, ciel)

	if profondeur or ciel then return end

	for ply, s in pairs(sonsJet) do
		if not tenants[ply] then s:FadeOut(0.25) sonsJet[ply] = nil end
	end
	if next(tenants) == nil then return end
	fabriquer()
	local t = RealTime()
	local oeil = EyePos()
	for ply in pairs(tenants) do
		local w = IsValid(ply) and ply:GetActiveWeapon()
		local ouvert = IsValid(w) and w.KvnPompLance and w:GetJet() and oeil:DistToSqr(ply:GetPos()) < 3000 * 3000
		if ouvert then
			local j = jets[ply]
			if not j then j = {} jets[ply] = j end
			local ok, err = pcall(dessinerJet, ply, w, j, t)
			if ok then impacts(ply, j, t) gouttes(j, t) else ErrorNoHalt("[Kaven Pompiers] jet : " .. tostring(err) .. "\n") end
		end

		local s = sonsJet[ply]
		if ouvert and not s then


			s = CreateSound(ply, "ambient/water/water_run1.wav")
			s:SetSoundLevel(72)
			s:PlayEx(0.55, 115)
			sonsJet[ply] = s
		elseif not ouvert and s then
			s:FadeOut(0.25)
			sonsJet[ply] = nil
		end
	end
end)

