-- oink.industries
-- lua source: addons/jma/lua/isla/cl_mesa.lua
local M = ISLA
local C = M.C
local HEX, ESQ, LADO = M.HEX, M.ESQ, M.LADO

C.vistas = C.vistas or {}

local MODELOS, RUTA = {}, "models/isla_brava/"
local BOTS = {"Group02/male_04", "mossman", "Group02/male_08", "Group03/female_02"}
local VUELA = 1.15
local BANCO, BANDEJA = Vector(-24.6, -24.6, 30.3), Vector(24.6, 24.6, 30.26)
local ESPALDA, ESPALDA2 = 11, 12

function C.Modelo(nombre)
	if (!IsValid(MODELOS[nombre])) then
		local ent = ClientsideModel(RUTA .. nombre .. ".mdl", RENDERGROUP_OPAQUE)
		if (!IsValid(ent)) then return end

		ent:SetNoDraw(true)
		MODELOS[nombre] = ent
	end

	return MODELOS[nombre]
end

local base, giro

local function Pone(nombre, pos, ang, piel, escala)
	local ent = C.Modelo(nombre)
	if (!ent) then return end

	local p, a = LocalToWorld(pos, ang, base, giro)
	ent:SetPos(p)
	ent:SetAngles(a)
	ent:SetSkin(piel or 0)

	if (isvector(escala)) then
		local m = Matrix()
		m:SetScale(escala)
		ent:EnableMatrix("RenderMultiply", m)
	else
		ent:SetModelScale(escala or 1)
	end

	ent:SetupBones()
	ent:DrawModel()
end

function C.Suena(mesa, archivo, volumen, tono, donde)
	if (IsValid(mesa)) then sound.Play("isla_brava/" .. archivo .. ".wav", mesa:LocalToWorld(donde or Vector(0, 0, 32)), 68, tono or 100, volumen or .8) end
end

local function Suave(k)
	k = math.Clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

local function Rebote(k)
	if (k >= 1) then return 0 end
	if (k < .55) then return 1 - (k / .55) ^ 2 end
	if (k < .82) then return math.sin((k - .55) / .27 * math.pi) * .16 end
	return math.sin((k - .82) / .18 * math.pi) * .05
end

function C.Nombre(v, a) return v.e.s[a] and v.e.s[a].nombre or "..." end
function C.Color(a) return M.COLORES[a] or color_white end
function C.Tinta(a)
	local c = C.Color(a)
	return Color(Lerp(.4, c.r, 255), Lerp(.4, c.g, 255), Lerp(.4, c.b, 255))
end

function C.Recurso(r) return C.T(M.RECURSOS[r]) end

function C.Lista(t)
	local lista = {}
	for r = 1, 5 do if ((t[r] or 0) > 0) then lista[#lista + 1] = t[r] .. " " .. C.Recurso(r):lower() end end
	return table.concat(lista, ", ")
end

local function Celda(r) return BANCO + Vector(((r - 1) % 3 - 1) * 3.46, (r < 4 and 1 or -1) * 2.35, 0) end
local function Mano(a) return M.Lugar(a, 31.2, 0, 32.4) end

local function Vuelo(v, x)
	x.t = x.t or CurTime()
	v.vuelos[#v.vuelos + 1] = x
	return x.t + VUELA
end

local function Llegan(v, a, r)
	local n = 0
	for _, f in ipairs(v.vuelos) do if (f.suma == a and (!r or f.r == r) and CurTime() < f.t + VUELA) then n = n + 1 end end
	return n
end

function C.Cartas(v, a) return math.max(v.e.j[a].n - Llegan(v, a), 0) end

function C.Mano(v, a)
	local t = {}
	for r = 1, 5 do t[r] = math.max((v.mio.r and v.mio.r[r] or 0) - Llegan(v, a, r), 0) end
	return t
end

function C.Rodando(v) return v.dados and CurTime() < v.dados.t + M.TIRO end

local SOMBRA = Material("isla_brava/sombra")

local function Sombra(pos, lado, alfa, z)
	render.SetMaterial(SOMBRA)
	render.DrawQuadEasy(LocalToWorld(Vector(pos.x, pos.y, z), angle_zero, base, giro), giro:Up(), lado, lado, Color(0, 0, 0, alfa), giro.y)
end

local function Vuelta(h) return h * 97 % 6 * 60 end
local function Piel(n) return n < 7 and n - 1 or n - 2 end
local function Casita(v) return v * 47 % 6 * 60 + 30 end

local function Tierra(v, frente)
	for h, x in ipairs(v.e.h) do
		Pone(M.TERRENOS[x.t], M.Hex(h), Angle(0, x.t == 0 and 0 or Vuelta(h), 0))
		if (x.n) then
			local b = v.brilla[h] and CurTime() - v.brilla[h]
			local alza = b and b > 0 and b < 1.6 and math.abs(math.sin(b / 1.6 * math.pi * 3)) * (1 - b / 1.6) * 1.5 or 0
			Pone("numero", M.Hex(h, M.TABLA + .3 + alza), Angle(0, frente, 0), Piel(x.n))
		end
	end

	for i, p in ipairs(M.PUERTOS) do
		Pone("puerto", M.Lado(p.l, M.TABLA + math.sin(CurTime() * .9 + i * 2) * .05), Angle(math.sin(CurTime() * .7 + i) * 1.2, p.giro, 0), v.e.pu[i])
	end
end

function C.SitioLadron(v, h)
	if (v.e.h[h].t == 0) then return M.Hex(h, M.TABLA + .3) + Vector(0, -2.45, 0) end
	return M.Hex(h, M.TABLA + .7)
end

local function Cae(v, id, alto)
	local t = v.nace[id]
	return t and Rebote((CurTime() - t) / .5) * alto or 0
end

local function Piezas(v)
	for l, a in pairs(v.e.c) do Pone("camino", M.Lado(l, M.TABLA + Cae(v, "c" .. l, 8)), Angle(0, LADO[l].giro, 0), a - 1) end
	for q, p in pairs(v.e.p) do Pone(p.c and "ciudad" or "pueblo", M.Esq(q, M.TABLA + Cae(v, "p" .. q, 9)), Angle(0, Casita(q), 0), p.a - 1) end

	local fin, k = C.SitioLadron(v, v.e.lad), v.anda and (CurTime() - v.anda.t) / 1
	if (k and k < 1) then
		k = math.max(k, 0)
		fin = LerpVector(Suave(k), C.SitioLadron(v, v.anda.de), fin) + Vector(0, 0, math.sin(k * math.pi) * 7)
	end
	Pone("ladron", fin, Angle(0, v.frente, 0))
end

local function Fantasma(v)
	local f = C.panel and IsValid(C.panel) and C.panel.encima
	if (!f) then return end

	render.SetBlend(.62)
	if (f.que == "ladron") then
		Pone("ladron", C.SitioLadron(v, f.i) + Vector(0, 0, .8), Angle(0, v.frente, 0))
	elseif (f.que == "camino") then
		Pone("camino", M.Lado(f.i, M.TABLA + .25), Angle(0, LADO[f.i].giro, 0), f.a - 1)
	else
		Pone(f.que, M.Esq(f.i, M.TABLA + .25), Angle(0, Casita(f.i), 0), f.a - 1)
	end
	render.SetBlend(1)
end

local function Reserva(v, a)
	local q = M.Quedan(v.e, a)
	local g = M.Frente(a)

	for i = 1, math.ceil(q.camino / 3) do Pone("camino", M.Lugar(a, 28.6, 8.6 + (i - 1) % 3 * 1, 30 + math.floor((i - 1) / 3) * .42), Angle(0, g, 0), a - 1) end
	for i = 1, q.pueblo do Pone("pueblo", M.Lugar(a, 29.4, -8.4 - i * 1.55, 30), Angle(0, g, 0), a - 1, .72) end
	for i = 1, q.ciudad do Pone("ciudad", M.Lugar(a, 26.8, -8 - i * 2, 30), Angle(0, g + 90, 0), a - 1, .72) end
end

local function Parada(a, i, n, piel, fuera, lado)
	local afuera = M.Lugar(a, 1, 0, 0)
	local derecha = M.Lugar(a, 0, 1, 0)
	local paso = math.min(1.15, 8.5 / math.max(n, 1))
	local x = (i - (n + 1) / 2)
	local normal = afuera * .87 + vector_up * .5
	local gira = Angle(derecha:AngleEx(normal))

	gira:RotateAroundAxis(normal, -x * math.min(5, 34 / math.max(n, 1)))
	Pone("carta", M.Lugar(a, (fuera or 31) + i * .035, (lado or 0) + x * paso, 31.35 - x * x * .012 * math.min(5 / math.max(n, 1), 1)), gira, piel)
end

local function Manos(v, mio)
	for a = 1, M.LUGARES do
		local j = v.e.j[a]
		if (j) then
			local pieles = {}
			if (a == mio and v.mio.r) then
				local t = C.Mano(v, a)
				for r = 1, 5 do for _ = 1, t[r] do pieles[#pieles + 1] = r end end
			else
				for _ = 1, C.Cartas(v, a) do pieles[#pieles + 1] = ESPALDA end
			end
			local n = math.min(#pieles, 16)
			for i = 1, n do Parada(a, i, n, pieles[i]) end

			for i = 1, math.min(j.d, 6) do Pone("carta", M.Lugar(a, 27.4, 5.6 + i * .28, 30.1 + i * .035), Angle(0, M.Frente(a) - 90, 0), ESPALDA2) end
			for i = 1, math.min(j.guardias, 8) do Pone("carta", M.Lugar(a, 27.6 - i * .16, -5.4 - i * .3, 30.1 + i * .035), Angle(0, M.Frente(a) - 90 + (i % 3 - 1) * 3, 0), 6) end
			if (v.e.ruta == a) then Pone("carta", M.Lugar(a, 28.4, 1.4, 30.1), Angle(0, M.Frente(a) - 90, 0), 13) end
			if (v.e.tropa == a) then Pone("carta", M.Lugar(a, 28.4, -1.4, 30.1), Angle(0, M.Frente(a) - 90, 0), 14) end
			Reserva(v, a)
		end
	end
end

local function Banco(v)
	for r = 1, 5 do
		local n = v.e.b and v.e.b[r] or M.BANCO
		if (n > 0) then Pone("mazo", Celda(r), Angle(0, 0, 0), r, Vector(1, 1, .08 + n * .042)) end
	end
	if (v.e.mazo > 0) then Pone("mazo", Celda(6), Angle(0, 0, 0), 6, Vector(1, 1, .08 + v.e.mazo * .035)) end
	Pone("mate", Vector(24.8, -24.8, 29.7), Angle(0, 30, 0), 0, 1.5)
end

local function Vuelos(v)
	for _, f in ipairs(v.vuelos) do
		local k = (CurTime() - f.t) / VUELA
		if (k > 0 and k < 1) then
			local s = Suave(k)
			local alto = 5 + f.p0:Distance(f.p1) * .16
			local pos = LerpVector(s, f.p0, f.p1) + Vector(0, 0, math.sin(k * math.pi) * alto)

			if (f.ficha) then
				Pone("r_" .. f.ficha, pos, Angle(0, CurTime() * 200 % 360 + f.ficha * 60, 0), 0, 1.25 * math.min(k * 6, 1) * (1 - Suave((k - .75) / .25) * .6))
			else
				Pone("carta", pos, Angle(math.sin(k * 8) * 20, k * 300, 20), f.piel or ESPALDA)
			end
		end
	end
end

local CARAS = {Angle(0, 0, 0), Angle(-90, 0, 0), Angle(0, 0, 90), Angle(0, 0, -90), Angle(90, 0, 0), Angle(180, 0, 0)}
if (-CARAS[3]:Right().z < 0) then CARAS[3], CARAS[4] = CARAS[4], CARAS[3] end

local LANZA, AIRE, RUEDA = .3, .62, 1.1

local function Dado(d, i)
	local r = .75
	local lado = i == 1 and 1 or -1
	local mano = M.Lugar(d.a, 33, 5 + lado * .8, 34.6)
	local dir = Vector(BANDEJA.x - mano.x, BANDEJA.y - mano.y, 0):GetNormalized()
	local cruz = Vector(-dir.y, dir.x, 0)
	local p1 = Vector(BANDEJA.x, BANDEJA.y, 0) + dir * (1.2 + util.SharedRandom("il", 0, 2, d.s + i)) + cruz * lado * (1.5 + util.SharedRandom("ic", 0, 1.4, d.s))
	local t = CurTime() - d.t - LANZA - (i - 1) * .05
	local rueda = 4.6 + d.f * 1.2

	if (t < 0) then
		return mano + Vector(math.sin(CurTime() * 31 + i), math.cos(CurTime() * 27 + i * 2), math.sin(CurTime() * 23)) * .35, Angle(CurTime() * 700 % 360, CurTime() * 430 % 360, i * 70)
	end

	local queda, z
	if (t < AIRE) then
		local k = t / AIRE
		queda = rueda + (1 - k) * 9
		local toca = p1 - dir * rueda
		local p = LerpVector(k, mano, toca + Vector(0, 0, BANDEJA.z + r))
		p.z = p.z + math.sin(k * math.pi) * (9 + 4 * d.f)
		z = p
	else
		local k = math.min((t - AIRE) / RUEDA, 1)
		queda = rueda * (1 - k) ^ 2.6
		local b = math.min(k * 2.1, 1)
		z = math.abs(math.sin(b ^ .7 * math.pi * 3)) * (1 - b) * (1.2 + 1.2 * d.f)
	end

	local gira = queda / r
	local fuera = gira % (math.pi / 2)
	local ang = Angle(CARAS[d.d[i]])
	ang:RotateAroundAxis(vector_up, math.deg(math.atan2(dir.y, dir.x)) + (i == 1 and 0 or 90))
	ang:RotateAroundAxis(vector_up:Cross(dir), -math.deg(gira))

	if (isvector(z)) then return z, ang end
	return p1 - dir * queda + Vector(0, 0, BANDEJA.z + r * (math.cos(fuera) + math.sin(fuera)) + z), ang
end

local function Dados(v)
	if (!v.dados) then
		for i = 1, 2 do Pone("dado", BANDEJA + Vector(i * 2.4 - 3.6, i * 1.1 - 1.6, .75), Angle(0, i * 37, 0)) end
		return
	end

	for i = 1, 2 do
		local pos, ang = Dado(v.dados, i)
		if (pos.z < BANDEJA.z + 4) then Sombra(pos, 2.7, 150 - (pos.z - BANDEJA.z) * 30, BANDEJA.z + .1) end
		Pone("dado", pos, ang)
	end
end

local HACE = {}

local function Gesto(v, a, tipo) if (a) then v.gesto[a] = {tipo = tipo, t = CurTime()} end end

function C.Anota(v, texto, a)
	table.insert(v.diario, 1, {texto = texto, a = a, t = CurTime()})
	v.diario[9] = nil
end

local function Mio(mesa)
	local suya, a = M.Mesa(LocalPlayer())
	if (suya == mesa) then return a end
end

local function Anuncia(v, texto, a, dura) v.anuncio = {texto = texto, a = a, t = CurTime(), dura = dura or 1.6} end

local function Reparte(v, mesa, lista, t)
	local cuantas = 0
	for _, x in ipairs(lista) do
		for _ = 1, x.x do
			Vuelo(v, {ficha = x.r, r = x.r, suma = x.a, p0 = x.p0 or M.Hex(x.h, M.TABLA + 1.2), p1 = Mano(x.a), t = t + math.min(cuantas * .09, .8)})
			cuantas = cuantas + 1
		end
	end
	if (cuantas > 0) then timer.Simple(math.max(t - CurTime(), 0) + VUELA - .15, function() C.Suena(mesa, "cosecha", .5) end) end
end

local function Limpia(v)
	v.vuelos, v.nace, v.brilla, v.diario, v.gesto = {}, {}, {}, {}, {}
	v.dados, v.anda, v.gane, v.anuncio, v.jugada = nil, nil, nil, nil, nil
end

function HACE.empieza(v, mesa, x)
	Limpia(v)
	C.Suena(mesa, "entra", .7)
	C.Anota(v, C.T("d_empieza", C.Nombre(v, x.a)), x.a)
end

function HACE.turno(v, mesa, x)
	local mio = Mio(mesa) == x.a
	if (mio) then C.Suena(mesa, "turno", .7) end
	Anuncia(v, mio and C.T("tu_turno") or C.T("turno_de", C.Nombre(v, x.a)), x.a)
end

function HACE.pueblo(v, mesa, x)
	v.nace["p" .. x.v] = CurTime()
	Gesto(v, x.a, "paga")
	timer.Simple(.25, function() C.Suena(mesa, "obra", .7, 104, M.Esq(x.v)) end)
	C.Anota(v, C.T("d_pueblo", C.Nombre(v, x.a)), x.a)
end

function HACE.ciudad(v, mesa, x)
	v.nace["p" .. x.v] = CurTime()
	Gesto(v, x.a, "paga")
	timer.Simple(.25, function() C.Suena(mesa, "obra", .8, 84, M.Esq(x.v)) end)
	C.Anota(v, C.T("d_ciudad", C.Nombre(v, x.a)), x.a)
end

function HACE.camino(v, mesa, x)
	v.nace["c" .. x.l] = CurTime()
	Gesto(v, x.a, "paga")
	timer.Simple(.27, function() C.Suena(mesa, "paso" .. math.random(4), .9, 84, M.Lado(x.l)) end)
	C.Anota(v, C.T("d_camino", C.Nombre(v, x.a)), x.a)
end

function HACE.gasta(v, mesa, x)
	local n = 0
	for r = 1, 5 do
		for _ = 1, x.x[r] or 0 do
			Vuelo(v, {piel = r, p0 = Mano(x.a), p1 = Celda(r) + Vector(0, 0, 1), t = CurTime() + n * .07})
			n = n + 1
		end
	end
	C.Suena(mesa, "carta" .. math.random(4), .7, 100, Mano(x.a))
end

function HACE.carta(v, mesa, x)
	Vuelo(v, {piel = ESPALDA2, p0 = Celda(6) + Vector(0, 0, 1), p1 = M.Lugar(x.a, 27.4, 6, 30.5), t = CurTime() + .3})
	Gesto(v, x.a, "paga")
	C.Suena(mesa, "carta" .. math.random(4), .9)
	C.Anota(v, C.T("d_carta", C.Nombre(v, x.a)), x.a)
end

function HACE.usa(v, mesa, x)
	v.jugada = {a = x.a, c = x.c, r = x.r, t = CurTime()}
	Gesto(v, x.a, "paga")
	C.Suena(mesa, "compra", .6)
	C.Anota(v, C.T("d_usa", C.Nombre(v, x.a), C.T(M.CARTAS[x.c])), x.a)
end

function HACE.cosecha(v, mesa, x)
	local lista = {}
	for r = 1, 5 do if (x.x[r] > 0) then lista[#lista + 1] = {a = x.a, r = r, x = x.x[r], p0 = Celda(r) + Vector(0, 0, 1)} end end
	Reparte(v, mesa, lista, CurTime() + .5)
	C.Anota(v, C.T("d_cosecha", C.Nombre(v, x.a), C.Lista(x.x)), x.a)
end

function HACE.acapara(v, mesa, x)
	local lista = {}
	for _, d in ipairs(x.de) do lista[#lista + 1] = {a = x.a, r = x.r, x = d[2], p0 = Mano(d[1])} end
	Reparte(v, mesa, lista, CurTime() + .5)
	C.Anota(v, C.T("d_acapara", C.Nombre(v, x.a), x.x .. " " .. C.Recurso(x.r):lower()), x.a)
end

function HACE.dados(v, mesa, x)
	v.dados = {t = x.t, d = x.d, a = x.a, f = x.f or .5, s = x.s, golpes = 0}
	Gesto(v, x.a, "tira")
	C.Suena(mesa, "cubilete", .45, 108, M.Lugar(x.a, 34))
end

function HACE.siete(v, mesa, x)
	Anuncia(v, C.T("salio_siete"), x.a, 2.4)
	C.Suena(mesa, "ladron", .7)
	C.Anota(v, C.T("d_siete", C.Nombre(v, x.a)), x.a)
end

function HACE.produce(v, mesa, x)
	if (x.x) then
		for h, q in ipairs(v.e.h) do if (q.n == x.x and h != v.e.lad) then v.brilla[h] = CurTime() end end
		if (!x.l[1]) then C.Anota(v, C.T("d_nada", x.x)) return end
	end

	Reparte(v, mesa, x.l, x.t + .25)

	local por = {}
	for _, l in ipairs(x.l) do
		por[l.a] = por[l.a] or {0, 0, 0, 0, 0}
		por[l.a][l.r] = por[l.a][l.r] + l.x
	end
	for a, t in SortedPairs(por) do C.Anota(v, C.T("d_produce", C.Nombre(v, a), C.Lista(t)), a) end
end

function HACE.escasea(v, mesa, x) C.Anota(v, C.T("d_escasea", C.Recurso(x.r):lower())) end

function HACE.descarta(v, mesa, x)
	for i = 1, math.min(x.x, 8) do Vuelo(v, {piel = ESPALDA, p0 = Mano(x.a), p1 = BANCO + Vector(0, 0, 1), t = CurTime() + i * .06}) end
	C.Suena(mesa, "carta" .. math.random(4), .8, 92, Mano(x.a))
	C.Anota(v, C.T("d_descarta", C.Nombre(v, x.a), x.x), x.a)
end

function HACE.ladron(v, mesa, x)
	v.anda = {t = CurTime(), de = x.de}
	Gesto(v, x.a, "paga")
	timer.Simple(.95, function() C.Suena(mesa, "paso1", 1, 70, M.Hex(x.h)) end)
	C.Anota(v, C.T("d_ladron", C.Nombre(v, x.a), C.T(M.TERRENOS[v.e.h[x.h].t]):lower()), x.a)
end

function HACE.roba(v, mesa, x)
	local yo = Mio(mesa)
	local r = v.mio.robo and v.mio.robo.n == x.n and (yo == x.a or yo == x.de) and v.mio.robo.r
	Vuelo(v, {piel = r or ESPALDA, r = r or nil, suma = x.a, p0 = Mano(x.de), p1 = Mano(x.a), t = x.t})
	timer.Simple(math.max(x.t - CurTime(), 0), function() C.Suena(mesa, "carta" .. math.random(4), .9, 88) end)

	local texto = r and C.T("d_roba_que", C.Nombre(v, x.a), C.Recurso(r):lower(), C.Nombre(v, x.de)) or C.T("d_roba", C.Nombre(v, x.a), C.Nombre(v, x.de))
	C.Anota(v, texto, x.a)
	if (yo == x.a or yo == x.de) then Anuncia(v, texto, x.a, 2.6) end
end

function HACE.banco(v, mesa, x)
	for i = 1, x.x do Vuelo(v, {piel = x.da, p0 = Mano(x.a), p1 = Celda(x.da) + Vector(0, 0, 1), t = CurTime() + i * .06}) end
	Vuelo(v, {ficha = x.pide, r = x.pide, suma = x.a, p0 = Celda(x.pide) + Vector(0, 0, 1), p1 = Mano(x.a), t = CurTime() + .35})
	C.Suena(mesa, "carta" .. math.random(4), .8)
	C.Anota(v, C.T("d_banco", C.Nombre(v, x.a), x.x .. " " .. C.Recurso(x.da):lower(), "1 " .. C.Recurso(x.pide):lower()), x.a)
end

function HACE.ofrece(v, mesa, x)
	local yo = Mio(mesa)
	C.Suena(mesa, "aviso", yo and yo != x.a and (!x.con or x.con == yo) and .6 or .3)
	Gesto(v, x.a, "puja")
	C.Anota(v, C.T("d_ofrece", C.Nombre(v, x.a), C.Lista(x.da), C.Lista(x.pide)), x.a)
end

function HACE.contesta(v, mesa, x)
	if (x.c != "no") then Gesto(v, x.a, "puja") end
	if (x.c != "no" and Mio(mesa) == v.e.turno) then C.Suena(mesa, "paso2", .8, 120) end
end

function HACE.trato(v, mesa, x)
	for _, l in ipairs({{x.da, x.de, x.a}, {x.pide, x.a, x.de}}) do
		for r = 1, 5 do
			for i = 1, l[1][r] do Vuelo(v, {ficha = r, r = r, suma = l[3], p0 = Mano(l[2]), p1 = Mano(l[3]), t = CurTime() + i * .1}) end
		end
		Gesto(v, l[2], "paga")
	end
	C.Suena(mesa, "trato", .7)
	C.Anota(v, C.T("d_trato", C.Nombre(v, x.de), C.Lista(x.da), C.Nombre(v, x.a), C.Lista(x.pide)), x.de)
end

function HACE.no_trato(v, mesa) C.Suena(mesa, "no_trato", .3) end

function HACE.tropa(v, mesa, x)
	Anuncia(v, C.T("d_tropa", C.Nombre(v, x.a)), x.a, 2.6)
	C.Suena(mesa, "compra", .7)
	C.Anota(v, C.T("d_tropa", C.Nombre(v, x.a)), x.a)
end

function HACE.ruta(v, mesa, x)
	Anuncia(v, C.T("d_ruta", C.Nombre(v, x.a), x.x), x.a, 2.6)
	C.Suena(mesa, "compra", .7)
	C.Anota(v, C.T("d_ruta", C.Nombre(v, x.a), x.x), x.a)
end

function HACE.gana(v, mesa, x)
	v.gane = {a = x.a, t = CurTime()}
	C.Suena(mesa, "gana", .9)
	C.Anota(v, C.T("d_gana", C.Nombre(v, x.a)), x.a)
end

function C.Recibe(id, e, mio)
	local v = C.vistas[id]
	if (!v) then
		v = {visto = e.n, bots = {}, frente = 0}
		Limpia(v)
		C.vistas[id] = v
		if (e.dados) then v.dados = {t = -10, d = e.dados, a = math.max(e.turno, 1), f = .5, s = 7, golpes = 9} end
	end

	if (v.e and e.n < v.visto) then
		v.visto = 0
		Limpia(v)
	end
	v.e, v.mio = e, mio

	for _, x in ipairs(e.sucesos) do
		if (x.n > v.visto) then
			v.visto = x.n
			if (HACE[x.q]) then HACE[x.q](v, Entity(id), x) end
		end
	end
end

net.Receive("isla_estado", function()
	local id = net.ReadUInt(16)
	local mio = util.JSONToTable(net.ReadString()) or {}
	C.Recibe(id, util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16)))), mio)
end)

function C.MeToca(v, a)
	local e = v.e
	if (e.fase == "descarta") then return e.faltan[a] != nil end
	if (e.trato and e.trato.de != a) then return !e.trato.r[a] and (!e.trato.con or e.trato.con == a) end
	return e.turno == a and e.fase != "rueda" and e.fase != "sala" and e.fase != "final"
end

local function Ruidos(v, mesa)
	local d = v.dados
	if (d and d.golpes < 4) then
		local cuando = LANZA + AIRE + d.golpes * (.1 + d.golpes * .04)
		if (CurTime() > d.t + cuando) then
			d.golpes = d.golpes + 1
			C.Suena(mesa, "dado" .. math.random(3), .8 - d.golpes * .14, math.random(92, 108), BANDEJA)
		end
	end

	local a = Mio(mesa)
	local queda = a and v.e.j[a] and C.MeToca(v, a) and (v.e.trato and v.e.trato.fin or v.e.fin) - CurTime()
	local seg = queda and math.ceil(queda) or 0
	if (seg != v.seg) then
		if (seg > 0 and seg <= 5 and v.seg) then C.Suena(mesa, "reloj", .35, seg <= 3 and 108 or 100) end
		v.seg = seg
	end
end

hook.Add("Think", "isla_brava", function()
	for id, v in pairs(C.vistas) do
		Ruidos(v, Entity(id))
		for i = #v.vuelos, 1, -1 do if (CurTime() > v.vuelos[i].t + VUELA + .3) then table.remove(v.vuelos, i) end end
	end
end)

function C.Olvida(id)
	local v = C.vistas[id]
	if (!v) then return end

	for _, ent in pairs(v.bots) do SafeRemoveEntity(ent) end
	C.vistas[id] = nil
end

local HUMO = {"particle/particle_smokegrenade", "particles/smokey"}

local function Humo(mesa, v)
	if (CurTime() < (v.humo or 0)) then return end
	v.humo = CurTime() + .38

	for h, x in ipairs(v.e.h) do
		if (x.t == 0) then
			local e = ParticleEmitter(mesa:GetPos())
			if (!e) then return end
			local p = e:Add(HUMO[math.random(2)], mesa:LocalToWorld(M.Hex(h, M.TABLA + 3) + Vector(0, .75, 0)))
			if (p) then
				p:SetVelocity(Vector(math.Rand(-.5, .5), math.Rand(-.5, .5), 2.6))
				p:SetDieTime(3)
				p:SetStartAlpha(70)
				p:SetEndAlpha(0)
				p:SetStartSize(.35)
				p:SetEndSize(1.7)
				p:SetRoll(math.Rand(0, 6))
				p:SetRollDelta(math.Rand(-.4, .4))
				p:SetColor(96, 88, 86)
			end
			e:Finish()
		end
	end
end

function C.Cuida(mesa)
	local v = C.vistas[mesa:EntIndex()]
	if (!v) then return end

	local lejos = EyePos():DistToSqr(mesa:GetPos()) > M.LEJOS * M.LEJOS or mesa:IsDormant()

	for a = 1, M.LUGARES do
		local s, ent = v.e.s[a], v.bots[a]

		if (lejos or !s or s.ent > 0) then
			if (ent) then
				SafeRemoveEntity(ent)
				v.bots[a] = nil
			end
		else
			if (!IsValid(ent)) then
				ent = ClientsideModel("models/player/" .. BOTS[a] .. ".mdl", RENDERGROUP_OPAQUE)
				if (!IsValid(ent)) then return end

				ent.isla = {mesa, a}
				ent:ResetSequence(ent:LookupSequence("sit"))
				v.bots[a] = ent
			end

			ent:SetPos(mesa:LocalToWorld(M.Lugar(a, M.SILLA, 0, 17.2)))
			ent:SetAngles(mesa:LocalToWorldAngles(Angle(0, M.Frente(a), 0)))
			ent:FrameAdvance()

			local mira = C.Rodando(v) and BANDEJA or v.e.turno > 0 and v.e.turno != a and v.e.fase != "sala" and M.Lugar(v.e.turno, 30, 0, 44) or M.Lugar(a, 12, 0, 32)
			ent:SetEyeTarget(mesa:LocalToWorld(mira))
			C.Posar(ent)
		end
	end

	if (!lejos and EyePos():DistToSqr(mesa:GetPos()) < 700 * 700) then
		local l = DynamicLight(mesa:EntIndex())
		if (l) then
			l.pos = mesa:LocalToWorld(Vector(0, 0, 92))
			l.r, l.g, l.b = 255, 230, 196
			l.brightness, l.size, l.decay, l.dietime = 3.4, 300, 1000, CurTime() + .3
		end
		if (EyePos():DistToSqr(mesa:GetPos()) < 260 * 260) then Humo(mesa, v) end
	end
end

local function DeFrente(mesa)
	local yo, a = M.Mesa(LocalPlayer())
	if (yo == mesa) then return M.Frente(a) - 90 end

	local p = mesa:WorldToLocal(EyePos())
	return math.Round(math.deg(math.atan2(p.y, p.x)) / 90) * 90 + 90
end

function C.DibujarMesa(mesa)
	mesa:DrawModel()

	local v = C.vistas[mesa:EntIndex()]
	if (!v or EyePos():DistToSqr(mesa:GetPos()) > M.LEJOS * M.LEJOS) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()
	v.frente = DeFrente(mesa)

	for a = 1, M.LUGARES do Pone("silla", M.Lugar(a, M.SILLA + 1.5, 0, 0), Angle(0, M.Frente(a), 0)) end

	local yo, mio = M.Mesa(LocalPlayer())
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(.56, .54, .51)
	render.SetModelLighting(BOX_TOP, 1.1, 1.06, .99)
	render.SetModelLighting(BOX_FRONT, .82, .79, .73)
	render.SetModelLighting(BOX_LEFT, .70, .68, .65)
	Tierra(v, v.frente)
	Banco(v)
	Dados(v)
	Piezas(v)
	if (v.e.fase != "sala") then
		Manos(v, yo == mesa and mio)
		Vuelos(v)
		if (yo == mesa) then Fantasma(v) end
	end
	render.SuppressEngineLighting(false)
end

function C.Cartel(nombre)
	C.carteles = C.carteles or {}
	C.carteles[nombre] = C.carteles[nombre] or Material("isla_brava/" .. nombre)
	return C.carteles[nombre]
end

function C.Carta(nombre)
	C.cartas = C.cartas or {}
	C.cartas[nombre] = C.cartas[nombre] or CreateMaterial("isla_ui_" .. nombre, "UnlitGeneric", {["$basetexture"] = RUTA .. nombre, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1})
	return C.cartas[nombre]
end

local function Texto(texto, fuente, x, y, color, ax, ay)
	for i = -1, 1, 2 do
		draw.SimpleText(texto, fuente, x + i * 2, y - 2, Color(0, 0, 0, color.a), ax, ay)
		draw.SimpleText(texto, fuente, x + i * 2, y + 2, Color(0, 0, 0, color.a), ax, ay)
	end
	draw.SimpleText(texto, fuente, x, y, color, ax, ay)
end

local function Cabeza(v, mesa, a)
	local s = v.e.s[a]
	local ent = s.ent > 0 and Entity(s.ent) or v.bots[a]

	if (IsValid(ent) and !ent:IsDormant()) then
		local h = ent:LookupBone("ValveBiped.Bip01_Head1")
		local pos = h and ent:GetBonePosition(h)
		if (pos and pos != ent:GetPos()) then return pos + vector_up * 11 end
	end

	return mesa:LocalToWorld(M.Lugar(a, M.SILLA - 1, 0, 58))
end

local function Plano(nombre, pos, lado, color, yaw)
	render.SetMaterial(C.Cartel(nombre))
	render.DrawQuadEasy(LocalToWorld(pos, angle_zero, base, giro), giro:Up(), lado, lado, color, giro.y + (yaw or 0))
end

local function Marcas(v)
	for h, t in pairs(v.brilla) do
		local k = (CurTime() - t) / 2.4
		if (k >= 1) then v.brilla[h] = nil elseif (k > 0) then
			local alfa = 255 * math.min(k * 8, 1) * (1 - k)
			Plano("hexa", M.Hex(h, M.TABLA + .42), 2 * M.R, Color(255, 236, 150, alfa))
			Plano("brillo", M.Hex(h, M.TABLA + 1.2), 11, Color(255, 214, 110, alfa * .7))
		end
	end

	local panel = C.panel and IsValid(C.panel) and C.panel
	if (!panel) then return end

	local late = .5 + .5 * math.sin(RealTime() * 4.5)
	for i, p in ipairs(panel.lugares or {}) do
		local suyo = panel.encima and panel.encima.i == p.i
		if (p.que == "ladron") then
			Plano("hexa", M.Hex(p.i, M.TABLA + .42), 1.8 * M.R, suyo and Color(255, 120, 90, 255) or Color(255, 226, 150, 90 + 60 * late))
		else
			local pos = p.que == "camino" and M.Lado(p.i, M.TABLA + .55) or M.Esq(p.i, M.TABLA + (p.que == "ciudad" and 2.2 or .3))
			local tam = p.que == "camino" and 1.7 or 2.5
			local mio = C.Color(p.a)
			Plano("punto", pos, tam * .8, Color(14, 20, 36, 215))
			Plano("punto", pos, tam * (suyo and .62 or .44 + .1 * late), suyo and color_white or Color(255, 232, 150))
			Plano("anillo", pos, tam * (1.04 + .16 * late), Color(mio.r, mio.g, mio.b, 235))
		end
	end

	if (panel.ojea and !(panel.lugares and panel.lugares[1])) then
		Plano("hexa", M.Hex(panel.ojea, M.TABLA + .42), 1.8 * M.R, Color(255, 240, 200, 110))
	end
end

function C.DibujarEfectos(mesa)
	local v = C.vistas[mesa:EntIndex()]
	local ojos = EyePos()
	if (!v or ojos:DistToSqr(mesa:GetPos()) > 420 * 420) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()
	local e = v.e
	local yo, mio = M.Mesa(LocalPlayer())
	if (yo != mesa) then mio = nil end

	Marcas(v)
	if (C.panel and IsValid(C.panel) and mio) then C.panel:Apunta(mesa, v, mio) end

	local mira = Angle(0, EyeAngles().y - 90, math.Clamp(90 - EyeAngles().p * .75, 10, 90))

	if (v.dados and e.fase != "sala") then
		local va = CurTime() - v.dados.t - LANZA - AIRE - RUEDA
		if (va > 0 and va < 2.2) then
			local alfa = math.Clamp((2.2 - va) / .3, 0, 1) * 255
			local n = v.dados.d[1] + v.dados.d[2]
			cam.Start3D2D(mesa:LocalToWorld(Vector(0, 0, 38 + math.min(va * 4, 1))), mira, .085 * math.min(.4 + va * 6, 1))
				Texto(n, "isla_mundo", 0, 0, n == 7 and Color(255, 112, 92, alfa) or Color(255, 226, 150, alfa), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end

	mira = Angle(0, EyeAngles().y - 90, 90)

	for a = 1, M.LUGARES do
		local s, j = e.s[a], e.j[a]
		if (s and a != mio and (yo == mesa or ojos:DistToSqr(mesa:GetPos()) < 260 * 260)) then
			cam.Start3D2D(Cabeza(v, mesa, a), mira, .045)
				Texto(s.nombre, "isla_cartel", 0, j and -40 or 0, C.Color(a), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
				if (j) then Texto(C.T("puntos", M.Publicos(e, a)), "isla_cartel", 0, 0, Color(246, 238, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM) end
			cam.End3D2D()
		end
	end

	if (yo or ojos:DistToSqr(mesa:GetPos()) > 280 * 280) then return end

	local hay = 0
	for a = 1, M.LUGARES do if (e.s[a]) then hay = hay + 1 end end

	cam.Start3D2D(mesa:LocalToWorld(Vector(0, 0, 80)), mira, .06)
		surface.SetMaterial(C.Cartel("isla"))
		surface.SetDrawColor(255, 255, 255)
		surface.DrawTexturedRect(-420, -200, 840, 210)
		Texto(C.T(e.fase == "sala" and "sentate" or "jugando", hay .. " / " .. M.LUGARES), "isla_cartel", 0, 6, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	cam.End3D2D()
end

