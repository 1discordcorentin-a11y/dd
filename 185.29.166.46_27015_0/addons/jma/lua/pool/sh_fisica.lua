-- oink.industries
-- lua source: addons/jma/lua/pool/sh_fisica.lua
local F = {}
POOLBAR.F = F

F.R, F.L, F.W = 1.125, 39, 19.5
F.PASO, F.FINO = 1 / 200, 1024
F.ESQUINA, F.MEDIO = 3.6, 2.75

local R, L, W, H = F.R, F.L, F.W, F.PASO
local D = R * 2
local G = 386
local DESLIZA, RUEDA = .2 * G, .0125 * G
local sqrt, abs, max, min = math.sqrt, math.abs, math.max, math.min

F.HOYOS = {
	{-L - 1.05, W + 1.05, 2.7}, {0, W + 2, 2.05}, {L + 1.05, W + 1.05, 2.7},
	{-L - 1.05, -W - 1.05, 2.7}, {0, -W - 2, 2.05}, {L + 1.05, -W - 1.05, 2.7}
}

local BANDAS, PUNTAS = {}, {}

local function Banda(ax, ay, bx, by, nx, ny)
	local dx, dy = bx - ax, by - ay
	local largo = sqrt(dx * dx + dy * dy)
	dx, dy = dx / largo, dy / largo
	local n1, n2 = -dy, dx
	if (n1 * nx + n2 * ny < 0) then n1, n2 = -n1, -n2 end
	BANDAS[#BANDAS + 1] = {ax = ax, ay = ay, dx = dx, dy = dy, nx = n1, ny = n2, largo = largo, blanda = nx != 0 and ny != 0}
end

local ce, me = F.ESQUINA, F.MEDIO
local je, jm = 2.4, 1.9
local ec, es, mc, ms = math.cos(math.rad(38)) * je, math.sin(math.rad(38)) * je, math.cos(math.rad(72)) * jm, math.sin(math.rad(72)) * jm

for _, sy in ipairs({1, -1}) do
	for _, sx in ipairs({1, -1}) do
		Banda(sx * me, sy * W, sx * (L - ce), sy * W, 0, -sy)
		Banda(sx * (L - ce), sy * W, sx * (L - ce + ec), sy * (W + es), sx, -sy)
		Banda(sx * me, sy * W, sx * (me - mc), sy * (W + ms), -sx, -sy)
		Banda(sx * L, sy * (W - ce), sx * (L + es), sy * (W - ce + ec), -sx, sy)
		PUNTAS[#PUNTAS + 1] = {sx * me, sy * W}
		PUNTAS[#PUNTAS + 1] = {sx * (L - ce), sy * W}
		PUNTAS[#PUNTAS + 1] = {sx * L, sy * (W - ce)}
	end
end
for _, sx in ipairs({1, -1}) do Banda(sx * L, -(W - ce), sx * L, W - ce, -sx, 0) end

F.BANDAS, F.PUNTAS = BANDAS, PUNTAS

function F.Redondo(x) return math.floor(x * F.FINO + .5) / F.FINO end

function F.Nueva(bolas)
	local s = {x = {}, y = {}, vx = {}, vy = {}, wx = {}, wy = {}, wz = {}, hay = {}, va = {}, ev = {}, n = 0, t = 0}
	for i = 0, 15 do
		local b = bolas[i]
		s.x[i], s.y[i], s.hay[i], s.va[i] = b and b[1] or 0, b and b[2] or 0, b and true or false, false
		s.vx[i], s.vy[i], s.wx[i], s.wy[i], s.wz[i] = 0, 0, 0, 0, 0
	end
	return s
end

function F.Pega(s, dx, dy, v, lado, alto)
	local k = 2.5 * v / R
	s.vx[0], s.vy[0], s.va[0] = dx * v, dy * v, true
	s.wx[0], s.wy[0], s.wz[0] = -dy * alto * k, dx * alto * k, lado * k * .8
	s.golpe = v
end

local function Anota(s, t, que, i, j, fuerza)
	s.ev[#s.ev + 1] = {t = t, que = que, i = i, j = j, f = fuerza, x = s.x[i], y = s.y[i]}
end

local function Choca(s, i, j, t)
	local nx, ny = s.x[j] - s.x[i], s.y[j] - s.y[i]
	local d = sqrt(nx * nx + ny * ny)
	if (d < 1e-6) then nx, ny, d = 1, 0, 1 end
	nx, ny = nx / d, ny / d

	local rel = (s.vx[i] - s.vx[j]) * nx + (s.vy[i] - s.vy[j]) * ny
	if (rel <= 0) then return end

	local p = rel * .97
	s.vx[i], s.vy[i] = s.vx[i] - p * nx, s.vy[i] - p * ny
	s.vx[j], s.vy[j] = s.vx[j] + p * nx, s.vy[j] + p * ny
	s.va[i], s.va[j] = true, true
	if (rel > .4) then Anota(s, t, "bola", i, j, rel) end
end

local function Rebota(s, i, nx, ny, t, blanda)
	local vn = s.vx[i] * nx + s.vy[i] * ny
	if (vn >= 0) then return end

	local tx, ty = -ny, nx
	local vt = s.vx[i] * tx + s.vy[i] * ty
	local e = blanda and .45 or max(.9 + vn * .00025, .7)
	local roce = vt - R * s.wz[i]
	local tope = .16 * (1 + e) * -vn
	local p = max(min(-roce * 2 / 7, tope), -tope)

	s.vx[i], s.vy[i] = -vn * e * nx + (vt + p) * tx, -vn * e * ny + (vt + p) * ty
	s.wz[i] = s.wz[i] - p * 2.5 / R

	local rueda, gira = s.wx[i] * tx + s.wy[i] * ty, s.wx[i] * nx + s.wy[i] * ny
	rueda = rueda * .2
	s.wx[i], s.wy[i] = rueda * tx + gira * nx, rueda * ty + gira * ny
	Anota(s, t, "banda", i, nil, -vn)
end

local function Pared(s, i, queda)
	local x, y, vx, vy = s.x[i], s.y[i], s.vx[i], s.vy[i]
	local mejor, nx, ny, blanda = queda, nil, nil, false

	for k = 1, #BANDAS do
		local b = BANDAS[k]
		local vn = vx * b.nx + vy * b.ny
		if (vn < 0) then
			local d = (x - b.ax) * b.nx + (y - b.ay) * b.ny - R
			if (d > -R) then
				local t = max(d / -vn, 0)
				if (t < mejor) then
					local u = (x + vx * t - b.ax) * b.dx + (y + vy * t - b.ay) * b.dy
					if (u >= 0 and u <= b.largo) then mejor, nx, ny, blanda = t, b.nx, b.ny, b.blanda end
				end
			end
		end
	end

	local vv = vx * vx + vy * vy
	for k = 1, #PUNTAS do
		local px, py = x - PUNTAS[k][1], y - PUNTAS[k][2]
		local b = px * vx + py * vy
		if (b < 0) then
			local c = px * px + py * py - R * R
			local q = b * b - vv * c
			if (q > 0) then
				local t = max((-b - sqrt(q)) / vv, 0)
				if (t < mejor) then
					local qx, qy = px + vx * t, py + vy * t
					local d = sqrt(qx * qx + qy * qy)
					mejor, nx, ny, blanda = t, qx / d, qy / d, true
				end
			end
		end
	end

	return mejor, nx, ny, blanda
end

local function Frena(s, i)
	local vx, vy, wx, wy = s.vx[i], s.vy[i], s.wx[i], s.wy[i]
	local ux, uy = vx - R * wy, vy + R * wx
	local u = sqrt(ux * ux + uy * uy)
	local cede = DESLIZA * H

	if (u > cede * 3.5) then
		local ax, ay = -ux / u * cede, -uy / u * cede
		s.vx[i], s.vy[i] = vx + ax, vy + ay
		s.wx[i], s.wy[i] = wx + ay * 2.5 / R, wy - ax * 2.5 / R
	else
		vx, vy = vx - ux * 2 / 7, vy - uy * 2 / 7
		local v = sqrt(vx * vx + vy * vy)
		local k = v > RUEDA * H + .05 and (v - RUEDA * H) / v or 0
		vx, vy = vx * k, vy * k
		s.vx[i], s.vy[i], s.wx[i], s.wy[i] = vx, vy, -vy / R, vx / R
		if (k == 0) then s.va[i] = false end
	end

	local wz = s.wz[i]
	wz = wz - wz * .5 * H
	s.wz[i] = abs(wz) > 9 * H and wz - (wz > 0 and 9 or -9) * H or 0
end

function F.Paso(s)
	local queda = H
	local x, y, vx, vy, hay, va = s.x, s.y, s.vx, s.vy, s.hay, s.va

	for vuelta = 1, 90 do
		local te, ti, tj, tnx, tny, tb = queda, nil, nil, nil, nil, false

		for i = 0, 15 do
			if (va[i]) then
				local xi, yi, vxi, vyi = x[i], y[i], vx[i], vy[i]
				local alcance = (abs(vxi) + abs(vyi)) * queda

				if (abs(xi) + alcance > L - R or abs(yi) + alcance > W - R) then
					local t, nx, ny, blanda = Pared(s, i, te)
					if (nx) then te, ti, tj, tnx, tny, tb = t, i, nil, nx, ny, blanda end
				end

				for j = 0, 15 do
					if (hay[j] and j != i and (j > i or !va[j])) then
						local dx, dy = x[j] - xi, y[j] - yi
						local wx, wy = vx[j] - vxi, vy[j] - vyi
						local b = dx * wx + dy * wy
						if (b < 0) then
							local c = dx * dx + dy * dy - D * D
							if (c <= 0) then
								if (te > 0) then te, ti, tj = 0, i, j end
							else
								local a = wx * wx + wy * wy
								local q = b * b - a * c
								if (q > 0) then
									local t = (-b - sqrt(q)) / a
									if (t < te) then te, ti, tj = t, i, j end
								end
							end
						end
					end
				end
			end
		end

		for i = 0, 15 do
			if (va[i]) then x[i], y[i] = x[i] + vx[i] * te, y[i] + vy[i] * te end
		end

		if (!ti) then break end
		queda = queda - te
		if (tj) then Choca(s, ti, tj, s.t + H - queda) else Rebota(s, ti, tnx, tny, s.t + H - queda, tb) end
	end

	s.n = s.n + 1
	s.t = s.n * H

	for i = 0, 15 do
		if (va[i]) then
			if (abs(x[i]) > L - 1.6 or abs(y[i]) > W - .6) then
				for k = 1, 6 do
					local h = F.HOYOS[k]
					local dx, dy = x[i] - h[1], y[i] - h[2]
					local lejos = abs(x[i]) > L + 1.6 or abs(y[i]) > W + 1.9
					if (dx * dx + dy * dy < (lejos and 36 or h[3] * h[3])) then
						Anota(s, s.t, "cae", i, k, sqrt(vx[i] * vx[i] + vy[i] * vy[i]))
						s.ev[#s.ev].vx, s.ev[#s.ev].vy = vx[i], vy[i]
						hay[i], va[i] = false, false
						vx[i], vy[i] = 0, 0
						break
					end
				end
			end
			if (va[i]) then Frena(s, i) end
		end
	end
end

function F.Quieta(s)
	for i = 0, 15 do if (s.va[i]) then return false end end
	return true
end

function F.Corre(s, tope)
	for _ = 1, (tope or 30) / H do
		F.Paso(s)
		if (F.Quieta(s)) then break end
	end
	return s
end

function F.Bolas(s)
	local bolas = {}
	for i = 0, 15 do if (s.hay[i]) then bolas[i] = {F.Redondo(s.x[i]), F.Redondo(s.y[i])} end end
	return bolas
end

function F.Fuerza(p) return F.Redondo(9 + (p ^ 1.7) * 330) end

function F.Libre(bolas, x, y, sin)
	if (abs(x) > L - R or abs(y) > W - R) then return false end
	for i, b in pairs(bolas) do
		if (i != sin and (b[1] - x) ^ 2 + (b[2] - y) ^ 2 < (D + .01) ^ 2) then return false end
	end
	return true
end

function F.Primera(bolas, x, y, dx, dy)
	local t, cual = math.huge, nil
	for i, b in pairs(bolas) do
		if (i != 0) then
			local px, py = b[1] - x, b[2] - y
			local largo = px * dx + py * dy
			local q = D * D - (px * px + py * py - largo * largo)
			if (largo > 0 and q > 0 and largo - sqrt(q) < t) then t, cual = largo - sqrt(q), i end
		end
	end
	if (cual) then return t, cual end

	local tx = dx > 0 and (L - R - x) / dx or dx < 0 and (-L + R - x) / dx or math.huge
	local ty = dy > 0 and (W - R - y) / dy or dy < 0 and (-W + R - y) / dy or math.huge
	return max(min(tx, ty), 0)
end

