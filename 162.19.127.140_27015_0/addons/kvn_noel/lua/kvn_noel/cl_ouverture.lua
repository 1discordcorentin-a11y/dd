-- oink.industries
-- lua source: addons/kvn_noel/lua/kvn_noel/cl_ouverture.lua




























local N = KVN_NOEL
local C = N.Cadeaux



local T_ELAN = 0.14
local ATTENTE_MAX = 0.7
local T_REPLI, D_REPLI = 1.7, 0.4
local T_FIN = 2.8
local MAX_OUVERTURES = 8


local CHARNIERE = 11
local PIVOT_COUV = 13
local PIVOT_NOEUD = 16.57
local COUV_SOL = 11

local MAT_LUEUR = Material("sprites/light_glow02_add")
local MAT_ETOILE = Material("kaven/noel/jeu/eclat")
local MAT_RAYONS = Material("kaven/noel/jeu/rayons")
local MAT_ANNEAU = Material("kaven/noel/jeu/anneau")
local MAT_CONFETTI = "kaven/noel/jeu/confetti"
local SON_REPLI = "garrysmod/balloon_pop_cute.wav"

local OR_ETOILE = Color(255, 210, 102)
local OR_PALE = Color(255, 238, 196)
local LUEUR_CHAUDE = Color(255, 226, 160)
local COEUR = Color(255, 244, 214)
local RAYONS = Color(255, 224, 150)
local ONDE_OR = Color(255, 214, 130)
local ONDE_LAGON = Color(64, 220, 205)
local VOILE = Color(255, 238, 205)
local CONFETTIS = {
	{ 34, 201, 190 }, { 127, 232, 220 },
	{ 255, 209, 102 }, { 255, 226, 154 },
	{ 244, 247, 243 },
}


local M = Matrix()
local V = Vector()
local A = Angle()
local P = Vector()
local HAUT = Vector(0, 0, 1)
local VUE = Vector()



N.Ouvertures = N.Ouvertures or {}
local ouvertures = N.Ouvertures
N.CadeauxVus = N.CadeauxVus or {}
local vus = N.CadeauxVus
N.OuverturePool = N.OuverturePool or {}
local pool = N.OuverturePool
local presents = {}
local chemins = {}
local sonPresent
N.OuvertureLumiere = N.OuvertureLumiere ~= false

for i, m in ipairs(C.Morceaux) do
	chemins[i] = { fond = m.base .. "_fond.mdl", cote = m.base .. "_cote.mdl", couvercle = m.base .. "_couvercle.mdl",
		boucles = m.ruban .. "_boucles.mdl", centre = m.ruban .. "_centre.mdl", pans = m.ruban .. "_pans.mdl" }
end

local function existe(chemin)
	local e = presents[chemin]
	if e == nil then e = file.Exists(chemin, "GAME") presents[chemin] = e end
	return e
end

local function modele(chemin)
	local m = pool[chemin]
	if IsValid(m) then return m end
	if not existe(chemin) then return nil end
	m = ClientsideModel(chemin, RENDERGROUP_OPAQUE)
	if not IsValid(m) then return nil end
	m:SetNoDraw(true)
	m:DrawShadow(false)
	pool[chemin] = m
	return m
end

local function viderPool()
	for k, m in pairs(pool) do
		if IsValid(m) then m:Remove() end
		pool[k] = nil
	end
end



local function lisse(a, b, x)
	local t = math.Clamp((x - a) / (b - a), 0, 1)
	return t * t * (3 - 2 * t)
end


local function chute(u)
	if u <= 0 then return 0 end
	if u < 1 then return u ^ 1.7 end
	local r = u - 1
	if r < 0.34 then return 1 - 0.11 * math.sin(math.pi * r / 0.34) end
	return 1
end

local function repli(tau)
	local u = math.Clamp((tau - T_REPLI) / D_REPLI, 0, 1)
	local c1 = 1.70158
	return 1 - ((c1 + 1) * u * u * u - c1 * u * u)
end



local function etoiles(o, n, vmin, vmax, vie, z)
	local e = o.e
	for _ = 1, n do
		local k = #e.x + 1
		local a = math.Rand(0, 6.2832)
		local h = math.Rand(vmin * 0.15, vmin * 0.55)
		e.x[k], e.y[k], e.z[k] = o.pos.x, o.pos.y, o.pos.z + z
		e.vx[k], e.vy[k], e.vz[k] = math.cos(a) * h, math.sin(a) * h, math.Rand(vmin, vmax)
		e.ne[k] = o.pop + math.Rand(0, 0.06)
		e.vie[k] = math.Rand(vie * 0.65, vie)
		e.taille[k] = math.Rand(5, 9.5) * (o.gros and 1.15 or 1)
		e.phase[k] = math.Rand(0, 6.2832)
		e.pale[k] = math.random() < 0.28
	end
end

local function fondre(p)

	p:SetLifeTime(0)
	p:SetDieTime(0.45)
	p:SetStartAlpha(255)
	p:SetEndAlpha(0)
	p:SetNextThink(CurTime() + 60)
end

local GRAVITE_CONFETTI = Vector(0, 0, -320)

local function confettis(o, n)
	local em = ParticleEmitter(o.pos, true)
	if not em then return end
	local base = o.pos + Vector(0, 0, 10)
	local t = CurTime()
	for i = 1, n do
		local p = em:Add(MAT_CONFETTI, base + VectorRand() * 3)
		if p then
			local a = math.Rand(0, 6.2832)
			local h = math.Rand(40, 175)
			p:SetVelocity(Vector(math.cos(a) * h, math.sin(a) * h, math.Rand(210, 400)))
			p:SetGravity(GRAVITE_CONFETTI)
			p:SetAirResistance(math.Rand(60, 95))
			p:SetCollide(true)
			p:SetBounce(0.12)
			p:SetAngles(AngleRand())
			p:SetAngleVelocity(Angle(math.Rand(-500, 500), math.Rand(-500, 500), math.Rand(-500, 500)))
			local s = math.Rand(1.7, 2.4)
			p:SetStartSize(s)
			p:SetEndSize(s)
			p:SetStartAlpha(255)
			p:SetEndAlpha(255)
			local vie = math.Rand(2.0, 2.6)
			p:SetDieTime(vie)
			p:SetNextThink(t + vie - 0.45)
			p:SetThinkFunction(fondre)

			local c = CONFETTIS[(o.gros and i % 2 == 0) and 3 or math.random(#CONFETTIS)]
			p:SetColor(c[1], c[2], c[3])
			p:SetLighting(false)
			o.confettis[#o.confettis + 1] = p
		end
	end
	em:Finish()
end


local function trajectoire(o)
	local depart = o.pos + Vector(0, 0, PIVOT_COUV + 30)
	local a0 = math.Rand(0, 6.2832)
	for k = 0, 5 do
		local a = a0 + k * 1.0472
		local d = Vector(math.cos(a), math.sin(a), 0)
		local tr = util.TraceHull({ start = depart, endpos = depart + d * 62, mins = Vector(-8, -8, -6),
			maxs = Vector(8, 8, 6), mask = MASK_SOLID })
		if not tr.Hit then
			local bas = util.TraceLine({ start = o.pos + d * 54 + Vector(0, 0, 30), endpos = o.pos + d * 54 - Vector(0, 0, 40),
				mask = MASK_SOLID })
			if bas.Hit and not bas.StartSolid then
				o.dx, o.dy, o.sol = d.x, d.y, math.Clamp(bas.HitPos.z - o.pos.z, -25, 12)
				return
			end
		end
	end
	o.dx, o.dy, o.sol = math.cos(a0), math.sin(a0), 0.5
	o.coince = true
end

local function pop(o, t)
	o.pop = t
	o.etat = "ouvert"
	o.e = { x = {}, y = {}, z = {}, vx = {}, vy = {}, vz = {}, ne = {}, vie = {}, taille = {}, phase = {}, pale = {} }
	o.confettis = {}
	etoiles(o, o.gros and 44 or 28, 170, 340, 2.2, 10)
	confettis(o, o.gros and 80 or 46)
	trajectoire(o)
	o.vitesseH = o.coince and 0 or 58
	if N.OuvertureLumiere then
		local dl = DynamicLight(0x4B4E0000 + o.n % 16)
		if dl then
			dl.pos = o.pos + Vector(0, 0, 14)
			dl.r, dl.g, dl.b = 255, 206, 128

			local taille = o.gros and 260 or 200
			dl.brightness = o.gros and 3 or 2
			dl.size = taille
			dl.decay = taille / 0.55
			dl.dietime = t + 0.55
		end
	end
	if sonPresent == nil then sonPresent = file.Exists("sound/" .. C.SonOuverture, "GAME") end
	sound.Play(sonPresent and C.SonOuverture or SON_REPLI, o.pos + Vector(0, 0, 10), 72, math.random(97, 103), 0.9)
end



local compte = 0
local poserCrochets, retirerCrochets

local function cadeauA(pos)
	for e in pairs(vus) do
		if IsValid(e) and e:GetPos():DistToSqr(pos) < 36 then return e end
	end
end

local function ouvertureA(pos)
	for _, o in ipairs(ouvertures) do
		if o.pos:DistToSqr(pos) < 36 then return o end
	end
end



local function nouvelle(pos, lacet, papier, etat)
	if #ouvertures >= MAX_OUVERTURES then return nil end
	compte = compte + 1
	local t = CurTime()
	local o = { n = compte, pos = Vector(pos), ang = Angle(0, lacet, 0), papier = math.Clamp(papier or 1, 1, 3),
		etat = etat, t0 = t, gros = false, mien = false }
	ouvertures[#ouvertures + 1] = o
	local e = cadeauA(pos)
	if IsValid(e) then o.ent = e e.kvnOuvert = true end
	poserCrochets()
	return o
end

local function confirmer(o, gros, mien)
	local t = CurTime()
	o.gros = gros or o.gros
	o.mien = mien or o.mien
	if o.etat == "attente" or o.etat == "repos" or o.etat == "fantome" then
		if o.etat == "fantome" then o.t0 = t end
		o.etat = "confirme"
		o.popA = math.max(t, o.t0 + T_ELAN)
	end
end


function N.OuvertureServeur(pos, ang, drapeaux, ramasseur)
	if not (N.CV:GetBool() and N.CarteOk()) then return end
	local papier = bit.band(drapeaux, 3) + 1
	local gros = bit.band(drapeaux, 4) ~= 0
	local lp = LocalPlayer()
	local mien = IsValid(lp) and ramasseur == lp
	local o = ouvertureA(pos)
	if o then
		if o.etat ~= "ouvert" and o.etat ~= "confirme" then confirmer(o, gros, mien) else o.gros = o.gros or gros end
		return
	end

	if IsValid(lp) and lp:EyePos():DistToSqr(pos) > 4000 * 4000 then return end
	o = nouvelle(pos, ang and ang.y or 0, papier, "attente")
	if o then confirmer(o, gros, mien) end
end


function N.OuvertureConfirmee(gros)
	for i = #ouvertures, 1, -1 do
		local o = ouvertures[i]
		if o.prediction and (o.etat == "attente" or o.etat == "repos") then
			confirmer(o, gros, true)
			return true
		end
	end
	return false
end


function N.OuvertureRefusee()
	for _, o in ipairs(ouvertures) do
		if o.prediction and o.etat == "attente" then o.etat = "repos" o.repos = CurTime() end
	end
end


local function predire(ply, cle)
	if cle ~= IN_USE or not IsFirstTimePredicted() then return end
	if ply ~= LocalPlayer() or not ply:Alive() or ply:InVehicle() or ply:GetMoveType() == MOVETYPE_NOCLIP then return end
	if not (N.CV:GetBool() and N.CarteOk()) then return end
	local oeil, vise = ply:EyePos(), ply:GetAimVector()
	local portee = math.min(C.Portee, 96)
	local meilleur, md
	for e in pairs(vus) do
		if IsValid(e) and not e.kvnOuvert then
			local c = e:WorldSpaceCenter()
			local d = c - oeil
			local l = d:Length()
			if l <= portee and l > 1 and vise:Dot(d) / l >= 0.9 and (not md or l < md) then meilleur, md = e, l end
		end
	end
	if not meilleur then return end
	local tr = util.TraceLine({ start = oeil, endpos = meilleur:WorldSpaceCenter(), filter = { ply, meilleur }, mask = MASK_SOLID })
	if tr.Hit then return end
	local o = nouvelle(meilleur:GetPos(), meilleur:GetAngles().y, N.PapierDe(meilleur:EntIndex()), "attente")
	if o then o.prediction = true o.mien = true end
end



local function suivre()
	if next(vus) then
		hook.Add("KeyPress", "kvn_noel_cadeau_elan", predire)
	else
		hook.Remove("KeyPress", "kvn_noel_cadeau_elan")
	end
end

function N.CadeauVu(e, present, fullUpdate)
	if present then
		vus[e] = true
	else
		vus[e] = nil


		if not fullUpdate and not e.kvnOuvert and N.CV:GetBool() then
			local lp = LocalPlayer()
			if IsValid(lp) and lp:EyePos():DistToSqr(e:GetPos()) < 2500 * 2500 and not ouvertureA(e:GetPos()) then
				nouvelle(e:GetPos(), e:GetAngles().y, N.PapierDe(e:EntIndex()), "fantome")
			end
		end
	end
	suivre()
end



local function relacher(o, couper)
	if IsValid(o.ent) then o.ent.kvnOuvert = nil end


	if couper and o.confettis and o.pop and CurTime() - o.pop < 1.9 then
		for _, p in ipairs(o.confettis) do p:SetDieTime(0) end
	end
	o.confettis = nil
end

local function tout_retirer()
	for i = #ouvertures, 1, -1 do
		relacher(ouvertures[i], true)
		ouvertures[i] = nil
	end
	retirerCrochets()
end
N.OuverturesRetirer = tout_retirer

local function avancer()
	if not (N.CV:GetBool() and N.CarteOk()) then tout_retirer() return end
	local t = CurTime()
	local dt = math.min(FrameTime(), 0.05)
	for i = #ouvertures, 1, -1 do
		local o = ouvertures[i]
		local fini = false
		if o.etat == "fantome" then
			fini = t - o.t0 > 0.35
		elseif o.etat == "attente" then
			if t - o.t0 > ATTENTE_MAX then o.etat = "repos" o.repos = t end
		elseif o.etat == "repos" then
			fini = t - o.repos > 0.2
		elseif o.etat == "confirme" then
			if t >= o.popA then pop(o, o.popA) end
		elseif o.etat == "ouvert" then
			fini = t - o.pop > T_FIN

			local e = o.e
			local frein = 1 - math.min(1, 1.5 * dt)
			for k = 1, #e.x do
				if t >= e.ne[k] then
					e.vx[k], e.vy[k] = e.vx[k] * frein, e.vy[k] * frein
					e.vz[k] = e.vz[k] * (1 - math.min(1, 0.6 * dt)) - 380 * dt
					e.x[k], e.y[k], e.z[k] = e.x[k] + e.vx[k] * dt, e.y[k] + e.vy[k] * dt, e.z[k] + e.vz[k] * dt
				end
			end

			if not o.poussiere and t - o.pop > T_REPLI + D_REPLI * 0.55 then
				o.poussiere = true
				etoiles(o, 10, 60, 130, 0.9, 8)
				for k = #e.x - 9, #e.x do e.ne[k] = t e.taille[k] = e.taille[k] * 0.6 end
			end
		end
		if fini then
			relacher(o)
			table.remove(ouvertures, i)
		end
	end
	if #ouvertures == 0 then retirerCrochets() end
end



local function tracer(m, o)
	m:SetPos(o.pos)
	m:SetAngles(o.ang)
	m:EnableMatrix("RenderMultiply", M)
	m:SetupBones()
	m:DrawModel()
end


local function corps(o, t, tau, s)
	M:Identity()
	local sz, sxy, tremble = 1, 1, 0

	if tau < 0 and o.etat ~= "fantome" then
		local k = math.min(1, (t - o.t0) / T_ELAN)
		if o.etat == "repos" then k = k * (1 - math.min(1, (t - o.repos) / 0.2)) end
		sz, sxy = 1 - 0.11 * k * k, 1 + 0.045 * k * k
		tremble = 2.6 * k * math.sin((t - o.t0) * 62)
	elseif tau >= 0 then
		local r = math.exp(-tau / 0.08) * math.cos(tau * 38)
		sz, sxy = 1 + 0.09 * r, 1 - 0.03 * r
	end
	if tremble ~= 0 then A:SetUnpacked(0, tremble, 0) M:Rotate(A) end
	V:SetUnpacked(sxy * s, sxy * s, sz * s)
	M:Scale(V)
end

local function dessinerMorceaux(o, t)
	local ch = chemins[o.papier]
	local fond = modele(ch.fond)
	if not fond then return end
	local tau = o.pop and (t - o.pop) or -1
	if tau > T_REPLI + D_REPLI then return end
	local s = tau >= 0 and repli(tau) or 1
	if s <= 0.001 then return end


	corps(o, t, tau, s)
	tracer(fond, o)


	local cote = modele(ch.cote)
	if cote then
		for k = 0, 3 do
			corps(o, t, tau, s)
			A:SetUnpacked(0, k * 90, 0)
			M:Rotate(A)
			if tau > 0 then
				local th = 90 * chute((tau - 0.03 - k * 0.035) / 0.38)
				V:SetUnpacked(CHARNIERE, 0, 0) M:Translate(V)
				A:SetUnpacked(th, 0, 0) M:Rotate(A)
				V:SetUnpacked(-CHARNIERE, 0, 0) M:Translate(V)
			end
			tracer(cote, o)
		end
	end


	local couv = modele(ch.couvercle)
	local boucles, centre, pans = modele(ch.boucles), modele(ch.centre), modele(ch.pans)
	if tau <= 0 then
		corps(o, t, tau, s)
		if couv then tracer(couv, o) end
		if boucles then tracer(boucles, o) end
		if centre then tracer(centre, o) end
		if pans then tracer(pans, o) end
		return
	end
	local V0, G = 250, 560
	local bas = -COUV_SOL + (o.sol or 0)
	local tSol = (V0 + math.sqrt(V0 * V0 - 2 * G * bas)) / G
	local dz, h
	if tau < tSol then
		dz = V0 * tau - 0.5 * G * tau * tau
		h = o.vitesseH * tau
	else
		local r = tau - tSol
		dz = bas + (r < 0.22 and 5 * math.sin(math.pi * r / 0.22) or 0)
		h = o.vitesseH * tSol
	end
	local bascule = 180 * lisse(0, tSol, tau)
	local tour = 300 * (1 - math.exp(-tau * 2.4))
	local lacetD = math.deg(math.atan2(o.dy, o.dx)) - o.ang.y
	if couv then
		M:Identity()
		local ca, sa = math.cos(math.rad(lacetD)), math.sin(math.rad(lacetD))
		V:SetUnpacked(ca * h, sa * h, PIVOT_COUV + dz) M:Translate(V)
		A:SetUnpacked(0, lacetD, 0) M:Rotate(A)
		A:SetUnpacked(bascule, 0, 0) M:Rotate(A)
		A:SetUnpacked(0, tour - lacetD, 0) M:Rotate(A)
		V:SetUnpacked(s, s, s) M:Scale(V)
		V:SetUnpacked(0, 0, -PIVOT_COUV) M:Translate(V)
		tracer(couv, o)
	end



	local zb = 73 * (1 - math.exp(-3 * tau)) - 30 * tau
	local u = lisse(0.06, 0.5, tau)
	local roulis = 16 * math.sin(tau * 10) * (1 - 0.5 * u)
	local lacetB = 140 * tau
	local ox, oy = -o.dy * 8 * math.sin(tau * 2.2), o.dx * 8 * math.sin(tau * 2.2)
	if boucles then
		M:Identity()
		V:SetUnpacked(ox, oy, PIVOT_NOEUD + zb) M:Translate(V)
		A:SetUnpacked(0, lacetB, roulis) M:Rotate(A)
		V:SetUnpacked(s * (1 - 0.2 * u), s * (1 + 0.95 * u), s * (1 - 0.75 * u)) M:Scale(V)
		V:SetUnpacked(0, 0, -PIVOT_NOEUD) M:Translate(V)
		tracer(boucles, o)
	end
	if pans then
		M:Identity()
		V:SetUnpacked(ox, oy, PIVOT_NOEUD + zb) M:Translate(V)
		A:SetUnpacked(-28 * math.sin(tau * 8) * math.exp(-tau * 0.9), lacetB, roulis) M:Rotate(A)
		V:SetUnpacked(s, s * (1 + 0.5 * u), s) M:Scale(V)
		V:SetUnpacked(0, 0, -PIVOT_NOEUD) M:Translate(V)
		tracer(pans, o)
	end
	if centre then
		local k = tau < 0.08 and (1 + 4 * tau) or math.max(0, 1.32 - (tau - 0.08) * 5)
		if k > 0.01 then
			M:Identity()
			V:SetUnpacked(ox, oy, PIVOT_NOEUD + zb) M:Translate(V)
			V:SetUnpacked(k * s, k * s, k * s) M:Scale(V)
			V:SetUnpacked(0, 0, -PIVOT_NOEUD) M:Translate(V)
			tracer(centre, o)
		end
	end
end

local function opaques(profondeur, ciel)
	if profondeur or ciel then return end
	local t = CurTime()
	for _, o in ipairs(ouvertures) do dessinerMorceaux(o, t) end
end



local function sprite(mat, x, y, z, taille, couleur, alpha)
	if alpha < 1 then return end
	couleur.a = math.min(255, alpha)
	P:SetUnpacked(x, y, z)
	render.SetMaterial(mat)
	render.DrawSprite(P, taille, taille, couleur)
end

local function dessinerLumiere(o, t)
	local tau = t - o.pop
	local x, y, z = o.pos.x, o.pos.y, o.pos.z
	local g = o.gros and 1.3 or 1

	if tau < 0.6 then
		local u = tau / 0.6
		local ouvre = 1 - (1 - math.min(1, tau / 0.18)) ^ 3
		sprite(MAT_LUEUR, x, y, z + 12, (40 + 90 * ouvre) * g, COEUR, 255 * (1 - u) ^ 1.6)
		RAYONS.a = 230 * (1 - u) ^ 1.4
		if RAYONS.a >= 1 then
			P:SetUnpacked(x, y, z + 13)
			render.SetMaterial(MAT_RAYONS)
			render.DrawQuadEasy(P, VUE, (36 + 130 * ouvre) * g, (36 + 130 * ouvre) * g, RAYONS, 40 * tau + o.n * 37)
		end
	end

	for j = 0, o.gros and 1 or 0 do
		local r = tau - j * 0.12
		if r > 0 and r < 0.55 then
			local u = r / 0.55
			local c = j == 0 and ONDE_OR or ONDE_LAGON
			c.a = 170 * (1 - u) ^ 1.5
			P:SetUnpacked(x, y, z + 1.5)
			render.SetMaterial(MAT_ANNEAU)
			local d = (24 + 105 * (1 - (1 - u) ^ 2.5)) * g
			render.DrawQuadEasy(P, HAUT, d, d, c, 0)
		end
	end

	if tau < T_REPLI + D_REPLI then
		local a = 110 * (1 - lisse(0.2, T_REPLI + D_REPLI, tau)) * (0.8 + 0.2 * math.sin(tau * 9))
		sprite(MAT_LUEUR, x, y, z + 6, 44 * g, LUEUR_CHAUDE, a)
	end

	local e = o.e
	for k = 1, #e.x do
		local age = t - e.ne[k]
		local vie = e.vie[k]
		if age >= 0 and age < vie then
			local nait = math.min(1, age / 0.08)
			local fin = 1 - lisse(vie - 0.5, vie, age)
			local sc = 0.55 + 0.45 * math.sin(e.phase[k] + age * 13)
			local a = 255 * nait * fin * (0.35 + 0.65 * sc)
			local taille = e.taille[k] * (0.75 + 0.35 * sc) * nait
			local c = e.pale[k] and OR_PALE or OR_ETOILE
			c.a = a
			P:SetUnpacked(e.x[k], e.y[k], e.z[k])
			render.SetMaterial(MAT_ETOILE)
			render.DrawQuadEasy(P, VUE, taille, taille, c, e.phase[k] * 57 + age * 90)
			sprite(MAT_LUEUR, e.x[k], e.y[k], e.z[k], taille * 2.2, OR_ETOILE, a * 0.3)
		end
	end
end

local function translucides(profondeur, ciel)
	if profondeur or ciel then return end
	local t = CurTime()
	local f = EyeAngles():Forward()
	VUE:SetUnpacked(-f.x, -f.y, -f.z)
	for _, o in ipairs(ouvertures) do
		if o.pop then dessinerLumiere(o, t) end
	end
end


local function voile()
	local t = CurTime()
	for _, o in ipairs(ouvertures) do
		if o.mien and o.pop then
			local tau = t - o.pop
			if tau >= 0 and tau < 0.4 then
				local a = 34 * (1 - tau / 0.4) ^ 2 * math.min(1, tau / 0.03)
				surface.SetDrawColor(VOILE.r, VOILE.g, VOILE.b, a)
				surface.DrawRect(0, 0, ScrW(), ScrH())
			end
		end
	end
end



local poses = false
function poserCrochets()
	if poses then return end
	poses = true
	hook.Add("Think", "kvn_noel_ouverture", avancer)
	hook.Add("PostDrawOpaqueRenderables", "kvn_noel_ouverture", opaques)
	hook.Add("PostDrawTranslucentRenderables", "kvn_noel_ouverture", translucides)
	hook.Add("HUDPaint", "kvn_noel_ouverture", voile)
end

function retirerCrochets()
	if not poses and not next(pool) then return end
	poses = false
	hook.Remove("Think", "kvn_noel_ouverture")
	hook.Remove("PostDrawOpaqueRenderables", "kvn_noel_ouverture")
	hook.Remove("PostDrawTranslucentRenderables", "kvn_noel_ouverture")
	hook.Remove("HUDPaint", "kvn_noel_ouverture")
	viderPool()
end


for i = #ouvertures, 1, -1 do
	if IsValid(ouvertures[i].ent) then ouvertures[i].ent.kvnOuvert = nil end
	ouvertures[i] = nil
end
poses = true
retirerCrochets()
suivre()

