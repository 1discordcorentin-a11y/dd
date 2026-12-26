-- oink.industries
-- lua source: addons/panpito_vehicules/lua/autorun/client/panpito_fx.lua
-- Effets de tir de Panpito pour les vehicules Panpito (panpito/fx_panpito.py ; donnees : panpito_fx_data.lua).
-- Rejoue les vues des .def GEM : particules (CLuaEmitter, pensee a 30 Hz : amortissement, gravite, courbes de taille
-- et d'opacite, planches animees), sprites orientes (flammes de bouche, dessines en quads) et lumiere dynamique.
-- Branche : les fonctions client Gredwitch gred.TankShootMG / gred.TankShootCannon sont enveloppees ; pour une arme
-- qui porte LBDH_Fx (WeaponTab), la flamme et la fumee au sol Gredwitch sont coupees et les effets Panpito joues a chaque
-- bouche. panpito_fx 0 rend les effets Gredwitch.
LBDH_PanpitoFx = LBDH_PanpitoFx or {}
local FX = LBDH_PanpitoFx
-- unites GEM -> Source (reglables a chaud) : positions/rayons, taille des sprites (1 pixel a l echelle 1 = 1 unite
-- GEM : memes rapports que les rayons de lumiere et d emission), vitesses, lumieres
FX.K = FX.K or {pos = 1.97, taille = 1.97, vit = 40, lum = 0.6}
-- halos Panpito (reflets d'ecran du moteur GEM, jusqu'a 50 m pour le 105) : ramenes a une lueur autour de la bouche
FX.K.halo = FX.K.halo or 0.25
FX.Vivants = FX.Vivants or 0
FX.Sprites = FX.Sprites or {}
local MAX_PART, LOIN, TRES_LOIN = 1500, 3000 * 3000, 9000 * 9000
local TICK = 1 / 30

local cv = CreateClientConVar("panpito_fx", "1", true, false, "Effets de tir Panpito sur les vehicules Panpito (0 = effets Gredwitch)")

local random, abs, clamp, max, min, floor = math.random, math.abs, math.Clamp, math.max, math.min, math.floor
local CurTime = CurTime

local mats = {}
local function M(n)
	local m = mats[n]
	if not m then m = Material(n) mats[n] = m end
	return m
end

local function R(p) -- {valeur, ecart} -> valeur +- ecart
	if not p then return 0 end
	return p[1] + (random() * 2 - 1) * (p[2] or 0)
end

-- courbe tiree a la naissance : produit des courbes (lineaire, pic, puissance), sinon la valeur de base
local function Tirer(c)
	if not c then return nil end
	local t = {b = c.b + (random() * 2 - 1) * c.r}
	for i, k in ipairs(c.k) do
		t[i] = {k[1], k[2] + (random() * 2 - 1) * k[3], k[4] + (random() * 2 - 1) * k[5], k[6]}
	end
	return t
end

local function Val(t, x, def)
	if not t then return def end
	if #t == 0 then return t.b end
	local v = 1
	for i = 1, #t do
		local k = t[i]
		local a, b = k[2], k[3]
		if k[1] == "l" then
			v = v * (a + (b - a) * x)
		elseif k[1] == "p" then
			v = v * (a + (b - a) * (1 - abs(2 * x - 1)))
		else
			v = v * (b + (a - b) * (1 - x) ^ k[4])
		end
	end
	return v
end

-- repere Panpito (x avant, y gauche, z haut) -> monde
local function Local(pos, ang, o)
	if not o or (o[1] == 0 and o[2] == 0 and o[3] == 0) then return pos end
	local k = FX.K.pos
	return pos + ang:Forward() * (o[1] * k) - ang:Right() * (o[2] * k) + ang:Up() * (o[3] * k)
end

-- direction dans un cone autour de l'axe (angles polaires alpha0..alpha1, azimut libre)
local function Cone(axe, a0, a1)
	local th = math.rad(a0 + (a1 - a0) * random())
	local ph = random() * math.pi * 2
	local u = axe:Angle()
	local d = axe * math.cos(th) + (u:Right() * math.cos(ph) + u:Up() * math.sin(ph)) * math.sin(th)
	return d, u
end

-- teinte Panpito (highlight) : modulation x2 pour les sprites en melange alpha (fumees grises a 0x75 = gris moyen, comme
-- en jeu Panpito) ; telle quelle pour les additifs (flammes). Pas d'eclairage du moteur : il noircissait les fumees.
local function Teinte(e)
	if e.add then return e.col end
	if not e.col2 then e.col2 = {min(255, e.col[1] * 2), min(255, e.col[2] * 2), min(255, e.col[3] * 2)} end
	return e.col2
end

---------------------------------------------------------------- particules
local function Particules(v, pos, ang, opt)
	if FX.Vivants > MAX_PART then return end
	local n = v.n
	if v.ttl < 0 then
		-- generateur continu Panpito (reserve de n particules) : par tir, la part de la reserve renouvelee depuis le tir
		-- precedent
		local vie = max(v.vie[1], 0.05)
		n = clamp(floor(v.n * min(1, (opt.dt or 10) / vie) + 0.5), 1, v.n)
	end
	if opt.loin then n = math.ceil(n * 0.4) end
	local o = Local(pos, ang, v.off)
	local axe = v.axez and Vector(0, 0, 1) or ang:Forward()
	local em = ParticleEmitter(o)
	if not em then return end
	local K = FX.K
	local amort = v.amort
	local g = Vector(0, 0, -v.grav * 900 * K.vit * TICK)
	local vieMax = 0
	for i = 1, n do
		local e = v.et[random(#v.et)]
		local nb = #e.tex
		local vie = max(R(v.vie), 0.06)
		local bref = vie < 0.15
		local d = Cone(axe, R(v.a0), R(v.a1))
		local r = max(R(v.rad), 0) * K.pos
		local p0 = o
		if r > 0 then
			local u = axe:Angle()
			local ph = random() * math.pi * 2
			local rr = r * math.sqrt(random())
			p0 = o + (u:Right() * math.cos(ph) + u:Up() * math.sin(ph)) * rr
		end
		local p = em:Add(M(e.tex[1]), p0)
		if p then
			vieMax = max(vieMax, vie)
			local cs, cx, cy = Tirer(e.s), Tirer(e.sx), Tirer(e.sy)
			local cl, cvv, ct = Tirer(e.lum), Tirer(e.vis), Tirer(e.turn)
			local px = max(e.px[1], e.px[2])
			local pre = R(e.pre)
			local t0 = CurTime()
			local trace = e.trace
			p:SetVelocity(d * max(R(v.sp), 0) * K.vit)
			p:SetDieTime(vie)
			local c = Teinte(e)
			p:SetColor(c[1], c[2], c[3])
			p:SetLighting(false)
			p:SetRoll(math.rad(pre))
			p:SetGravity(vector_origin)
			local function Penser(pa)
				local x = clamp((CurTime() - t0) / vie, 0, 1)
				-- vie de 2 a 4 images : on part du tiers de la courbe (sinon taille nulle a la naissance, jamais vue)
				if bref then x = 0.35 + 0.65 * x end
				pa:SetVelocity(pa:GetVelocity() * amort + g)
				local s = Val(cs, x, 1)
				local w = Val(cx, x, s) * px * K.taille * 0.5
				local h = Val(cy, x, s) * px * K.taille * 0.5
				if trace then
					pa:SetStartSize(h) pa:SetEndSize(h)
					pa:SetStartLength(w * 2) pa:SetEndLength(w * 2)
				else
					local m = (w + h) * 0.5
					pa:SetStartSize(m) pa:SetEndSize(m)
				end
				local a = clamp(Val(cl, x, 1) * Val(cvv, x, 1), 0, 1) * 255
				pa:SetStartAlpha(a) pa:SetEndAlpha(a)
				if ct then pa:SetRoll(math.rad(pre + Val(ct, x, 0))) end
				if nb > 1 then
					local f = e.dur[1] > 0 and min((CurTime() - t0) / e.dur[1], 1) or x
					pa:SetMaterial(M(e.tex[min(nb, 1 + floor(f * nb))]))
				end
				pa:SetNextThink(CurTime() + TICK)
			end
			Penser(p)
			p:SetThinkFunction(Penser)
			p:SetNextThink(CurTime() + TICK)
		end
	end
	em:Finish()
	FX.Vivants = FX.Vivants + n
	timer.Simple(vieMax + 0.1, function() FX.Vivants = max(0, FX.Vivants - n) end)
end

---------------------------------------------------------------- sprites orientes
local function Sprite(v, pos, ang)
	local e = {v = v, pos = Local(pos, ang, v.off), ang = Angle(ang.p, ang.y, ang.r), t0 = CurTime(),
		dur = max(R(v.dur), 0.05), s = Tirer(v.s), sx = Tirer(v.sx), sy = Tirer(v.sy), lum = Tirer(v.lum),
		vis = Tirer(v.vis), turn = Tirer(v.turn), pre = R(v.pre)}
	FX.Sprites[#FX.Sprites + 1] = e
end

local function Lumiere(v, pos, ang, id)
	local dl = DynamicLight(id)
	if not dl then return end
	local d = max(R(v.dur), 0.03)
	dl.pos = Local(pos, ang, v.off)
	dl.r, dl.g, dl.b = v.col[1], v.col[2], v.col[3]
	dl.brightness = v.int * FX.K.lum
	local taille = v.rad * FX.K.pos     -- champs du dlight : Size, Decay, DieTime en majuscules
	dl.Size = taille
	dl.Decay = taille / d
	dl.DieTime = CurTime() + d
end

-- joue un effet nomme a une position (ang : avant = axe du tube) ; opt = {dt = temps depuis le tir precedent, id}
function FX.Jouer(nom, pos, ang, opt)
	local def = FX.Defs and FX.Defs[nom]
	if not def then return end
	opt = opt or {}
	local d2 = EyePos():DistToSqr(pos)
	if d2 > TRES_LOIN then return end
	opt.loin = d2 > LOIN
	for i, v in ipairs(def) do
		local function Faire()
			if v.k == "P" then
				Particules(v, pos, ang, opt)
			elseif v.k == "S" then
				if not opt.loin or not v.halo then Sprite(v, pos, ang) end
			elseif v.k == "L" then
				Lumiere(v, pos, ang, opt.id or 0)
			end
		end
		if (v.delai or 0) > 0 then timer.Simple(v.delai, Faire) else Faire() end
	end
end

local QUAD = {Vector(), Vector(), Vector(), Vector()}
hook.Add("PostDrawTranslucentRenderables", "panpito_fx_sprites", function(depth, sky)
	if sky or depth then return end
	local L = FX.Sprites
	if #L == 0 then return end
	local now, K = CurTime(), FX.K
	local ea = EyeAngles()
	local j = 1
	for i = 1, #L do
		local e = L[i]
		local age = now - e.t0
		if age <= e.dur or not e.vu then
			e.vu = true
			L[j] = e
			j = j + 1
			local v = e.v
			-- eclairs Panpito de 15 a 80 ms qui partent d'une taille nulle : affiches au moins 3 images, courbe prise a
			-- partir du tiers
			local x = 0.35 + 0.65 * clamp(age / e.dur, 0, 1)
			local s = Val(e.s, x, 1)
			local w = Val(e.sx, x, s) * v.px[1] * K.taille
			local h = Val(e.sy, x, s) * v.px[2] * K.taille
			if v.halo then w, h = w * K.halo, h * K.halo end
			local a = clamp(Val(e.lum, x, 1) * Val(e.vis, x, 1), 0, 1) * 255
			if a > 1 and w > 0.05 and h > 0.05 then
				local U, V
				local o = v.ori
				if o == "XY" then U, V = e.ang:Forward(), -e.ang:Right()
				elseif o == "XZ" then U, V = e.ang:Forward(), e.ang:Up()
				elseif o == "YZ" then U, V = -e.ang:Right(), e.ang:Up()
				else U, V = ea:Right(), ea:Up() end
				local rot = e.pre + Val(e.turn, x, 0)
				if rot ~= 0 then
					local c, sn = math.cos(math.rad(rot)), math.sin(math.rad(rot))
					U, V = U * c + V * sn, V * c - U * sn
				end
				local nb = #v.tex
				local f = v.dur[1] > 0 and x or x
				render.SetMaterial(M(v.tex[nb > 1 and min(nb, 1 + floor(f * nb)) or 1]))
				local tl = e.pos - U * (v.piv[1] * w) + V * (v.piv[2] * h)
				QUAD[1] = tl
				QUAD[2] = tl + U * w
				QUAD[3] = tl + U * w - V * h
				QUAD[4] = tl - V * h
				local c = Teinte(v)
				render.DrawQuad(QUAD[1], QUAD[2], QUAD[3], QUAD[4], Color(c[1], c[2], c[3], a))
			end
		end
	end
	for i = j, #L do L[i] = nil end
end)

---------------------------------------------------------------- branchement Gredwitch
local function Sol(vehicle)
	local p = vehicle:GetPos()
	local tr = util.TraceLine({start = p + Vector(0, 0, 60), endpos = p - Vector(0, 0, 200), filter = vehicle, mask = MASK_SOLID_BRUSHONLY})
	return tr.Hit and tr.HitPos or p
end

local function Arme(seat, SeatID, vehicle, IsPrimary)
	if not cv:GetBool() or not SeatID or not IsValid(vehicle) then return end
	local T = gred.simfphys and vehicle.CachedSpawnList and gred.simfphys[vehicle.CachedSpawnList]
	local S = T and T.Seats and T.Seats[SeatID]
	if not S then return end
	local W = S[vehicle.ArcadeMode and "ArcadeMode" or "NormalMode"]
	W = W and W[IsPrimary and "Primary" or "Secondary"]
	if IsPrimary and W then W = W[seat:GetNWInt("SlotID", 1)] end
	if W and W.LBDH_Fx then return W end
end

FX.DernierTir = FX.DernierTir or {}
local function Tirer_(vehicle, W, liste, cle)
	local now = CurTime()
	local dt = now - (FX.DernierTir[cle] or 0)
	FX.DernierTir[cle] = now
	for k, att in ipairs(liste) do
		local a = vehicle:GetAttachment(type(att) == "number" and att or vehicle:LookupAttachment(att))
		if a then
			for _, nom in ipairs(W.LBDH_Fx) do
				FX.Jouer(nom, a.Pos, a.Ang, {dt = dt, id = vehicle:EntIndex() * 8 + (k % 8)})
			end
		end
	end
	if W.LBDH_FxSol then
		local va = vehicle:GetAngles()
		FX.Jouer(W.LBDH_FxSol, Sol(vehicle), Angle(0, va.y, 0), {dt = dt})
	end
end

function FX.Installer()
	if FX.Installe or not (gred and gred.TankShootMG and gred.TankShootCannon) then return FX.Installe end
	-- garde sur l'effet Gredwitch des flammes et fumees : muet pendant un tir joue par nos effets
	local E = effects.Create("gred_particle_simple")
	if E and E.Init then
		local init = E.Init
		E.Init = function(self, data)
			if FX.Couper then return end
			return init(self, data)
		end
		effects.Register(E, "gred_particle_simple")
	end
	local MG, CAN = gred.TankShootMG, gred.TankShootCannon
	gred.TankShootMG = function(seat, SeatID, vehicle, IsPrimary, SequentialID)
		local W = Arme(seat, SeatID, vehicle, IsPrimary)
		if not W then return MG(seat, SeatID, vehicle, IsPrimary, SequentialID) end
		local SS = seat[IsPrimary and "Primary" or "Secondary"]
		if IsPrimary and SS then SS = SS[seat:GetNWInt("SlotID", 1)] end
		local liste = W.Muzzles
		if W.Sequential and SS and SS.CurrentMuzzle then liste = {W.Muzzles[SS.CurrentMuzzle]} end
		FX.Couper = true
		local ok, err = pcall(MG, seat, SeatID, vehicle, IsPrimary, SequentialID)
		FX.Couper = false
		if not ok then ErrorNoHalt(err, "\n") end
		Tirer_(vehicle, W, liste, vehicle:EntIndex() .. "_" .. SeatID .. tostring(IsPrimary))
	end
	gred.TankShootCannon = function(seat, SeatID, vehicle, IsPrimary)
		local W = Arme(seat, SeatID, vehicle, IsPrimary)
		if not W then return CAN(seat, SeatID, vehicle, IsPrimary) end
		FX.Couper = true
		local ok, err = pcall(CAN, seat, SeatID, vehicle, IsPrimary)
		FX.Couper = false
		if not ok then ErrorNoHalt(err, "\n") end
		Tirer_(vehicle, W, W.Muzzles, vehicle:EntIndex() .. "_" .. SeatID .. tostring(IsPrimary))
	end
	FX.Installe = true
	return true
end

hook.Add("InitPostEntity", "panpito_fx", function() FX.Installer() end)
timer.Simple(0, function() FX.Installer() end)

