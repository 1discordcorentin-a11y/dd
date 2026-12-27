-- oink.industries
-- lua source: addons/jma/lua/ajedrez/sh_reglas.lua
local R = {}
AJEDREZ.R = R

local band, bxor, rshift = bit.band, bit.bxor, bit.rshift

R.PEON, R.CABALLO, R.ALFIL, R.TORRE, R.DAMA, R.REY = 1, 2, 3, 4, 5, 6
R.BLANCAS, R.NEGRAS = 0, 8

local LETRA = {P = 1, N = 2, B = 3, R = 4, Q = 5, K = 6}
local SALTOS = {
	[2] = {-33, -31, -18, -14, 14, 18, 31, 33},
	[3] = {-17, -15, 15, 17},
	[4] = {-16, -1, 1, 16},
	[5] = {-17, -16, -15, -1, 1, 15, 16, 17},
	[6] = {-17, -16, -15, -1, 1, 15, 16, 17}
}
R.SALTOS = SALTOS

local PIERDE = {}
for s = 0, 127 do PIERDE[s] = 15 end
PIERDE[0], PIERDE[7], PIERDE[4] = 13, 14, 12
PIERDE[112], PIERDE[119], PIERDE[116] = 7, 11, 3

local semilla = 20261
local function Azar()
	semilla = (semilla * 16807) % 2147483647
	return semilla
end

local ZA, ZB = {}, {}
for p = 1, 14 do
	ZA[p], ZB[p] = {}, {}
	for s = 0, 127 do ZA[p][s], ZB[p][s] = Azar(), Azar() end
end

local TA, TB = Azar(), Azar()
local EA, EB, PA, PB = {}, {}, {}, {}
for i = 0, 15 do EA[i], EB[i] = Azar(), Azar() end
for i = 0, 7 do PA[i], PB[i] = Azar(), Azar() end

R.DOBLE, R.PASO, R.ENROQUE = 1, 2, 4

function R.Arma(de, a, corona, clase)
	return de + a * 128 + (corona or 0) * 16384 + (clase or 0) * 131072
end

function R.De(m) return band(m, 127) end
function R.A(m) return band(rshift(m, 7), 127) end
function R.Corona(m) return band(rshift(m, 14), 7) end
function R.Clase(m) return rshift(m, 17) end

function R.Casilla(texto) return (texto:byte(2) - 49) * 16 + texto:byte(1) - 97 end
function R.Nombre(s) return string.char(97 + band(s, 7), 49 + rshift(s, 4)) end

function R.Clave(p) return p.ha * 2097152 + band(p.hb, 2097151) end

local function Calcula(p)
	local a, b = 0, 0

	for s = 0, 127 do
		local x = p.b[s]
		if (x and x > 0) then a, b = bxor(a, ZA[x][s]), bxor(b, ZB[x][s]) end
	end

	if (p.turno == 8) then a, b = bxor(a, TA), bxor(b, TB) end
	a, b = bxor(a, EA[p.enroque]), bxor(b, EB[p.enroque])
	if (p.paso >= 0) then a, b = bxor(a, PA[band(p.paso, 7)]), bxor(b, PB[band(p.paso, 7)]) end
	p.ha, p.hb = a, b
end

function R.Nueva(fen)
	local tablero, turno, enroque, paso, medio, n = (fen or "rnbqkbnr/pppppppp/8/8/8/8/PPPPPPPP/RNBQKBNR w KQkq - 0 1"):match("(%S+) (%S+) (%S+) (%S+) ?(%d*) ?(%d*)")
	local p = {b = {}, rey = {}, pila = {}, alto = 0}

	for s = 0, 127 do p.b[s] = band(s, 136) == 0 and 0 or false end

	local fila, col = 7, 0
	for l in tablero:gmatch(".") do
		if (l == "/") then
			fila, col = fila - 1, 0
		elseif (tonumber(l)) then
			col = col + tonumber(l)
		else
			local x = LETRA[l:upper()] + (l == l:lower() and 8 or 0)
			local s = fila * 16 + col
			p.b[s] = x
			if (band(x, 7) == 6) then p.rey[band(x, 8)] = s end
			col = col + 1
		end
	end

	p.turno = turno == "w" and 0 or 8
	p.enroque = (enroque:find("K", 1, true) and 1 or 0) + (enroque:find("Q", 1, true) and 2 or 0) + (enroque:find("k", 1, true) and 4 or 0) + (enroque:find("q", 1, true) and 8 or 0)
	p.paso = paso == "-" and -1 or R.Casilla(paso)
	p.medio, p.n = tonumber(medio) or 0, tonumber(n) or 1
	Calcula(p)

	return p
end

function R.Copia(p)
	local q = {b = {}, rey = {[0] = p.rey[0], [8] = p.rey[8]}, pila = {}, alto = 0}
	for s = 0, 127 do q.b[s] = p.b[s] end
	for _, que in ipairs({"turno", "enroque", "paso", "medio", "n", "ha", "hb"}) do q[que] = p[que] end
	return q
end

function R.Atacada(p, s, quien)
	local b = p.b
	local d = quien == 0 and -16 or 16

	if (b[s + d - 1] == 1 + quien or b[s + d + 1] == 1 + quien) then return true end

	local x = 2 + quien
	if (b[s - 33] == x or b[s - 31] == x or b[s - 18] == x or b[s - 14] == x or b[s + 14] == x or b[s + 18] == x or b[s + 31] == x or b[s + 33] == x) then return true end

	local dama, rey = 5 + quien, 6 + quien

	for t = 3, 4 do
		local pieza = t + quien
		local dirs = SALTOS[t]

		for i = 1, 4 do
			local paso = dirs[i]
			local a = s + paso
			local y = b[a]
			if (y == rey) then return true end

			while (y == 0) do
				a = a + paso
				y = b[a]
			end
			if (y == pieza or y == dama) then return true end
		end
	end

	return false
end

local Atacada = R.Atacada

function R.Jaque(p, color)
	color = color or p.turno
	return Atacada(p, p.rey[color], 8 - color)
end

local function Peon(lista, n, de, a, fila, clase)
	if (fila == 0 or fila == 7) then
		for c = 5, 2, -1 do
			n = n + 1
			lista[n] = de + a * 128 + c * 16384
		end
		return n
	end

	lista[n + 1] = de + a * 128 + clase * 131072
	return n + 1
end

function R.Genera(p, lista, come)
	local b, turno, n = p.b, p.turno, 0
	local otro = 8 - turno
	local sube = turno == 0 and 16 or -16
	local salida = turno == 0 and 1 or 6

	for s = 0, 119 do
		local x = b[s]

		if (x and x > 0 and band(x, 8) == turno) then
			local t = band(x, 7)

			if (t == 1) then
				local a = s + sube
				local fila = rshift(a, 4)

				if (b[a] == 0 and (!come or fila == 0 or fila == 7)) then
					n = Peon(lista, n, s, a, fila, 0)
					if (!come and rshift(s, 4) == salida and b[a + sube] == 0) then
						n = n + 1
						lista[n] = s + (a + sube) * 128 + 131072
					end
				end

				for d = -1, 1, 2 do
					local c = a + d
					local y = b[c]
					if (y and y > 0 and band(y, 8) == otro) then
						n = Peon(lista, n, s, c, fila, 0)
					elseif (y == 0 and c == p.paso) then
						n = n + 1
						lista[n] = s + c * 128 + 262144
					end
				end
			else
				local dirs = SALTOS[t]
				local lejos = t > 2 and t < 6

				for i = 1, #dirs do
					local d = dirs[i]
					local a = s + d
					local y = b[a]

					while (y) do
						if (y == 0) then
							if (!come) then
								n = n + 1
								lista[n] = s + a * 128
							end
						else
							if (band(y, 8) == otro) then
								n = n + 1
								lista[n] = s + a * 128
							end
							break
						end
						if (!lejos) then break end
						a = a + d
						y = b[a]
					end
				end

				if (t == 6 and !come and p.enroque > 0) then
					local corto, largo = turno == 0 and 1 or 4, turno == 0 and 2 or 8

					if (band(p.enroque, corto) > 0 and b[s + 1] == 0 and b[s + 2] == 0 and !Atacada(p, s, otro) and !Atacada(p, s + 1, otro)) then
						n = n + 1
						lista[n] = s + (s + 2) * 128 + 524288
					end
					if (band(p.enroque, largo) > 0 and b[s - 1] == 0 and b[s - 2] == 0 and b[s - 3] == 0 and !Atacada(p, s, otro) and !Atacada(p, s - 1, otro)) then
						n = n + 1
						lista[n] = s + (s - 2) * 128 + 524288
					end
				end
			end
		end
	end

	return n
end

function R.Hace(p, m)
	local b, pila, k, turno = p.b, p.pila, p.alto, p.turno
	local de, a, corona, clase = band(m, 127), band(rshift(m, 7), 127), band(rshift(m, 14), 7), rshift(m, 17)
	local x = b[de]
	local en = clase == 2 and a + (turno == 0 and -16 or 16) or a
	local come = b[en]
	local ha, hb = p.ha, p.hb

	pila[k + 1], pila[k + 2], pila[k + 3], pila[k + 4], pila[k + 5], pila[k + 6], pila[k + 7], pila[k + 8] = m, x, come, p.enroque, p.paso, p.medio, ha, hb
	p.alto = k + 8

	ha, hb = bxor(ha, ZA[x][de]), bxor(hb, ZB[x][de])
	if (come > 0) then
		ha, hb = bxor(ha, ZA[come][en]), bxor(hb, ZB[come][en])
		b[en] = 0
	end

	b[de] = 0
	local nueva = corona > 0 and corona + turno or x
	b[a] = nueva
	ha, hb = bxor(ha, ZA[nueva][a]), bxor(hb, ZB[nueva][a])

	if (x == 6 + turno) then
		p.rey[turno] = a

		if (clase == 4) then
			local desde, hasta = a > de and de + 3 or de - 4, a > de and de + 1 or de - 1
			local torre = 4 + turno
			b[desde], b[hasta] = 0, torre
			ha = bxor(ha, ZA[torre][desde], ZA[torre][hasta])
			hb = bxor(hb, ZB[torre][desde], ZB[torre][hasta])
		end
	end

	local enroque = band(p.enroque, PIERDE[de], PIERDE[a])
	if (enroque != p.enroque) then
		ha, hb = bxor(ha, EA[p.enroque], EA[enroque]), bxor(hb, EB[p.enroque], EB[enroque])
		p.enroque = enroque
	end

	if (p.paso >= 0) then ha, hb = bxor(ha, PA[band(p.paso, 7)]), bxor(hb, PB[band(p.paso, 7)]) end
	p.paso = -1

	if (clase == 1) then
		local enemigo = 9 - turno
		if (b[a - 1] == enemigo or b[a + 1] == enemigo) then
			p.paso = (de + a) / 2
			ha, hb = bxor(ha, PA[band(p.paso, 7)]), bxor(hb, PB[band(p.paso, 7)])
		end
	end

	p.medio = (come > 0 or band(x, 7) == 1) and 0 or p.medio + 1
	if (turno == 8) then p.n = p.n + 1 end
	p.turno = 8 - turno
	p.ha, p.hb = bxor(ha, TA), bxor(hb, TB)
end

function R.Pasa(p)
	if (p.paso >= 0) then p.ha, p.hb = bxor(p.ha, PA[band(p.paso, 7)]), bxor(p.hb, PB[band(p.paso, 7)]) end
	p.paso, p.turno, p.medio = -1, 8 - p.turno, p.medio + 1
	p.ha, p.hb = bxor(p.ha, TA), bxor(p.hb, TB)
end

function R.Deshace(p)
	local b, pila, k = p.b, p.pila, p.alto - 8
	local m, x, come = pila[k + 1], pila[k + 2], pila[k + 3]
	local de, a, clase = band(m, 127), band(rshift(m, 7), 127), rshift(m, 17)
	local turno = 8 - p.turno

	p.alto, p.turno = k, turno
	p.enroque, p.paso, p.medio, p.ha, p.hb = pila[k + 4], pila[k + 5], pila[k + 6], pila[k + 7], pila[k + 8]
	if (turno == 8) then p.n = p.n - 1 end

	b[a] = 0
	b[de] = x
	b[clase == 2 and a + (turno == 0 and -16 or 16) or a] = come

	if (x == 6 + turno) then
		p.rey[turno] = de

		if (clase == 4) then
			local desde, hasta = a > de and de + 3 or de - 4, a > de and de + 1 or de - 1
			b[hasta], b[desde] = 0, 4 + turno
		end
	end
end

function R.Legales(p)
	local lista, buenas = {}, {}
	local n, turno = R.Genera(p, lista), p.turno

	for i = 1, n do
		R.Hace(p, lista[i])
		if (!Atacada(p, p.rey[turno], 8 - turno)) then buenas[#buenas + 1] = lista[i] end
		R.Deshace(p)
	end

	return buenas
end

function R.Material(p, color)
	local n, menores, pares = 0, 0, {}

	for s = 0, 119 do
		local x = p.b[s]
		if (x and x > 0 and (!color or band(x, 8) == color)) then
			local t = band(x, 7)
			if (t == 1 or t >= 4 and t < 6) then return true end
			if (t < 6) then
				n = n + 1
				if (t == 3) then pares[(band(s, 7) + rshift(s, 4)) % 2] = true menores = menores + 1 end
			end
		end
	end

	if (n < 2) then return false end
	if (menores == n and !(pares[0] and pares[1])) then return false end
	return true
end

function R.Final(p, veces)
	local legales = R.Legales(p)

	if (#legales == 0) then return R.Jaque(p) and "mate" or "ahogado", legales end
	if (!R.Material(p)) then return "material", legales end
	if (p.medio >= 100) then return "cincuenta", legales end
	if ((veces or 1) >= 3) then return "repetida", legales end
	return nil, legales
end

local INICIAL = {[2] = "N", [3] = "B", [4] = "R", [5] = "Q", [6] = "K"}

function R.Escribe(p, m, legales)
	local de, a, corona, clase = R.De(m), R.A(m), R.Corona(m), R.Clase(m)
	local x = band(p.b[de], 7)
	local texto

	if (clase == 4) then
		texto = a > de and "O-O" or "O-O-O"
	else
		local come = p.b[a] > 0 or clase == 2

		if (x == 1) then
			texto = come and R.Nombre(de):sub(1, 1) or ""
		else
			texto = INICIAL[x]

			local otras, fila, col = false, false, false
			for _, y in ipairs(legales or R.Legales(p)) do
				local d = R.De(y)
				if (y != m and R.A(y) == a and d != de and p.b[d] == p.b[de]) then
					otras = true
					if (band(d, 7) == band(de, 7)) then col = true end
					if (rshift(d, 4) == rshift(de, 4)) then fila = true end
				end
			end

			if (otras) then
				local nombre = R.Nombre(de)
				texto = texto .. (col and fila and nombre or col and nombre:sub(2) or nombre:sub(1, 1))
			end
		end

		texto = texto .. (come and "x" or "") .. R.Nombre(a) .. (corona > 0 and "=" .. INICIAL[corona] or "")
	end

	R.Hace(p, m)
	if (R.Jaque(p)) then texto = texto .. (#R.Legales(p) == 0 and "#" or "+") end
	R.Deshace(p)

	return texto
end

