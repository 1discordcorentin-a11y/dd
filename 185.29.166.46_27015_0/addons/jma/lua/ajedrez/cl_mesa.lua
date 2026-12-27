-- oink.industries
-- lua source: addons/jma/lua/ajedrez/cl_mesa.lua
local M = AJEDREZ
local R, C = M.R, M.C

C.vistas = C.vistas or {}

local MODELOS, RUTA = {}, "models/ajedrez_clasico/"
local BOTS = {"Group01/male_07", "mossman"}
local pedido, elegido

local function ModeloBot(a)
	local pide = M.BOT:GetString()
	if (pide != pedido) then
		local ruta = player_manager.AllValidModels()[pide] or pide
		pedido, elegido = pide, ruta:EndsWith(".mdl") and file.Exists(ruta, "GAME") and ruta or nil
	end

	return elegido or "models/player/" .. BOTS[a] .. ".mdl"
end
local SOMBRA = Material("ajedrez_clasico/sombra")
local PUNTO, ANILLO, BRILLO = Material("ajedrez_clasico/punto"), Material("ajedrez_clasico/anillo"), Material("ajedrez_clasico/brillo")

M.PIEZAS = {"peon", "caballo", "alfil", "torre", "dama", "rey"}
M.ALTOS = {2.66, 3.49, 4.13, 3.03, 4.69, 5.38}
M.VALE = {1, 3, 3, 5, 9, 0}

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

local function Pone(nombre, pos, ang, piel)
	local ent = C.Modelo(nombre)
	if (!ent) then return end

	local p, a = LocalToWorld(pos, ang, base, giro)
	ent:SetPos(p)
	ent:SetAngles(a)
	ent:SetSkin(piel or 0)
	ent:SetupBones()
	ent:DrawModel()
end

local function Echa(material, pos, lado, color)
	render.SetMaterial(material)
	render.DrawQuadEasy(LocalToWorld(pos, angle_zero, base, giro), giro:Up(), lado, lado, color, giro.y)
end

function C.Suena(mesa, archivo, volumen, tono, donde)
	if (IsValid(mesa)) then sound.Play("ajedrez_clasico/" .. archivo .. ".wav", mesa:LocalToWorld(donde or Vector(0, 0, 32)), 68, tono or 100, volumen or .8) end
end

local function Suave(k)
	k = math.Clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end
C.Suave = Suave

function C.Nombre(v, a) return v.e.s[a] and v.e.s[a].nombre or "..." end
function C.Blancas(v, a) return v.e.blancas == a end
function C.Toca(v) return #v.e.jugadas % 2 == 0 and v.e.blancas or 3 - v.e.blancas end

function C.Queda(v, a)
	local e = v.e
	if (!e.reloj) then return end

	local x = e.reloj[a]
	if (e.desde and e.fase == "juega" and C.Toca(v) == a) then x = x - (CurTime() - e.desde) end
	return math.max(x, 0)
end

function C.Hora(x)
	if (x < 20) then return string.format("0:%04.1f", math.floor(x * 10) / 10) end
	x = math.ceil(x)
	if (x >= 3600) then return string.format("%d:%02d:%02d", math.floor(x / 3600), math.floor(x / 60) % 60, x % 60) end
	return string.format("%d:%02d", math.floor(x / 60), x % 60)
end

function C.Dueno(v, x) return (x < 8) == (v.e.blancas == 1) and 1 or 2 end

local function Reinicia(v)
	v.pos, v.hechas, v.san, v.comidas, v.cola = R.Nueva(), {}, {}, {{}, {}}, {}
	v.anda, v.previa = nil, nil
	v.legales = R.Legales(v.pos)
	v.jaque = R.Jaque(v.pos, v.pos.turno)
end

local function Aplica(v, m)
	local p = v.pos
	local de, a, clase = R.De(m), R.A(m), R.Clase(m)
	local x = p.b[de]
	local donde = clase == 2 and (x < 8 and a - 16 or a + 16) or a
	local come = clase != 4 and p.b[donde] or 0
	local quien = C.Dueno(v, x)

	v.san[#v.san + 1] = R.Escribe(p, m)
	R.Hace(p, m)
	v.hechas[#v.hechas + 1] = m
	v.legales = R.Legales(p)
	v.jaque = R.Jaque(p, p.turno)
	if (come > 0) then table.insert(v.comidas[quien], come) end

	return {m = m, quien = quien, x = x, de = de, a = a, donde = donde, come = come > 0 and come or nil, sitio = #v.comidas[quien], corona = R.Corona(m) > 0,
		torre = clase == 4 and {a > de and a + 1 or a - 2, a > de and a - 1 or a + 1} or nil}
end

function C.Mueve(v, m, desde)
	local n = Aplica(v, m)
	n.t, n.desde = CurTime(), desde

	if (desde) then
		n.va = {0, .13}
		if (n.come) then n.saca = {.1, .5} end
	elseif (n.come) then
		n.saca, n.va = {.2, .56}, {.76, 1.12}
	else
		n.va = {.22, .6}
	end

	n.fin = n.va[2]
	if (n.torre) then n.gira = {n.fin + .2, n.fin + .55} n.fin = n.gira[2] end
	if (n.saca) then n.fin = math.max(n.fin, n.saca[2]) end
	v.anda = n
	return n
end

local function Copia(v)
	Reinicia(v)
	for _, m in ipairs(v.e.jugadas) do Aplica(v, m) end
end

local function Ajusta(v)
	local lista = v.e.jugadas
	local n, van = #lista, #v.hechas
	local mal = false

	for i = 1, math.min(n, van) do if (lista[i] != v.hechas[i]) then mal = true break end end

	if (!mal and van > n) then
		if (van == n + 1 and v.previa and CurTime() - v.previa < 1.5) then return end
		mal = true
	end

	if (mal or n - van > 3) then Copia(v) return end

	v.cola = {}
	if (n >= van) then v.previa = nil end
	for i = van + 1, n do v.cola[#v.cola + 1] = lista[i] end
end

net.Receive("ajedrez_estado", function()
	local id = net.ReadUInt(16)
	local e = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))))
	local v, mesa = C.vistas[id], Entity(id)
	local nueva = !v

	if (!v) then
		v = {bots = {}, aprieta = {0, 0}, sono = {0, 0}, baja = {0, 0}, tocaron = CurTime()}
		C.vistas[id] = v
	end

	local antes = v.e
	v.e = e

	if (nueva or antes.partida != e.partida or antes.fase != "sala" and e.fase == "sala") then
		Copia(v)
		v.fin, v.tocaron, v.empezo = nil, CurTime(), e.fase == "juega" and CurTime() or nil
		if (!nueva and e.fase == "juega") then C.Suena(mesa, "entra", .7) end
	else
		if (#antes.jugadas != #e.jugadas) then v.tocaron = CurTime() end
		Ajusta(v)
	end

	if (e.fase == "final" and !v.fin) then v.fin = {t = nueva and -99 or nil} end
	if (e.fase == "juega" and antes and e.ofrece and e.ofrece != antes.ofrece) then C.Suena(mesa, "aviso", .7) end
end)

local function Cambio(antes, ahora, x) return x and antes < x and ahora >= x end

local function Ruidos(v, mesa)
	local n = v.anda
	if (n) then
		local antes, ahora = n.visto or -1, CurTime() - n.t
		n.visto = ahora

		if (Cambio(antes, ahora, n.saca and n.saca[1] or n.va[1]) and !n.desde) then C.Suena(mesa, "alza" .. math.random(2), .5) end
		if (Cambio(antes, ahora, n.va[2])) then
			C.Suena(mesa, n.come and "come" .. math.random(3) or "pone" .. math.random(5), 1, nil, M.Punto(n.a, v.e.blancas))
			if (n.corona) then C.Suena(mesa, "corona", .7) end
			if (v.jaque and v.legales[1]) then C.Suena(mesa, "jaque", .8) v.aviso = CurTime() end
		end
		if (Cambio(antes, ahora, n.saca and n.saca[2])) then C.Suena(mesa, "pone" .. math.random(5), .45) end
		if (Cambio(antes, ahora, n.gira and n.gira[2])) then C.Suena(mesa, "pone" .. math.random(5), .9) end

		if (ahora >= n.fin) then
			if (v.e.reloj and !v.e.gana) then v.aprieta[n.quien] = CurTime() + .22 end
			v.anda = nil
		end
	elseif (v.cola[1]) then
		C.Mueve(v, table.remove(v.cola, 1))
	elseif (v.fin and !v.fin.t) then
		v.fin.t = CurTime()
		local yo, a = M.Mesa(LocalPlayer())
		if (yo == mesa) then surface.PlaySound("ajedrez_clasico/" .. (v.e.gana == 0 and "empate" or v.e.gana == a and "gana" or "pierde") .. ".wav") end
	end

	if (v.previa and CurTime() - v.previa > 1.5) then v.previa = nil Ajusta(v) end

	for a = 1, 2 do
		local t = v.aprieta[a]
		if (t > 0 and CurTime() > t + .17 and v.sono[a] != t) then
			v.sono[a] = t
			C.Suena(mesa, "boton" .. a, .45, nil, M.BOTON[a])
		end
	end

	local f = v.fin
	if (f and f.t and f.t > 0 and v.e.gana > 0 and (v.e.por == "mate" or v.e.por == "rinde") and !f.cayo and CurTime() > f.t + .95) then
		f.cayo = true
		C.Suena(mesa, "cae", 1)
	end
end

hook.Add("Think", "ajedrez_clasico", function()
	for id, v in pairs(C.vistas) do if (IsValid(Entity(id))) then Ruidos(v, Entity(id)) end end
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

	for a = 1, 2 do
		local s, ent = v.e.s[a], v.bots[a]

		if (lejos or !s or !s.maquina) then
			if (ent) then
				SafeRemoveEntity(ent)
				v.bots[a] = nil
			end
		else
			local modelo = ModeloBot(a)
			if (IsValid(ent) and ent.modelo != modelo) then
				ent:Remove()
				ent = nil
			end

			if (!IsValid(ent)) then
				ent = ClientsideModel(modelo, RENDERGROUP_OPAQUE)
				if (!IsValid(ent)) then return end

				ent.ajedrez = {mesa, a}
				ent.modelo = modelo
				local sec = ent:LookupSequence("sit")
				ent:ResetSequence(sec >= 0 and sec or math.max(ent:SelectWeightedSequence(ACT_IDLE), 0))
				v.bots[a] = ent
			end

			ent:SetPos(mesa:LocalToWorld(M.Lugar(a, M.SILLA, 0, 17.2)))
			ent:SetAngles(mesa:LocalToWorldAngles(Angle(0, M.Frente(a), 0)))
			ent:FrameAdvance()

			local n = v.anda
			ent:SetEyeTarget(mesa:LocalToWorld(n and M.Punto(n.a, v.e.blancas) or C.Toca(v) != a and M.Lugar(3 - a, 24, 0, 48) or M.Lugar(a, math.sin(CurTime() * .7) * 5, math.sin(CurTime() * .43) * 8, 31)))
			C.Posar(ent)
		end
	end

	if (!lejos and EyePos():DistToSqr(mesa:GetPos()) < 700 * 700) then
		local l = DynamicLight(mesa:EntIndex())
		if (l) then
			l.pos = mesa:LocalToWorld(Vector(0, 0, 92))
			l.r, l.g, l.b = 255, 230, 196
			l.brightness, l.size, l.decay, l.dietime = 3.2, 280, 1000, CurTime() + .3
		end
	end
end

local function Vuelo(p0, p1, k, alto)
	k = Suave(k)
	return LerpVector(k, p0, p1) + Vector(0, 0, math.sin(k * math.pi) * alto)
end

function C.Lleva(v, n, que, ahora)
	local b = v.e.blancas
	if (que == "va") then
		local k = (ahora - n.va[1]) / (n.va[2] - n.va[1])
		if (n.desde) then return LerpVector(Suave(k), n.desde, M.Punto(n.a, b)) end
		return Vuelo(M.Punto(n.de, b), M.Punto(n.a, b), k, n.x % 8 == 2 and 5.6 or n.torre and 1.4 or 1.9)
	elseif (que == "saca") then
		return Vuelo(M.Punto(n.donde, b), M.Bandeja(n.quien, n.sitio), (ahora - n.saca[1]) / (n.saca[2] - n.saca[1]), 5.5)
	end
	return Vuelo(M.Punto(n.torre[1], b), M.Punto(n.torre[2], b), (ahora - n.gira[1]) / (n.gira[2] - n.gira[1]), 5.8)
end

local function Pieza(v, x, pos, caida)
	local t, negra = x % 8, x > 8
	local yaw = (negra and -90 or 90) + (v.e.blancas == 2 and 180 or 0)
	local ang = Angle(0, yaw, 0)

	if (caida) then
		local r, g = 1.12, math.rad(caida[2])
		local d = Angle(0, caida[1], 0):Forward()
		pos = pos + d * r * (1 - math.cos(g)) + vector_up * r * math.sin(g)
		ang:RotateAroundAxis(vector_up:Cross(d), caida[2])
	end

	Pone(M.PIEZAS[t], pos, ang, ((v.e.cfg.estilo or 1) - 1) * 2 + (negra and 1 or 0))
end

local function Cae(v, s)
	local f, e = v.fin, v.e
	if (!f or !f.t or !e.gana or e.gana == 0 or (e.por != "mate" and e.por != "rinde")) then return end
	if (s != v.pos.rey[e.blancas == e.gana and 8 or 0]) then return end

	if (!f.hacia) then
		local mejor, desde = -1, M.Punto(s, e.blancas)
		for i = 0, 23 do
			local yaw, libre = i * 15 + 5, 2.4
			local hasta = desde + Angle(0, yaw, 0):Forward() * 6
			for c, x in pairs(v.pos.b) do
				if (x and x > 0 and c != s) then libre = math.min(libre, (util.DistanceToLine(desde, hasta, M.Punto(c, e.blancas)))) end
			end
			if (!M.Donde(hasta.x, hasta.y, e.blancas)) then libre = libre - .5 end
			if (libre > mejor) then mejor, f.hacia = libre, yaw end
		end
	end

	local k = (CurTime() - f.t - .45) / .55
	if (k <= 0) then return end
	if (k < 1) then return {f.hacia, 95.5 * k * k} end
	local r = (k - 1) / .5
	return {f.hacia, 95.5 - (r < 1 and math.sin(r * math.pi) * 9 or r < 1.6 and math.sin((r - 1) / .6 * math.pi) * 2.5 or 0)}
end

function C.Arrastra(v)
	local panel = C.panel
	if (IsValid(panel) and panel.arrastra and panel.arrastra.va and C.vistas[panel.mesa:EntIndex()] == v) then return panel.arrastra.s, panel.arrastra.pos end
end

local function Piezas(v, cada)
	local n, b = v.anda, v.e.blancas
	local ahora = n and CurTime() - n.t
	local de, lugar = C.Arrastra(v)

	for s = 0, 119 do
		local x = v.pos.b[s]
		if (x and x > 0) then
			local pos = M.Punto(s, b)
			if (n and s == n.a) then
				pos = C.Lleva(v, n, "va", ahora)
				if (n.corona and ahora < n.va[2]) then x = n.x end
			elseif (n and n.torre and s == n.torre[2]) then
				pos = C.Lleva(v, n, "gira", ahora)
			elseif (s == de and lugar) then
				pos = lugar
			end
			cada(v, x, pos, Cae(v, s))
		end
	end

	for a = 1, 2 do
		for i, x in ipairs(v.comidas[a]) do
			cada(v, x, n and n.saca and a == n.quien and i == n.sitio and C.Lleva(v, n, "saca", ahora) or M.Bandeja(a, i))
		end
	end
end

local function Mancha(v, x, pos, caida)
	if (caida) then return end
	local piso = math.abs(pos.x) < 13.7 and math.abs(pos.y) < 13.7 and M.TABLA or M.ALTO + .2
	local alto = math.max(pos.z - piso, 0)
	Echa(SOMBRA, Vector(pos.x, pos.y, piso + .11), 3.1 + alto * .25, Color(0, 0, 0, math.max(150 - alto * 22, 30)))
end

local function Marcas(v, mesa)
	local e, b = v.e, v.e.blancas
	local z = M.TABLA + .09
	local ultima = v.hechas[#v.hechas]

	local function Cuadro(s, color)
		render.SetColorMaterial()
		render.DrawQuadEasy(LocalToWorld(M.Punto(s, b, z), angle_zero, base, giro), giro:Up(), M.LADO, M.LADO, color, giro.y)
	end

	if (ultima) then
		Cuadro(R.De(ultima), Color(255, 214, 80, 70))
		Cuadro(R.A(ultima), Color(255, 214, 80, 95))
	end

	if (v.jaque and !(v.anda and CurTime() - v.anda.t < v.anda.va[2])) then
		Echa(BRILLO, M.Punto(v.pos.rey[v.pos.turno], b, z + .006), 4.6, Color(255, 30, 20, 235 + math.sin(CurTime() * 5) * 20))
	end

	local panel = C.panel
	if (!IsValid(panel) or panel.mesa != mesa) then return end

	if (panel.elegida) then
		Cuadro(panel.elegida, Color(90, 200, 120, 120))
		for _, a in ipairs(panel.pueden) do
			local come = v.pos.b[a] > 0 or a == v.pos.paso and v.pos.b[panel.elegida] % 8 == 1
			local encima = panel.casilla == a
			if (encima) then Cuadro(a, Color(90, 220, 130, 130)) end
			if (come) then
				Echa(ANILLO, M.Punto(a, b, z + .008), 2.9, Color(226, 60, 44, 235))
			elseif (!encima) then
				Echa(PUNTO, M.Punto(a, b, z + .008), .95, Color(34, 120, 66, 220))
			end
		end
	elseif (panel.casilla and panel:Mia(v, panel.casilla)) then
		Cuadro(panel.casilla, Color(120, 220, 150, 75))
	end
end

function C.DibujarMesa(mesa)
	mesa:DrawModel()

	local v = C.vistas[mesa:EntIndex()]
	if (!v or EyePos():DistToSqr(mesa:GetPos()) > M.LEJOS * M.LEJOS) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()

	for a = 1, 2 do Pone("silla", M.Lugar(a, M.SILLA + 1.5, 0, 0), Angle(0, M.Frente(a), 0)) end

	for a = 1, 2 do
		local va = CurTime() - v.aprieta[a]
		local abajo = v.e.fase == "juega" and v.e.reloj and C.Toca(v) != a and (#v.e.jugadas > 0)
		if (va < .17) then abajo = false end
		v.baja[a] = math.Approach(v.baja[a], abajo and 1 or 0, FrameTime() * 14)
		Pone("boton", M.BOTON[a] - Vector(.25, 0, .3 + v.baja[a] * .42), angle_zero)
	end

	Pone("mate", Vector(20.6, 9.2, M.ALTO), Angle(0, 34, 0))

	render.SuppressEngineLighting(true)
	render.ResetModelLighting(.50, .48, .45)
	render.SetModelLighting(BOX_TOP, 1.2, 1.15, 1.06)
	render.SetModelLighting(BOX_FRONT, .72, .69, .64)
	render.SetModelLighting(BOX_LEFT, .62, .60, .57)
	Pone("tablero", Vector(0, 0, M.ALTO), Angle(0, v.e.blancas == 2 and 180 or 0, 0), (v.e.cfg.estilo or 1) - 1)
	Piezas(v, Pieza)
	render.SuppressEngineLighting(false)
end

function C.Cartel(nombre)
	C.carteles = C.carteles or {}
	C.carteles[nombre] = C.carteles[nombre] or Material("ajedrez_clasico/" .. nombre)
	return C.carteles[nombre]
end

local SEGMENTOS = {["0"] = 119, ["1"] = 36, ["2"] = 93, ["3"] = 109, ["4"] = 46, ["5"] = 107, ["6"] = 123, ["7"] = 37, ["8"] = 127, ["9"] = 111, ["-"] = 8}
local TRAZOS = {{3, 0, 18, 4}, {0, 3, 4, 17}, {20, 3, 4, 17}, {3, 19, 18, 4}, {0, 22, 4, 17}, {20, 22, 4, 17}, {3, 38, 18, 4}}

local function Digitos(texto, color)
	local ancho = 0
	for i = 1, #texto do ancho = ancho + (SEGMENTOS[texto[i]] and 31 or 11) end

	local x = -ancho / 2
	for i = 1, #texto do
		local que = SEGMENTOS[texto[i]]
		if (que) then
			for n, t in ipairs(TRAZOS) do
				surface.SetDrawColor(color.r, color.g, color.b, bit.band(que, bit.lshift(1, n - 1)) > 0 and 255 or 14)
				surface.DrawRect(x + t[1], t[2] - 21, t[3], t[4])
			end
			x = x + 31
		else
			surface.SetDrawColor(color)
			if (texto[i] == ":") then surface.DrawRect(x + 1, -9, 5, 5) end
			surface.DrawRect(x + 1, texto[i] == ":" and 6 or 17, 5, 5)
			x = x + 11
		end
	end
end

local NORMAL = Vector(2.7, 0, 1.1):GetNormalized()
local FRENTE_RELOJ = Vector(0, 1, 0):AngleEx(NORMAL)

local function Reloj(v)
	for a = 1, 2 do
		local x = C.Queda(v, a)
		local toca = v.e.fase == "juega" and v.e.desde and C.Toca(v) == a
		local color = x and x < 20 and Color(255, 84, 60) or toca and Color(150, 255, 170) or Color(96, 170, 116)
		if (!x and v.e.fase == "sala") then x = M.Tiempo(v.e.cfg.tiempo) end

		local pos, ang = LocalToWorld(M.RELOJ + Vector(1.5, a == 1 and -2 or 2, 2.1) + NORMAL * .15, FRENTE_RELOJ, base, giro)
		cam.Start3D2D(pos, ang, .0205)
			Digitos(x and C.Hora(x) or "--:--", color)
		cam.End3D2D()
	end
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

function C.DibujarEfectos(mesa)
	local v = C.vistas[mesa:EntIndex()]
	local ojos = EyePos()
	if (!v or ojos:DistToSqr(mesa:GetPos()) > 420 * 420) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()
	local e = v.e
	local yo, mio = M.Mesa(LocalPlayer())
	if (yo != mesa) then mio = nil end

	Piezas(v, Mancha)
	Marcas(v, mesa)
	Reloj(v)

	if (mio and IsValid(C.panel)) then C.panel:Apunta(v, mesa) end

	local mira = Angle(0, EyeAngles().y - 90, 90)

	for a = 1, 2 do
		local s = e.s[a]
		if (s and a != mio and (yo == mesa or ojos:DistToSqr(mesa:GetPos()) < 260 * 260)) then
			local x = C.Queda(v, a)
			cam.Start3D2D(Cabeza(v, mesa, a), mira, .042)
				Texto(s.nombre, "ajedrez_cartel", 0, x and -40 or 0, Color(214, 172, 92), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
				if (x) then Texto(C.Hora(x), "ajedrez_cartel", 0, 0, x < 20 and Color(255, 110, 90) or Color(246, 238, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM) end
			cam.End3D2D()
		end
	end

	if (yo or ojos:DistToSqr(mesa:GetPos()) > 280 * 280) then return end

	local hay = 0
	for a = 1, 2 do if (e.s[a]) then hay = hay + 1 end end

	cam.Start3D2D(mesa:LocalToWorld(Vector(0, 0, 78)), mira, .05)
		surface.SetMaterial(C.Cartel("titulo_" .. C.Idioma()))
		surface.SetDrawColor(255, 255, 255)
		surface.DrawTexturedRect(-420, -200, 840, 210)
		Texto(e.fase == "sala" and C.T("sentate", hay .. " / 2") or C.T("jugando"), "ajedrez_cartel", 0, 6, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	cam.End3D2D()
end

