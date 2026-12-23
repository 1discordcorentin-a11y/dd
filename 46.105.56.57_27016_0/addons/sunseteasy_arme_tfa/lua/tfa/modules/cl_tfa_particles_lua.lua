-- oink.industries
-- lua source: addons/sunseteasy_arme_tfa/lua/tfa/modules/cl_tfa_particles_lua.lua
local vector_origin = Vector()

TFA.Particles = TFA.Particles or {}
TFA.Particles.FlareParts = {}
TFA.Particles.VMAttachments = {}

local VMAttachments = TFA.Particles.VMAttachments
local FlareParts = TFA.Particles.FlareParts

local ply, vm, wep

local IsValid_ = FindMetaTable("Entity").IsValid
local GetModel = FindMetaTable("Entity").GetModel
local lastVMModel, lastVMAtts

local lastRequired = 0
local RealTime = RealTime
local FrameTime = FrameTime
local LocalPlayer = LocalPlayer
local ipairs = ipairs
local istable = istable
local isfunction = isfunction
local WorldToLocal = WorldToLocal
local table = table

local thinkAttachments = {}
local slowThinkers = 0

hook.Add("PreDrawEffects", "TFAMuzzleUpdate", function()
	if lastRequired < RealTime() then return end

	if not ply then
		ply = LocalPlayer()
	end

	if not IsValid_(vm) then
		vm = ply:GetViewModel()
		if not IsValid_(vm) then return end
	end

	local vmmodel = GetModel(vm)

	if vmmodel ~= lastVMModel then
		lastVMModel = vmmodel
		lastVMAtts = vm:GetAttachments()
	end

	if not lastVMAtts then return end

	if slowThinkers == 0 then
		for i in pairs(thinkAttachments) do
			VMAttachments[i] = vm:GetAttachment(i)
		end
	else
		for i = 1, #lastVMAtts do
			VMAttachments[i] = vm:GetAttachment(i)
		end
	end

	for _, v in ipairs(FlareParts) do
		if v and v.ThinkFunc then
			v:ThinkFunc()
		end
	end
end)

function TFA.Particles.RegisterParticleThink(particle, partfunc)
	if not particle or not isfunction(partfunc) then return end

	if not ply then
		ply = LocalPlayer()
	end

	if not IsValid_(vm) then
		vm = ply:GetViewModel()
		if not IsValid_(vm) then return end
	end

	particle.ThinkFunc = partfunc

	if IsValid(particle.FollowEnt) and particle.Att then
		local angpos = particle.FollowEnt:GetAttachment(particle.Att)

		if angpos then
			particle.OffPos = WorldToLocal(particle:GetPos(), particle:GetAngles(), angpos.Pos, angpos.Ang)
		end
	end

	local att = particle.Att

	local isFast = partfunc == TFA.Particles.FollowMuzzle and att ~= nil
	local isVM = particle.FollowEnt == vm

	if isFast then
		if isVM then
			thinkAttachments[att] = (thinkAttachments[att] or 0) + 1
		end
	else
		slowThinkers = slowThinkers + 1
	end

	table.insert(FlareParts, particle)

	timer.Simple(particle:GetDieTime(), function()
		if particle then
			table.RemoveByValue(FlareParts, particle)
		end

		if not isFast then
			slowThinkers = slowThinkers - 1
		elseif isVM and att then
			thinkAttachments[att] = thinkAttachments[att] - 1
			if thinkAttachments[att] <= 0 then thinkAttachments[att] = nil end
		end
	end)

	lastRequired = RealTime() + 0.5
end

-- SUNSET PERF 21/12/2026 : un tir = une douzaine de particules accrochees a la meme bouche. L'attache de l'arme et
-- « lunette active » sont lues une fois par image et partagees (avant : une fois par particule, 21 Ko/s a la capture du 21/12).
local iImage, bLunette = -1, false
local tAttaches = {} -- [arme] = { [attache] = angpos ou false }

local function NouvelleImage()
	local i = FrameNumber()
	if i == iImage then return end
	iImage = i
	if next(tAttaches) ~= nil then tAttaches = {} end
	wep = ply:GetActiveWeapon()
	bLunette = IsValid(wep) and wep.IsCurrentlyScoped and wep:IsCurrentlyScoped() or false
end

local function Attache(ent, att)
	local t = tAttaches[ent]
	if not t then
		t = {}
		tAttaches[ent] = t
	end
	local angpos = t[att]
	if angpos == nil then
		angpos = ent:GetAttachment(att) or false
		t[att] = angpos
	end
	return angpos
end

function TFA.Particles.FollowMuzzle(self, first)
	if lastRequired < RealTime() then
		lastRequired = RealTime() + 0.5
		return
	end

	lastRequired = RealTime() + 0.5

	if self.isfirst == nil then
		self.isfirst = false
		first = true
	end

	if not IsValid_(ply) or not IsValid_(vm) then return end
	NouvelleImage()
	if bLunette then return end

	if not IsValid(self.FollowEnt) then return end
	local owent = self.FollowEnt:GetOwner() or self.FollowEnt
	if not IsValid(owent) then return end

	if not self.Att or not self.OffPos then return end

	-- vitesse du porteur : seulement a la premiere image de la particule
	local firvel = first and owent:GetVelocity() * FrameTime() * 1.1 or nil

	if self.FollowEnt == vm then
		local angpos = VMAttachments[self.Att]

		if angpos then
			local ang = self:GetAngles()
			local npos = LocalToWorld(self.OffPos, ang, angpos.Pos, angpos.Ang)
			local vel = self:GetVelocity()
			vel:Mul(FrameTime())
			npos:Add(vel)
			if firvel then npos:Add(firvel) end
			self.OffPos = WorldToLocal(npos, ang, angpos.Pos, angpos.Ang)
			self:SetPos(npos)
		end

		return
	end

	local angpos = Attache(self.FollowEnt, self.Att)

	if angpos then
		local ang = self:GetAngles()
		local npos = LocalToWorld(self.OffPos, ang, angpos.Pos, angpos.Ang)
		local vel = self:GetVelocity()
		vel:Mul(FrameTime())
		npos:Add(vel)

		if firvel then
			self.OffPos = WorldToLocal(npos + firvel * 0.5, ang, angpos.Pos, angpos.Ang)
			npos:Add(firvel)
		else
			self.OffPos = WorldToLocal(npos, ang, angpos.Pos, angpos.Ang)
		end

		self:SetPos(npos)
	end
end

--[[ ---------------------------------------------------------------------------------------------------------------------
	SUNSET PERF 22/12/2026 : flammes de tir (tfa/muzzleflash_base.lua et flammes colorees des ameliorations).
	Un tir = une quarantaine de particules, dont 12 accrochees a la bouche du canon et 9 a 13 etincelles qui zigzaguent.
	Avant, a chaque tir vu ou entendu : une « entite effet » creee par le moteur (table recopiee), l'attache de l'arme relue
	13 fois (8 us chacune), un minuteur par particule accrochee ; puis a chaque image une dizaine d'appels et 5 objets jetes par
	particule. Maintenant : appel direct, attache lue une fois par image et par arme, calculs en nombres simples, aucun minuteur.
	Memes sprites, memes tailles, memes durees, memes mouvements pour ses propres tirs et ceux d'a cote.
	Tirs des autres : rien n'est fabrique si le tireur est derriere le joueur ou derriere un mur ; au loin, moins de sprites
	(les etincelles y font moins d'un pixel).
------------------------------------------------------------------------------------------------------------------------]]
local ENTITY = FindMetaTable("Entity")
local PART, EMETTEUR = FindMetaTable("CLuaParticle"), FindMetaTable("CLuaEmitter")
local GetTable, GetOwner, GetAttachment, GetVelocity = ENTITY.GetTable, ENTITY.GetOwner, ENTITY.GetAttachment, ENTITY.GetVelocity
local Lire, LireAngle = FindMetaTable("Vector").Unpack, FindMetaTable("Angle").Unpack
local Ecrire = FindMetaTable("Vector").SetUnpacked
local Ajouter, Finir = EMETTEUR.Add, EMETTEUR.Finish
local PSetPos, PSetVelocity, PSetDieTime = PART.SetPos, PART.SetVelocity, PART.SetDieTime
local PSetStartAlpha, PSetEndAlpha, PSetStartSize, PSetEndSize = PART.SetStartAlpha, PART.SetEndAlpha, PART.SetStartSize, PART.SetEndSize
local PSetRoll, PSetRollDelta, PSetColor, PSetLighting = PART.SetRoll, PART.SetRollDelta, PART.SetColor, PART.SetLighting
local PSetGravity, PSetAirResistance = PART.SetGravity, PART.SetAirResistance
local PSetStartLength, PSetEndLength, PSetVelocityScale = PART.SetStartLength, PART.SetEndLength, PART.SetVelocityScale
local ParticleEmitter, FrameNumber, IsValid, GetViewEntity = ParticleEmitter, FrameNumber, IsValid, GetViewEntity
-- l'heure sans prediction : ses propres tirs partent pendant la prediction, ou CurTime() a un ping d'avance (une particule morte
-- aurait encore ete deplacee pendant ce temps)
local UnPredictedCurTime = UnPredictedCurTime
local hasard, sin, cos, tan, abs, max, min, sqrt, ceil, floor = math.random, math.sin, math.cos, math.tan, math.abs, math.max, math.min, math.sqrt, math.ceil, math.floor
local puissance = math.pow
local RAD = math.pi / 180
local setmetatable = setmetatable
local TraceLine = util.TraceLine

-- place de la bouche du canon (position + matrice de rotation en nombres), lue une fois par arme, par image et par phase
local tBouches = setmetatable({}, {__mode = "k"}) -- [arme ou bras] = { [attache] = bouche }

local function Bouche(ent, att, cle)
	local t = tBouches[ent]

	if not t then
		t = {}
		tBouches[ent] = t
	end

	local b = t[att]

	if not b then
		b = {cle = -1, ok = false}
		t[att] = b
	end

	if b.cle ~= cle then
		b.cle = cle
		local a = GetAttachment(ent, att)
		b.ok = a ~= nil

		if a then
			b.x, b.y, b.z = Lire(a.Pos)
			local p, y, r = LireAngle(a.Ang)
			p, y, r = p * RAD, y * RAD, r * RAD
			local sp, cp, sy, cy, sr, cr = sin(p), cos(p), sin(y), cos(y), sin(r), cos(r)
			-- colonnes : avant, gauche, haut (axes X, Y, Z de LocalToWorld)
			b.ax, b.ay, b.az = cp * cy, cp * sy, -sp
			b.gx, b.gy, b.gz = sr * sp * cy - cr * sy, sr * sp * sy + cr * cy, sr * cp
			b.hx, b.hy, b.hz = cr * sp * cy + sr * sy, cr * sp * sy - sr * cy, cr * cp
		end
	end

	return b.ok and b or nil
end

local tTirs, nTirs = {}, 0 -- tirs en cours : tables reutilisees d'un tir a l'autre
local tLibres, nLibres = {}, 0
local vA = Vector()

local iFlammes = -1

hook.Add("PreDrawEffects", "TFAFlammes", function()
	if nTirs == 0 then return end

	local image = FrameNumber() -- une fois par image, meme si une camera redessine la scene
	if image == iFlammes then return end
	iFlammes = image

	local moi = LocalPlayer()
	local w = moi:GetActiveWeapon()
	-- lunette plein ecran : comme avant, les particules ne suivent plus le canon (on ne le voit pas)
	local lunette = IsValid(w) and w.IsCurrentlyScoped and w:IsCurrentlyScoped() or false
	local t, dt, cle = UnPredictedCurTime(), FrameTime(), image * 2 + 1
	local tdt = t + dt
	local i = 1

	while i <= nTirs do
		local tir = tTirs[i]
		local ent = tir.ent

		if t >= tir.fin or not IsValid(ent) then
			tTirs[i] = tTirs[nTirs]
			tTirs[nTirs] = nil
			nTirs = nTirs - 1
			tir.ent = nil

			if nLibres < 24 then
				nLibres = nLibres + 1
				tLibres[nLibres] = tir
			end
		else
			i = i + 1

			if not lunette and tir.ns > 0 then
				local b = Bouche(ent, tir.att, cle)
				local porteur = GetOwner(ent)

				if b and IsValid(porteur) then
					local px, py, pz = b.x, b.y, b.z
					local ax, ay, az, gx, gy, gz, hx, hy, hz = b.ax, b.ay, b.az, b.gx, b.gy, b.gz, b.hx, b.hy, b.hz
					-- vitesse du porteur : seulement a la premiere image (chez les autres, la moitie reste dans le decalage)
					local ex, ey, ez, part = 0, 0, 0, 1

					if not tir.vu then
						tir.vu = true
						ex, ey, ez = Lire(GetVelocity(porteur))
						local k = dt * 1.1
						ex, ey, ez = ex * k, ey * k, ez * k
						if not tir.bras then part = 0.5 end
					end

					local s = tir.s

					for j = 1, tir.ns, 8 do
						if tdt < s[j + 7] then -- encore en vie apres cette image
							local ox, oy, oz = s[j + 1], s[j + 2], s[j + 3]
							local dx, dy, dz = s[j + 4] * dt, s[j + 5] * dt, s[j + 6] * dt
							Ecrire(vA, px + ax * ox + gx * oy + hx * oz + dx + ex, py + ay * ox + gy * oy + hy * oz + dy + ey, pz + az * ox + gz * oy + hz * oz + dz + ez)
							PSetPos(s[j], vA)
							dx, dy, dz = dx + ex * part, dy + ey * part, dz + ez * part
							s[j + 1] = ox + ax * dx + ay * dy + az * dz
							s[j + 2] = oy + gx * dx + gy * dy + gz * dz
							s[j + 3] = oz + hx * dx + hy * dy + hz * dz
						end
					end
				end
			end

			-- etincelles : vitesse qui derive au hasard (meme calcul qu'avant, sans objet cree)
			local e = tir.e
			local racine = sqrt(dt)

			for j = 1, tir.ne, 8 do
				if tdt < e[j + 7] then
					local vx, vy, vz = e[j + 1], e[j + 2], e[j + 3]
					local elan = sqrt(vx * vx + vy * vy + vz * vz) * 12
					local rx, ry, rz = e[j + 4], e[j + 5], e[j + 6]

					if not rx then
						rx, ry, rz = (hasard() * 2 - 1) * elan, (hasard() * 2 - 1) * elan, (hasard() * 2 - 1) * elan
					end

					elan = elan * racine
					rx, ry, rz = rx + (hasard() * 2 - 1) * elan, ry + (hasard() * 2 - 1) * elan, rz + (hasard() * 2 - 1) * elan
					local k = tir.taille * dt
					vx, vy, vz = vx + rx * k, vy + ry * k, vz + rz * k
					e[j + 1], e[j + 2], e[j + 3], e[j + 4], e[j + 5], e[j + 6] = vx, vy, vz, rx, ry, rz
					Ecrire(vA, vx, vy, vz)
					PSetVelocity(e[j], vA)
				end
			end
		end
	end
end)

-- Un autre joueur tire : le voit-on ? Rend oui / non et la distance apparente (zoom compris).
local rVue = {}
local tVue = {start = Vector(), endpos = Vector(), mask = MASK_OPAQUE, collisiongroup = COLLISION_GROUP_WORLD, output = rVue}

function TFA.Particles.TirVisible(porteur)
	local vue, axe = TFA.SunsetVuePos, TFA.SunsetVueAng
	if not vue then return true, 0 end

	local x, y, z = Lire(vue)
	local dx, dy, dz = Lire(porteur:EyePos())
	dx, dy, dz = dx - x, dy - y, dz - z
	local d = sqrt(dx * dx + dy * dy + dz * dz)

	if d > 200 then
		local ax, ay, az = Lire(axe:Forward())
		if dx * ax + dy * ay + dz * az < d * 0.15 then return false, d end -- plus de 80 degres de cote, ou derriere

		if d > 300 then
			-- un mur du decor juste devant le tireur (24 u de marge) ? Les props poses dans la map ne comptent pas (grillages, arbres)
			local k = 1 - 24 / d
			Ecrire(tVue.start, x, y, z)
			Ecrire(tVue.endpos, x + dx * k, y + dy * k, z + dz * k)
			TraceLine(tVue)
			if rVue.HitWorld and not rVue.StartSolid and not rVue.HitNoDraw and rVue.HitTexture ~= "**studio**" then return false, d end
		end
	end

	return true, d * tan(min(TFA.SunsetFOV or 90, 140) * 0.5 * RAD)
end

local function Suivre(tir, p, ox, oy, oz, vx, vy, vz, fin)
	local s, n = tir.s, tir.ns
	s[n + 1], s[n + 2], s[n + 3], s[n + 4], s[n + 5], s[n + 6], s[n + 7], s[n + 8] = p, ox, oy, oz, vx, vy, vz, fin
	tir.ns = n + 8
end

local VIDE, G_FUMEE, G_GAZ = Vector(), Vector(0, 0, 60), Vector(0, 0, 40)
local SX, SXC, SF, SFC, SH = "effects/muzzleflashx_nemole", "effects/muzzleflashx_nemole_w", "effects/scotchmuzzleflash4", "effects/scotchmuzzleflashw", "effects/scotchmuzzleflash1"

--[[ Dessine une flamme.
	p : reglages (Life, XFlashSize, FlashSize, SmokeSize, SparkSize, HeatSize, Color, ColorSprites) ; arme, att : bouche du canon ;
	origine, normale : a defaut d'attache ; loin : distance apparente du tir d'un autre joueur (nil = tout dessiner).
	Rend la position et la direction. ]]
function TFA.Particles.Flammes(p, arme, att, origine, normale, loin)
	local moi = LocalPlayer()
	local porteur = GetOwner(arme)
	local suivi, dir = arme, nil

	if IsValid(porteur) then
		if porteur == moi and not moi:ShouldDrawLocalPlayer() then
			suivi = GetTable(arme).OwnerViewModel
			if not IsValid(suivi) then return end
		else
			dir = porteur:EyeAngles():Forward()
		end
	else
		porteur = moi
	end

	dir = dir or normale

	local b = Bouche(suivi, att, FrameNumber() * 2)
	local pos = b and Vector(b.x, b.y, b.z) or origine
	local x, y, z = Lire(pos)
	local dx, dy, dz = Lire(dir)
	local halo = abs(dir:Dot(GetViewEntity():EyeAngles():Forward()))
	local halo2 = halo * 0.8 + 0.2
	local avx, avy, avz = Lire(GetVelocity(porteur))
	avx, avy, avz = avx * 0.05, avy * 0.05, avz * 0.05
	local ft, t = FrameTime(), UnPredictedCurTime()
	local sens = 1 - hasard(0, 1) * 2
	local vie, fs = p.Life, p.FlashSize
	local couleur, cr, cg, cb = p.ColorSprites, 255, 255, 255
	if couleur then cr, cg, cb = p.Color.r, p.Color.g, p.Color.b end

	-- part des sprites gardee : tout pour soi et jusqu'a 600 u ; au-dela ni etincelles ni fumee, puis la moitie des sprites
	local part, petits = 1, 1

	if loin then
		if loin > 1200 then part, petits = 0.5, 0
		elseif loin > 600 then petits = 0
		elseif loin > 250 then petits = 0.5 end
	end

	local tir

	if nLibres > 0 then
		tir = tLibres[nLibres]
		tLibres[nLibres] = nil
		nLibres = nLibres - 1
	else
		tir = {s = {}, e = {}}
	end

	tir.ns, tir.ne, tir.ent, tir.att, tir.bras, tir.vu, tir.taille = 0, 0, suivi, att, suivi ~= arme, false, p.SparkSize
	tir.fin = t + vie * 1.1
	nTirs = nTirs + 1
	tTirs[nTirs] = tir

	-- decalages par rapport a la bouche : le depart (un peu en avant, selon la vitesse du porteur) et la direction du tir
	local lx, ly, lz, ldx, ldy, ldz

	if b then
		local ox, oy, oz = avx * ft, avy * ft, avz * ft
		lx, ly, lz = b.ax * ox + b.ay * oy + b.az * oz, b.gx * ox + b.gy * oy + b.gz * oz, b.hx * ox + b.hy * oy + b.hz * oz
		ldx, ldy, ldz = b.ax * dx + b.ay * dy + b.az * dz, b.gx * dx + b.gy * dy + b.gz * dz, b.hx * dx + b.hy * dy + b.hz * dz
	end

	local em = ParticleEmitter(pos)
	local depart = Vector(x + avx * ft, y + avy * ft, z + avz * ft)

	-- croix de feu, un tir sur deux en grand
	local tSuivi = GetTable(suivi)
	local croix = 1 - (tSuivi.XTick or 0)
	tSuivi.XTick = croix
	local xs = p.XFlashSize

	if xs > 0 and b then
		local grande = croix == 1
		local e = grande and xs or fs
		local q = Ajouter(em, couleur and SXC or SX, VIDE) -- posee sur la bouche a la premiere image

		if q then
			local vx, vy, vz = dx * 4 * e, dy * 4 * e, dz * 4 * e
			Ecrire(vA, vx, vy, vz)
			PSetVelocity(q, vA)
			PSetDieTime(q, vie / 2)
			PSetStartAlpha(q, 200 + 55 * hasard())
			PSetEndAlpha(q, 0)
			e = e * halo2
			PSetStartSize(q, (grande and 3 or 0.6) * e)
			PSetEndSize(q, (grande and 15 or 1.8) * e)
			local r = (hasard() * 20 - 10) * 3.14 / 180
			PSetRoll(q, r)
			PSetRollDelta(q, r / 5)
			PSetColor(q, cr, cg, cb)
			PSetLighting(q, false)
			PSetGravity(q, VIDE)
			Suivre(tir, q, lx, ly, lz, vx, vy, vz, t + vie / 2)
		end
	end

	-- langue de feu, le long du canon
	local n = floor(fs * 8 + 0.5)
	if part < 1 then n = max(1, floor(n * part + 0.5)) end
	local pas = n > 0 and puissance(1 / n * 0.9, 0.8) or 0
	local sprite, vie2 = couleur and SFC or SF, vie * 0.75

	for i = 1, n do
		local q = Ajouter(em, sprite, depart)

		if q then
			local k = 300 * (0.2 + (i / n) * 0.8) * fs
			local vx, vy, vz = dx * k, dy * k, dz * k
			Ecrire(vA, vx, vy, vz)
			PSetVelocity(q, vA)
			PSetDieTime(q, vie2)
			PSetStartAlpha(q, 128 + 127 * hasard())
			PSetEndAlpha(q, 0)
			k = (1 + (n - i) * pas) * fs
			PSetStartSize(q, 1.25 * (1 + 0.5 * hasard()) * k)
			PSetEndSize(q, 6 * (0.75 + 0.25 * hasard()) * k)
			PSetRoll(q, hasard() * 360 * RAD)
			PSetRollDelta(q, (15 + 15 * hasard()) * RAD * sens)
			PSetColor(q, cr, cg, cb)
			PSetLighting(q, false)
			PSetGravity(q, VIDE)
			if b then Suivre(tir, q, lx, ly, lz, vx, vy, vz, t + vie2) end
		end
	end

	-- boule de lumiere qui grossit sur place
	Ecrire(vA, dx * 6 * fs + 1.05 * avx, dy * 6 * fs + 1.05 * avy, dz * 6 * fs + 1.05 * avz)
	local eclat = part < 1 and 1 / part or 1

	for _ = 1, n do
		local q = Ajouter(em, SH, depart)

		if q then
			PSetVelocity(q, vA)
			PSetDieTime(q, vie)
			PSetStartAlpha(q, min(255, (40 + 100 * hasard()) * eclat))
			PSetEndAlpha(q, 0)
			PSetStartSize(q, 2 * (1 + 0.5 * hasard()) * fs)
			PSetEndSize(q, 20 * (0.5 + 0.5 * hasard()) * fs)
			PSetRoll(q, hasard() * 360 * RAD)
			PSetRollDelta(q, (30 + 30 * hasard()) * RAD * sens)
			PSetColor(q, cr, cg, cb)
			PSetLighting(q, false)
			PSetGravity(q, VIDE)
		end
	end

	-- lueur le long du canon : invisible de face (transparence selon l'angle de vue)
	n = ceil(fs * 3)

	if part == 1 or halo < 0.95 then
		for i = 1, n do
			Ecrire(vA, x + dx * 0.9 * i, y + dy * 0.9 * i, z + dz * 0.9 * i)
			local q = Ajouter(em, SH, vA)

			if q then
				local k = max(12 - 12 / n * i * 0.5, 1) * fs
				PSetDieTime(q, vie2)
				PSetStartAlpha(q, 255 * (1 - halo))
				PSetEndAlpha(q, 0)
				PSetStartSize(q, k * 0.2)
				PSetEndSize(q, k * 0.6)
				PSetRoll(q, hasard() * 360 * RAD)
				PSetRollDelta(q, (15 + 15 * hasard()) * RAD * sens)
				PSetColor(q, cr, cg, cb)
				PSetLighting(q, false)
				PSetVelocity(q, VIDE)
				PSetGravity(q, VIDE)
				if b then Suivre(tir, q, ldx * 0.9 * i, ldy * 0.9 * i, ldz * 0.9 * i, 0, 0, 0, t + vie2) end
			end
		end
	end

	if petits > 0 and TFA.GetMZFSmokeEnabled() then
		local fu = p.SmokeSize

		for _ = 0, floor(ceil(fu * 6) * petits) do
			local k = 3 + 11 * hasard()
			Ecrire(vA, x + dx * k, y + dy * k, z + dz * k)
			local q = Ajouter(em, "particles/smokey", vA)

			if q then
				k = (35 + 15 * hasard()) * fu
				Ecrire(vA, (hasard() * 2 - 1) * 10 * fu + dx * k + 1.05 * avx, (hasard() * 2 - 1) * 10 * fu + dy * k + 1.05 * avy, (hasard() * 2 - 1) * 10 * fu + dz * k + 1.05 * avz)
				PSetVelocity(q, vA)
				PSetDieTime(q, (0.6 + 0.4 * hasard()) * vie * 6)
				PSetStartAlpha(q, 12 + 12 * hasard())
				PSetEndAlpha(q, 0)
				PSetStartSize(q, (5 + 2 * hasard()) * fu)
				PSetEndSize(q, (15 + 5 * hasard()) * fu)
				PSetRoll(q, hasard() * 360 * RAD)
				PSetRollDelta(q, hasard() * 1.6 - 0.8)
				PSetLighting(q, true)
				PSetAirResistance(q, 20)
				PSetGravity(q, G_FUMEE)
				PSetColor(q, 255, 255, 255)
			end
		end
	end

	if petits > 0 then
		local e, ne, ta = tir.e, 0, p.SparkSize

		for _ = 0, floor(floor(hasard(8, 12) * ta + 0.5) * petits) do
			local q = Ajouter(em, "effects/yellowflare", pos)

			if q then
				local vx = (hasard() * 2 - 1) * 30 * ta + 1.15 * avx
				local vy = (hasard() * 2 - 1) * 30 * ta + 1.15 * avy
				local vz = (hasard() * 2 - 1) * 30 * ta + 1.15 * avz
				local l = sqrt(vx * vx + vy * vy + vz * vz)
				local recul = l > 0 and max(-(vx * dx + vy * dy + vz * dz) / l, 0) or 0
				local k = (80 + 20 * hasard()) * (1 - recul) * ta
				vx, vy, vz = vx + dx * k, vy + dy * k, vz + dz * k
				Ecrire(vA, vx, vy, vz)
				PSetVelocity(q, vA)
				local v = vie * (0.9 + 0.2 * hasard())
				PSetDieTime(q, v)
				PSetStartAlpha(q, 255)
				PSetEndAlpha(q, 0)
				PSetStartSize(q, 0.6)
				PSetEndSize(q, 1)
				PSetRoll(q, hasard() * 360 * RAD)
				PSetGravity(q, VIDE)
				PSetAirResistance(q, 1)
				PSetStartLength(q, 0.1)
				PSetEndLength(q, 0.05)
				if couleur then PSetColor(q, cr, cg, cb) else PSetColor(q, 255, hasard(192, 225), hasard(140, 192)) end
				PSetVelocityScale(q, true)
				e[ne + 1], e[ne + 2], e[ne + 3], e[ne + 4], e[ne + 5], e[ne + 6], e[ne + 7], e[ne + 8] = q, vx, vy, vz, false, false, false, t + v
				ne = ne + 8
			end
		end

		tir.ne = ne
	end

	if petits == 1 and TFA.GetGasEnabled() then
		local q = Ajouter(em, "sprites/heatwave", pos + dir * 2)

		if q then
			local h = p.HeatSize
			Ecrire(vA, dx * 25 * h + 1.05 * avx, dy * 25 * h + 1.05 * avy, dz * 25 * h + 1.05 * avz)
			PSetVelocity(q, vA)
			PSetDieTime(q, vie)
			PSetStartAlpha(q, 200 + 25 * hasard())
			PSetEndAlpha(q, 0)
			PSetStartSize(q, (3 + 2 * hasard()) * h)
			PSetEndSize(q, (8 + 4 * hasard()) * h)
			PSetRoll(q, hasard() * 360)
			PSetRollDelta(q, hasard() * 4 - 2)
			PSetAirResistance(q, 5)
			PSetGravity(q, G_GAZ)
			PSetColor(q, 255, 255, 255)
		end
	end

	Finir(em)

	return pos, dir
end

--[[ Flamme par son nom d'effet, sans passer par util.Effect (pas d'entite effet, pas de table recopiee a chaque tir).
	Rend faux si cet effet n'est pas une flamme de la base : l'appelant garde alors util.Effect. ]]
local tFlammes = {} -- [nom d'effet] = modele de l'effet, ou false

function TFA.Particles.Flamme(nom, arme, att, loin)
	nom = TFA.Effects.GetOverride(nom)
	local p = tFlammes[nom]

	if p == nil then
		p = effects and effects.Create and effects.Create(nom) or false
		if p and not (p.SunsetFlamme and p.Init == p.SunsetInit) then p = false end
		tFlammes[nom] = p
	end

	if not p then return false end
	if not IsFirstTimePredicted() and IsValid(GetPredictionPlayer()) then return true end -- commande rejouee : comme util.Effect

	local porteur = GetOwner(arme)
	if p.SunsetPreparer then p:SunsetPreparer(arme) end
	local pos, dir = TFA.Particles.Flammes(p, arme, att, porteur:GetShootPos(), porteur:EyeAngles():Forward(), loin)
	if p.SunsetApres and pos then p:SunsetApres(pos, dir) end

	return true
end

