-- oink.industries
-- lua source: addons/jma/lua/magnate/sh_reglas.lua
local M = MAGNATE
local CASILLAS, GRUPOS = M.CASILLAS, M.GRUPOS

function M.Hipoteca(c) return CASILLAS[c].x / 2 end
function M.Rescate(c) return math.ceil(CASILLAS[c].x * .55) end
function M.Interes(c) return math.ceil(CASILLAS[c].x * .05) end
function M.Obra(c) return CASILLAS[c].g <= 8 and M.CIUDADES[CASILLAS[c].g].casa or 0 end

function M.Tiene(e, a, c) return e.p[c] != nil and e.p[c].de == a end

function M.Cuantas(e, a, g)
	local n = 0
	for _, c in ipairs(GRUPOS[g]) do if (M.Tiene(e, a, c)) then n = n + 1 end end
	return n
end

function M.Completo(e, a, g) return M.Cuantas(e, a, g) == #GRUPOS[g] end

function M.Edificado(e, g)
	for _, c in ipairs(GRUPOS[g]) do if (e.p[c] and e.p[c].casas > 0) then return true end end
	return false
end

function M.Quedan(e)
	local casas, hoteles = M.Config.Houses, M.Config.Hotels
	for _, p in pairs(e.p) do
		if (p.casas == 5) then hoteles = hoteles - 1 else casas = casas - p.casas end
	end
	return casas, hoteles
end

function M.Renta(e, c, suma, especial)
	local p, q = e.p[c], CASILLAS[c]
	if (!p or p.hip) then return 0 end

	if (q.t == "vuelo") then return 25 * 2 ^ (M.Cuantas(e, p.de, 9) - 1) * (especial and 2 or 1) end
	if (q.t == "servicio") then return suma * ((especial or M.Completo(e, p.de, 10)) and 10 or 4) end
	if (p.casas == 0 and M.Completo(e, p.de, q.g)) then return q.r[1] * 2 end

	return q.r[p.casas + 1]
end

local function Extremos(e, g)
	local menos, mas, hip = 5, 0, false
	for _, c in ipairs(GRUPOS[g]) do
		local p = e.p[c]
		if (p) then menos, mas, hip = math.min(menos, p.casas), math.max(mas, p.casas), hip or p.hip end
	end
	return menos, mas, hip
end

function M.PuedeConstruir(e, a, c)
	local q, p = CASILLAS[c], e.p[c]
	if (!q or q.t != "calle" or !p or p.de != a) then return false end
	if (!M.Completo(e, a, q.g)) then return false, "falta_grupo" end

	local menos, _, hip = Extremos(e, q.g)
	if (hip) then return false, "hay_hipoteca" end
	if (p.casas >= 5) then return false, "ya_hotel" end
	if (p.casas > menos) then return false, "parejo" end

	local casas, hoteles = M.Quedan(e)
	if (p.casas < 4 and casas < 1) then return false, "sin_casas" end
	if (p.casas == 4 and hoteles < 1) then return false, "sin_hoteles" end
	if (e.j[a].plata < M.Obra(c)) then return false, "noplata" end

	return true
end

function M.PuedeVender(e, a, c)
	local q, p = CASILLAS[c], e.p[c]
	if (!q or !p or p.de != a or p.casas == 0) then return false end

	local _, mas = Extremos(e, q.g)
	if (p.casas < mas) then return false, "parejo2" end
	return true
end

function M.PuedeHipotecar(e, a, c)
	local q, p = CASILLAS[c], e.p[c]
	if (!q or !p or p.de != a or p.hip) then return false end
	if (M.Edificado(e, q.g)) then return false, "vende_antes" end
	return true
end

function M.PuedeRescatar(e, a, c)
	local p = e.p[c]
	if (!p or p.de != a or !p.hip) then return false end
	if (e.j[a].plata < M.Rescate(c)) then return false, "noplata" end
	return true
end

function M.PuedeCambiar(e, a, c)
	local p = e.p[c]
	return p != nil and p.de == a and !M.Edificado(e, CASILLAS[c].g)
end

function M.Liquido(e, a)
	local x = e.j[a].plata
	for c, p in pairs(e.p) do
		if (p.de == a) then x = x + p.casas * M.Obra(c) / 2 + (p.hip and 0 or M.Hipoteca(c)) end
	end
	return x
end

function M.Patrimonio(e, a)
	local x = e.j[a].plata
	for c, p in pairs(e.p) do
		if (p.de == a) then x = x + p.casas * M.Obra(c) + (p.hip and M.Hipoteca(c) or CASILLAS[c].x) end
	end
	return x
end

function M.Vivos(e)
	local t = {}
	for a = 1, M.LUGARES do if (e.j[a] and !e.j[a].quebro) then t[#t + 1] = a end end
	return t
end

function M.Cambio(x)
	local t = {}
	for i, b in ipairs(M.BILLETES) do
		t[i] = math.floor(x / b)
		x = x - t[i] * b
	end

	for i = 1, #t - 1 do
		local n = M.BILLETES[i] / M.BILLETES[i + 1]
		if (t[i] > 0 and t[i + 1] < 2 and n % 1 == 0) then t[i], t[i + 1] = t[i] - 1, t[i + 1] + n end
	end

	return t
end

M.TIRO, M.LEE = 2.7, 6

function M.Paso(pasos) return math.min(.3, 4.4 / math.max(math.abs(pasos), 1)) end
function M.Dura(pasos) return math.abs(pasos) * M.Paso(pasos) + .55 end

