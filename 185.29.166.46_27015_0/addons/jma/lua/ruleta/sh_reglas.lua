-- oink.industries
-- lua source: addons/jma/lua/ruleta/sh_reglas.lua
RULETA.R = RULETA.R or {}
local R = RULETA.R

R.LUGARES = 8
R.CAE, R.TOCA, R.DURA = 6.4, 7.3, 9.2
R.ORDEN = {0, 32, 15, 19, 4, 21, 2, 25, 17, 34, 6, 27, 13, 36, 11, 30, 8, 23, 10, 5, 24, 16, 33, 1, 20, 14, 31, 9, 22, 18, 29, 7, 28, 12, 35, 3, 26}
R.CASILLA, R.APUESTAS = {}, {}

for i, n in ipairs(R.ORDEN) do R.CASILLA[n] = i - 1 end

local ROJO = {}
for _, n in ipairs({1, 3, 5, 7, 9, 12, 14, 16, 18, 19, 21, 23, 25, 27, 30, 32, 34, 36}) do ROJO[n] = true end

function R.Color(n) return n == 0 and "verde" or ROJO[n] and "rojo" or "negro" end

local FILA = {7.1, 1.7, -3.7}
local MX, MY = .95, 1.05

function R.Donde(n)
	if (n == 0) then return 14.5, 1.7 end
	return 12 - 5 * (math.floor((n - 1) / 3) + .5), FILA[(n - 1) % 3 + 1]
end

local GRUPO = {pleno = "Straight", caballo = "Split", calle = "Street", trio = "Street", cuadro = "Corner", seisena = "SixLine", docena = "Dozen", columna = "Column"}

local function Agrega(tipo, numeros, x, y, ancho, alto)
	local hay, grupo = {}, GRUPO[tipo] or "EvenMoney"
	for _, n in ipairs(numeros) do hay[n] = true end
	R.APUESTAS[#R.APUESTAS + 1] = {tipo = tipo, paga = RULETA.Config.Payouts[grupo], limite = RULETA.Config.SpotLimits[grupo], n = numeros, hay = hay, x = x, y = y, w = ancho, h = alto}
end

Agrega("cuadro", {0, 1, 2, 3}, 12, 9.8, MX, MY)
Agrega("trio", {0, 1, 2}, 12, 4.4, MX, MY)
Agrega("trio", {0, 2, 3}, 12, -1, MX, MY)

for c = 1, 11 do
	local n = c * 3 - 2
	Agrega("seisena", {n, n + 1, n + 2, n + 3, n + 4, n + 5}, 12 - 5 * c, 9.8, MX, MY)
	Agrega("cuadro", {n, n + 1, n + 3, n + 4}, 12 - 5 * c, 4.4, MX, MY)
	Agrega("cuadro", {n + 1, n + 2, n + 4, n + 5}, 12 - 5 * c, -1, MX, MY)
end

for f = 1, 3 do Agrega("caballo", {0, f}, 12, FILA[f], MX, 2.7 - MY) end

for c = 1, 12 do
	local n, x = c * 3 - 2, 12 - 5 * (c - .5)
	Agrega("calle", {n, n + 1, n + 2}, x, 9.8, 2.5 - MX, MY)
	Agrega("caballo", {n, n + 1}, x, 4.4, 2.5 - MX, MY)
	Agrega("caballo", {n + 1, n + 2}, x, -1, 2.5 - MX, MY)
	if (c < 12) then
		for f = 1, 3 do Agrega("caballo", {n + f - 1, n + f + 2}, 12 - 5 * c, FILA[f], MX, 2.7 - MY) end
	end
end

Agrega("pleno", {0}, 14.5, 1.7, 2.5, 8.1)

for n = 1, 36 do
	local x, y = R.Donde(n)
	Agrega("pleno", {n}, x, y, 2.5, 2.7)
end

local function Juntos(Va)
	local t = {}
	for n = 1, 36 do if (Va(n)) then t[#t + 1] = n end end
	return t
end

for f = 1, 3 do Agrega("columna", Juntos(function(n) return (n - 1) % 3 == f - 1 end), -50.5, FILA[f], 2.5, 2.7) end
for d = 1, 3 do Agrega("docena", Juntos(function(n) return math.ceil(n / 12) == d end), 22 - 20 * d, 12.1, 10, 2.3) end

for i, s in ipairs({
	{"falta", function(n) return n < 19 end}, {"par", function(n) return n % 2 == 0 end}, {"rojo", function(n) return ROJO[n] end},
	{"negro", function(n) return !ROJO[n] end}, {"impar", function(n) return n % 2 == 1 end}, {"pasa", function(n) return n > 18 end}
}) do Agrega(s[1], Juntos(s[2]), 17 - 10 * i, 16.7, 5, 2.3) end

function R.En(x, y)
	for id, a in ipairs(R.APUESTAS) do
		if (math.abs(x - a.x) <= a.w and math.abs(y - a.y) <= a.h) then return id end
	end
end

function R.Suma(b)
	local t = 0
	for _, x in pairs(b) do t = t + x end
	return t
end

function R.Premio(b, n)
	local t = 0
	for id, x in pairs(b) do
		if (R.APUESTAS[id].hay[n]) then t = t + x * (R.APUESTAS[id].paga + 1) end
	end
	return math.floor(t)
end

