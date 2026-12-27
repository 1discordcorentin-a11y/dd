-- oink.industries
-- lua source: addons/jma/lua/last_card/sh_cartas.lua
local L = LASTCARD

L.LUGARES = 8
L.CARTAS = {}

for c = 1, 4 do
	for v = 0, 12 do
		for _ = 1, v == 0 and 1 or 2 do L.CARTAS[#L.CARTAS + 1] = {c = c, v = v} end
	end
end

for v = 13, 14 do
	for _ = 1, 4 do L.CARTAS[#L.CARTAS + 1] = {c = 5, v = v} end
end

function L.Vale(e, id)
	local q = L.CARTAS[id]

	if (e.pena > 0) then return e.cfg.encima and (q.v == e.valor or q.v == 14) end
	return q.c == 5 or q.c == e.color or q.v == e.valor
end

function L.Puntos(id)
	local v = L.CARTAS[id].v
	return v < 10 and v or v < 13 and 20 or 50
end

function L.Figura(id, color)
	local q = L.CARTAS[id]
	if (q.c < 5) then return (q.c - 1) * 13 + q.v + 1 end
	return color and 54 + (q.v - 13) * 4 + color or 40 + q.v
end

function L.Baraja(n, cartas) return 1.1 + n * cartas * .07 + 1.1 end

