-- oink.industries
-- lua source: addons/jma/lua/magnate/cl_mesa.lua
local M = MAGNATE
local C = M.C
local CASILLAS = M.CASILLAS

C.vistas = C.vistas or {}

local MODELOS, RUTA = {}, "models/magnate_juego/"
local TITULO, DORSO = {}, {}
local BOTS = {"Group01/male_07", "Group01/female_02", "Group02/male_04", "mossman", "Group02/male_08", "Group01/female_04", "Group03/male_02", "Group01/female_06"}
local VUELA, ANCHO_CARTA = .9, 5.2

-- Anomalie : dans le modèle, l'image du plateau est à 0,02 du bois. Loin du centre de la carte, les deux clignotaient.
-- L'image est redessinée 0,08 plus haut, et les dessins à plat (ombres, textes, cases) 0,08 au-dessus des objets posés.
local PLANO, SUBE = .08, .08
local tablero

local function Tablero(mesa)
	if (!IsValid(tablero)) then
		tablero = ClientsideModel(RUTA .. "mesa.mdl", RENDERGROUP_OPAQUE)
		if (!IsValid(tablero)) then return end

		tablero:SetNoDraw(true)
		CreateMaterial("magnate_nada", "UnlitGeneric", {["$basetexture"] = "color/white", ["$translucent"] = 1, ["$alpha"] = 0, ["$no_draw"] = 1})
		for i, nombre in ipairs(tablero:GetMaterials()) do
			if (!nombre:EndsWith("tablero")) then tablero:SetSubMaterial(i - 1, "!magnate_nada") end
		end
	end

	tablero:SetPos(mesa:LocalToWorld(Vector(0, 0, SUBE)))
	tablero:SetAngles(mesa:GetAngles())
	tablero:SetupBones()
	tablero:DrawModel()
end

for _, c in ipairs(M.PROPIEDADES) do TITULO[c], DORSO[c] = Material(RUTA .. "t_" .. c), Material(RUTA .. "h_" .. c) end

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

local function Angulo(yaw)
	local _, a = LocalToWorld(vector_origin, Angle(0, yaw, 0), vector_origin, giro)
	return a
end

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

local function PoneTitulo(c, pos, ang, escala)
	local ent = C.Modelo("titulo")
	if (!ent) then return end

	C.cara = C.cara or table.KeyFromValue(ent:GetMaterials(), RUTA .. "titulo") - 1
	C.dorso = C.dorso or table.KeyFromValue(ent:GetMaterials(), RUTA .. "titulo_dorso") - 1
	render.MaterialOverrideByIndex(C.cara, TITULO[c])
	render.MaterialOverrideByIndex(C.dorso, DORSO[c])
	Pone("titulo", pos, ang, 0, escala)
	render.MaterialOverrideByIndex(C.cara)
	render.MaterialOverrideByIndex(C.dorso)
end

function C.Suena(mesa, archivo, volumen, tono, donde)
	if (IsValid(mesa)) then sound.Play("magnate_juego/" .. archivo .. ".wav", mesa:LocalToWorld(donde or Vector(0, 0, 32)), 68, tono or 100, volumen or .8) end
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

function C.Nombre(v, a)
	if (a == M.BANCO) then return C.T("banco") end
	if (a == M.POZO) then return C.T("pozo") end
	return v.e.s[a] and v.e.s[a].nombre or "..."
end

function C.Color(v, a) return v.e.s[a] and M.COLORES[v.e.s[a].ficha] or color_white end

function C.Propia(c)
	local q = CASILLAS[c]
	if (q.t == "calle") then return q.n end
	if (q.t == "vuelo") then return C.T("aeropuerto", q.n) end
	return C.T(q.t == "servicio" and q.n or q.t)
end

function C.Donde(a)
	if (a == M.BANCO) then return M.CAJA end
	if (a == M.POZO) then return M.POTE end
	return M.Lugar(a, 36.1, 0, 31)
end

local VISITA = {{-20.7, 25.9}, {-22.4, 25.9}, {-24.1, 25.9}, {-25.9, 25.9}, {-25.9, 24.1}, {-25.9, 22.4}, {-25.9, 20.7}, {-24.6, 24.6}}

local function Sitio(e, a)
	local j = e.j[a]
	local c = j.pos
	local n, yo = 0, 0

	for b = 1, M.LUGARES do
		local o = e.j[b]
		if (o and !o.quebro and o.pos == c and (o.preso == nil) == (j.preso == nil)) then
			n = n + 1
			if (b == a) then yo = n end
		end
	end

	local s, largo = M.Casilla(c)
	if (c == 10 and j.preso) then
		return M.Punto(s, -22.15 + (n > 1 and ((yo - 1) % 2 - .5) * 2.3 or 0), 22.15 + (n > 2 and (math.floor((yo - 1) / 2) - .5) * 2.3 or 0)), n > 4 and .75 or 1
	end
	if (c == 10) then return M.Punto(s, VISITA[yo][1], VISITA[yo][2]), .82 end

	local filas = math.ceil(n / 2)
	local ancho = c % 10 == 0 and 1.6 or 1.04
	local x = n == 1 and 0 or (yo == n and n % 2 == 1) and 0 or ((yo - 1) % 2 * 2 - 1) * -ancho
	local y = (math.floor((yo - 1) / 2) - (filas - 1) / 2) * (filas > 2 and 1.5 or 2.2)
	return M.Punto(s, largo + x, (c % 10 == 0 and 23.3 or 23.9) + y), filas > 2 and .78 or 1
end

local function Casillero(c) local s, largo = M.Casilla(c % 40) return M.Punto(s, largo, 23.9), s end

local function Rumbo(p0, p1) return (p1 - p0):Angle().y end

local function Camina(v, a)
	local f = v.fichas[a]
	local w = f.va
	local sitio, escala = Sitio(v.e, a)

	if (w and w.vuela) then
		local k = (CurTime() - w.t - .7) / 1.35
		if (k < 0) then return w.p0 + Vector(math.sin(CurTime() * 40) * .12, 0, 0), f.yaw, 1, 0 end
		if (k >= 1) then f.va = nil else
			local s = Suave(k)
			return LerpVector(s, w.p0, sitio) + Vector(0, 0, math.sin(k * math.pi) * 15), f.yaw + s * 720, escala, 1
		end
	elseif (w) then
		local k = math.max((CurTime() - w.t) / w.paso, 0)
		local total = math.abs(w.pasos)

		if (k >= total) then
			f.va, f.pos = nil, f.pos or sitio
		else
			local dir = w.pasos > 0 and 1 or -1
			local i = math.floor(k)
			local u = k - i
			local p0 = i == 0 and w.p0 or Casillero(w.de + i * dir)
			local p1 = i + 1 >= total and sitio or Casillero(w.de + (i + 1) * dir)
			local s = Suave(math.Clamp(u / .82, 0, 1))
			local yaw = Rumbo(p0, p1)

			f.yaw = f.yaw + math.AngleDifference(yaw, f.yaw) * math.min(FrameTime() * 16, 1)
			f.i = i
			f.pos = LerpVector(s, p0, p1)
			return f.pos + Vector(0, 0, math.sin(s * math.pi) * 1.9), f.yaw, 1, math.sin(s * math.pi)
		end
	end

	f.pos = LerpVector(1 - math.exp(-9 * FrameTime()), f.pos or sitio, sitio)
	f.escala = Lerp(1 - math.exp(-9 * FrameTime()), f.escala or escala, escala)
	return f.pos, f.yaw, f.escala, 0
end

function C.Ficha(v, a)
	local f = v.fichas[a]
	return f and f.dibujo or Casillero(v.e.j[a] and v.e.j[a].pos or 0)
end

function C.Anda(v)
	for a, f in pairs(v.fichas) do if (f.va and CurTime() >= f.va.t - .15) then return a, f.va end end
end

local SOMBRA = Material("magnate_juego/sombra")

local function Sombra(pos, lado, alfa)
	render.SetMaterial(SOMBRA)
	render.DrawQuadEasy(LocalToWorld(Vector(pos.x, pos.y, M.TABLA + PLANO), angle_zero, base, giro), giro:Up(), lado, lado, Color(0, 0, 0, alfa), giro.y)
end

local function Fichas(v)
	local e = v.e

	for a = 1, M.LUGARES do
		local s, j = e.s[a], e.j[a]

		if (s and j and !j.quebro) then
			v.fichas[a] = v.fichas[a] or {yaw = 180 - 90 * math.floor(j.pos / 10)}
			local pos, yaw, escala, alto = Camina(v, a)
			local f = v.fichas[a]
			f.dibujo = pos

			Sombra(pos, 3.7 * escala, 150 - alto * 60)

			local col = M.COLORES[s.ficha]
			render.SetColorModulation(col.r / 255, col.g / 255, col.b / 255)
			Pone("base", pos, Angle(0, yaw, 0), 0, escala)
			render.SetColorModulation(1, 1, 1)
			Pone("aro", pos, Angle(0, yaw, 0), 0, escala)
			Pone(M.FICHAS[s.ficha], pos, Angle(0, yaw + 90, 0), 0, escala)
		end
	end
end

local PINO = Color(168, 170, 178)

local function Barrotes(v)
	for a = 1, M.LUGARES do
		local j, f = v.e.j[a], v.fichas[a]

		if (j and j.preso and !j.quebro and f and f.dibujo and !f.va) then
			local cae = v.jaula[a] and Rebote((CurTime() - v.jaula[a]) / .6) * 12 or 0

			render.SetColorMaterial()
			for i = 0, 7 do
				local g = i / 8 * math.pi * 2
				local p = f.dibujo + Vector(math.cos(g) * 1.35, math.sin(g) * 1.35, cae)
				render.DrawBox(LocalToWorld(p, angle_zero, base, giro), giro, Vector(-.07, -.07, 0), Vector(.07, .07, 3.6), PINO)
			end
			Pone("aro", f.dibujo + Vector(0, 0, cae + 3.5), angle_zero, 0, 1.22)
			Pone("aro", f.dibujo + Vector(0, 0, cae), angle_zero, 0, 1.22)
		end
	end
end

local ARRIBA = {Angle(0, 0, 0), Angle(-90, 0, 0), Angle(0, 0, 90), Angle(0, 0, -90), Angle(90, 0, 0), Angle(180, 0, 0)}
if (-ARRIBA[3]:Right().z < 0) then ARRIBA[3], ARRIBA[4] = ARRIBA[4], ARRIBA[3] end

local LANZA, AIRE, RUEDA = .3, .42, 1.25

local function Dado(v, d, i)
	local r = .75
	local g = util.SharedRandom("mg", 0, math.pi * 2, d.s)
	local lejos = 1.6 + util.SharedRandom("ml", 0, 2.6, d.s)
	local lado = i == 1 and 1 or -1
	local p1 = Vector(math.cos(g) * lejos * lado, math.sin(g) * lejos * lado, 0)
	local p0 = M.Lugar(d.a, 38, 5 + lado * .8, 0)
	local t = CurTime() - d.t - LANZA - (i - 1) * .05

	local dir = p1 - p0
	local total = dir:Length()
	dir:Normalize()

	local toca = total * (.62 + .1 * (1 - d.f))
	local va, z

	if (t < 0) then
		local mano = M.Lugar(d.a, 38.5, 5 + lado * .8, 34.6) + Vector(math.sin(CurTime() * 31 + i), math.cos(CurTime() * 27 + i * 2), math.sin(CurTime() * 23)) * .35
		return mano, Angle(CurTime() * 700 % 360, CurTime() * 430 % 360, i * 70)
	elseif (t < AIRE) then
		local k = t / AIRE
		va, z = toca * k, Lerp(k, 4.2, 0) + math.sin(k * math.pi) * (2 + 3 * d.f)
	else
		local k = math.min((t - AIRE) / RUEDA, 1)
		va = Lerp(1 - (1 - k) ^ 2.6, toca, total)
		z = math.abs(math.sin(math.min(k * 2.1, 1) ^ .7 * math.pi * 3)) * (1 - math.min(k * 2.1, 1)) * (1.4 + 2 * d.f)
	end

	local gira = (total - va) / r
	local fuera = gira % (math.pi / 2)
	local eje = vector_up:Cross(dir)
	local ang = Angle(ARRIBA[d.d[i]])

	ang:RotateAroundAxis(vector_up, math.deg(math.atan2(dir.y, dir.x)) + (i == 1 and 0 or 90))
	ang:RotateAroundAxis(eje, -math.deg(gira))

	return p0 + dir * va + Vector(0, 0, M.TABLA + r * (math.cos(fuera) + math.sin(fuera)) + z), ang, t > AIRE + RUEDA
end

function C.Rodando(v) return v.dados and CurTime() < v.dados.t + M.TIRO end

local function Dados(v)
	if (!v.dados) then return end

	for i = 1, 2 do
		local pos, ang = Dado(v, v.dados, i)
		Sombra(pos, 2.7, math.Clamp(170 - (pos.z - 31) * 20, 0, 160))
		Pone("dado", pos, ang)
	end
end

local montos = {}

local function Fajos(x)
	if (!montos[x]) then
		if (table.Count(montos) > 500) then montos = {} end
		montos[x] = M.Cambio(x)
	end
	return montos[x]
end

function C.Muestra(v, a)
	local x = v.e.j[a].plata
	for _, f in ipairs(v.vuelos) do if (f.a == a and CurTime() < f.t + VUELA) then x = x - f.x end end
	return math.max(x, 0)
end

local function Billetes(v)
	for a = 1, M.LUGARES do
		local j = v.e.j[a]

		if (j and !j.quebro) then
			for i, n in ipairs(Fajos(C.Muestra(v, a))) do
				if (n > 0) then Pone("fajo", M.Lugar(a, 36.05, (i - 4) * 1.98, 30.02), Angle(0, M.Frente(a) + util.SharedRandom("mf", -2, 2, a * 10 + i), 0), i - 1, Vector(1, 1, .05 + n * .05)) end
			end
		end
	end

	if (v.e.cfg.pozo and (v.e.pozo or 0) > 0) then
		local z, k = 0, 0
		for i, n in ipairs(Fajos(v.e.pozo)) do
			if (n > 0) then
				k = k + 1
				Pone("fajo", M.POTE + Vector(math.sin(k * 2.4) * .5, math.cos(k * 2.4) * .5, z), Angle(0, 45 + k * 37, 0), i - 1, Vector(1, 1, .05 + n * .05))
				z = z + .05 + n * .05
			end
		end
	end

	for _, f in ipairs(v.vuelos) do
		local p0, p1 = C.Donde(f.de), C.Donde(f.a)
		local medio = p0:Distance(p1)

		for n, i in ipairs(f.lista) do
			local k = (CurTime() - f.t - (n - 1) * .05) / (VUELA - .3)
			if (k > 0 and k < 1) then
				local s = Suave(k)
				local pos = LerpVector(s, p0, p1) + Vector(math.sin(n * 2.1) * 1.6 * math.sin(k * math.pi), math.cos(n * 1.7) * 1.6 * math.sin(k * math.pi), math.sin(k * math.pi) * (5 + medio * .13))
				Pone("fajo", pos, Angle(math.sin(k * 9 + n) * 24, Rumbo(p0, p1) + k * 40, math.cos(k * 7 + n) * 24), i - 1, Vector(1, 1, .05))
			end
		end
	end
end

local function Titulos(v)
	for a = 1, M.LUGARES do
		local j = v.e.j[a]

		if (j and !j.quebro) then
			local columnas = {}
			for g = 1, 10 do
				if (M.Cuantas(v.e, a, g) > 0) then columnas[#columnas + 1] = g end
			end

			local paso = math.min(2.6, 25 / math.max(#columnas, 1))
			for n, g in ipairs(columnas) do
				local k = 0
				for _, c in ipairs(M.GRUPOS[g]) do
					if (M.Tiene(v.e, a, c)) then
						local llega = v.llega[c]
						local u = llega and Suave((CurTime() - llega.t) / .8) or 1
						local fin = M.Lugar(a, 30.1 + k * .82, (n - (#columnas + 1) / 2) * paso, 30.03 + k * .04)
						local ang = Angle(0, M.Giro(M.Lado(a)), 0)
						local vuelta = v.vuelta[c] and Suave((CurTime() - v.vuelta[c]) / .45) or 1
						local alza = math.sin(vuelta * math.pi) * 2

						ang:RotateAroundAxis(ang:Right(), (v.e.p[c].hip and 180 or 0) + (v.vuelta[c] and (1 - vuelta) * 180 or 0))
						if (v.e.p[c].hip) then alza = alza + .03 end
						if (u < 1) then fin = LerpVector(u, llega.p, fin) + Vector(0, 0, math.sin(u * math.pi) * 9) end

						PoneTitulo(c, fin + Vector(0, 0, alza), ang)
						k = k + 1
					end
				end
			end
		end
	end
end

local function Casas(v)
	for c, p in pairs(v.e.p) do
		if (p.casas > 0) then
			local s, largo = M.Casilla(c)
			local cae = v.obra[c] and Rebote((CurTime() - v.obra[c]) / .55) * 11 or 0

			if (p.casas == 5) then
				Pone("hotel", M.Punto(s, largo, 20.42, M.TABLA + cae), Angle(0, M.Giro(s), 0))
			else
				for i = 1, p.casas do
					Pone("casa", M.Punto(s, largo + ((p.casas + 1) / 2 - i) * 1.04, 20.42, M.TABLA + (i == p.casas and cae or 0)), Angle(0, M.Giro(s), 0), 0, .98)
				end
			end
		end
	end
end

local function Mazos(v)
	Pone("mazo", Vector(-13.4, 13.4, M.TABLA), Angle(0, 45, 0), 0, Vector(1, 1, .7))
	Pone("mazo", Vector(13.4, -13.4, M.TABLA), Angle(0, 45, 0), 1, Vector(1, 1, .7))

	local k = v.carta
	if (!k or CurTime() > k.t + M.LEE) then return end

	local u, sale = Suave((CurTime() - k.t) / .7), Suave((CurTime() - k.t - M.LEE + .5) / .5)
	local p0 = k.mazo == "noticias" and Vector(-13.4, 13.4, M.TABLA + .8) or Vector(13.4, -13.4, M.TABLA + .8)
	local mira = (EyePos() - base):Angle().y + 90 - giro.y
	local ang = Angle(0, 45 + math.AngleDifference(mira, 45) * u, 0)

	ang:RotateAroundAxis(ang:Right(), 180 * (1 - u))
	ang:RotateAroundAxis(ang:Forward(), 62 * u * (1 - sale))
	local pos, escala = LerpVector(u * (1 - sale), p0, Vector(0, 0, 45)), 1 + u * 1.1 * (1 - sale)
	Pone("aviso", pos, ang, k.mazo == "noticias" and 0 or 1, escala)
	k.pos, k.ang = LocalToWorld(pos + ang:Up() * .06 * escala, ang, base, giro)
	k.escala = escala
end

local HACE = {}

local function Gesto(v, a, tipo) if (a and a > 0 and a < 9) then v.gesto[a] = {tipo = tipo, t = CurTime()} end end

function C.Anota(v, texto, a)
	table.insert(v.diario, 1, {texto = texto, a = a, t = CurTime()})
	v.diario[9] = nil
end

function HACE.empieza(v, mesa, x)
	v.fichas, v.vuelos, v.diario, v.obra, v.llega, v.jaula, v.vuelta, v.dados, v.carta, v.gane = {}, {}, {}, {}, {}, {}, {}, nil, nil, nil
	C.Suena(mesa, "entra", .7)
	C.Anota(v, C.T("d_empieza", C.Nombre(v, x.a)), x.a)
end

function HACE.turno(v, mesa, x)
	local suya, a = M.Mesa(LocalPlayer())
	if (suya == mesa and a == x.a) then C.Suena(mesa, "turno", .7) end
	v.anuncio = {texto = suya == mesa and a == x.a and C.T("tu_turno") or C.T("turno_de", C.Nombre(v, x.a)), a = x.a, t = CurTime()}
end

function HACE.otra(v, mesa, x)
	v.anuncio = {texto = C.T("otra_vez"), a = x.a, t = CurTime()}
	C.Suena(mesa, "aviso", .6)
end

function HACE.dados(v, mesa, x)
	v.dados = {t = x.t, d = x.d, a = x.a, f = x.f or .5, s = x.s, golpes = 0}
	Gesto(v, x.a, "tira")
	C.Suena(mesa, "cubilete", .5, 108, M.Lugar(x.a, 38))
end

function HACE.mueve(v, mesa, x)
	local f = v.fichas[x.a] or {yaw = 0}
	v.fichas[x.a] = f
	f.va = {de = x.de, pasos = x.pasos, t = x.t, paso = M.Paso(x.pasos), p0 = f.dibujo or Casillero(x.de)}
	f.i = -1
end

function HACE.encierra(v, mesa, x)
	local f = v.fichas[x.a] or {yaw = 0}
	v.fichas[x.a] = f
	f.va = {vuela = true, t = x.t, p0 = f.dibujo or Casillero(x.de)}
	v.jaula[x.a] = x.t + 2.05
	v.sirena = x.t
	C.Anota(v, C.T(x.por == "dobles" and "d_dobles" or "d_preso", C.Nombre(v, x.a)), x.a)
end

function HACE.sale(v, mesa, x)
	C.Suena(mesa, "llave", .8, 100, Casillero(10))
	C.Anota(v, C.T("d_sale", C.Nombre(v, x.a)), x.a)
end

function HACE.paga(v, mesa, x)
	local lista = {}
	for i, n in ipairs(M.Cambio(x.x)) do for _ = 1, n do if (#lista < 7) then lista[#lista + 1] = i end end end

	v.vuelos[#v.vuelos + 1] = {de = x.de, a = x.a, x = x.x, t = CurTime(), lista = lista}
	Gesto(v, x.de, "paga")
	C.Suena(mesa, "billetes" .. math.random(3), .8, math.random(95, 105), C.Donde(x.de))
	if (x.a > 0 and x.a < 9) then timer.Simple(VUELA - .25, function() C.Suena(mesa, "cobra", .45, 100, C.Donde(x.a)) end) end

	if (x.por == "obra" or x.por == "compra" or x.por == "hipoteca") then return end
	local suyo = x.de > 0 and x.de < 9
	if (suyo) then
		C.Anota(v, C.T("d_paga", C.Nombre(v, x.de), C.Plata(x.x), C.Nombre(v, x.a)), x.de)
	else
		C.Anota(v, C.T(x.por == "sueldo" and "d_sueldo" or "d_cobra", C.Nombre(v, x.a), C.Plata(x.x)), x.a)
	end
end

function HACE.compra(v, mesa, x)
	v.llega[x.c] = {t = CurTime(), p = Vector(0, 0, 36)}
	C.Suena(mesa, "compra", .7)
	C.Anota(v, C.T("d_compra", C.Nombre(v, x.a), C.Propia(x.c), C.Plata(x.x)), x.a)
end

function HACE.carta(v, mesa, x)
	v.carta = {mazo = x.mazo, i = x.i, a = x.a, t = CurTime()}
	Gesto(v, x.a, "paga")
	C.Suena(mesa, "carta" .. math.random(4), .9)
end

function HACE.construye(v, mesa, x)
	v.obra[x.c] = CurTime()
	timer.Simple(.28, function() C.Suena(mesa, "obra", .8, x.casas == 5 and 84 or 100, Casillero(x.c)) end)
	C.Anota(v, C.T(x.casas == 5 and "d_hotel" or "d_casa", C.Nombre(v, x.a), C.Propia(x.c)), x.a)
end

function HACE.demuele(v, mesa, x)
	v.obra[x.c] = nil
	C.Suena(mesa, "derrumbe", .8, 100, Casillero(x.c))
	C.Anota(v, C.T("d_demuele", C.Nombre(v, x.a), C.Propia(x.c)), x.a)
end

function HACE.hipoteca(v, mesa, x)
	v.vuelta[x.c] = CurTime()
	C.Suena(mesa, "carta" .. math.random(4), .8, 90, C.Donde(x.a))
	C.Anota(v, C.T("d_hipoteca", C.Nombre(v, x.a), C.Propia(x.c)), x.a)
end

function HACE.rescata(v, mesa, x)
	v.vuelta[x.c] = CurTime()
	C.Suena(mesa, "carta" .. math.random(4), .8, 110, C.Donde(x.a))
	C.Anota(v, C.T("d_rescata", C.Nombre(v, x.a), C.Propia(x.c)), x.a)
end

function HACE.remate(v, mesa, x)
	C.Suena(mesa, "martillo", .8)
	C.Anota(v, C.T("d_remate", C.Propia(x.c)))
end

function HACE.puja(v, mesa, x)
	Gesto(v, x.a, "puja")
	C.Suena(mesa, "aviso", .4, math.min(90 + x.x / 12, 130))
end

function HACE.martillo(v, mesa, x)
	C.Suena(mesa, "martillo", 1)
	if (!x.a) then C.Anota(v, C.T("d_desierto", C.Propia(x.c))) end
end

function HACE.ofrece(v, mesa, x)
	local suya, a = M.Mesa(LocalPlayer())
	C.Suena(mesa, "aviso", suya == mesa and a == x.a and .9 or .4)
	Gesto(v, x.de, "puja")
end

function HACE.trato(v, mesa, x)
	for _, l in ipairs({{x.da, x.de}, {x.pide, x.a}}) do
		for _, c in ipairs(l[1]) do v.llega[c] = {t = CurTime(), p = C.Donde(l[2])} end
	end
	Gesto(v, x.de, "paga")
	Gesto(v, x.a, "paga")
	C.Suena(mesa, "trato", .8)
	C.Anota(v, C.T("d_trato", C.Nombre(v, x.de), C.Nombre(v, x.a)), x.de)
end

function HACE.no_trato(v, mesa, x)
	C.Suena(mesa, "no_trato", .6)
	C.Anota(v, C.T("d_no_trato", C.Nombre(v, x.por)), x.por)
end

function HACE.deuda(v, mesa, x)
	C.Suena(mesa, "no_trato", .7)
	C.Anota(v, C.T("d_deuda", C.Nombre(v, x.a), C.Plata(x.x)), x.a)
end

function HACE.quiebra(v, mesa, x)
	C.Suena(mesa, "quiebra", .8)
	C.Anota(v, C.T("d_quiebra", C.Nombre(v, x.a)), x.a)
	v.anuncio = {texto = C.T("d_quiebra", C.Nombre(v, x.a)), a = x.a, t = CurTime()}
end

function HACE.gana(v, mesa, x)
	v.gane = {a = x.a, t = CurTime()}
	C.Suena(mesa, "gana", .9)
	C.Anota(v, C.T("d_gana", C.Nombre(v, x.a)), x.a)
end

net.Receive("magnate_estado", function()
	local id = net.ReadUInt(16)
	local e = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))))
	local v = C.vistas[id]

	if (!v) then
		v = {visto = e.n, prog = {}, fichas = {}, vuelos = {}, diario = {}, obra = {}, llega = {}, jaula = {}, vuelta = {}, gesto = {}, bots = {}}
		C.vistas[id] = v
		if (e.dados) then v.dados = {t = -10, d = e.dados, a = math.max(e.turno, 1), f = .5, s = 7, golpes = 9} end
	end

	if (v.e and e.n < v.visto) then
		v.visto, v.prog, v.fichas, v.vuelos, v.carta, v.dados, v.gane = 0, {}, {}, {}, nil, nil, nil
	end
	v.e = e

	for _, x in ipairs(e.sucesos) do
		if (x.n > v.visto) then
			v.visto = x.n
			if (HACE[x.q]) then HACE[x.q](v, Entity(id), x) end
		end
	end
end)

local function Ruidos(v, mesa)
	for a, f in pairs(v.fichas) do
		if (f.va and !f.va.vuela and f.i and f.i > (f.va.sono or 0)) then
			f.va.sono = f.i
			C.Suena(mesa, "paso" .. math.random(4), .7, math.random(94, 108), f.dibujo)
		elseif (f.va == nil and f.i) then
			f.i = nil
			C.Suena(mesa, "paso1", .9, 82, f.dibujo)
		end
	end

	for a, t in pairs(v.jaula) do
		if (CurTime() > t + .3) then
			if (!v.rejas or v.rejas != t) then
				v.rejas = t
				if (CurTime() < t + 1) then C.Suena(mesa, "reja", .9, 100, Casillero(10)) end
			end
		end
	end

	local d = v.dados
	if (d and d.golpes < 5) then
		local cuando = LANZA + AIRE + d.golpes * (.1 + d.golpes * .035)
		if (CurTime() > d.t + cuando) then
			d.golpes = d.golpes + 1
			C.Suena(mesa, "dado" .. math.random(3), .9 - d.golpes * .13, math.random(92, 108))
		end
	end

	local e = v.e
	local suya, yo = M.Mesa(LocalPlayer())
	local queda = suya == mesa and C.MeToca(v, yo) and e.fin - CurTime()
	local seg = queda and math.ceil(queda) or 0
	if (seg != v.seg) then
		if (seg > 0 and seg <= 5 and v.seg) then C.Suena(mesa, "reloj", seg <= 3 and .55 or .35, seg <= 3 and 112 or 100) end
		v.seg = seg
	end
end

function C.MeToca(v, a)
	local e = v.e
	if (e.trato) then return e.trato.a == a end
	if (e.fase == "remate") then return e.remate.de != a and !e.remate.fuera[a] and e.j[a] and !e.j[a].quebro end
	if (e.fase == "deuda") then return e.deuda.de == a end
	return e.turno == a and (e.fase == "tirar" or e.fase == "compra" or e.fase == "fin")
end

hook.Add("Think", "magnate_juego", function()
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

function C.Cuida(mesa)
	local v = C.vistas[mesa:EntIndex()]
	if (!v) then return end

	local lejos = EyePos():DistToSqr(mesa:GetPos()) > M.LEJOS * M.LEJOS or mesa:IsDormant()

	for a = 1, M.LUGARES do
		local s, ent = v.e.s[a], v.bots[a]

		if (lejos or !s or s.ent > 0 or v.e.j[a] and v.e.j[a].quebro) then
			if (ent) then
				SafeRemoveEntity(ent)
				v.bots[a] = nil
			end
		else
			if (!IsValid(ent)) then
				ent = ClientsideModel("models/player/" .. BOTS[a] .. ".mdl", RENDERGROUP_OPAQUE)
				if (!IsValid(ent)) then return end

				ent.magnate = {mesa, a}
				ent:ResetSequence(ent:LookupSequence("sit"))
				v.bots[a] = ent
			end

			ent:SetPos(mesa:LocalToWorld(M.Lugar(a, M.SILLA, 0, 17.2)))
			ent:SetAngles(mesa:LocalToWorldAngles(Angle(0, M.Frente(a), 0)))
			ent:FrameAdvance()

			local mira = v.dados and C.Rodando(v) and Vector(0, 0, 32) or C.Anda(v) and C.Ficha(v, (C.Anda(v))) or M.Lugar(a, 20, 0, 34)
			ent:SetEyeTarget(mesa:LocalToWorld(mira))
			C.Posar(ent)
		end
	end

	if (!lejos and EyePos():DistToSqr(mesa:GetPos()) < 700 * 700) then
		local l = DynamicLight(mesa:EntIndex())
		if (l) then
			local susto = v.sirena and CurTime() - v.sirena < 2.6
			l.pos = mesa:LocalToWorld(Vector(0, 0, 96))
			l.r, l.g, l.b = 255, 230, 196
			if (susto) then
				local azul = math.floor(CurTime() * 5) % 2 == 0
				l.r, l.g, l.b = azul and 70 or 255, 80, azul and 255 or 60
			end
			l.brightness, l.size, l.decay, l.dietime = 2.7, 320, 1000, CurTime() + .3
		end
	end
end

local function Cuadro(c, adentro, z)
	local s, largo = M.Casilla(c)
	local ancho = (c % 10 == 0 and M.ESQUINA or M.ANCHO) / 2 - (adentro or 0)
	local f0, f1 = M.MITAD - M.ESQUINA + (adentro or 0), M.MITAD - (adentro or 0)
	z = z or M.TABLA + PLANO
	return M.Punto(s, largo - ancho, f0, z), M.Punto(s, largo + ancho, f0, z), M.Punto(s, largo + ancho, f1, z), M.Punto(s, largo - ancho, f1, z)
end

function C.Esquinas(c) return {Cuadro(c)} end

local function Pinta(c, color, adentro)
	local p = {Cuadro(c, adentro)}
	for i = 1, 4 do p[i] = LocalToWorld(p[i], angle_zero, base, giro) end
	render.DrawQuad(p[1], p[2], p[3], p[4], color)
end

local function Marcas(v)
	render.SetColorMaterial()

	for c, p in pairs(v.e.p) do
		local s, largo = M.Casilla(c)
		local col = C.Color(v, p.de)
		render.DrawBox(LocalToWorld(M.Punto(s, largo, 28.05, 30), angle_zero, base, giro), Angulo(M.Giro(s)), Vector(-1.8, -.42, 0), Vector(1.8, .42, .28), col)
		if (p.hip) then Pinta(c, Color(30, 22, 24, 150), .08) end
	end

	if (C.panel and IsValid(C.panel) and C.panel.casilla) then Pinta(C.panel.casilla, Color(255, 226, 150, 46 + 16 * math.sin(RealTime() * 5))) end

	local a, va = C.Anda(v)
	if (a and !va.vuela) then
		local col = C.Color(v, a)
		Pinta((va.de + va.pasos) % 40, Color(col.r, col.g, col.b, 70 + 40 * math.sin(CurTime() * 9)))
	end
end

function C.DibujarMesa(mesa)
	mesa:DrawModel()

	local v = C.vistas[mesa:EntIndex()]
	if (!v or EyePos():DistToSqr(mesa:GetPos()) > M.LEJOS * M.LEJOS) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()
	Tablero(mesa)

	for a = 1, M.LUGARES do Pone("silla", M.Lugar(a, M.SILLA + 1.5, 0, 0), Angle(0, M.Frente(a), 0)) end

	render.SuppressEngineLighting(true)
	render.ResetModelLighting(.52, .50, .47)
	render.SetModelLighting(BOX_TOP, 1.25, 1.2, 1.1)
	Mazos(v)
	if (v.e.fase != "sala") then
		Titulos(v)
		Billetes(v)
		Casas(v)
		Fichas(v)
		Dados(v)
	end
	render.SuppressEngineLighting(false)
	if (v.e.fase != "sala") then Barrotes(v) end
end

function C.Cartel(nombre)
	C.carteles = C.carteles or {}
	C.carteles[nombre] = C.carteles[nombre] or Material("magnate_juego/" .. nombre)
	return C.carteles[nombre]
end

function C.Imagen(c, dorso)
	C.imagenes = C.imagenes or {}
	local id = (dorso and "h_" or "t_") .. c
	C.imagenes[id] = C.imagenes[id] or CreateMaterial("magnate_ui_" .. id, "UnlitGeneric", {["$basetexture"] = RUTA .. id, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1})
	return C.imagenes[id]
end

function C.Titulo() return C.Cartel(C.Idioma() == "ru" and "magnate_ru" or "magnate") end

local TINTA = Color(28, 34, 48)

local function Letra(s, largo, fuera, texto, fuente, tam, color, ancho)
	cam.Start3D2D(LocalToWorld(M.Punto(s, largo, fuera, M.TABLA + PLANO), Angle(0, 0, 0), base, giro), Angulo(M.Giro(s)), tam)
		surface.SetFont(fuente)
		local w = surface.GetTextSize(texto) * tam
		if (ancho and w > ancho) then
			local lineas, medio = string.Explode(" ", texto), nil
			if (#lineas > 1) then
				local corte = math.ceil(#lineas / 2)
				medio = {table.concat(lineas, " ", 1, corte), table.concat(lineas, " ", corte + 1)}
			else
				medio = {texto}
			end

			local mayor = 0
			for _, l in ipairs(medio) do mayor = math.max(mayor, (surface.GetTextSize(l))) end
			local k = math.min(ancho / (mayor * tam), 1)
			local m = Matrix()
			m:Scale(Vector(k, k, 1))
			cam.PushModelMatrix(m, true)
				for i, l in ipairs(medio) do draw.SimpleText(l, fuente, 0, (i - (#medio + 1) / 2) * 64, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
			cam.PopModelMatrix()
		else
			draw.SimpleText(texto, fuente, 0, 0, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	cam.End3D2D()
end

local function Rotulos()
	for c = 0, 39 do
		local q = CASILLAS[c]
		local s, largo = M.Casilla(c)

		if (q.t == "servicio" or q.t == "noticias" or q.t == "correo" or q.t == "impuesto" or q.t == "lujo") then
			Letra(s, largo, 20.75, C.T(q.t == "servicio" and q.n or q.t), "magnate_tablero", .0128, TINTA, M.ANCHO - .5)
		elseif (q.t == "salida") then
			Letra(s, largo, 21, C.T("salida"), "magnate_tablero", .02, Color(250, 244, 220), 6.6)
			Letra(s, largo, 22.8, "+" .. C.Plata(M.Config.Salary), "magnate_tablero", .0165, Color(242, 208, 132), 6.6)
		elseif (q.t == "carcel") then
			Letra(s, largo + 1.1, 25.9, C.T("visita"), "magnate_tablero", .0125, TINTA, 5)
		elseif (q.t == "descanso") then
			Letra(s, largo, 26.2, C.T("descanso"), "magnate_tablero", .014, TINTA, 6.8)
		elseif (q.t == "preso") then
			Letra(s, largo, 26.3, C.T("preso"), "magnate_tablero", .014, Color(242, 208, 132), 6.8)
		end
	end
end

local function Texto(texto, fuente, x, y, color, ax, ay)
	for i = -1, 1, 2 do
		draw.SimpleText(texto, fuente, x + i * 2, y - 2, Color(0, 0, 0, color.a), ax, ay)
		draw.SimpleText(texto, fuente, x + i * 2, y + 2, Color(0, 0, 0, color.a), ax, ay)
	end
	draw.SimpleText(texto, fuente, x, y, color, ax, ay)
end

local function Escrito(v)
	local k = v.carta
	if (!k or !k.pos or CurTime() > k.t + M.LEE) then return end

	cam.Start3D2D(k.pos, k.ang, k.escala * ANCHO_CARTA / 640)
		draw.SimpleText(C.T(k.mazo), "magnate_carta3", 0, -154, Color(250, 242, 222), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		C.Parrafo(C.TextoCarta(k.mazo, k.i), "magnate_carta3", -262, -60, 524, Color(32, 34, 46))
	cam.End3D2D()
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

function C.DibujarEfectos(mesa)
	local v = C.vistas[mesa:EntIndex()]
	local ojos = EyePos()
	if (!v or ojos:DistToSqr(mesa:GetPos()) > 420 * 420) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()
	local e = v.e
	local yo, mio = M.Mesa(LocalPlayer())
	if (yo != mesa) then mio = nil end

	Rotulos()
	if (e.fase != "sala") then
		Marcas(v)
		Escrito(v)
	end

	local p = mesa:WorldToLocal(ojos)
	local lado = mio and M.Lado(mio) or math.abs(p.x) > math.abs(p.y) and (p.x < 0 and 1 or 3) or (p.y < 0 and 0 or 2)

	cam.Start3D2D(LocalToWorld(Vector(0, 0, M.TABLA + PLANO), angle_zero, base, giro), Angulo(M.Giro(lado)), .02)
		surface.SetMaterial(C.Titulo())
		surface.SetDrawColor(255, 255, 255)
		surface.DrawTexturedRect(-460, -115, 920, 230)
	cam.End3D2D()

	if (C.panel and IsValid(C.panel) and mio) then C.panel:Apunta(mesa) end

	local mira = Angle(0, EyeAngles().y - 90, math.Clamp(90 - EyeAngles().p * .75, 10, 90))

	if (v.dados and e.fase != "sala") then
		local va = CurTime() - v.dados.t - LANZA - AIRE - RUEDA
		if (va > 0 and va < 1.6) then
			local alfa = math.Clamp((1.6 - va) / .3, 0, 1) * 255
			cam.Start3D2D(mesa:LocalToWorld(Vector(0, 0, 36 + math.min(va * 4, 1))), mira, .05 * math.min(.4 + va * 6, 1))
				Texto(v.dados.d[1] + v.dados.d[2], "magnate_mundo", 0, 0, Color(255, 226, 150, alfa), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				if (v.dados.d[1] == v.dados.d[2]) then Texto(C.T("dobles"), "magnate_cartel", 0, 62, Color(255, 255, 255, alfa), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
			cam.End3D2D()
		end
	end

	for _, f in ipairs(v.vuelos) do
		for _, l in ipairs({{f.a, "+", Color(126, 232, 140), VUELA - .25}, {f.de, "-", Color(244, 118, 106), 0}}) do
			local va = CurTime() - f.t - l[4]
			if (l[1] > 0 and l[1] < 9 and va > 0) then
				cam.Start3D2D(mesa:LocalToWorld(M.Lugar(l[1], 35, 0, 34 + va * 3)), mira, .035)
					Texto(l[2] .. C.Plata(f.x), "magnate_mundo", 0, 0, ColorAlpha(l[3], math.Clamp(1.1 - va, 0, .4) * 637), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				cam.End3D2D()
			end
		end
	end

	mira = Angle(0, EyeAngles().y - 90, 90)

	for a = 1, M.LUGARES do
		local s, j = e.s[a], e.j[a]
		if (s and a != mio and (yo == mesa or ojos:DistToSqr(mesa:GetPos()) < 260 * 260)) then
			cam.Start3D2D(Cabeza(v, mesa, a), mira, .045)
				Texto(s.nombre, "magnate_cartel", 0, j and -40 or 0, C.Color(v, a), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
				if (j) then Texto(j.quebro and C.T("quebro") or C.Plata(C.Muestra(v, a)), "magnate_cartel", 0, 0, Color(246, 238, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM) end
			cam.End3D2D()
		end
	end

	if (yo or ojos:DistToSqr(mesa:GetPos()) > 280 * 280) then return end

	local hay = 0
	for a = 1, M.LUGARES do if (e.s[a]) then hay = hay + 1 end end

	cam.Start3D2D(mesa:LocalToWorld(Vector(0, 0, 84)), mira, .06)
		surface.SetMaterial(C.Titulo())
		surface.SetDrawColor(255, 255, 255)
		surface.DrawTexturedRect(-420, -200, 840, 210)
		Texto(C.T(e.fase == "sala" and "sentate" or "jugando", hay .. " / " .. M.LUGARES), "magnate_cartel", 0, 6, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	cam.End3D2D()
end

