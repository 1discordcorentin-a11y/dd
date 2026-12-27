-- oink.industries
-- lua source: addons/jma/lua/last_card/cl_mesa.lua
local L = LASTCARD
local C = L.C

C.vistas = C.vistas or {}
C.COLORES = {Color(218, 48, 50), Color(246, 180, 30), Color(42, 154, 86), Color(40, 112, 200)}
C.CLAROS = {Color(255, 122, 108), Color(255, 210, 92), Color(112, 214, 140), Color(120, 180, 255)}

local MODELOS, RUTA = {}, "models/last_card/"
local CARA, DORSO = {}, Material(RUTA .. "dorso")
local BOTS = {"Group01/male_07", "Group01/female_02", "Group02/male_04", "mossman", "Group02/male_08", "Group01/female_04", "Group03/male_02", "Group01/female_06"}
local VUELO, PASO, ROBO = .42, .07, .13
local TINTA, CREMA = Color(26, 22, 36), Color(252, 245, 230)

for i = 1, 62 do CARA[i] = Material(RUTA .. "c_" .. i) end

local base, giro

function C.Modelo(nombre)
	if (!IsValid(MODELOS[nombre])) then
		local ent = ClientsideModel(RUTA .. nombre .. ".mdl", RENDERGROUP_OPAQUE)
		if (!IsValid(ent)) then return end

		ent:SetNoDraw(true)
		MODELOS[nombre] = ent
	end

	return MODELOS[nombre]
end

function C.Dibuja(nombre, pos, ang, escala, piel)
	local ent = C.Modelo(nombre)
	if (!ent) then return end

	ent:SetPos(pos)
	ent:SetAngles(ang)
	ent:SetModelScale(escala or 1)
	ent:SetSkin(piel or 0)
	ent:SetupBones()
	ent:DrawModel()
end

local function Pone(nombre, pos, ang, escala, piel)
	local p, a = LocalToWorld(pos, ang, base, giro)
	C.Dibuja(nombre, p, a, escala, piel)
end

local function Carta(figura, pos, ang, escala)
	local ent = C.Modelo("carta")
	if (!ent) then return end

	C.cara = C.cara or table.KeyFromValue(ent:GetMaterials(), RUTA .. "carta") - 1
	render.MaterialOverrideByIndex(C.cara, figura and CARA[figura] or DORSO)
	Pone("carta", pos, ang, escala)
	render.MaterialOverrideByIndex(C.cara)
end

function C.Suena(mesa, archivo, volumen, tono)
	if (IsValid(mesa)) then sound.Play("last_card/" .. archivo .. ".wav", mesa:LocalToWorld(Vector(0, 0, 34)), 65, tono or 100, volumen or .7) end
end

function C.Nombre(v, a)
	local s = v.e.s[a]
	if (!s) then return "..." end

	local ply = s.ent > 0 and Entity(s.ent)
	return IsValid(ply) and ply:IsPlayer() and ply:Nick() or s.nombre or "..."
end

function C.Cartel(nombre)
	C.carteles = C.carteles or {}
	C.carteles[nombre] = C.carteles[nombre] or Material("last_card/" .. nombre)
	return C.carteles[nombre]
end

function C.Yo(mesa)
	local suya, a = L.Mesa(LocalPlayer())
	if (suya == mesa) then return a end
end

function C.Libre(v, a)
	local e = v.e
	return e.fase == "juego" and e.turno == a and !e.ocupado and !e.obliga and CurTime() >= (v.reparte or 0)
end

local function Suave(k)
	k = math.Clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

local function Mio(v) return v.yo or 1 end

local function Acostada(yaw, tapada)
	if (!tapada) then return Angle(0, yaw, 0) end
	local _, ang = LocalToWorld(vector_origin, Angle(180, 0, 0), vector_origin, Angle(0, yaw + 180, 0))
	return ang
end

local function Tope(v, i, id)
	return L.PILA + Vector(util.SharedRandom("lx", -.55, .55, id), util.SharedRandom("ly", -.55, .55, id), .18 + i * .055), Angle(0, L.Frente(Mio(v)) + util.SharedRandom("lg", -15, 15, id * 3), 0)
end

local function AltoMazo(v) return v.e.mazo / 108 * 3 * 1.2 * L.GRANDE end

local abanicos = {}

local function Abanico(a, n)
	local id = a * 200 + n
	if (abanicos[id]) then return abanicos[id] end

	local t = {}
	local afuera = L.Lugar(a, 1, 0, 0)
	local lado = L.Lugar(a, 0, 1, 0)
	local cara = (afuera * .86 + Vector(0, 0, .5)):GetNormalized()
	local arriba = lado:Cross(cara)
	if (arriba.z < 0) then arriba = arriba * -1 end

	local pivote = L.Lugar(a, 38, -3, 36.4)
	local paso = math.min(10, 84 / math.max(n, 1))

	for i = 1, n do
		local g = math.rad((i - (n + 1) / 2) * paso)
		local x = arriba * math.cos(g) + lado * math.sin(g)
		t[i] = {pivote + x * 5.1 + cara * i * .05, x:AngleEx(cara)}
	end

	abanicos[id] = t
	return t
end

local function Tendida(a, i, n)
	local paso = math.min(2.4, 17 / math.max(n, 1))
	return L.Lugar(a, 22.4, (i - (n + 1) / 2) * paso, L.TABLA + .1 + i * .045), Angle(0, L.Frente(a), 0)
end

function C.Vuela(v, d)
	d.t, d.dura = d.t or CurTime(), d.dura or VUELO
	v.vuelos[#v.vuelos + 1] = d
end

local function Tarea(v, cuanto, Hace) v.tareas[#v.tareas + 1] = {t = CurTime() + cuanto, Hace = Hace} end

local function Gesto(v, a, tipo) v.gesto[a] = {tipo = tipo, t = CurTime()} end

local function Globo(v, a, texto, color) v.globos[a] = {texto = texto, t = CurTime(), color = color} end

function C.Anota(v, texto, a)
	table.insert(v.diario, 1, {texto = texto, t = CurTime(), a = a})
	v.diario[9] = nil
end

local function Recibe(v, mesa, a, cuando, mudo)
	local mano = Abanico(a, 1)[1]
	C.Vuela(v, {t = cuando, dura = .36, p0 = L.MAZO + Vector(0, 0, AltoMazo(v)), p1 = mano[1], g0 = Acostada(90, true), g1 = mano[2], e0 = L.GRANDE, e1 = 1, propio = v.yo == a, Sale = function()
		if (!mudo) then C.Suena(mesa, "reparte" .. math.random(3), .34, math.random(94, 108)) end
	end, Llega = function() v.n[a] = (v.n[a] or 0) + 1 end})
end

local HACE = {}

function HACE.reparte(v, mesa, x)
	local ahora, n = CurTime(), #x.x

	v.pila, v.n, v.vuelos, v.tareas, v.globos, v.gane, v.aviso = {}, {}, {}, {}, {}, nil, nil
	v.baraja, v.orden, v.reparte = ahora, x.x, ahora + L.Baraja(n, x.k) - .1
	v.color, v.sentido = nil, 1
	C.Suena(mesa, "barajar", .5)
	C.Anota(v, C.T("d_ronda", v.e.ronda))

	for k = 1, x.k do
		for i, a in ipairs(x.x) do Recibe(v, mesa, a, ahora + 1.1 + ((k - 1) * n + i - 1) * PASO, i % 2 == 0) end
	end

	Tarea(v, 1.1 + n * x.k * PASO + .3, function()
		v.pila[1] = {id = x.id, color = L.CARTAS[x.id].c, t = CurTime(), del_mazo = true}
		v.color = L.CARTAS[x.id].c
		C.Suena(mesa, "carta" .. math.random(4), .8)
	end)
end

function HACE.turno(v, mesa, x)
	if (v.yo == x.a) then C.Suena(mesa, "turno", .6) end
end

function HACE.juega(v, mesa, x)
	local q = L.CARTAS[x.id]
	local desde = v.yo == x.a and v.suelta and v.suelta.id == x.id and v.suelta
	local mano = Abanico(x.a, 1)[1]

	v.n[x.a] = x.queda
	Gesto(v, x.a, "juega")
	C.Vuela(v, {figura = L.Figura(x.id), p0 = desde and desde.p or mano[1], g0 = desde and desde.g or mano[2], e0 = 1, e1 = L.GRANDE, pila = x.id, alto = 3, Llega = function()
		v.pila[#v.pila + 1] = {id = x.id, color = x.color}
		if (#v.pila > 9) then table.remove(v.pila, 1) end

		C.Suena(mesa, "carta" .. math.random(4), .9, math.random(94, 106))
		if (q.c == 5 or v.color != x.color) then
			v.cambio = CurTime()
			if (q.c == 5) then C.Suena(mesa, "color" .. x.color, .7) end
		end
		v.color = x.color

		if (q.v == 12 or q.v == 14) then
			v.golpe = {texto = "+" .. (v.e.pena > 0 and v.e.pena or q.v == 12 and 2 or 4), t = CurTime(), color = x.color}
			C.Suena(mesa, "pena", .6)
		end
	end})

	C.Anota(v, C.T(q.c == 5 and "d_comodin" or "d_juega", C.Nombre(v, x.a), C.TextoCarta(x.id), C.T("color" .. x.color)), x.a)
end

function HACE.roba(v, mesa, x)
	for i = 1, x.k do Recibe(v, mesa, x.a, CurTime() + (i - 1) * ROBO + .02) end
	Gesto(v, x.a, "roba")
	if (x.por) then Globo(v, x.a, "+" .. x.k, Color(200, 52, 48)) end
	C.Anota(v, C.T(x.k == 1 and "d_roba1" or "d_roba", C.Nombre(v, x.a), x.k), x.a)
end

function HACE.pasa(v, mesa, x)
	Globo(v, x.a, C.T("g_pasa"), Color(84, 78, 102))
	C.Suena(mesa, "pasa", .7)
end

function HACE.salta(v, mesa, x)
	Tarea(v, VUELO, function()
		Globo(v, x.a, C.T("g_salta"), Color(84, 78, 102))
		C.Suena(mesa, "salta", .6)
	end)
	C.Anota(v, C.T("d_salta", C.Nombre(v, x.a)), x.a)
end

function HACE.gira(v, mesa, x)
	Tarea(v, VUELO, function()
		v.sentido, v.vuelta = v.e.sentido, CurTime()
		C.Suena(mesa, "gira", .6)
	end)
	C.Anota(v, C.T("d_gira"))
end

function HACE.grita(v, mesa, x)
	v.ultima = {a = x.a, t = CurTime()}
	Gesto(v, x.a, "grita")
	C.Suena(mesa, "grita", .8)
	C.Anota(v, C.T("d_grita", C.Nombre(v, x.a)), x.a)
end

function HACE.caza(v, mesa, x)
	Gesto(v, x.a, "grita")
	Globo(v, x.a, C.T("g_caza"), Color(200, 52, 48))
	C.Suena(mesa, "caza", .7)
	C.Anota(v, C.T("d_caza", C.Nombre(v, x.a), C.Nombre(v, x.b)), x.a)
end

function HACE.baraja(v, mesa)
	v.baraja = CurTime()
	C.Suena(mesa, "barajar", .4)
end

function HACE.gana(v, mesa, x)
	v.gane = {a = x.a, x = x.x, final = x.final, t = CurTime()}
	Gesto(v, x.a, "grita")
	C.Suena(mesa, (!v.yo or v.yo == x.a) and "gana" or "pierde", .8)
	C.Anota(v, C.T("d_gana", C.Nombre(v, x.a), x.x), x.a)
end

local function Asienta(v)
	local e = v.e
	v.sentido, v.color, v.n, v.pila = e.sentido, e.color, {}, {}

	for a = 1, L.LUGARES do v.n[a] = e.j[a] and e.j[a].n or 0 end
	for i, x in ipairs(e.tope) do v.pila[i] = {id = x.id, color = x.color} end
end

net.Receive("lastcard_estado", function()
	local id = net.ReadUInt(16)
	local e = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))))
	local mio = util.JSONToTable(net.ReadString())
	local v = C.vistas[id]
	local nueva = !v

	if (!v) then
		v = {visto = e.n, vuelos = {}, tareas = {}, diario = {}, gesto = {}, globos = {}, bots = {}}
		C.vistas[id] = v
	end
	if (v.e and e.n < v.visto) then v.visto, v.diario = 0, {} end

	v.e, v.mio, v.yo = e, mio, C.Yo(Entity(id))
	if (nueva or e.fase == "sala") then
		v.vuelos, v.tareas, v.gane, v.reparte = {}, {}, nil, nil
		Asienta(v)
	end

	for _, x in ipairs(e.sucesos) do
		if (x.n > v.visto) then
			v.visto = x.n
			if (HACE[x.q]) then HACE[x.q](v, Entity(id), x) end
		end
	end
end)

local function Reloj(v, mesa)
	local e = v.e
	local queda = v.yo and e.cfg.turno > 0 and C.Libre(v, v.yo) and math.ceil(e.fin - CurTime()) or 0

	if (queda != v.seg) then
		if (queda > 0 and queda <= 5 and v.seg) then C.Suena(mesa, "reloj", .5) end
		v.seg = queda
	end
end

hook.Add("Think", "last_card", function()
	local ahora = CurTime()

	for id, v in pairs(C.vistas) do
		v.yo = C.Yo(Entity(id))
		for i = #v.tareas, 1, -1 do
			if (ahora >= v.tareas[i].t) then table.remove(v.tareas, i).Hace() end
		end

		for i = #v.vuelos, 1, -1 do
			local f = v.vuelos[i]
			if (f.Sale and ahora >= f.t) then
				f.Sale()
				f.Sale = nil
			end
			if (ahora >= f.t + f.dura) then
				table.remove(v.vuelos, i)
				f.Llega()
			end
		end

		if (!v.vuelos[1] and !v.tareas[1] and !(v.pila[1] and v.pila[1].t and ahora < v.pila[1].t + .5)) then
			local tope, suyo = v.pila[#v.pila], v.e.tope[#v.e.tope]
			for a = 1, L.LUGARES do v.n[a] = v.e.j[a] and v.e.j[a].n or 0 end
			if ((tope and tope.id) != (suyo and suyo.id)) then Asienta(v) end
			v.sentido, v.color = v.e.sentido, v.e.color
		end

		Reloj(v, Entity(id))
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

	local d = EyePos():DistToSqr(mesa:GetPos())
	local lejos = d > L.LEJOS * L.LEJOS or mesa:IsDormant()

	for a = 1, L.LUGARES do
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

				ent.lastcard = {mesa, a}
				ent:ResetSequence(ent:LookupSequence("sit"))
				ent:SetCycle(a / 9)
				v.bots[a] = ent
			end

			local mira = v.e.fase == "juego" and v.e.turno != a and L.Lugar(v.e.turno, 40, 0, 52) or L.Lugar(a, 12, 0, 32)
			ent:SetPos(mesa:LocalToWorld(L.Lugar(a, L.SILLA, 0, 17.2)))
			ent:SetAngles(mesa:LocalToWorldAngles(Angle(0, L.Frente(a), 0)))
			ent:FrameAdvance()
			ent:SetEyeTarget(mesa:LocalToWorld(mira))
			C.Posar(ent)
		end
	end

	if (!lejos and d < 700 * 700) then
		local l = DynamicLight(mesa:EntIndex())
		if (l) then
			l.pos = mesa:LocalToWorld(Vector(0, 0, 96))
			l.r, l.g, l.b = 255, 232, 204
			l.brightness, l.size, l.decay, l.dietime = 3.4, 320, 1000, CurTime() + .3
		end
	end
end

local function Mazo(v)
	local alto, piso = AltoMazo(v), L.TABLA - 3 * 1.2 * L.GRANDE
	local b = v.baraja and CurTime() - v.baraja or 9

	if (b < 1.05) then
		local abre = math.sin(b / 1.05 * math.pi)
		for s = -1, 1, 2 do
			local tiembla = abre > .1 and math.sin(CurTime() * 70 + s) * .06 or 0
			Pone("mazo", L.MAZO + Vector(s * abre * 3, 0, abre * .9 + tiembla + (s > 0 and .8 or 0) * (1 - abre)), Angle(0, 90, s * abre * -14), L.GRANDE)
		end
	elseif (alto > 0) then
		for i = 1, 3 do Pone("mazo", Vector(L.MAZO.x, L.MAZO.y, piso + alto + (i - 1) * 1.2 * L.GRANDE), Angle(0, 90, 0), L.GRANDE) end
	end
end

function C.DibujarMesa(mesa)
	mesa:DrawModel()

	local v = C.vistas[mesa:EntIndex()]
	if (!v or EyePos():DistToSqr(mesa:GetPos()) > L.LEJOS * L.LEJOS) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()
	local e, ahora = v.e, CurTime()

	for a = 1, L.LUGARES do Pone("silla", L.Lugar(a, L.SILLA + 1.5, 0, 0), Angle(0, L.Frente(a), 0), 1, (a - 1) % 4) end
	if (e.fase == "sala") then
		Pone("mazo", L.MAZO, Angle(0, 90, 0), L.GRANDE)
		return
	end

	Mazo(v)

	for i, x in ipairs(v.pila) do
		local p, g = Tope(v, i, x.id)
		local k = x.t and x.del_mazo and (ahora - x.t) / .45 or 1

		if (k < 1) then
			local s = Suave(k)
			local _, vuelta = LocalToWorld(vector_origin, Angle(0, 0, 180 * (1 - s)), vector_origin, g)
			p, g = LerpVector(s, L.MAZO + Vector(0, 0, AltoMazo(v)), p) + Vector(0, 0, math.sin(k * math.pi) * 5), vuelta
		end
		Carta(L.Figura(x.id, L.CARTAS[x.id].c == 5 and x.color or nil), p, g, L.GRANDE)
	end

	local abierta = C.Abierta(mesa)
	for a = 1, L.LUGARES do
		local j = e.j[a]

		if (j and j.mano and v.gane and ahora > v.gane.t + .2) then
			for i, id in ipairs(j.mano) do
				local p, g = Tendida(a, i, #j.mano)
				Carta(L.Figura(id), p, g)
			end
		elseif (j and !(abierta and a == v.yo)) then
			for i, x in ipairs(Abanico(a, v.n[a] or 0)) do Carta(a == v.yo and v.mio.mano[i] and L.Figura(v.mio.mano[i]) or nil, x[1], x[2]) end
		end
	end

	for _, f in ipairs(v.vuelos) do
		local k = (ahora - f.t) / f.dura
		if (k > 0 and !(f.propio and abierta)) then
			local s = Suave(k)
			local p1, g1 = f.p1, f.g1
			if (f.pila) then p1, g1 = Tope(v, #v.pila + 1, f.pila) end
			Carta(f.figura, LerpVector(s, f.p0, p1) + Vector(0, 0, math.sin(math.min(k, 1) * math.pi) * (f.alto or 2)), LerpAngle(s, f.g0, g1), Lerp(s, f.e0, f.e1))
		end
	end
end

local function Plana(material, pos, lado, yaw, color, espejo)
	cam.Start3D2D(LocalToWorld(pos, angle_zero, base, giro), Angle(0, giro.y + yaw, 0), .02)
		surface.SetMaterial(material)
		surface.SetDrawColor(color)
		surface.DrawTexturedRectUV(-lado * 25, -lado * 25, lado * 50, lado * 50, espejo and 1 or 0, 0, espejo and 0 or 1, 1)
	cam.End3D2D()
end

local function Rueda(v)
	local color = C.COLORES[v.color or 0] or Color(70, 110, 118)
	v.tinte = v.tinte or Color(color.r, color.g, color.b)

	local dt = math.min(RealFrameTime(), .1)
	local k = 1 - math.exp(-9 * dt)
	v.tinte.r, v.tinte.g, v.tinte.b = Lerp(k, v.tinte.r, color.r), Lerp(k, v.tinte.g, color.g), Lerp(k, v.tinte.b, color.b)

	local salto = v.vuelta and math.Clamp(1 - (CurTime() - v.vuelta) / .8, 0, 1) or 0
	v.rueda = ((v.rueda or 0) - v.sentido * dt * (22 + 420 * salto)) % 360

	local late = v.cambio and math.Clamp(1 - (CurTime() - v.cambio) / .6, 0, 1) or 0
	Plana(C.Cartel("brillo"), Vector(0, 0, L.TABLA + .13), 46 + late * 8, 0, Color(v.tinte.r, v.tinte.g, v.tinte.b, 60 + late * 130))
	Plana(C.Cartel("anillo"), Vector(0, 0, L.TABLA + .16), 27.4 + late * 1.6, v.rueda, Color(v.tinte.r, v.tinte.g, v.tinte.b, 235), v.sentido < 0)
end

local function Foco(v)
	if (v.e.fase != "juego") then return end

	local meta = -45 * (v.e.turno + 1)
	v.foco = v.foco and LerpAngle(1 - math.exp(-9 * math.min(RealFrameTime(), .1)), Angle(0, v.foco, 0), Angle(0, meta, 0)).y or meta

	local r = math.rad(v.foco)
	Plana(C.Cartel("brillo"), Vector(math.cos(r) * 23.5, math.sin(r) * 23.5, L.TABLA + .19), 17, 0, Color(255, 240, 206, 120 + 30 * math.sin(CurTime() * 4)))
end

function C.Cabeza(v, mesa, a)
	local s = v.e.s[a]
	local ply = s and s.ent > 0 and Entity(s.ent)
	local ent = IsValid(ply) and !ply:IsDormant() and ply or v.bots[a]

	if (IsValid(ent)) then
		local h = ent:LookupBone("ValveBiped.Bip01_Head1")
		local pos = h and ent:GetBonePosition(h)
		if (pos and pos != ent:GetPos()) then return pos + vector_up * 10 end
	end

	return mesa:LocalToWorld(L.Lugar(a, L.SILLA - 1, 0, 62))
end

function C.Salta(va, dura)
	if (va < .14) then return Lerp(va / .14, .3, 1.18), va / .14 end
	if (va < .24) then return Lerp((va - .14) / .1, 1.18, 1), 1 end
	return 1 + (va - .24) * .02, math.Clamp((dura - va) / .3, 0, 1)
end

local function Texto(texto, fuente, x, y, color, ax, ay) draw.SimpleTextOutlined(texto, fuente, x, y, color, ax, ay, 2, Color(0, 0, 0, math.min(color.a, 220))) end

function C.DibujarEfectos(mesa)
	local v = C.vistas[mesa:EntIndex()]
	local ojos = EyePos()
	if (!v or ojos:DistToSqr(mesa:GetPos()) > 420 * 420) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()
	local e, ahora = v.e, CurTime()
	local yo = C.Abierta(mesa) and v.yo or nil

	if (e.fase != "sala") then
		Rueda(v)
		Foco(v)
	end

	local mira = Angle(0, EyeAngles().y - 90, math.Clamp(90 - EyeAngles().p * .75, 10, 90))

	if (v.golpe and ahora - v.golpe.t < 1.3) then
		local s, alfa = C.Salta(ahora - v.golpe.t, 1.3)
		local c = C.CLAROS[v.golpe.color]
		cam.Start3D2D(mesa:LocalToWorld(L.PILA + Vector(0, 0, 7)), mira, .09 * s)
			draw.SimpleTextOutlined(v.golpe.texto, "lastcard_mundo", 0, 0, Color(c.r, c.g, c.b, 255 * alfa), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 5, Color(20, 16, 28, 240 * alfa))
		cam.End3D2D()
	end

	mira = Angle(0, EyeAngles().y - 90, 90)

	for a = 1, L.LUGARES do
		local s, j = e.s[a], e.j[a]

		if (s and a != yo) then
			local pos = C.Cabeza(v, mesa, a)
			local g = v.globos[a]
			local u = v.ultima and v.ultima.a == a and ahora - v.ultima.t

			cam.Start3D2D(pos, mira, .055)
				if (g and ahora - g.t < 1.6) then
					local z, alfa = C.Salta(ahora - g.t, 1.6)
					surface.SetFont("lastcard_cartel")
					local w = surface.GetTextSize(g.texto) * z + 44
					surface.SetAlphaMultiplier(alfa)
						draw.RoundedBox(16, -w / 2 - 4, -132 - 4, w + 8, 72, TINTA)
						draw.RoundedBox(14, -w / 2, -132, w, 64, g.color)
						draw.SimpleText(g.texto, "lastcard_cartel", 0, -100, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
					surface.SetAlphaMultiplier(1)
				elseif (u and u < 2) then
					local z, alfa = C.Salta(u, 2)
					surface.SetMaterial(C.Cartel("ultima_" .. C.Idioma()))
					surface.SetDrawColor(255, 255, 255, 255 * alfa)
					surface.DrawTexturedRect(-300 * z, -140 - 75 * z, 600 * z, 150 * z)
				end

				Texto(s.nombre, "lastcard_cartel", 0, j and -24 or 0, e.fase == "juego" and e.turno == a and Color(255, 214, 110) or color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
				if (j and e.fase != "sala") then
					surface.SetMaterial(C.Cartel("naipe"))
					surface.SetDrawColor(255, 255, 255)
					surface.DrawTexturedRect(-44, -24, 46, 46)
					Texto(v.n[a] or 0, "lastcard_cartel", 6, 0, (v.n[a] or 0) == 1 and C.CLAROS[1] or color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
				end
			cam.End3D2D()
		end
	end

	if (L.Mesa(LocalPlayer()) or ojos:DistToSqr(mesa:GetPos()) > 280 * 280) then return end

	local hay = 0
	for a = 1, L.LUGARES do if (e.s[a]) then hay = hay + 1 end end

	cam.Start3D2D(mesa:LocalToWorld(Vector(0, 0, e.fase == "sala" and 62 or 88)), mira, .06)
		surface.SetMaterial(C.Cartel("lastcard"))
		surface.SetDrawColor(255, 255, 255)
		surface.DrawTexturedRect(-420, -200, 840, 210)
		Texto(C.T(e.fase == "sala" and "sentate" or "jugando", hay .. " / " .. L.LUGARES), "lastcard_cartel", 0, 6, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	cam.End3D2D()
end

