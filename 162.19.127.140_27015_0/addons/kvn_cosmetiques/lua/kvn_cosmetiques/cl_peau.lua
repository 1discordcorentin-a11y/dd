-- oink.industries
-- lua source: addons/kvn_cosmetiques/lua/kvn_cosmetiques/cl_peau.lua












KvnCosm.Peau = KvnCosm.Peau or {}
local P = KvnCosm.Peau

local sqrt, max, min, floor, huge = math.sqrt, math.max, math.min, math.floor, math.huge
local CRREF = { 3.307, 0, 0 }
P.CRREF = CRREF



local CASE = 1
local function cleCase(x, y, z)
	return (floor(x / CASE) + 64) + (floor(y / CASE) + 64) * 128 + (floor(z / CASE) + 64) * 16384
end

local debut = 0
local BUDGET = 0.0015
local function pause()
	if SysTime() - debut > BUDGET then coroutine.yield() end
end

local function grille(T, n)


	local tete_, suiv, tri, k = {}, {}, {}, 0
	local vus_ = {}
	local function ajouter(c, i)
		k = k + 1
		tri[k], suiv[k] = i, tete_[c] or 0
		tete_[c] = k
	end
	for i = 1, n, 9 do
		local ax, ay, az = T[i], T[i + 1], T[i + 2]
		local e1x, e1y, e1z, e2x, e2y, e2z = T[i + 3], T[i + 4], T[i + 5], T[i + 6], T[i + 7], T[i + 8]
		local bx, by, bz = ax + e1x, ay + e1y, az + e1z
		local cx, cy, cz = ax + e2x, ay + e2y, az + e2z
		local x0, x1 = floor((min(ax, bx, cx) - 0.5) / CASE), floor((max(ax, bx, cx) + 0.5) / CASE)
		local y0, y1 = floor((min(ay, by, cy) - 0.5) / CASE), floor((max(ay, by, cy) + 0.5) / CASE)
		local z0, z1 = floor((min(az, bz, cz) - 0.5) / CASE), floor((max(az, bz, cz) + 0.5) / CASE)
		if (x1 - x0 + 1) * (y1 - y0 + 1) * (z1 - z0 + 1) <= 64 then
			for ix = x0, x1 do
				for iy = y0, y1 do
					for iz = z0, z1 do ajouter((ix + 64) + (iy + 64) * 128 + (iz + 64) * 16384, i) end
				end
			end
		else


			local l = max(sqrt(e1x * e1x + e1y * e1y + e1z * e1z), sqrt(e2x * e2x + e2y * e2y + e2z * e2z),
				sqrt((e2x - e1x) ^ 2 + (e2y - e1y) ^ 2 + (e2z - e1z) ^ 2))
			local m = math.ceil(l / 0.4)
			for p in pairs(vus_) do vus_[p] = nil end
			for a = 0, m do
				for b = 0, m - a do
					local u, v = a / m, b / m
					local px, py, pz = ax + u * e1x + v * e2x, ay + u * e1y + v * e2y, az + u * e1z + v * e2z
					for ix = floor((px - 0.7) / CASE), floor((px + 0.7) / CASE) do
						for iy = floor((py - 0.7) / CASE), floor((py + 0.7) / CASE) do
							for iz = floor((pz - 0.7) / CASE), floor((pz + 0.7) / CASE) do
								local c = (ix + 64) + (iy + 64) * 128 + (iz + 64) * 16384
								if not vus_[c] then vus_[c] = true ajouter(c, i) end
							end
						end
					end
					pause()
				end
			end
		end
		if i % 72 == 1 then pause() end
	end
	return { tete = tete_, suiv = suiv, tri = tri }
end


local vu, tampon = {}, 0
local function impact(ox, oy, oz, dx, dy, dz, T, G, lmax)
	tampon = tampon + 1
	local Gt, Gsuiv, Gtri = G.tete, G.suiv, G.tri
	local best = huge
	local derniere
	for s = 0, lmax, 0.5 do
		local c = cleCase(ox + dx * s, oy + dy * s, oz + dz * s)
		if c ~= derniere then
			derniere = c
			local e = Gt[c]
			while e and e > 0 do
				local i = Gtri[e]
				e = Gsuiv[e]
				do
					if vu[i] ~= tampon then
						vu[i] = tampon
						local e1x, e1y, e1z, e2x, e2y, e2z = T[i + 3], T[i + 4], T[i + 5], T[i + 6], T[i + 7], T[i + 8]
						local px, py, pz = dy * e2z - dz * e2y, dz * e2x - dx * e2z, dx * e2y - dy * e2x
						local det = e1x * px + e1y * py + e1z * pz
						if det > 1e-9 or det < -1e-9 then
							local inv = 1 / det
							local sx, sy, sz = ox - T[i], oy - T[i + 1], oz - T[i + 2]
							local u = (sx * px + sy * py + sz * pz) * inv
							if u >= 0 and u <= 1 then
								local qx, qy, qz = sy * e1z - sz * e1y, sz * e1x - sx * e1z, sx * e1y - sy * e1x
								local v = (dx * qx + dy * qy + dz * qz) * inv
								if v >= 0 and u + v <= 1 then
									local t = (e2x * qx + e2y * qy + e2z * qz) * inv
									if t > 0 and t < best then best = t end
								end
							end
						end
					end
				end
			end
		end
	end
	return best
end







local byte, ldexp = string.byte, math.ldexp
local function i32(s, o)
	local a, b, c, d = byte(s, o + 1, o + 4)
	local n = a + b * 256 + c * 65536 + d * 16777216
	if n >= 2147483648 then n = n - 4294967296 end
	return n
end
local function u16(s, o)
	local a, b = byte(s, o + 1, o + 2)
	return a + b * 256
end
local function f32(s, o)
	local a, b, c, d = byte(s, o + 1, o + 4)
	local e = (d % 128) * 2 + floor(c / 128)
	local m = (c % 128) * 65536 + b * 256 + a
	local v
	if e == 0 then v = ldexp(m, -149) elseif e == 255 then v = 0 else v = ldexp(m + 8388608, e - 150) end
	return d >= 128 and -v or v
end


local function lire(chemin, depuis, taille)
	local f = file.Open(chemin, "rb", "GAME")
	if not f then return nil end
	local total = f:Size()
	depuis = depuis or 0
	taille = taille or (total - depuis)
	if depuis < 0 or taille < 0 or depuis + taille > total then f:Close() return nil end
	f:Seek(depuis)
	local morceaux, reste = {}, taille
	while reste > 0 do
		local k = min(reste, 262144)
		morceaux[#morceaux + 1] = f:Read(k)
		reste = reste - k
		if reste > 0 then pause() end
	end
	f:Close()
	return table.concat(morceaux)
end




local function groupeValide(X, sg)
	if sg < 0 or sg + 24 > #X then return false end
	local nverts, vertoff, nidx, idxoff = i32(X, sg), i32(X, sg + 4), i32(X, sg + 8), i32(X, sg + 12)
	if nverts < 0 or nverts > 65536 or nidx < 0 or nidx % 3 ~= 0 then return false end
	if sg + vertoff < 0 or sg + vertoff + nverts * 9 > #X or sg + idxoff < 0 or sg + idxoff + nidx * 2 > #X then return false end
	for q = 0, nidx - 1, max(1, floor(nidx / 24)) do
		if u16(X, sg + idxoff + q * 2) >= nverts then return false end
	end
	return true
end

local function tailleGroupes(Md, Xd)
	local nbp, bpidx, vbpoff = i32(Md, 232), i32(Md, 236), i32(Xd, 32)
	for _, t in ipairs({ 25, 33 }) do
		local ok = true
		for b = 0, nbp - 1 do
			local bo = bpidx + b * 16
			local nmod, modidx = i32(Md, bo + 4), i32(Md, bo + 12)
			local vb = vbpoff + b * 8
			for m = 0, nmod - 1 do
				local nmesh = i32(Md, bo + modidx + m * 148 + 72)
				local vm = vb + i32(Xd, vb + 4) + m * 8
				if i32(Xd, vm) > 0 then
					local vl = vm + i32(Xd, vm + 4)
					local vmeshoff = i32(Xd, vl + 4)
					for me = 0, nmesh - 1 do
						local vme = vl + vmeshoff + me * 9
						local nsg, sgoff = i32(Xd, vme), i32(Xd, vme + 4)
						for g = 0, nsg - 1 do
							if not groupeValide(Xd, vme + sgoff + g * t) then ok = false break end
						end
						if not ok then break end
					end
				end
				if not ok then break end
			end
			if not ok then break end
			pause()
		end
		if ok then return t end
	end
end











local BRAS_REPOS = { -0.959, 0.207, -0.191 }
local function peau(mdl, corps, b4, tete, cou, avecTete, bras, avantBras)
	local racine = mdl:gsub("%.mdl$", "")
	local vvd = racine .. ".vvd"
	local Md = lire(mdl)
	local Xd = Md and lire(racine .. ".dx90.vtx")
	local Vh = Xd and lire(vvd, 0, 64)
	if not (Md and Xd and Vh) or #Md < 240 or #Xd < 36 then return nil end
	pause()
	local nb, bi = i32(Md, 156), i32(Md, 160)
	if not b4 or b4 >= nb then return nil end
	local function p2b(k)
		local o, t = bi + k * 216 + 96, {}
		for q = 0, 11 do t[q + 1] = f32(Md, o + q * 4) end
		return t
	end
	local A = p2b(b4)
	local exclu = {}
	if tete and tete < nb then
		exclu[tete] = true
		for k = 0, nb - 1 do
			if exclu[i32(Md, bi + k * 216 + 4)] then exclu[k] = true end
		end
	end

	local brasDe, RB, pvx, pvy, pvz = {}, nil, 0, 0, 0
	if bras and avantBras and bras < nb and avantBras < nb then
		local function origine(k)
			local B = p2b(k)
			local x = -(B[1] * B[4] + B[5] * B[8] + B[9] * B[12])
			local y = -(B[2] * B[4] + B[6] * B[8] + B[10] * B[12])
			local z = -(B[3] * B[4] + B[7] * B[8] + B[11] * B[12])
			return A[1] * x + A[2] * y + A[3] * z + A[4], A[5] * x + A[6] * y + A[7] * z + A[8], A[9] * x + A[10] * y + A[11] * z + A[12]
		end
		pvx, pvy, pvz = origine(bras)
		local fx, fy, fz = origine(avantBras)
		local dx, dy, dz = fx - pvx, fy - pvy, fz - pvz
		local l = sqrt(dx * dx + dy * dy + dz * dz)
		if l > 1 then
			dx, dy, dz = dx / l, dy / l, dz / l
			local tx, ty, tz = BRAS_REPOS[1], BRAS_REPOS[2], BRAS_REPOS[3]
			local cx, cy, cz = dy * tz - dz * ty, dz * tx - dx * tz, dx * ty - dy * tx
			local sn = sqrt(cx * cx + cy * cy + cz * cz)
			local co = dx * tx + dy * ty + dz * tz
			if sn > 0.02 then
				local kx, ky, kz = cx / sn, cy / sn, cz / sn
				local v = 1 - co
				RB = { co + kx * kx * v, kx * ky * v - kz * sn, kx * kz * v + ky * sn,
					ky * kx * v + kz * sn, co + ky * ky * v, ky * kz * v - kx * sn,
					kz * kx * v - ky * sn, kz * ky * v + kx * sn, co + kz * kz * v }
				brasDe[bras] = true
				for k = 0, nb - 1 do
					if brasDe[i32(Md, bi + k * 216 + 4)] then brasDe[k] = true end
				end
			end
		end
	end
	local base = CRREF
	if cou and cou < nb then
		local B = p2b(cou)
		local x = -(B[1] * B[4] + B[5] * B[8] + B[9] * B[12])
		local y = -(B[2] * B[4] + B[6] * B[8] + B[10] * B[12])
		local z = -(B[3] * B[4] + B[7] * B[8] + B[11] * B[12])
		base = { A[1] * x + A[2] * y + A[3] * z + A[4], A[5] * x + A[6] * y + A[7] * z + A[8],
			A[9] * x + A[10] * y + A[11] * z + A[12] }
	end


	local nfix, fixstart, vstart = i32(Vh, 48), i32(Vh, 52), i32(Vh, 56)
	local segs = {}
	if nfix > 0 then
		local Fx = lire(vvd, fixstart, nfix * 12)
		if not Fx then return nil end
		local cum = 0
		for f = 0, nfix - 1 do
			local o = f * 12
			if i32(Fx, o) >= 0 then
				local cnt = i32(Fx, o + 8)
				segs[#segs + 1] = { cum, i32(Fx, o + 4), cnt }
				cum = cum + cnt
			end
		end
	else
		segs[1] = { 0, 0, i32(Vh, 16) }
	end
	local nbp, bpidx = i32(Md, 232), i32(Md, 236)
	local SM = {}
	for b = 0, nbp - 1 do
		local bo = bpidx + b * 16
		local nmod, bbase, modidx = i32(Md, bo + 4), max(i32(Md, bo + 8), 1), i32(Md, bo + 12)
		if nmod > 0 then
			local mo = bo + modidx + (floor(corps / bbase) % nmod) * 148
			local d0, cnt = floor(i32(Md, mo + 84) / 48), i32(Md, mo + 80)
			local VX, VY, VZ, VE, VB = {}, {}, {}, {}, {}
			SM[b] = { VX, VY, VZ, VE, VB }
			for _, sg in ipairs(segs) do

				local a0, a1 = max(d0, sg[1]), min(d0 + cnt, sg[1] + sg[3])
				if a1 > a0 then
					local Vd = lire(vvd, vstart + (sg[2] + a0 - sg[1]) * 48, (a1 - a0) * 48)
					if not Vd then return nil end
					for k = 0, a1 - a0 - 1 do
						local o = k * 48
						local w1, w2, w3 = f32(Vd, o), f32(Vd, o + 4), f32(Vd, o + 8)
						local b1, b2, b3 = byte(Vd, o + 13, o + 15)
						local dom = b1
						if w2 > w1 and w2 >= w3 then dom = b2 elseif w3 > w1 and w3 > w2 then dom = b3 end
						local x, y, z = f32(Vd, o + 16), f32(Vd, o + 20), f32(Vd, o + 24)
						local i = a0 + k - d0 + 1
						local X = A[1] * x + A[2] * y + A[3] * z + A[4]
						local Y = A[5] * x + A[6] * y + A[7] * z + A[8]
						local Z = A[9] * x + A[10] * y + A[11] * z + A[12]
						if RB then

							local wb = (brasDe[b1] and w1 or 0) + (brasDe[b2] and w2 or 0) + (brasDe[b3] and w3 or 0)
							if wb > 0 then
								local qx, qy, qz = X - pvx, Y - pvy, Z - pvz
								X = X + wb * (RB[1] * qx + RB[2] * qy + RB[3] * qz + pvx - X)
								Y = Y + wb * (RB[4] * qx + RB[5] * qy + RB[6] * qz + pvy - Y)
								Z = Z + wb * (RB[7] * qx + RB[8] * qy + RB[9] * qz + pvz - Z)
							end
						end
						VX[i], VY[i], VZ[i] = X, Y, Z
						VE[i] = exclu[dom] or false
						if VE[i] then VB[i] = dom end
						if k % 16 == 15 then pause() end
					end
				end
			end
		end
	end

	local dxc, dyc, dzc = base[1] - CRREF[1], base[2] - CRREF[2], base[3] - CRREF[3]
	local vbpoff = i32(Xd, 32)
	local tg = tailleGroupes(Md, Xd)
	if not tg then return nil end
	pause()
	local T, n, cpt = {}, 0, 0

	local Hv = {}
	if avecTete then
		local vus = {}
		for _, S in pairs(SM) do
			local VX, VY, VZ, VB = S[1], S[2], S[3], S[5]
			for i, bo in pairs(VB) do
				local x, y, z = VX[i], VY[i], VZ[i]
				local cx, cy, cz = x - dxc, y - dyc, z - dzc
				if cx > -12 and cx < 12 and cz > -11 and cz < 11 and cy > -8 and cy < 18 then
					local c = floor(x * 2) .. "," .. floor(y * 2) .. "," .. floor(z * 2)
					if not vus[c] then
						vus[c] = true
						Hv[#Hv + 1], Hv[#Hv + 2], Hv[#Hv + 3], Hv[#Hv + 4] = x, y, z, bo
					end
				end
			end
			pause()
		end
	end
	for b = 0, nbp - 1 do
		local bo = bpidx + b * 16
		local nmod, bbase, modidx = i32(Md, bo + 4), max(i32(Md, bo + 8), 1), i32(Md, bo + 12)
		if nmod > 0 then
			local m = floor(corps / bbase) % nmod
			local mo = bo + modidx + m * 148
			local nmesh, meshidx, mvidx = i32(Md, mo + 72), i32(Md, mo + 76), i32(Md, mo + 84)
			local vb = vbpoff + b * 8
			local vm = vb + i32(Xd, vb + 4) + m * 8
			local nlod, lodoff = i32(Xd, vm), i32(Xd, vm + 4)
			if nlod > 0 then
				local vl = vm + lodoff
				local vmeshoff = i32(Xd, vl + 4)
				for me = 0, nmesh - 1 do
					local mvoff = i32(Md, mo + meshidx + me * 116 + 12)
					local vme = vl + vmeshoff + me * 9
					local nsg, sgoff = i32(Xd, vme), i32(Xd, vme + 4)
					local bv = mvoff + 1
					local S = SM[b]
					local VX, VY, VZ, VE = S[1], S[2], S[3], S[4]
					for g = 0, nsg - 1 do
						local sg = vme + sgoff + g * tg
						local vo, nidx, io = sg + i32(Xd, sg + 4), i32(Xd, sg + 8), sg + i32(Xd, sg + 12)
						for q = 0, nidx - 3, 3 do
							local i1 = bv + u16(Xd, vo + u16(Xd, io + q * 2) * 9 + 4)
							local i2 = bv + u16(Xd, vo + u16(Xd, io + q * 2 + 2) * 9 + 4)
							local i3 = bv + u16(Xd, vo + u16(Xd, io + q * 2 + 4) * 9 + 4)
							local x1, x2, x3 = VX[i1], VX[i2], VX[i3]
							if x1 and x2 and x3 and not (VE[i1] or VE[i2] or VE[i3]) then
								local y1, y2, y3, z1, z2, z3 = VY[i1], VY[i2], VY[i3], VZ[i1], VZ[i2], VZ[i3]
								local cx = (x1 + x2 + x3) / 3 - dxc
								local cy = (y1 + y2 + y3) / 3 - dyc
								local cz = (z1 + z2 + z3) / 3 - dzc
								if cx > -12 and cx < 12 and cz > -11 and cz < 11 and cy > -8 and cy < 18 then
									T[n + 1], T[n + 2], T[n + 3] = x1, y1, z1
									T[n + 4], T[n + 5], T[n + 6] = x2 - x1, y2 - y1, z2 - z1
									T[n + 7], T[n + 8], T[n + 9] = x3 - x1, y3 - y1, z3 - z1
									n = n + 9
								end
							end
							cpt = cpt + 1
							if cpt % 32 == 0 then pause() end
						end
					end
				end
			end
		end
	end
	return T, n, base, avecTete and Hv or nil
end





local taches, co, fini_, nom_ = {}, nil, nil, nil
local function avancer()
	if not co then
		local t = table.remove(taches, 1)
		if not t then
			hook.Remove("Think", "KvnCosm_Peau")
			return
		end
		co, fini_, nom_ = coroutine.create(t[1]), t[2], t[3]
	end
	debut = SysTime()
	local ok, res = coroutine.resume(co)
	if not ok then
		ErrorNoHalt("[KvnCosm] mesure de " .. tostring(nom_) .. " : " .. tostring(res) .. "\n")
		co = nil
		fini_(nil)
	elseif coroutine.status(co) == "dead" then
		co = nil
		fini_(res)
	end
end

function P.Executer(fonction, fini, nom)
	taches[#taches + 1] = { fonction, fini, nom }
	hook.Add("Think", "KvnCosm_Peau", avancer)
end






function P.Corps(ent, utiles)
	local m, mu, base = 0, 0, 1
	for _, g in ipairs(ent:GetBodyGroups() or {}) do
		local nb = max(g.num or 1, 1)
		local v = (ent:GetBodygroup(g.id) or 0) * base
		m = m + v
		if not utiles or utiles[g.id] then mu = mu + v end
		base = base * nb
	end
	return m, mu
end






local reperes = {}
function P.Repere(mdl, b4, b)
	local cle = mdl .. "|" .. b4 .. "|" .. b
	if reperes[cle] ~= nil then return reperes[cle] or nil end
	local Md = lire(mdl, 0, 240)
	if not Md or #Md < 240 then reperes[cle] = false return nil end
	local nb, bi = i32(Md, 156), i32(Md, 160)
	if b4 >= nb or b >= nb then reperes[cle] = false return nil end
	Md = lire(mdl, 0, bi + nb * 216)
	if not Md then reperes[cle] = false return nil end
	local function p2b(k)
		local o, t = bi + k * 216 + 96, {}
		for q = 0, 11 do t[q + 1] = f32(Md, o + q * 4) end
		return t
	end
	local A, B = p2b(b4), p2b(b)

	local ox = -(B[1] * B[4] + B[5] * B[8] + B[9] * B[12])
	local oy = -(B[2] * B[4] + B[6] * B[8] + B[10] * B[12])
	local oz = -(B[3] * B[4] + B[7] * B[8] + B[11] * B[12])
	local function pt(x, y, z) return A[1] * x + A[2] * y + A[3] * z + A[4], A[5] * x + A[6] * y + A[7] * z + A[8], A[9] * x + A[10] * y + A[11] * z + A[12] end
	local function dir(x, y, z) return A[1] * x + A[2] * y + A[3] * z, A[5] * x + A[6] * y + A[7] * z, A[9] * x + A[10] * y + A[11] * z end
	local r = { pt(ox, oy, oz) }

	local x1, x2, x3 = dir(B[1], B[2], B[3])
	local y1, y2, y3 = dir(B[5], B[6], B[7])
	local z1, z2, z3 = dir(B[9], B[10], B[11])
	r[4], r[5], r[6], r[7], r[8], r[9], r[10], r[11], r[12] = x1, x2, x3, y1, y2, y3, z1, z2, z3
	reperes[cle] = r
	return r
end








local function sommetsOs(mdl, corps, os, sauf)
	local racine = mdl:gsub("%.mdl$", "")
	local vvd = racine .. ".vvd"
	local Md = lire(mdl)
	local Vh = Md and lire(vvd, 0, 64)
	if not (Md and Vh) or #Md < 240 then return nil end
	pause()
	local nb, bi = i32(Md, 156), i32(Md, 160)
	if not os or os >= nb then return nil end
	local o = bi + os * 216 + 96
	local A = {}
	for q = 0, 11 do A[q + 1] = f32(Md, o + q * 4) end
	local dans = { [os] = true }
	for k = 0, nb - 1 do
		local p = i32(Md, bi + k * 216 + 4)
		if dans[p] and k ~= sauf then dans[k] = true end
	end
	local nfix, fixstart, vstart = i32(Vh, 48), i32(Vh, 52), i32(Vh, 56)
	local segs = {}
	if nfix > 0 then
		local Fx = lire(vvd, fixstart, nfix * 12)
		if not Fx then return nil end
		local cum = 0
		for fx = 0, nfix - 1 do
			local q = fx * 12
			if i32(Fx, q) >= 0 then
				local cnt = i32(Fx, q + 8)
				segs[#segs + 1] = { cum, i32(Fx, q + 4), cnt }
				cum = cum + cnt
			end
		end
	else
		segs[1] = { 0, 0, i32(Vh, 16) }
	end
	local nbp, bpidx = i32(Md, 232), i32(Md, 236)
	local L = {}
	for b = 0, nbp - 1 do
		local bo = bpidx + b * 16
		local nmod, bbase, modidx = i32(Md, bo + 4), max(i32(Md, bo + 8), 1), i32(Md, bo + 12)
		if nmod > 0 then
			local mo = bo + modidx + (floor(corps / bbase) % nmod) * 148
			local d0, cnt = floor(i32(Md, mo + 84) / 48), i32(Md, mo + 80)
			for _, sg in ipairs(segs) do
				local a0, a1 = max(d0, sg[1]), min(d0 + cnt, sg[1] + sg[3])
				if a1 > a0 then
					local Vd = lire(vvd, vstart + (sg[2] + a0 - sg[1]) * 48, (a1 - a0) * 48)
					if not Vd then return nil end
					for k = 0, a1 - a0 - 1 do
						local q = k * 48
						local w1, w2, w3 = f32(Vd, q), f32(Vd, q + 4), f32(Vd, q + 8)
						local b1, b2, b3 = byte(Vd, q + 13, q + 15)
						local wb = (dans[b1] and w1 or 0) + (dans[b2] and w2 or 0) + (dans[b3] and w3 or 0)
						if wb > 0.05 then
							local x, y, z = f32(Vd, q + 16), f32(Vd, q + 20), f32(Vd, q + 24)
							L[#L + 1] = A[1] * x + A[2] * y + A[3] * z + A[4]
							L[#L + 1] = A[5] * x + A[6] * y + A[7] * z + A[8]
							L[#L + 1] = A[9] * x + A[10] * y + A[11] * z + A[12]
							L[#L + 1] = wb
						end
						if k % 32 == 31 then pause() end
					end
				end
			end
		end
	end
	return L
end
P.Os = sommetsOs

P.Pause, P.Grille, P.Impact, P.Lire = pause, grille, impact, peau

