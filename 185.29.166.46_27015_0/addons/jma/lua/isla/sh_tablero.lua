-- oink.industries
-- lua source: addons/jma/lua/isla/sh_tablero.lua
local M = ISLA
local R, RAIZ = 4.6, math.sqrt(3)

M.LUGARES, M.R = 4, R
M.HEX, M.ESQ, M.LADO, M.COSTA = {}, {}, {}, {}

M.MADERA, M.BARRO, M.LANA, M.TRIGO, M.PIEDRA = 1, 2, 3, 4, 5
M.RECURSOS = {"madera", "barro", "lana", "trigo", "piedra"}
M.TERRENOS = {[0] = "volcan", "bosque", "cantera", "pradera", "trigal", "sierra"}
M.GUARDIA, M.MONUMENTO, M.SENDEROS, M.COSECHA, M.ACAPARAR = 1, 2, 3, 4, 5
M.CARTAS = {"guardia", "monumento", "senderos", "cosecha", "acaparar"}

M.COLORES = {Color(214, 52, 44), Color(48, 116, 214), Color(240, 236, 222), Color(150, 78, 190)}

local esquinas, lados = {}, {}

local function Esquina(x, y)
	local id = math.floor(x * 10 + .5) .. ":" .. math.floor(y * 10 + .5)
	if (!esquinas[id]) then
		local n = #M.ESQ + 1
		M.ESQ[n] = {x = x, y = y, h = {}, l = {}, v = {}}
		esquinas[id] = n
	end
	return esquinas[id]
end

local function Lado(a, b, h)
	if (a > b) then a, b = b, a end
	local id = a .. ":" .. b
	local n = lados[id]
	if (!n) then
		n = #M.LADO + 1
		local p, q = M.ESQ[a], M.ESQ[b]
		M.LADO[n] = {a = a, b = b, h = {}, x = (p.x + q.x) / 2, y = (p.y + q.y) / 2, giro = math.deg(math.atan2(q.y - p.y, q.x - p.x))}
		lados[id] = n
		table.insert(p.l, n)
		table.insert(q.l, n)
		table.insert(p.v, b)
		table.insert(q.v, a)
	end
	table.insert(M.LADO[n].h, h)
	return n
end

for r = -2, 2 do
	for q = math.max(-2, -2 - r), math.min(2, 2 - r) do
		local n = #M.HEX + 1
		local hex = {x = R * RAIZ * (q + r / 2), y = R * 1.5 * r, e = {}, l = {}, v = {}}
		M.HEX[n] = hex
		for i = 0, 5 do
			local g = math.rad(30 + 60 * i)
			local v = Esquina(hex.x + math.cos(g) * R, hex.y + math.sin(g) * R)
			hex.e[i + 1] = v
			table.insert(M.ESQ[v].h, n)
		end
		for i = 1, 6 do hex.l[i] = Lado(hex.e[i], hex.e[i % 6 + 1], n) end
	end
end

for n, l in ipairs(M.LADO) do
	if (#l.h == 1) then
		M.COSTA[#M.COSTA + 1] = n
	else
		table.insert(M.HEX[l.h[1]].v, l.h[2])
		table.insert(M.HEX[l.h[2]].v, l.h[1])
	end
end
table.sort(M.COSTA, function(a, b) return math.atan2(M.LADO[a].y, M.LADO[a].x) < math.atan2(M.LADO[b].y, M.LADO[b].x) end)

M.PUERTOS = {}
for i, n in ipairs({1, 4, 7, 11, 14, 17, 21, 24, 27}) do
	local lado = M.COSTA[n]
	local l = M.LADO[lado]
	local h = M.HEX[l.h[1]]
	M.PUERTOS[i] = {l = lado, giro = math.deg(math.atan2(l.y - h.y, l.x - h.x))}
	M.ESQ[l.a].p, M.ESQ[l.b].p = i, i
end

