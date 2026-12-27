-- oink.industries
-- lua source: addons/jma/lua/poker/sh_reglas.lua
local R = {}
POKER.R = R

R.LUGARES = 8

function R.Palo(c) return math.floor((c - 1) / 13) + 1 end
function R.Num(c) return (c - 1) % 13 + 2 end

local Palo, Num = R.Palo, R.Num

local function Corrida(cartas)
	local de = {}
	for _, c in ipairs(cartas) do de[Num(c)] = de[Num(c)] or c end
	de[1] = de[14]

	for alta = 14, 5, -1 do
		local cinco = {}
		for n = alta, alta - 4, -1 do
			if (!de[n]) then break end
			cinco[#cinco + 1] = de[n]
		end
		if (#cinco == 5) then return alta, cinco end
	end
end

local function Puntaje(cat, nums)
	local x = cat
	for i = 1, 5 do x = x * 15 + (nums[i] or 0) end
	return x
end

function R.Mano(cartas)
	local cs = {}
	for i, c in ipairs(cartas) do cs[i] = c end
	table.sort(cs, function(a, b)
		if (Num(a) != Num(b)) then return Num(a) > Num(b) end
		return a < b
	end)

	local palos, grupos, de = {{}, {}, {}, {}}, {}, {}

	for _, c in ipairs(cs) do
		table.insert(palos[Palo(c)], c)
		local n = Num(c)
		if (!de[n]) then
			de[n] = {n = n}
			grupos[#grupos + 1] = de[n]
		end
		table.insert(de[n], c)
	end

	table.sort(grupos, function(a, b)
		if (#a != #b) then return #a > #b end
		return a.n > b.n
	end)

	local color
	for i = 1, 4 do if (#palos[i] >= 5) then color = palos[i] end end

	if (color) then
		local alta, cinco = Corrida(color)
		if (alta) then return Puntaje(9, {alta}), cinco, {alta == 14 and 10 or 9, alta} end
	end

	local g, h = grupos[1], grupos[2]

	local function Arma(cat, ...)
		local cinco, nums, nombre = {}, {}, {cat}

		for _, x in ipairs({...}) do
			for i = 1, x[2] do cinco[#cinco + 1] = x[1][i] end
			nums[#nums + 1] = x[1].n
			nombre[#nombre + 1] = x[1].n
		end

		for _, c in ipairs(cs) do
			if (#cinco == 5) then break end
			local ya = false
			for _, d in ipairs(cinco) do ya = ya or d == c end
			if (!ya) then
				cinco[#cinco + 1] = c
				nums[#nums + 1] = Num(c)
			end
		end

		return Puntaje(cat, nums), cinco, nombre[2] and nombre or {cat, nums[1]}
	end

	if (#g == 4) then return Arma(8, {g, 4}) end

	if (#g == 3 and h and #h >= 2) then return Arma(7, {g, 3}, {h, 2}) end

	if (color) then
		local cinco, nums = {}, {}
		for i = 1, 5 do cinco[i], nums[i] = color[i], Num(color[i]) end
		return Puntaje(6, nums), cinco, {6, nums[1]}
	end

	local alta, cinco = Corrida(cs)
	if (alta) then return Puntaje(5, {alta}), cinco, {5, alta} end

	if (#g == 3) then return Arma(4, {g, 3}) end
	if (#g == 2 and h and #h == 2) then return Arma(3, {g, 2}, {h, 2}) end
	if (#g == 2) then return Arma(2, {g, 2}) end

	return Arma(1)
end

function R.Nueva(chica, grande, comision)
	return {chica = chica, grande = grande, comision = comision or 0, s = {}, boton = 0, fase = "espera", mesa = {}, apuesta = 0, sube = grande, avisos = {}, reparto = 0}
end

local function Avisa(p, t, a, x, y)
	p.avisos[#p.avisos + 1] = {t = t, a = a, x = x, y = y}
end

local function Sigue(p, a, Vale)
	for k = 1, R.LUGARES do
		local b = (a + k - 1) % R.LUGARES + 1
		if (p.s[b] and Vale(p.s[b])) then return b end
	end
end

local function Vivo(s) return s.estado == "juega" or s.estado == "allin" end
local function Habla(s) return s.estado == "juega" end
local function Listo(s) return s.fichas > 0 and !s.descansa and !s.seva end

local function Cuenta(p, Vale)
	local n = 0
	for a = 1, R.LUGARES do if (p.s[a] and Vale(p.s[a])) then n = n + 1 end end
	return n
end

R.Vivo = Vivo

function R.Listos(p) return Cuenta(p, Listo) end

function R.Entra(p, a, fichas)
	p.s[a] = {fichas = fichas, apuesta = 0, puesto = 0, estado = "espera"}
end

local function Pone(p, a, x)
	local s = p.s[a]
	x = math.min(x, s.fichas)
	s.fichas, s.apuesta, s.puesto = s.fichas - x, s.apuesta + x, s.puesto + x
	if (s.fichas == 0) then s.estado = "allin" end
	return x
end

function R.Falta(p, a)
	local s = p.s[a]
	local tope, otros = 0, false

	for b = 1, R.LUGARES do
		local o = p.s[b]
		if (o and b != a and Vivo(o)) then
			tope = math.max(tope, o.apuesta)
			otros = otros or Habla(o)
		end
	end

	return math.max((otros and p.apuesta or math.min(p.apuesta, tope)) - s.apuesta, 0), otros
end

local function Debe(p, a)
	local s = p.s[a]
	if (!s or !Habla(s)) then return false end

	local falta, otros = R.Falta(p, a)
	return falta > 0 or !s.hablo and otros
end

function R.Opciones(p, a)
	local s = p.s[a]
	if (p.fase != "jugando" or p.turno != a or !s) then return end

	local falta, otros = R.Falta(p, a)
	local o = {falta = math.min(falta, s.fichas)}
	local reabre = !s.hablo or p.apuesta - s.vio >= p.sube

	if (otros and reabre and s.fichas > falta) then
		o.maximo = s.apuesta + s.fichas
		o.minimo = math.min(p.apuesta + p.sube, o.maximo)
	end

	return o
end

function R.Pozos(p)
	local niveles, visto, tope = {}, {}, 0

	for a = 1, R.LUGARES do
		local s = p.s[a]
		if (s and Vivo(s)) then tope = math.max(tope, s.puesto) end
	end

	for a = 1, R.LUGARES do
		local s = p.s[a]
		if (s and Vivo(s) and s.puesto > 0 and !visto[s.puesto] and (s.estado == "allin" or s.puesto == tope)) then
			visto[s.puesto] = true
			niveles[#niveles + 1] = s.puesto
		end
	end

	table.sort(niveles)

	local pozos, antes, sumado, total = {}, 0, 0, 0
	for a = 1, R.LUGARES do if (p.s[a]) then total = total + p.s[a].puesto end end

	for _, nivel in ipairs(niveles) do
		local x, van = 0, {}

		for a = 1, R.LUGARES do
			local s = p.s[a]
			if (s) then
				x = x + math.min(s.puesto, nivel) - math.min(s.puesto, antes)
				if (Vivo(s) and s.puesto >= nivel) then van[#van + 1] = a end
			end
		end

		local ultimo = pozos[#pozos]
		if (ultimo and #ultimo.van == #van) then
			ultimo.x = ultimo.x + x
		else
			pozos[#pozos + 1] = {x = x, van = van}
		end

		antes, sumado = nivel, sumado + x
	end

	if (total > sumado) then
		if (pozos[1]) then
			pozos[#pozos].x = pozos[#pozos].x + total - sumado
		elseif (total > 0) then
			pozos[1] = {x = total, van = {}}
		end
	end

	return pozos
end

local function Devuelve(p)
	local primero, segundo, quien = 0, 0, nil

	for a = 1, R.LUGARES do
		local s = p.s[a]
		if (s and s.apuesta > 0) then
			if (s.apuesta > primero) then
				primero, segundo, quien = s.apuesta, primero, a
			elseif (s.apuesta > segundo) then
				segundo = s.apuesta
			end
		end
	end

	if (quien and primero > segundo and Vivo(p.s[quien])) then
		local s, x = p.s[quien], primero - segundo
		s.fichas, s.apuesta, s.puesto = s.fichas + x, s.apuesta - x, s.puesto - x
		if (s.estado == "allin") then s.estado = "juega" end
		Avisa(p, "devuelve", quien, x)
	end
end

local function Junta(p)
	Devuelve(p)

	local hay = false
	for a = 1, R.LUGARES do
		local s = p.s[a]
		if (s) then
			hay = hay or s.apuesta > 0
			s.apuesta, s.hablo, s.vio = 0, false, 0
		end
	end

	p.apuesta, p.sube = 0, p.grande
	if (hay) then Avisa(p, "junta") end
end

local function Cobra(p, a, x, nombre)
	p.s[a].fichas = p.s[a].fichas + x
	p.gano[a] = (p.gano[a] or 0) + x
	Avisa(p, "gana", a, x, nombre)
end

local function Termina(p)
	p.fase, p.turno = "fin", nil
	for a = 1, R.LUGARES do if (p.s[a]) then p.s[a].puesto, p.s[a].apuesta = 0, 0 end end
end

local function Reparte(p, van, x, Nombre)
	local parte = math.floor(x / #van)
	local resto = x - parte * #van
	local desde, falta = p.boton, {}
	for _, a in ipairs(van) do falta[a] = true end

	for _ = 1, #van do
		local a = Sigue(p, desde, function(s)
			for b in pairs(falta) do if (p.s[b] == s) then return true end end
			return false
		end)

		falta[a], desde = nil, a
		local suyo = parte + (resto > 0 and 1 or 0)
		resto = math.max(resto - 1, 0)
		if (suyo > 0) then Cobra(p, a, suyo, Nombre and Nombre(a)) end
	end
end

local function Casa(p, x)
	if (p.comision <= 0 or #p.mesa < 3) then return x end

	local corte = math.floor(x * p.comision / 100)
	p.casa = p.casa + corte
	return x - corte
end

local function Muestran(p)
	local manos, nombre, cinco = {}, {}, {}

	for a = 1, R.LUGARES do
		local s = p.s[a]
		if (s and Vivo(s)) then
			local todas = {s.cartas[1], s.cartas[2]}
			for _, c in ipairs(p.mesa) do todas[#todas + 1] = c end
			manos[a], cinco[a], nombre[a] = R.Mano(todas)
		end
	end

	local pozos = R.Pozos(p)
	local gana = {}

	for i, pozo in ipairs(pozos) do
		local mejor = -1
		for _, a in ipairs(pozo.van) do mejor = math.max(mejor, manos[a]) end
		pozo.ganan = {}
		for _, a in ipairs(pozo.van) do
			if (manos[a] == mejor) then
				table.insert(pozo.ganan, a)
				gana[a] = true
			end
		end
	end

	local a = p.agresor and p.s[p.agresor] and Vivo(p.s[p.agresor]) and p.agresor or Sigue(p, p.boton, Vivo)
	local mejor = -1

	for _ = 1, Cuenta(p, Vivo) do
		local s = p.s[a]
		if (!s.muestra) then
			if (gana[a] or manos[a] >= mejor) then
				s.muestra = true
				Avisa(p, "muestra", a, s.cartas, nombre[a])
			else
				Avisa(p, "guarda", a)
			end
		end
		mejor = math.max(mejor, manos[a])
		a = Sigue(p, a, Vivo)
	end

	p.gano, p.cinco = {}, nil

	for i = #pozos, 1, -1 do
		local pozo = pozos[i]
		p.cinco = cinco[pozo.ganan[1]]
		Avisa(p, "cinco", pozo.ganan[1], p.cinco, i > 1 and i - 1 or nil)
		Reparte(p, pozo.ganan, Casa(p, pozo.x), function(b) return nombre[b] end)
	end

	Termina(p)
end

local function Saca(p, n)
	local cs = {}
	p.va = p.va + 1
	for i = 1, n do
		p.va = p.va + 1
		cs[i] = p.mazo[p.va]
		p.mesa[#p.mesa + 1] = cs[i]
	end
	Avisa(p, "mesa", n, cs)
end

local function Avanza(p, desde)
	if (Cuenta(p, Vivo) == 1) then
		local a = Sigue(p, 0, Vivo)
		Junta(p)
		p.gano = {}
		local x = 0
		for _, pozo in ipairs(R.Pozos(p)) do x = x + pozo.x end
		p.sinver = a
		Reparte(p, {a}, Casa(p, x))
		Termina(p)
		return
	end

	for k = 1, R.LUGARES do
		local a = (desde + k - 1) % R.LUGARES + 1
		if (Debe(p, a)) then
			p.turno = a
			return
		end
	end

	Junta(p)

	if (#p.mesa == 5) then return Muestran(p) end

	if (Cuenta(p, Habla) <= 1 and !p.destapada) then
		p.destapada = true
		for a = 1, R.LUGARES do
			local s = p.s[a]
			if (s and Vivo(s)) then
				s.muestra = true
				Avisa(p, "muestra", a, s.cartas)
			end
		end
	end

	p.agresor = nil
	Saca(p, #p.mesa == 0 and 3 or 1)

	return Avanza(p, p.boton)
end

function R.Mezcla()
	local mazo = {}
	for i = 1, 52 do mazo[i] = i end
	for i = 52, 2, -1 do
		local j = math.random(i)
		mazo[i], mazo[j] = mazo[j], mazo[i]
	end
	return mazo
end

function R.Repartir(p, mazo)
	if (R.Listos(p) < 2) then return false end

	for a = 1, R.LUGARES do
		local s = p.s[a]
		if (s) then
			s.estado = Listo(s) and "juega" or "espera"
			s.apuesta, s.puesto, s.hablo, s.vio, s.cartas, s.muestra = 0, 0, false, 0, nil, nil
		end
	end

	p.reparto, p.fase, p.mesa, p.mazo, p.va = p.reparto + 1, "jugando", {}, mazo or R.Mezcla(), 0
	p.gano, p.cinco, p.sinver, p.agresor, p.destapada, p.casa = nil, nil, nil, nil, nil, 0
	p.boton = Sigue(p, p.boton, Habla)

	local n = Cuenta(p, Habla)
	local chica = n == 2 and p.boton or Sigue(p, p.boton, Habla)
	local grande = Sigue(p, chica, Habla)
	p.sb, p.bb = chica, grande

	local orden, a = {}, p.boton
	for i = 1, n do
		a = Sigue(p, a, Habla)
		orden[i] = a
		p.s[a].cartas = {}
	end

	for i = 1, 2 do
		for _, b in ipairs(orden) do
			p.va = p.va + 1
			p.s[b].cartas[i] = p.mazo[p.va]
		end
	end

	Avisa(p, "ciega", chica, Pone(p, chica, p.chica), "chica")
	Avisa(p, "ciega", grande, Pone(p, grande, p.grande), "grande")
	Avisa(p, "reparte", nil, orden)
	p.apuesta, p.sube = p.grande, p.grande

	Avanza(p, grande)
	return true
end

function R.Hacer(p, a, que, x)
	local o = R.Opciones(p, a)
	if (!o) then return false end

	local s = p.s[a]

	if (que == "todo") then
		if (o.maximo) then que, x = "sube", o.maximo else que = "paga" end
	end

	if (que == "novoy") then
		s.estado = "fuera"
		Avisa(p, "novoy", a)
	elseif (que == "paga") then
		if (o.falta == 0) then
			Avisa(p, "paso", a)
		else
			Pone(p, a, o.falta)
			Avisa(p, s.estado == "allin" and "allin" or "pago", a, o.falta, s.apuesta)
		end
	elseif (que == "sube") then
		if (!o.maximo or type(x) != "number" or x != math.floor(x) or x < o.minimo or x > o.maximo) then return false end

		local abre = p.apuesta == 0
		local puso = Pone(p, a, x - s.apuesta)
		if (x - p.apuesta >= p.sube) then p.sube = x - p.apuesta end
		p.apuesta, p.agresor = x, a
		Avisa(p, s.estado == "allin" and "allin" or abre and "apuesto" or "subo", a, puso, x)
	else
		return false
	end

	s.hablo, s.vio = true, p.apuesta
	Avanza(p, a)
	return true
end

function R.Sale(p, a)
	local s = p.s[a]
	if (!s) then return 0 end

	if (p.fase == "jugando" and Vivo(s)) then
		if (s.estado == "allin") then
			s.seva = true
			return nil
		end

		local x = s.fichas
		s.fichas, s.estado, s.seva = 0, "fuera", true
		Avisa(p, "novoy", a)
		if (p.turno == a or Cuenta(p, Vivo) == 1) then Avanza(p, a) end
		return x
	end

	if (p.fase == "jugando" and s.puesto > 0) then
		local x = s.fichas
		s.fichas, s.seva = 0, true
		return x
	end

	p.s[a] = nil
	return s.fichas
end

local function Inicial(c)
	local x, y = Num(c[1]), Num(c[2])
	if (x < y) then x, y = y, x end

	local v = x == 14 and 10 or x == 13 and 8 or x == 12 and 7 or x == 11 and 6 or x / 2
	if (x == y) then return math.max(v * 2, 5) end

	local salto = x - y - 1
	if (Palo(c[1]) == Palo(c[2])) then v = v + 2 end
	v = v - (salto == 0 and 0 or salto == 1 and 1 or salto == 2 and 2 or salto == 3 and 4 or 5)
	if (salto <= 1 and x < 12) then v = v + 1 end
	return v
end

local function Chance(p, a, rivales)
	local s, usada, resto = p.s[a], {}, {}
	for _, c in ipairs(s.cartas) do usada[c] = true end
	for _, c in ipairs(p.mesa) do usada[c] = true end
	for c = 1, 52 do if (!usada[c]) then resto[#resto + 1] = c end end

	local gana, veces = 0, 40
	rivales = math.min(rivales, 3)

	for _ = 1, veces do
		local n = #resto
		local function Otra()
			local j = math.random(n)
			resto[j], resto[n] = resto[n], resto[j]
			n = n - 1
			return resto[n + 1]
		end

		local mia = {s.cartas[1], s.cartas[2]}
		local comunes = {}
		for i = 1, 5 do comunes[i] = p.mesa[i] or Otra() end
		for i = 1, 5 do mia[i + 2] = comunes[i] end

		local yo, vale = R.Mano(mia), 1
		for _ = 1, rivales do
			local el = {Otra(), Otra()}
			for i = 1, 5 do el[i + 2] = comunes[i] end
			local suya = R.Mano(el)
			if (suya > yo) then vale = 0 break elseif (suya == yo) then vale = .5 end
		end
		gana = gana + vale
	end

	return gana / veces
end

function R.Maquina(p, a)
	local o, s = R.Opciones(p, a), p.s[a]
	if (!o) then return end

	local pozo = 0
	for b = 1, R.LUGARES do if (p.s[b]) then pozo = pozo + p.s[b].puesto end end

	local rivales = Cuenta(p, Vivo) - 1
	local azar = math.random()

	local function Sube(cuanto)
		if (!o.maximo) then return "paga" end
		local x = p.apuesta + math.max(p.sube, math.floor(cuanto))
		x = math.ceil(x / p.chica) * p.chica
		if (x > o.maximo * .8) then x = o.maximo end
		return "sube", math.max(o.minimo, math.min(x, o.maximo))
	end

	if (#p.mesa == 0) then
		local v = Inicial(s.cartas) + math.random() * 2 - 1
		local caro = o.falta / p.grande

		if (v >= 10 and (caro < 12 or v >= 14)) then return Sube(p.grande * (2 + math.random(2)) + (p.apuesta > p.grande and p.apuesta * 1.5 or 0)) end
		if (o.falta == 0) then return "paga" end
		if (v >= 8 and azar < .3 and caro <= 1) then return Sube(p.grande * 2) end
		if (caro <= 1 and v >= 4 or caro <= 4 and v >= 7 or caro <= 10 and v >= 9 or v >= 13) then return "paga" end
		return "novoy"
	end

	local fuerza = Chance(p, a, rivales)
	local precio = o.falta / math.max(pozo + o.falta, 1)

	if (o.falta == 0) then
		if (fuerza > .62 or azar < .12) then return Sube(pozo * (.4 + math.random() * .45)) end
		return "paga"
	end

	if (fuerza > .8 and azar < .7) then return Sube(pozo * (.5 + math.random() * .6)) end
	if (fuerza > precio + .06 or azar < .04) then return "paga" end
	return "novoy"
end

