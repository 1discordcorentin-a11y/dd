-- oink.industries
-- lua source: addons/kvn_noel/lua/kvn_noel/sh_patinoire.lua
















KVN_NOEL = KVN_NOEL or {}
local N = KVN_NOEL

N.Patinoire = {




	Boites = {
		{ min = Vector(7400, -9800, -100), max = Vector(8560, -9250, -84) },
	},

















	Sols = {
		{ min = Vector(7345, -9855, -110), max = Vector(8690, -9105, -91), fond = -400 },
		{ min = Vector(7400, -9800, -110), max = Vector(8560, -9250, -90) },
	},











	Bandes = {
		x0 = 7400, x1 = 8560, y0 = -9800, y1 = -9250, r = 110,
		z0 = -100, z1 = -10, ep = 8, pas = 10, retrait = 4,
		ouvertures = { { 7678.7, 7775.1 }, { 8184.9, 8281.3 } },
	},
	Pousse = 240,
	PousseCourse = 330,


	VitesseMax = 360,
	VitesseMaxCourse = 460,
	Glisse = 0.42,
	Frein = 2.6,
	Rebond = 0.3,
	Marche = 18,
}
local P = N.Patinoire


function N.SurGlace(o)
	for _, b in ipairs(P.Boites) do
		local mn, mx = b.min, b.max
		if o.x >= mn.x and o.x <= mx.x and o.y >= mn.y and o.y <= mx.y and o.z >= mn.z - 4 and o.z <= mx.z + 8 then
			return true
		end
	end
	return false
end




local carteOk
local function glisseVoulue(ply, mv)
	if #P.Boites == 0 or not N.CV:GetBool() then return false end
	if carteOk == nil then carteOk = N.CarteOk() end
	if not carteOk then return false end
	if ply:GetMoveType() ~= MOVETYPE_WALK or ply:InVehicle() or not ply:Alive() then return false end
	if not ply:IsOnGround() or ply:WaterLevel() >= 2 then return false end

	if mv:KeyPressed(IN_JUMP) then return false end
	return N.SurGlace(mv:GetOrigin())
end

local HAUT = Vector(0, 0, 1)

local function trace(ply, a, b, mins, maxs)
	return util.TraceHull({ start = a, endpos = b, mins = mins, maxs = maxs, mask = MASK_PLAYERSOLID, filter = ply })
end



local function glisser(ply, o, v, dt, mins, maxs)
	local pos, reste = o, dt
	for essai = 1, 4 do
		if v:LengthSqr() < 1 or reste <= 0 then break end
		local tr = trace(ply, pos, pos + v * reste, mins, maxs)
		if tr.StartSolid then break end
		local avance = tr.Fraction
		local ici = tr.HitPos
		if tr.Hit and tr.HitNormal.z < 0.7 and essai == 1 then

			local up = trace(ply, pos, pos + HAUT * P.Marche, mins, maxs)
			local tr2 = trace(ply, up.HitPos, up.HitPos + v * reste, mins, maxs)
			local bas = trace(ply, tr2.HitPos, tr2.HitPos - HAUT * (P.Marche + 2), mins, maxs)
			if not tr2.StartSolid and bas.Hit and bas.HitNormal.z >= 0.7 and tr2.Fraction > avance + 0.05 then
				tr, ici, avance = tr2, bas.HitPos, tr2.Fraction
			end
		end
		pos = ici
		if not tr.Hit then break end
		reste = reste * (1 - avance)
		local n = tr.HitNormal
		local vn = v:Dot(n)
		if vn < 0 then
			v = v - n * (vn * (n.z >= 0.7 and 1 or (1 + P.Rebond)))
		end
		v.z = 0
	end

	local sol = trace(ply, pos + HAUT * 2, pos - HAUT * (P.Marche + 2), mins, maxs)
	if sol.Hit and not sol.StartSolid and sol.HitNormal.z >= 0.7 then
		return sol.HitPos, v, true
	end
	return pos, v, false
end









local function vitesseNormale(ply, mv)
	local v = mv:KeyDown(IN_SPEED) and ply:GetRunSpeed() or ply:GetWalkSpeed()
	if mv:KeyDown(IN_WALK) then v = math.min(v, ply:GetSlowWalkSpeed()) end
	if mv:KeyDown(IN_DUCK) or ply:Crouching() then v = v * math.min(1, ply:GetCrouchedWalkSpeed()) end
	return v
end

hook.Add("Move", "kvn_noel_patinoire", function(ply, mv)
	if not glisseVoulue(ply, mv) then return end
	local dt = FrameTime()
	if dt <= 0 then return end
	local v = mv:GetVelocity()
	v.z = 0
	local ang = mv:GetMoveAngles()
	local av, dr = ang:Forward(), ang:Right()
	av.z, dr.z = 0, 0
	av:Normalize()
	dr:Normalize()
	local voulu = av * mv:GetForwardSpeed() + dr * mv:GetSideSpeed()
	local course = mv:KeyDown(IN_SPEED)
	local l = voulu:Length()
	if l > 1 then
		v = v + voulu * ((course and P.PousseCourse or P.Pousse) * dt / l)
	end
	v = v * math.exp(-(mv:KeyDown(IN_DUCK) and P.Frein or P.Glisse) * dt)
	local vmax = course and P.VitesseMaxCourse or P.VitesseMax
	local s = v:Length()
	if s > vmax and l > 1 then v = v * (math.max(vmax, s - 400 * dt) / s) end

	local impose = math.max(0, mv:GetMaxSpeed())
	if impose < vmax and impose < vitesseNormale(ply, mv) - 1 then
		local s2 = v:Length()
		if s2 > impose then v = v * (impose / s2) end
	end
	if s < 3 and l <= 1 then v = Vector(0, 0, 0) end
	local mins, maxs
	if ply:Crouching() then mins, maxs = ply:GetHullDuck() else mins, maxs = ply:GetHull() end
	local o, vf, auSol = glisser(ply, mv:GetOrigin(), v, dt, mins, maxs)
	mv:SetOrigin(o)
	mv:SetVelocity(vf)
	if not auSol then ply:SetGroundEntity(NULL) end
	return true
end)



if CLIENT then return end

N.SolsGlace = N.SolsGlace or {}



local function boitesBandes()
	local B = P.Bandes
	local t = {}
	if not B then return t end
	local function boite(ax, ay, bx, by)
		t[#t + 1] = { min = Vector(math.min(ax, bx), math.min(ay, by), B.z0),
			max = Vector(math.max(ax, bx), math.max(ay, by), B.z1), matiere = "wood" }
	end
	local x0, x1, y0, y1, r, e = B.x0, B.x1, B.y0, B.y1, B.r, B.ep
	boite(x0 + r, y0 - e, x1 - r, y0)
	boite(x1, y0 + r, x1 + e, y1 - r)
	boite(x0 - e, y0 + r, x0, y1 - r)
	local x = x0 + r
	for _, o in ipairs(B.ouvertures or {}) do
		boite(x, y1, o[1], y1 + e)
		x = o[2]
	end
	boite(x, y1, x1 - r, y1 + e)




	local n, rc, q = B.pas, r - B.retrait, math.pi / 2
	local coins = { { x1 - r, y0 + r, 1, -1 }, { x1 - r, y1 - r, 1, 1 }, { x0 + r, y1 - r, -1, 1 }, { x0 + r, y0 + r, -1, -1 } }
	for _, c in ipairs(coins) do
		local cx, cy, sx, sy = c[1], c[2], c[3], c[4]
		for k = 1, n do
			local m = (k - 0.5) / n * q
			local lx0 = k == n and -e or rc * math.cos(m)
			local ly0 = k == 1 and -e or rc * math.sin(m)
			local lx1 = k == 1 and r + e or rc * math.cos((k - 1.5) / n * q) + e
			local ly1 = k == n and r + e or rc * math.sin((k + 0.5) / n * q) + e
			boite(cx + sx * lx0, cy + sy * ly0, cx + sx * lx1, cy + sy * ly1)
		end
	end
	return t
end
local MURS = boitesBandes()
N.MursBandes = MURS





local function fondSous(mn, mx)
	local nx, ny = math.max(1, math.ceil((mx.x - mn.x) / 64)), math.max(1, math.ceil((mx.y - mn.y) / 64))
	local bas
	for i = 0, nx do
		for j = 0, ny do
			local x, y = mn.x + (mx.x - mn.x) * i / nx, mn.y + (mx.y - mn.y) * j / ny
			local tr = util.TraceLine({ start = Vector(x, y, mx.z + 100), endpos = Vector(x, y, mx.z - 1500),
				mask = MASK_SOLID_BRUSHONLY })
			if tr.Hit and not tr.StartSolid and (not bas or tr.HitPos.z < bas) then bas = tr.HitPos.z end
		end
	end
	return bas
end



local function boitesAPoser()
	local t = {}
	for _, b in ipairs(P.Sols or {}) do
		local mn = b.min
		if b.fond then
			local bas = fondSous(b.min, b.max)
			local z = bas and math.max(bas - 16, b.max.z - 1000) or b.fond
			mn = Vector(b.min.x, b.min.y, math.min(z, b.min.z))
			N.FondMesure = bas
		end
		t[#t + 1] = { min = mn, max = b.max, matiere = "ice", dalle = true }
	end
	for _, b in ipairs(MURS) do t[#t + 1] = b end
	return t
end






local function degager(boites)
	for _, ply in ipairs(player.GetAll()) do
		if ply:Alive() and ply:GetMoveType() == MOVETYPE_WALK and not ply:InVehicle() then
			for _ = 1, 3 do
				local pos = ply:GetPos()
				local hmn, hmx
				if ply:Crouching() then hmn, hmx = ply:GetHullDuck() else hmn, hmx = ply:GetHull() end
				local a, c = pos + hmn, pos + hmx
				local bt
				for _, b in ipairs(boites) do
					if a.x < b.max.x - 1 and c.x > b.min.x + 1 and a.y < b.max.y - 1 and c.y > b.min.y + 1
						and a.z < b.max.z - 1 and c.z > b.min.z + 1 then
						bt = b
						break
					end
				end
				if not bt then break end
				if bt.dalle then


					local haut = bt.max.z
					for _, b in ipairs(boites) do
						if b.dalle and a.x < b.max.x and c.x > b.min.x and a.y < b.max.y and c.y > b.min.y then
							haut = math.max(haut, b.max.z)
						end
					end
					pos.z = haut + 2
				else

					local B = P.Bandes
					local mxc, myc = (B.x0 + B.x1) * 0.5, (B.y0 + B.y1) * 0.5
					local best, bx, by
					for _, d in ipairs({ { bt.min.x - c.x, 0 }, { bt.max.x - a.x, 0 }, { 0, bt.min.y - c.y }, { 0, bt.max.y - a.y } }) do
						local l = math.abs(d[1]) + math.abs(d[2])
						if (d[1] ~= 0 and (d[1] > 0) ~= (mxc > pos.x)) or (d[2] ~= 0 and (d[2] > 0) ~= (myc > pos.y)) then
							l = l + 0.5
						end
						if not best or l < best then best, bx, by = l, d[1], d[2] end
					end
					if bx ~= 0 then pos.x = pos.x + bx + (bx < 0 and -1 or 1) end
					if by ~= 0 then pos.y = pos.y + by + (by < 0 and -1 or 1) end
				end
				ply:SetPos(pos)
			end
		end
	end
end

local function solsVoulus()
	return N.CV:GetBool() and N.CarteOk() and #(P.Sols or {}) > 0
end

function N.PoserSols()
	for _, e in ipairs(N.SolsGlace) do if IsValid(e) then e:Remove() end end
	N.SolsGlace = {}
	local boites = boitesAPoser()
	for _, b in ipairs(boites) do
		local e = ents.Create("kvn_noel_glace")
		if IsValid(e) then
			e:Spawn()
			e:Configurer(b.min, b.max, b.matiere)
			N.SolsGlace[#N.SolsGlace + 1] = e
		end
	end
	degager(boites)
end

function N.RetirerSols()
	for _, e in ipairs(N.SolsGlace) do if IsValid(e) then e:Remove() end end
	N.SolsGlace = {}
end


timer.Create("kvn_noel_sols", 5, 0, function()
	if solsVoulus() then
		local ok = #N.SolsGlace == #P.Sols + #MURS
		for _, e in ipairs(N.SolsGlace) do if not IsValid(e) then ok = false end end
		if not ok then N.PoserSols() end
	elseif #N.SolsGlace > 0 then
		N.RetirerSols()
	end
end)

