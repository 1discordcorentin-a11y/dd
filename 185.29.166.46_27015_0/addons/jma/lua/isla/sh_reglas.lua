-- oink.industries
-- lua source: addons/jma/lua/isla/sh_reglas.lua
local M = ISLA
local ESQ, LADO, HEX = M.ESQ, M.LADO, M.HEX

M.CUESTA = {camino = {1, 1, 0, 0, 0}, pueblo = {1, 1, 1, 1, 0}, ciudad = {0, 0, 0, 2, 3}, carta = {0, 0, 1, 1, 1}}
M.PIEZAS = {camino = 15, pueblo = 5, ciudad = 4}
M.BANCO = 19
M.TIRO = 2.4

function M.Suma(t)
	local n = 0
	for i = 1, 5 do n = n + (t[i] or 0) end
	return n
end

function M.Alcanza(tiene, cuesta)
	for i = 1, 5 do if ((tiene[i] or 0) < (cuesta[i] or 0)) then return false end end
	return true
end

function M.Puntitos(n) return n and 6 - math.abs(7 - n) or 0 end

function M.Quedan(e, a)
	local camino, pueblo, ciudad = M.PIEZAS.camino, M.PIEZAS.pueblo, M.PIEZAS.ciudad
	for _, b in pairs(e.c) do if (b == a) then camino = camino - 1 end end
	for _, p in pairs(e.p) do
		if (p.a == a) then
			if (p.c) then ciudad = ciudad - 1 else pueblo = pueblo - 1 end
		end
	end
	return {camino = camino, pueblo = pueblo, ciudad = ciudad}
end

function M.PuedeCamino(e, a, l)
	local lado = LADO[l]
	if (!lado or e.c[l]) then return false end
	if (e.funda) then return lado.a == e.funda.v or lado.b == e.funda.v end

	for _, v in ipairs({lado.a, lado.b}) do
		local p = e.p[v]
		if (p and p.a == a) then return true end
		if (!p) then
			for _, otro in ipairs(ESQ[v].l) do if (e.c[otro] == a) then return true end end
		end
	end
	return false
end

function M.PuedePueblo(e, a, v)
	if (!ESQ[v] or e.p[v]) then return false end
	for _, w in ipairs(ESQ[v].v) do if (e.p[w]) then return false end end
	if (e.funda) then return true end
	for _, l in ipairs(ESQ[v].l) do if (e.c[l] == a) then return true end end
	return false
end

function M.PuedeCiudad(e, a, v)
	local p = e.p[v]
	return p != nil and p.a == a and !p.c
end

local PUEDE = {camino = {LADO, M.PuedeCamino}, pueblo = {ESQ, M.PuedePueblo}, ciudad = {ESQ, M.PuedeCiudad}}

function M.Lugares(e, a, que)
	local t = {}
	for i = 1, #PUEDE[que][1] do if (PUEDE[que][2](e, a, i)) then t[#t + 1] = i end end
	return t
end

local function Recorre(e, a, v, usados)
	local mejor = 0
	local p = e.p[v]
	if (p and p.a != a and next(usados)) then return 0 end

	for _, l in ipairs(ESQ[v].l) do
		if (e.c[l] == a and !usados[l]) then
			usados[l] = true
			mejor = math.max(mejor, 1 + Recorre(e, a, LADO[l].a == v and LADO[l].b or LADO[l].a, usados))
			usados[l] = nil
		end
	end
	return mejor
end

function M.Largo(e, a)
	local mejor, vistas = 0, {}
	for l, b in pairs(e.c) do
		if (b == a) then
			for _, v in ipairs({LADO[l].a, LADO[l].b}) do
				if (!vistas[v]) then
					vistas[v] = true
					mejor = math.max(mejor, Recorre(e, a, v, {}))
				end
			end
		end
	end
	return mejor
end

function M.Tasa(e, a, r)
	local x = 4
	for v, p in pairs(e.p) do
		if (p.a == a and ESQ[v].p) then
			local que = e.pu[ESQ[v].p]
			if (que == r) then return 2 end
			if (que == 0) then x = 3 end
		end
	end
	return x
end

function M.Publicos(e, a)
	local n = (e.ruta == a and 2 or 0) + (e.tropa == a and 2 or 0)
	for _, p in pairs(e.p) do if (p.a == a) then n = n + (p.c and 2 or 1) end end
	return n
end

function M.Rinde(e, a)
	local t = {0, 0, 0, 0, 0}
	for v, p in pairs(e.p) do
		if (p.a == a) then
			for _, h in ipairs(ESQ[v].h) do
				local x = e.h[h]
				if (x.t > 0 and h != e.lad) then t[x.t] = t[x.t] + M.Puntitos(x.n) * (p.c and 2 or 1) end
			end
		end
	end
	return t
end

function M.Victimas(e, a, h)
	local t, ya = {}, {}
	for _, v in ipairs(HEX[h].e) do
		local p = e.p[v]
		if (p and p.a != a and !ya[p.a]) then
			ya[p.a] = true
			if (e.j[p.a].n > 0) then t[#t + 1] = p.a end
		end
	end
	return t
end

function M.Oferta(x)
	if (!istable(x)) then return end
	local t = {}
	for i = 1, 5 do
		local n = x[i] or 0
		if (!isnumber(n) or n % 1 != 0 or n < 0 or n > 19) then return end
		t[i] = n
	end
	return t
end

