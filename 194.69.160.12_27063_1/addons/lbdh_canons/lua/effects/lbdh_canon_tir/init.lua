-- oink.industries
-- lua source: addons/lbdh_canons/lua/effects/lbdh_canon_tir/init.lua
-- Effet de tir LBDH (addon lbdh_canons) : flamme, fumée de bouche, souffle latéral du frein
-- de bouche, poussière au sol teintée selon la matière, onde, éclairage. Le recul de la pièce et
-- le tremblement des vues sont dans lbdh_canons/cl_recul.lua (joués même sans visuel).
-- Lancé par LBDH_CANONS.EffetTir (cl_tir.lua). Données :
--   Origin = bouche, Normal = axe du tir, Scale = échelle du calibre,
--   Flags = 1 frein | 2 sol | 4 onde | 8 fumée longue, Magnitude = palier (0 complet .. 3 lueur seule),
--   Radius = variante (1 A, 2 B, 3 C), Color = famille (1 AT, 2 obusier, 3 mortier, 5 lance-roquettes),
--   MaterialIndex = poussière x10, Entity + Attachment = bouche (fumée du tube, C),
--   HitBox = signature de la pièce (C.SignaturesParIndex, 0 = aucune) : couches propres à chaque canon.
-- Matériaux UnlitGeneric / Refract du jeu de base seulement (jamais de SpriteCard dans un émetteur Lua).

local math, util, bit = math, util, bit
local Vector, VectorRand, Lerp, CurTime, IsValid = Vector, VectorRand, Lerp, CurTime, IsValid

local FLAMMES = { "effects/muzzleflash1", "effects/muzzleflash2", "effects/muzzleflash3", "effects/muzzleflash4" }
local FLAMMECHES = { "sprites/flamelet1", "sprites/flamelet2", "sprites/flamelet3", "sprites/flamelet4", "sprites/flamelet5" }
local BOULES = { "effects/fire_cloud1", "effects/fire_cloud2" }
local BRAISES = { "effects/fire_embers1", "effects/fire_embers2", "effects/fire_embers3" }
local DEBRIS = { "particle/particle_debris_01", "particle/particle_debris_02" }
local LUEUR = "sprites/light_glow02_add"
local ONDE = "particle/warp1_warp"
local function fumee() return string.format("particle/smokesprites_%04d", math.random(1, 16)) end

-- Base par famille, à l'échelle 1 (les nombres sont multipliés par l'échelle et par la variante)
local FAMILLES = {
	[1] = { -- antichar
		flamme = 10, flamme_t = { 18, 40 }, flamme_long = 1.0,
		fumee = 10, fumee_vie = { 3, 5 }, fumee_v = { 700, 900 }, fumee_t = { 8, 140 }, fumee_grav = 0,
		anneau = 20, lents = 6, lumiere = 300,
	},
	[2] = { -- obusier : flamme plus large, fumée blanchâtre qui sort puis dérive bas
		flamme = 14, flamme_t = { 30, 70 }, flamme_long = 1.3,
		fumee = 16, fumee_vie = { 6, 10 }, fumee_v = { 500, 800 }, fumee_t = { 12, 180 }, fumee_grav = 40,
		anneau = 24, lents = 8, lumiere = 380,
	},
	[3] = { -- mortier : petite flamme vers le haut, bouffée courte
		flamme = 4, flamme_t = { 10, 24 }, flamme_long = 0.6,
		fumee = 5, fumee_vie = { 2, 3 }, fumee_v = { 250, 400 }, fumee_t = { 6, 80 }, fumee_grav = 10,
		anneau = 10, lents = 2, lumiere = 160,
	},
	[5] = { -- lance-roquettes : départ de roquette, gros jet de fumée vers l'arrière
		flamme = 3, flamme_t = { 14, 30 }, flamme_long = 0.6,
		fumee = 4, fumee_vie = { 2, 3 }, fumee_v = { 300, 500 }, fumee_t = { 8, 70 }, fumee_grav = 10,
		arriere = 10, anneau = 12, lents = 4, lumiere = 200,
	},
}

-- Teinte de la poussière selon la matière touchée ; meuble = terre qui vole
local function teinteSol(mt)
	if mt == MAT_SAND then return 196, 178, 140, true end
	if mt == MAT_SNOW then return 236, 238, 242, true end
	if mt == MAT_GRASS or mt == MAT_FOLIAGE then return 118, 108, 82, true end
	if mt == MAT_DIRT then return 128, 108, 84, true end
	if mt == MAT_SLOSH then return 205, 210, 215, false end
	if mt == MAT_WOOD then return 130, 115, 95, false end
	if mt == MAT_CONCRETE or mt == MAT_TILE then return 150, 148, 145, false end
	if mt == MAT_METAL or mt == MAT_GRATE or mt == MAT_VENT then return 140, 140, 138, false end
	return 135, 120, 100, true
end

local function rnd(t) return math.Rand(t[1], t[2]) end

function EFFECT:Init(data)
	local C = LBDH_CANONS
	if not C or not C.VariantesParIndex then return end

	local pos = data:GetOrigin()
	local dir = data:GetNormal()
	if dir:LengthSqr() < 0.01 then dir = Vector(1, 0, 0) end
	dir:Normalize()
	local s = math.Clamp(data:GetScale(), 0.1, 3)
	local flags = data:GetFlags()
	local palier = math.Round(data:GetMagnitude())
	local v = C.VariantesParIndex[math.Round(data:GetRadius())] or C.Variantes.B
	local F = FAMILLES[data:GetColor()] or FAMILLES[1]
	local poussiere = data:GetMaterialIndex() / 10
	if poussiere <= 0 then poussiere = 1 end
	local ent = data:GetEntity()
	local frein = bit.band(flags, 1) ~= 0
	local auSol = bit.band(flags, 2) ~= 0
	local onde = bit.band(flags, 4) ~= 0
	local longue = bit.band(flags, 8) ~= 0
	local reduit = palier >= 1
	local S = C.SignaturesParIndex and C.SignaturesParIndex[data:GetHitBox()] or {}

	-- éclairage du lieu : teinte des fumées, et nuit (0..1) pour la flamme et la lumière
	local lc = render.GetLightColor(pos)
	local cr = math.Clamp(lc.x, 0, 1) * 0.8 + 0.2
	local cg = math.Clamp(lc.y, 0, 1) * 0.8 + 0.2
	local cb = math.Clamp(lc.z, 0, 1) * 0.8 + 0.2
	local nuit = C.NuitForcee or (1 - math.Clamp((lc.x + lc.y + lc.z) / 3 * 2.5, 0, 1))
	local alphaF = 255 * Lerp(nuit, v.flamme_jour, v.flamme_nuit)
	local ft = v.fumee_teinte
	local vent = Vector(C.VENT[1], C.VENT[2], C.VENT[3]) * (F.vent or 1)

	local em = ParticleEmitter(pos, false)
	if not em then return end
	local ang = dir:Angle()
	local droite = ang:Right()

	-- Lueur (toujours, à tout palier ; plus grande de loin pour rester lisible)
	do
		local k = palier >= 2 and 3 or 1
		local pt = em:Add(LUEUR, pos + dir * 10 * s)
		if pt then
			pt:SetDieTime(0.05 * v.flamme_vie)
			pt:SetStartAlpha(math.min(255, alphaF + 40))
			pt:SetEndAlpha(0)
			pt:SetStartSize(110 * s * k * math.max(v.flamme, 0.6) * (S.eclair or 1))
			pt:SetEndSize(20 * s * k)
			if S.blanc then pt:SetColor(225, 235, 255) else pt:SetColor(255, 210, 160) end
		end
	end
	if palier >= 3 then em:Finish() return end

	-- Fumée de bouche (palier 2 : 3 fumées seulement)
	local function fumeeBouche(n)
		local vieMax = F.fumee_vie[2] * (longue and 1.2 or 1) * 1.3
		n = C.Reserver(n, vieMax)
		for i = 1, n do
			local pt = em:Add(fumee(), pos + dir * math.Rand(0, 30) * s)
			if pt then
				pt:SetDieTime(rnd(F.fumee_vie) * (longue and 1.2 or 1) * math.Rand(0.9, 1.1) * (v.lents_vie > 1 and 1.15 or 1))
				pt:SetVelocity(dir * rnd(F.fumee_v) * math.Rand(0.35, 1) * (0.6 + 0.4 * s) + VectorRand() * 60 * s)
				pt:SetAirResistance(250)
				pt:SetGravity(vent + Vector(0, 0, F.fumee_grav))
				pt:SetStartAlpha(v.fumee_alpha * math.Rand(0.7, 1))
				pt:SetEndAlpha(0)
				pt:SetStartSize(F.fumee_t[1] * s)
				pt:SetEndSize(F.fumee_t[2] * s * math.Rand(0.7, 1.2))
				pt:SetRoll(math.Rand(0, 360))
				pt:SetRollDelta(math.Rand(-0.3, 0.3))
				pt:SetColor(ft * cr, ft * cg, ft * cb)
			end
		end
	end
	if palier == 2 then
		fumeeBouche(3)
		em:Finish()
		return
	end

	-- Flamme
	local nF = math.Clamp(math.Round(F.flamme * s * v.flamme), 2, 24)
	for i = 1, nF do
		local u = math.Rand(0, 1) ^ 1.5
		local pt = em:Add(FLAMMES[math.random(1, 4)], pos + dir * u * 60 * s * F.flamme_long + VectorRand() * 2 * s)
		if pt then
			pt:SetDieTime(0.06 * v.flamme_vie * F.flamme_long)
			pt:SetStartAlpha(alphaF)
			pt:SetEndAlpha(0)
			pt:SetStartSize(rnd(F.flamme_t) * s * v.flamme * (1 - u * 0.5))
			pt:SetEndSize(rnd(F.flamme_t) * s * 0.3)
			pt:SetRoll(math.Rand(0, 360))
			pt:SetColor(255, math.random(215, 235), math.random(160, 190))
			pt:SetVelocity(dir * math.Rand(200, 600) * s)
		end
	end

	-- Boule de feu (variante C, gros calibres)
	if (v.boule_feu or 0) > 0 and s >= 0.8 and not reduit then
		for i = 1, 3 do
			local pt = em:Add(BOULES[math.random(1, 2)], pos + dir * math.Rand(20, 60) * s)
			if pt then
				pt:SetDieTime(math.Rand(0.18, 0.28))
				pt:SetStartAlpha(math.min(220, alphaF))
				pt:SetEndAlpha(0)
				pt:SetStartSize(30 * s)
				pt:SetEndSize(110 * s * math.Rand(0.8, 1.2))
				pt:SetRoll(math.Rand(0, 360))
				pt:SetColor(255, 190, 130)
				pt:SetVelocity(dir * math.Rand(300, 700) * s)
				pt:SetAirResistance(200)
			end
		end
	end

	-- Lumière dynamique (de jour presque rien en A ; de nuit, l'éclair éclaire l'emplacement)
	local brillance = 4 * Lerp(nuit, v.lumiere, v.lumiere_nuit)
	if brillance > 0.3 then
		local dl = DynamicLight(IsValid(ent) and ent:EntIndex() or (8192 + math.random(0, 63)))
		if dl then
			dl.pos = pos + dir * 20 * s
			dl.r, dl.g, dl.b = 255, 190, 120
			dl.brightness = brillance
			-- les champs d'une DynamicLight ne se relisent pas (dl.Size rend nil) : taille gardée en local
			local taille = F.lumiere * s * (v.lumiere > 1 and 1.4 or 1)
			dl.Size = taille
			dl.Decay = taille / 0.08
			dl.DieTime = CurTime() + 0.08 * v.flamme_vie
		end
	end

	fumeeBouche(math.Round(F.fumee * s * v.fumee * (S.fumee or 1) * (reduit and 0.5 or 1)))

	-- Lance-roquettes : jet de fumée vers l'arrière
	if F.arriere then
		local n = C.Reserver(math.Round(F.arriere * s * v.fumee * (reduit and 0.5 or 1)), 7 * v.lents_vie)
		for i = 1, n do
			local pt = em:Add(fumee(), pos - dir * math.Rand(10, 40) * s)
			if pt then
				pt:SetDieTime(math.Rand(4, 7) * v.lents_vie)
				pt:SetVelocity(-dir * math.Rand(400, 900) + VectorRand() * 80)
				pt:SetAirResistance(200)
				pt:SetGravity(vent + Vector(0, 0, 12))
				pt:SetStartAlpha(math.min(255, v.fumee_alpha + 30))
				pt:SetEndAlpha(0)
				pt:SetStartSize(20 * s)
				pt:SetEndSize(200 * s * math.Rand(0.8, 1.2))
				pt:SetRoll(math.Rand(0, 360))
				pt:SetRollDelta(math.Rand(-0.3, 0.3))
				pt:SetColor(ft * cr, ft * cg, ft * cb)
			end
		end
	end

	-- Frein de bouche à deux chambres : deux jets sur les côtés, un peu vers l'arrière (TM-E 30-451)
	if frein then
		local nJ = math.Round((reduit and 3 or 6) * v.frein * (S.frein or 1))
		for side = -1, 1, 2 do
			local jet = (droite * side - dir * 0.25):GetNormalized()
			local depart = pos - dir * 4 * s
			local n = C.Reserver(nJ, 3)
			for i = 1, n do
				local pt = em:Add(fumee(), depart + jet * math.Rand(0, 10) * s)
				if pt then
					pt:SetDieTime(math.Rand(1.5, 3))
					pt:SetVelocity(jet * 900 * math.Rand(0.5, 1) * (0.6 + 0.4 * s) + VectorRand() * 80 + dir * math.Rand(0, 150))
					pt:SetAirResistance(300)
					pt:SetGravity(vent + Vector(0, 0, 10))
					pt:SetStartAlpha(math.min(255, v.fumee_alpha * 1.1))
					pt:SetEndAlpha(0)
					pt:SetStartSize(10 * s)
					pt:SetEndSize(math.Rand(70, 100) * s)
					pt:SetRoll(math.Rand(0, 360))
					pt:SetColor(ft * cr, ft * cg, ft * cb)
				end
			end
			if not reduit then
				for i = 1, math.Round(v.flammeches or 0) do
					local pt = em:Add(FLAMMECHES[math.random(1, 5)], depart)
					if pt then
						pt:SetDieTime(0.08 * v.flamme_vie)
						pt:SetVelocity(jet * math.Rand(300, 600))
						pt:SetStartAlpha(alphaF)
						pt:SetEndAlpha(0)
						pt:SetStartSize(10 * s)
						pt:SetEndSize(30 * s * v.flamme)
						pt:SetRoll(math.Rand(0, 360))
						pt:SetColor(255, 220, 170)
					end
				end
			end
		end
	end

	-- Souffle au sol : anneau rapide pondéré vers l'avant (et vers les côtés avec un frein), nuages lents
	local tr
	if auSol then
		tr = util.TraceLine({ start = pos, endpos = pos - Vector(0, 0, 400), mask = MASK_SOLID_BRUSHONLY })
	end
	local meuble = false
	if tr and tr.Hit then
		local force = 1 - tr.Fraction * 0.7
		local r, g, b
		r, g, b, meuble = teinteSol(tr.MatType)
		r, g, b = r * cr, g * cg, b * cb
		local hp = tr.HitPos + tr.HitNormal * 4
		local avantH = Vector(dir.x, dir.y, 0)
		local lh = avantH:Length()
		if lh > 0.05 then avantH:Mul(1 / lh) else avantH = nil end
		local droiteH = Vector(droite.x, droite.y, 0)
		droiteH:Normalize()
		local kSol = math.sqrt(poussiere) * (meuble and 1 or 0.6)

		local kS = S.souffle_sol or 1
		local nA = math.Round(F.anneau * v.sol * kSol * kS * (reduit and 0.4 or 1))
		for i = 1, nA do
			local a = (i / math.max(nA, 1)) * math.pi * 2 + math.Rand(-0.15, 0.15)
			local h = Vector(math.cos(a), math.sin(a), 0)
			local w = 0.8
			if avantH then w = 0.35 + 0.65 * math.max(0, h:Dot(avantH)) end
			if frein then w = w + 0.5 * math.abs(h:Dot(droiteH)) end
			local pt = em:Add(fumee(), hp + h * math.Rand(0, 30) * s)
			if pt then
				pt:SetDieTime(math.Rand(0.6, 1.2) * (v.sol > 1.2 and 1.25 or 1))
				pt:SetVelocity(h * 2500 * w * force * math.Rand(0.7, 1.1) * (0.6 + 0.4 * s) * math.sqrt(kS) + Vector(0, 0, math.Rand(40, 160)))
				pt:SetAirResistance(450)
				pt:SetGravity(Vector(0, 0, -20))
				pt:SetStartAlpha(v.sol_alpha * force)
				pt:SetEndAlpha(0)
				pt:SetStartSize(40 * s)
				pt:SetEndSize(200 * s * math.Rand(0.8, 1.2))
				pt:SetRoll(math.Rand(0, 360))
				pt:SetRollDelta(math.Rand(-1, 1))
				pt:SetColor(r, g, b)
			end
		end

		-- nuages lents qui masquent la pièce plusieurs secondes (Bundesarchiv 183-J16445)
		local vieL = 8 * v.lents_vie
		local nL = C.Reserver(math.Round(F.lents * v.lents * kSol * (reduit and 0.5 or 1)), vieL)
		local mr, mg, mb = Lerp(0.3, r, ft * cr), Lerp(0.3, g, ft * cg), Lerp(0.3, b, ft * cb)
		for i = 1, nL do
			local base = hp + Vector(math.Rand(-80, 80), math.Rand(-80, 80), math.Rand(0, 20)) * s
			if avantH then base = base + avantH * math.Rand(0, 200) * s end
			local pt = em:Add(fumee(), base)
			if pt then
				pt:SetDieTime(math.Rand(5, 8) * v.lents_vie)
				pt:SetVelocity((avantH or VectorRand()) * math.Rand(60, 220) + Vector(math.Rand(-40, 40), math.Rand(-40, 40), math.Rand(5, 30)))
				pt:SetAirResistance(60)
				pt:SetGravity(vent + Vector(0, 0, 6))
				pt:SetStartAlpha(v.lents_alpha * force)
				pt:SetEndAlpha(0)
				pt:SetStartSize(60 * s)
				pt:SetEndSize(260 * s * math.Rand(0.8, 1.3))
				pt:SetRoll(math.Rand(0, 360))
				pt:SetRollDelta(math.Rand(-0.15, 0.15))
				pt:SetColor(mr, mg, mb)
			end
		end

		-- terre et gravillons projetés (sol meuble)
		if not reduit and meuble and (v.debris or 0) > 0 then
			for i = 1, math.Round(8 * v.debris * s * (S.debris or 1)) do
				local pt = em:Add(DEBRIS[math.random(1, 2)], hp)
				if pt then
					local h = avantH or VectorRand()
					pt:SetDieTime(math.Rand(1, 2))
					pt:SetVelocity(h * math.Rand(200, 600) + VectorRand() * 120 + Vector(0, 0, math.Rand(250, 600)))
					pt:SetGravity(Vector(0, 0, -600))
					pt:SetStartAlpha(255)
					pt:SetEndAlpha(0)
					pt:SetStartSize(math.Rand(1.5, 3.5) * s)
					pt:SetEndSize(1)
					pt:SetRoll(math.Rand(0, 360))
					pt:SetRollDelta(math.Rand(-5, 5))
					pt:SetColor(r * 0.6, g * 0.6, b * 0.6)
					pt:SetCollide(true)
					pt:SetBounce(0.25)
				end
			end
		end

		-- ===== signature : couches au sol =====
		local function nuageSol(base, vel, vie, t0, t1, alpha, rr, gg, bb, grav)
			local pt = em:Add(fumee(), base)
			if not pt then return end
			pt:SetDieTime(vie)
			pt:SetVelocity(vel)
			pt:SetAirResistance(120)
			pt:SetGravity(vent + Vector(0, 0, grav or 4))
			pt:SetStartAlpha(alpha)
			pt:SetEndAlpha(0)
			pt:SetStartSize(t0)
			pt:SetEndSize(t1 * math.Rand(0.8, 1.25))
			pt:SetRoll(math.Rand(0, 360))
			pt:SetRollDelta(math.Rand(-0.2, 0.2))
			pt:SetColor(rr, gg, bb)
		end
		local kR = reduit and 0.5 or 1
		-- rideau de poussière devant la pièce, qui la masque
		if S.voile and avantH then
			local vie = 7 * v.lents_vie
			for i = 1, C.Reserver(math.Round(S.voile * kSol * kR), vie * 1.2) do
				local base = hp + avantH * math.Rand(60, 420) * s + droiteH * math.Rand(-160, 160) * s
				nuageSol(base, avantH * math.Rand(60, 200) + Vector(0, 0, math.Rand(20, 70)), vie * math.Rand(0.8, 1.2),
					70 * s, 380 * s, math.min(255, v.lents_alpha * 1.3 * force), r, g, b, 3)
			end
		end
		-- poussière soulevée sous les jets du frein
		if S.poussiere_frein and frein then
			for side = -1, 1, 2 do
				for i = 1, C.Reserver(math.Round(S.poussiere_frein * kSol * kR * 0.5), 5) do
					local base = hp + droiteH * side * math.Rand(30, 160) * s
					if avantH then base = base + avantH * math.Rand(-20, 40) * s end
					nuageSol(base, droiteH * side * math.Rand(250, 600) + Vector(0, 0, math.Rand(30, 120)), math.Rand(3, 5),
						40 * s, 220 * s, v.sol_alpha * 0.9 * force, r, g, b, 2)
				end
			end
		end
		-- anneau ras du sol autour de la plaque (mortiers)
		if S.anneau_plaque then
			local n = math.Round(S.anneau_plaque * kSol * kR)
			for i = 1, n do
				local a = i / n * math.pi * 2 + math.Rand(-0.2, 0.2)
				local h = Vector(math.cos(a), math.sin(a), 0)
				local pt = em:Add(fumee(), hp + h * 10 * s)
				if pt then
					pt:SetDieTime(math.Rand(1.2, 2.2))
					pt:SetVelocity(h * math.Rand(700, 1100) * force + Vector(0, 0, math.Rand(10, 50)))
					pt:SetAirResistance(400)
					pt:SetGravity(Vector(0, 0, -10))
					pt:SetStartAlpha(v.sol_alpha * force)
					pt:SetEndAlpha(0)
					pt:SetStartSize(20 * s)
					pt:SetEndSize(120 * s * math.Rand(0.8, 1.2))
					pt:SetRoll(math.Rand(0, 360))
					pt:SetColor(r, g, b)
				end
			end
		end
		-- souffle arrière au sol (canon sans recul)
		if S.arriere_poussiere and avantH then
			local arr = hp - avantH * (S.arriere_dist or 40) * s
			for i = 1, C.Reserver(math.Round(S.arriere_poussiere * kSol * kR), 6) do
				local h = (-avantH + droiteH * math.Rand(-0.6, 0.6)):GetNormalized()
				nuageSol(arr + h * math.Rand(0, 60) * s, h * math.Rand(500, 1300) + Vector(0, 0, math.Rand(40, 160)), math.Rand(3.5, 6),
					50 * s, 300 * s, v.sol_alpha * force, r, g, b, 3)
			end
		end
	end

	-- ===== signature : couches à la bouche =====
	do
		local kR = reduit and 0.5 or 1
		local haut = ang:Up()
		-- longue langue de flamme fine dans l'axe
		if S.langue and not reduit then
			local n = math.Round(S.langue * v.flamme)
			local L = 70 * s * (S.langue_l or 1.5)
			for i = 1, n do
				local u = (i - 0.5) / n
				local pt = em:Add(FLAMMES[math.random(1, 4)], pos + dir * u * L)
				if pt then
					pt:SetDieTime(0.05 * v.flamme_vie)
					pt:SetStartAlpha(alphaF)
					pt:SetEndAlpha(0)
					pt:SetStartSize(26 * s * v.flamme * (1 - u * 0.75))
					pt:SetEndSize(6 * s)
					pt:SetRoll(math.Rand(0, 360))
					if S.blanc then pt:SetColor(235, 240, 255) else pt:SetColor(255, math.random(225, 245), math.random(180, 210)) end
					pt:SetVelocity(dir * math.Rand(400, 900) * s)
				end
			end
		end
		-- boules de feu (même hors variante C)
		if S.boule and not reduit then
			local bt = S.boule_t or 1
			for i = 1, math.Round(S.boule * math.max(v.flamme, 0.7)) do
				local pt = em:Add(BOULES[math.random(1, 2)], pos + dir * math.Rand(15, 70) * s + VectorRand() * 10 * s)
				if pt then
					pt:SetDieTime(math.Rand(0.16, 0.3) * bt)
					pt:SetStartAlpha(math.min(230, alphaF))
					pt:SetEndAlpha(0)
					pt:SetStartSize(35 * s * bt)
					pt:SetEndSize(130 * s * bt * math.Rand(0.8, 1.2))
					pt:SetRoll(math.Rand(0, 360))
					pt:SetColor(255, math.random(160, 200), math.random(100, 140))
					pt:SetVelocity(dir * math.Rand(250, 650) * s + VectorRand() * 60 * s)
					pt:SetAirResistance(220)
				end
			end
		end
		-- anneau de fumée qui s'ouvre devant la bouche
		if S.anneau_bouche then
			local n = C.Reserver(math.Round(S.anneau_bouche * kR), 4)
			local centre = pos + dir * 30 * s
			for i = 1, n do
				local a = i / n * math.pi * 2
				local radial = droite * math.cos(a) + haut * math.sin(a)
				local pt = em:Add(fumee(), centre + radial * 8 * s)
				if pt then
					pt:SetDieTime(math.Rand(2, 3.5) * (v.lents_vie > 1 and 1.15 or 1))
					pt:SetVelocity(radial * math.Rand(160, 260) * (0.6 + 0.4 * s) + dir * math.Rand(250, 450) * s)
					pt:SetAirResistance(200)
					pt:SetGravity(vent + Vector(0, 0, 8))
					pt:SetStartAlpha(math.min(255, v.fumee_alpha * 1.25))
					pt:SetEndAlpha(0)
					pt:SetStartSize(10 * s)
					pt:SetEndSize(55 * s * math.Rand(0.8, 1.2))
					pt:SetRoll(math.Rand(0, 360))
					pt:SetRollDelta(math.Rand(-0.5, 0.5))
					pt:SetColor(ft * cr, ft * cg, ft * cb)
				end
			end
		end
		-- fumée lourde qui monte et traîne au-dessus de la pièce
		if S.colonne then
			local vie = 10 * v.lents_vie
			for i = 1, C.Reserver(math.Round(S.colonne * v.lents * kR), vie * 1.2) do
				local pt = em:Add(fumee(), pos + dir * math.Rand(0, 90) * s + VectorRand() * 20 * s)
				if pt then
					pt:SetDieTime(vie * math.Rand(0.8, 1.2))
					pt:SetVelocity(dir * math.Rand(60, 220) * s + Vector(0, 0, math.Rand(50, 130)))
					pt:SetAirResistance(90)
					pt:SetGravity(vent + Vector(0, 0, 22))
					pt:SetStartAlpha(v.fumee_alpha * 0.85)
					pt:SetEndAlpha(0)
					pt:SetStartSize(40 * s)
					pt:SetEndSize(320 * s * math.Rand(0.8, 1.2))
					pt:SetRoll(math.Rand(0, 360))
					pt:SetRollDelta(math.Rand(-0.1, 0.1))
					pt:SetColor(ft * cr * 0.92, ft * cg * 0.92, ft * cb * 0.92)
				end
			end
		end
		-- souffle arrière d'un canon sans recul : feu et fumée par la tuyère
		if S.arriere_feu then
			local tuyere = pos - dir * (S.arriere_dist or 40) * s
			if not reduit then
				for i = 1, math.Round(S.arriere_feu * math.max(v.flamme, 0.7)) do
					local pt = em:Add(FLAMMES[math.random(1, 4)], tuyere - dir * math.Rand(0, 50) * s)
					if pt then
						pt:SetDieTime(0.08 * v.flamme_vie)
						pt:SetStartAlpha(alphaF)
						pt:SetEndAlpha(0)
						pt:SetStartSize(math.Rand(30, 55) * s * v.flamme)
						pt:SetEndSize(10 * s)
						pt:SetRoll(math.Rand(0, 360))
						pt:SetColor(255, math.random(200, 230), math.random(140, 180))
						pt:SetVelocity(-dir * math.Rand(500, 1100) * s + VectorRand() * 80)
					end
				end
			end
			for i = 1, C.Reserver(math.Round(S.arriere_feu * 1.2 * v.fumee * kR), 6) do
				local pt = em:Add(fumee(), tuyere)
				if pt then
					pt:SetDieTime(math.Rand(3.5, 6) * v.lents_vie)
					pt:SetVelocity((-dir + VectorRand() * 0.25):GetNormalized() * math.Rand(500, 1200))
					pt:SetAirResistance(220)
					pt:SetGravity(vent + Vector(0, 0, 12))
					pt:SetStartAlpha(math.min(255, v.fumee_alpha + 30))
					pt:SetEndAlpha(0)
					pt:SetStartSize(20 * s)
					pt:SetEndSize(230 * s * math.Rand(0.8, 1.2))
					pt:SetRoll(math.Rand(0, 360))
					pt:SetRollDelta(math.Rand(-0.3, 0.3))
					pt:SetColor(ft * cr, ft * cg, ft * cb)
				end
			end
		end
		-- étincelles en plus
		if S.etincelles and not reduit then
			for i = 1, math.Round(S.etincelles * math.max(v.etincelles or 0, 0.5)) do
				local pt = em:Add(LUEUR, pos + dir * 6 * s)
				if pt then
					pt:SetDieTime(math.Rand(0.1, 0.3))
					pt:SetVelocity((dir + VectorRand() * 0.25):GetNormalized() * math.Rand(1200, 2600))
					pt:SetAirResistance(100)
					pt:SetGravity(Vector(0, 0, -400))
					pt:SetStartAlpha(255)
					pt:SetEndAlpha(0)
					pt:SetStartSize(math.Rand(2, 4))
					pt:SetEndSize(0)
					if S.blanc then pt:SetColor(220, 230, 255) else pt:SetColor(255, 190, 100) end
				end
			end
		end
	end

	-- Onde de choc (distorsion)
	if onde and not reduit then
		local pt = em:Add(ONDE, pos + dir * 20 * s)
		if pt then
			pt:SetDieTime(0.12)
			pt:SetStartAlpha(255)
			pt:SetEndAlpha(0)
			pt:SetStartSize(0)
			pt:SetEndSize(220 * s * (v.onde or 1) * (S.onde or 1))
		end
	end

	-- Étincelles rapides et braises (B et C)
	if not reduit then
		for i = 1, math.Round(10 * s * (v.etincelles or 0)) do
			local pt = em:Add(LUEUR, pos + dir * 8 * s)
			if pt then
				pt:SetDieTime(math.Rand(0.15, 0.4))
				pt:SetVelocity((dir + VectorRand() * 0.35):GetNormalized() * math.Rand(900, 2200))
				pt:SetAirResistance(120)
				pt:SetGravity(Vector(0, 0, -400))
				pt:SetStartAlpha(255)
				pt:SetEndAlpha(0)
				pt:SetStartSize(math.Rand(2, 4))
				pt:SetEndSize(0)
				pt:SetColor(255, 180, 90)
			end
		end
		for i = 1, math.Round(6 * s * (v.braises or 0)) do
			local pt = em:Add(BRAISES[math.random(1, 3)], pos + dir * math.Rand(10, 40) * s)
			if pt then
				pt:SetDieTime(math.Rand(1, 2))
				pt:SetVelocity(dir * math.Rand(150, 400) + VectorRand() * 100)
				pt:SetAirResistance(80)
				pt:SetGravity(Vector(0, 0, -100))
				pt:SetStartAlpha(255)
				pt:SetEndAlpha(0)
				pt:SetStartSize(math.Rand(3, 6) * s)
				pt:SetEndSize(0)
				pt:SetRoll(math.Rand(0, 360))
				pt:SetColor(255, 200, 140)
			end
		end
	end

	em:Finish()

	-- Variante C : PCF de complément (Gredwitch's Base), au palier complet seulement
	if v.pcf_extra and palier == 0 then
		local fam = data:GetColor()
		local att = data:GetAttachment()
		if IsValid(ent) and att and att > 0 and (fam == 1 or fam == 2) then
			local ps = CreateParticleSystem(ent, "weapon_muzzle_smoke", PATTACH_POINT_FOLLOW, att)
			if ps then
				timer.Simple(8, function() if IsValid(ps) then ps:StopEmission() end end)
			end
		end
		if tr and tr.Hit then
			if fam == 2 then
				ParticleEffect("gred_40mm_smoke_ground", tr.HitPos, angle_zero)
			elseif fam == 1 and meuble then
				ParticleEffect("doi_impact_dirt_dust_b", tr.HitPos, tr.HitNormal:Angle())
			end
		end
	end

end

function EFFECT:Think()
	return false
end

function EFFECT:Render()
end

