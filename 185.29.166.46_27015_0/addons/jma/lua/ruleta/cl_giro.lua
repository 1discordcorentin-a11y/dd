-- oink.industries
-- lua source: addons/jma/lua/ruleta/cl_giro.lua
local C = RULETA.C
local R = RULETA.R

local PASO, ALTA, QUIETA = 360 / 37, 100, 18
local W0, W1, DESDE = 760, 190, -122
local PISTA, CASILLA = Vector(14.55, 0, 34.02), Vector(7.75, 0, 31.36)

local function En(ang, r, z)
	ang = math.rad(ang)
	return RULETA.RUEDA + Vector(math.cos(ang) * r, math.sin(ang) * r, z)
end

local function Lugar(n) return -R.CASILLA[n] * PASO end

local function Falta(u) return (W0 + ALTA) * (R.TOCA - u) + (W1 - W0) * (R.TOCA * R.TOCA - u * u) / (2 * R.TOCA) end

local function Saltos(g)
	local function Azar(que, a, b) return util.SharedRandom("ruleta" .. que, a, b, g.s) end
	local function Entero(que, a, b) return math.floor(Azar(que, a, b + .999)) end

	local lista = {
		{Azar("d1", .40, .52), Entero("p1", 4, 8), Azar("a1", 1.3, 2.1)},
		{Azar("d2", .28, .36), Entero("p2", 2, 4), Azar("a2", .7, 1.1)},
		{Azar("d3", .20, .26), Entero("p3", -1, 2), Azar("a3", .4, .6)},
		{Azar("d4", .12, .17), Entero("p4", -1, 1), Azar("a4", .2, .35)}
	}

	local pasos = 0
	for _, s in ipairs(lista) do pasos = pasos + s[2] end

	return lista, pasos
end

local function Bajada(r)
	if (r > 13.7) then return Lerp((r - 13.7) / .85, 34.1, 34.02) end
	return Lerp((r - 10.05) / 3.65, 31.95, 34.1)
end

function C.Tiempo(v) return v.e.giro and CurTime() - v.e.giro.t or 99 end

function C.Rueda(v, dt)
	local u = C.Tiempo(v)

	v.vel = v.vel or QUIETA

	if (u < 0) then
		v.vel = Lerp(math.min(dt / math.max(-u, dt), 1), v.vel, ALTA)
	elseif (u < R.TOCA) then
		v.vel = ALTA
	else
		v.vel = math.Approach(v.vel, QUIETA, dt * 42)
	end

	v.ang = ((v.ang or 0) - v.vel * dt) % 360

	if (v.e.giro and v.e.giro.s != v.semilla and u >= 0) then
		local g = v.e.giro
		v.semilla = g.s
		v.saltos, v.pasos = Saltos(g)
		v.llega = Lugar(g.n) - v.pasos * PASO
		v.ajuste = math.NormalizeAngle(v.ang + ALTA * math.min(u, R.TOCA) + v.llega - Falta(0) - DESDE) / R.TOCA
	end
end

function C.Bola(v)
	local g, u = v.e.giro, C.Tiempo(v)

	if (!g or u < 0 or v.semilla != g.s) then
		local ang = v.ang + Lugar(v.reposa or 0)
		if (u < -.9 or !g) then
			v.saca = ang
			return En(ang, CASILLA.x, CASILLA.z)
		end

		v.saca = v.saca or ang
		local k = math.Clamp((u + .9) / .65, 0, 1)
		k = k * k * (3 - 2 * k)
		return En(v.saca + math.NormalizeAngle(DESDE - v.saca) * k, Lerp(k, CASILLA.x, PISTA.x), Lerp(k, CASILLA.z, PISTA.z) + math.sin(k * math.pi) * 2.5)
	end

	if (u < R.TOCA) then
		local ang = v.ang + v.llega - Falta(u) - v.ajuste * (R.TOCA - u)
		local r, alza = PISTA.x, 0

		if (u > R.CAE) then
			local k = (u - R.CAE) / (R.TOCA - R.CAE)
			r = Lerp(k ^ 1.7, PISTA.x, 10.05)
			if (k > .62) then alza = math.sin((k - .62) / .38 * math.pi) * .7 end
		end

		return En(ang, r, Bajada(r) + alza)
	end

	local t, rel, r, z = u - R.TOCA, v.llega, 10.05, 31.95

	for _, s in ipairs(v.saltos) do
		local k = math.min(t / s[1], 1)
		if (k < 1) then return En(v.ang + rel + s[2] * PASO * k, Lerp(k, r, CASILLA.x), Lerp(k, z, CASILLA.z) + 4 * k * (1 - k) * s[3]) end

		t, rel, r, z = t - s[1], rel + s[2] * PASO, CASILLA.x, CASILLA.z
	end

	return En(v.ang + Lugar(g.n), CASILLA.x, CASILLA.z)
end

function C.Mano(v)
	local u = C.Tiempo(v)
	if (u < -1 or u > .55) then return end

	local pos = u < 0 and C.Bola(v) or En(DESDE + 30 * math.min(u * 6, 1), PISTA.x, PISTA.z)
	return pos + Vector(0, 0, 1.6), u < -.7 and (u + 1) / .3 or u > .2 and 1 - (u - .2) / .35 or 1
end

