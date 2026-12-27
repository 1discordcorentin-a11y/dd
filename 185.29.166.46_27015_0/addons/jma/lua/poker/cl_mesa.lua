-- oink.industries
-- lua source: addons/jma/lua/poker/cl_mesa.lua
local C = POKER.C
local R = POKER.R

C.vistas = C.vistas or {}

local MODELOS, RUTA = {}, "models/poker_texas/"
local CARA, DORSO = {}, Material(RUTA .. "dorso")
local ACOSTADA = Angle(180, 0, 0)
local MAZO, DESCARTE = Vector(-13.6, -20.4, 30), Vector(13.8, -20.4, 30.13)
local POZO = Vector(0, -7.5, 30)

for i = 1, 52 do CARA[i] = Material(RUTA .. "c_" .. i) end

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

function C.Carta(carta, pos, ang, escala)
	local ent = C.Modelo("carta")
	if (!ent) then return end

	C.cara = C.cara or table.KeyFromValue(ent:GetMaterials(), RUTA .. "carta") - 1
	render.MaterialOverrideByIndex(C.cara, carta and CARA[carta] or DORSO)
	C.Dibuja("carta", pos, ang, escala)
	render.MaterialOverrideByIndex(C.cara)
end

function C.Suena(mesa, archivo, volumen, tono)
	if (IsValid(mesa)) then sound.Play("poker_texas/" .. archivo .. ".wav", mesa:GetPos() + vector_up * 32, 66, tono or 100, volumen or .8) end
end

function C.Nombre(s)
	if (!s) then return "" end
	local ply = s.ent > 0 and Entity(s.ent)
	return IsValid(ply) and ply:IsPlayer() and ply:Nick() or s.nombre or "..."
end

local cambios = {}

local function Cambio(x, desde, tope)
	local id = x .. "/" .. desde .. "/" .. tope
	if (cambios[id]) then return cambios[id] end

	local columnas = {}
	local cuenta = POKER.Cambio(x, desde, tope)

	for i = #POKER.VALORES, 1, -1 do
		local n = cuenta[i]
		while (n > 0) do
			columnas[#columnas + 1] = {i, math.min(n, 12)}
			n = n - 12
		end
	end

	if (table.Count(cambios) > 400) then cambios = {} end
	cambios[id] = columnas
	return columnas
end

local base, giro, luz

local function Pone(nombre, pos, ang, piel)
	local p, a = LocalToWorld(pos, ang, base, giro)
	C.Dibuja(nombre, p, a, 1, piel)
end

local function Sombra(pos, ancho, largo, yaw, alfa)
	render.SetColorMaterial()
	render.DrawQuadEasy(LocalToWorld(Vector(pos.x, pos.y, 30.1), angle_zero, base, giro), giro:Up(), ancho, largo, Color(0, 0, 0, alfa), giro.y + yaw)
end

local function Monton(x, pos, yaw, desde, tope, ancho)
	if (x <= 0) then return end

	local columnas = Cambio(x, desde, tope)
	local mira = Angle(0, yaw, 0)
	local f, r = mira:Forward(), mira:Right()

	for k, c in ipairs(columnas) do
		local fila = math.floor((k - 1) / ancho)
		local col = (k - 1) % ancho
		local p = pos + r * (col * 2.45 + (fila % 2) * 1.2) + f * fila * 2.2
		local z = 0

		for q = 1, math.floor(c[2] / 5) do
			Pone("pila", p + Vector(0, 0, z), Angle(0, k * 47 + q * 80, 0), c[1] - 1)
			z = z + 1
		end
		for q = 1, c[2] % 5 do
			Pone("ficha", p + Vector(util.SharedRandom("fx", -.04, .04, k * 9 + q), util.SharedRandom("fy", -.04, .04, k * 9 + q), z), Angle(0, k * 31 + q * 67, 0), c[1] - 1)
			z = z + .2
		end
	end
end

local function LugarApuesta(a) return POKER.Lugar(a, 14.2, 0) end
local function LugarFichas(a) return POKER.Lugar(a, 21.6, 6) end

local function LugarCarta(v, a, i, donde)
	if (donde == "mano") then
		local yaw = POKER.Frente(a) + (i == 1 and 5 or -4)
		local _, ang = LocalToWorld(vector_origin, ACOSTADA, vector_origin, Angle(0, yaw, 0))
		return POKER.Lugar(a, 21.8, (i - 1.5) * 2.4 - .6, 30.15 + i * .04), ang
	elseif (donde == "vista") then
		return POKER.Lugar(a, 21.4, (i - 1.5) * 3.85 - 1.2, 30.12 + i * .03), Angle(0, POKER.Frente(a) - (i - 1.5) * 5, 0)
	elseif (donde == "descarte") then
		local _, ang = LocalToWorld(vector_origin, ACOSTADA, vector_origin, Angle(0, 90 + util.SharedRandom("pk", -25, 25, a * 2 + i), 0))
		return DESCARTE + Vector(util.SharedRandom("px", -.8, .8, a * 2 + i), util.SharedRandom("py", -.8, .8, a * 5 + i), (a * 2 + i) * .036), ang
	end

	local _, ang = LocalToWorld(vector_origin, ACOSTADA, vector_origin, Angle(0, 75, 0))
	return MAZO + Vector(0, 0, 1.24), ang
end

local function Mueve(v, a, i, donde, t, dura)
	local c = v.cartas[a][i]
	c.antes, c.donde, c.t, c.dura = c.donde, donde, t, dura
end

local function Vuela(v, x, p0, p1, t, dura, Llega)
	v.vuelos[#v.vuelos + 1] = {x = x, p0 = p0, p1 = p1, t = t, dura = dura, Llega = Llega}
end

local function Globo(v, a, que, x, color) v.globos[a] = {que = que, x = x, t = CurTime(), color = color} end

local function Gesto(v, a, tipo) v.gesto[a] = {tipo = tipo, t = CurTime()} end

function C.Reparte(v, tipo, hacia) v.gesto[0] = {tipo = tipo, t = CurTime(), hacia = hacia} end

local HACE = {}

local function Apuesta(v, mesa, a, x)
	v.f[a] = math.max((v.f[a] or 0) - x, 0)
	Gesto(v, a, "tira")

	timer.Simple(.12, function()
		Vuela(v, x, LugarFichas(a), LugarApuesta(a), CurTime(), .32, function() v.b[a] = (v.b[a] or 0) + x end)
		C.Suena(mesa, x > v.e.grande * 8 and "fichas3" or x > v.e.grande * 2 and "fichas" .. math.random(2) or "ficha" .. math.random(3), .8, math.random(94, 106))
	end)
end

function HACE.ciega(v, mesa, x)
	Apuesta(v, mesa, x.a, x.x)
end

function HACE.reparte(v, mesa, x, t)
	v.mesa, v.cinco, v.nombres, v.pozo, v.viaja, v.cartel, v.aviso = {}, nil, {}, 0, 0, nil, nil

	for a in pairs(v.cartas) do
		for i = 1, 2 do if (v.cartas[a][i].donde != "descarte") then Mueve(v, a, i, "descarte", t, .4) end end
	end

	timer.Simple(.45, function()
		v.cartas = {}
		for _, a in ipairs(x.x) do v.cartas[a] = {{donde = "mazo", t = 0, dura = .1}, {donde = "mazo", t = 0, dura = .1}} end
		v.baraja = CurTime()
		C.Suena(mesa, "barajar", .6)
	end)

	for i = 1, 2 do
		for k, a in ipairs(x.x) do
			timer.Simple(1.75 + ((i - 1) * #x.x + k - 1) * .13, function()
				local c = v.cartas[a] and v.cartas[a][i]
				if (!c or c.donde != "mazo") then return end

				Mueve(v, a, i, "mano", CurTime(), .38)
				C.Reparte(v, "reparte", POKER.Lugar(a, 20))
				C.Suena(mesa, "reparte" .. math.random(3), .5, math.random(94, 108))
			end)
		end
	end
end

local function Descarta(v, mesa, a, t)
	if (v.cartas[a]) then
		for i = 1, 2 do Mueve(v, a, i, "descarte", t + i * .05, .45) end
	end
	C.Suena(mesa, "carta" .. math.random(4), .5, 110)
end

function HACE.novoy(v, mesa, x, t)
	Gesto(v, x.a, "tira")
	Descarta(v, mesa, x.a, t)
	Globo(v, x.a, "novoy", nil, "gris")
end

function HACE.guarda(v, mesa, x, t) Descarta(v, mesa, x.a, t) end

function HACE.paso(v, mesa, x)
	Gesto(v, x.a, "golpea")
	Globo(v, x.a, "paso", nil, "azul")
	timer.Simple(.12, function() C.Suena(mesa, "paso", .9, math.random(95, 105)) end)
end

function HACE.pago(v, mesa, x)
	Apuesta(v, mesa, x.a, x.x)
	Globo(v, x.a, "pago", x.x, "verde")
end

function HACE.apuesto(v, mesa, x)
	Apuesta(v, mesa, x.a, x.x)
	Globo(v, x.a, "apuesto", x.y, "rojo")
end

function HACE.subo(v, mesa, x)
	Apuesta(v, mesa, x.a, x.x)
	Globo(v, x.a, "subo", x.y, "rojo")
end

function HACE.allin(v, mesa, x, t)
	Apuesta(v, mesa, x.a, x.x)
	Globo(v, x.a, "allin", nil, "oro")
	v.cartel = {a = x.a, t = t}
	C.Suena(mesa, "allin", 1)
end

function HACE.devuelve(v, mesa, x, t)
	v.b[x.a] = math.max((v.b[x.a] or 0) - x.x, 0)
	Vuela(v, x.x, LugarApuesta(x.a), LugarFichas(x.a), t, .4, function() v.f[x.a] = (v.f[x.a] or 0) + x.x end)
	C.Suena(mesa, "ficha" .. math.random(3), .6)
end

function HACE.junta(v, mesa, x, t)
	for a = 1, R.LUGARES do
		local b = v.b[a] or 0

		if (b > 0) then
			v.b[a], v.viaja = 0, (v.viaja or 0) + b
			Vuela(v, b, LugarApuesta(a), POZO, t + math.random() * .12, .5, function() v.pozo, v.viaja = v.pozo + b, math.max(v.viaja - b, 0) end)
		end
	end

	C.Reparte(v, "junta", POZO)
	C.Suena(mesa, "junta", .7)
end

function HACE.mesa(v, mesa, x, t)
	for k, c in ipairs(x.x) do
		local i = #v.mesa + 1
		v.mesa[i] = {c = c, t = t + .25 + (k - 1) * .28, dura = .42}

		timer.Simple(.25 + (k - 1) * .28, function()
			C.Reparte(v, "reparte", Vector(-(i - 3) * 4.05, 3, 30))
			C.Suena(mesa, "carta" .. math.random(4), .8, math.random(95, 106))
		end)
	end
end

function HACE.muestra(v, mesa, x, t)
	if (!v.cartas[x.a]) then return end

	for i = 1, 2 do
		v.cartas[x.a][i].c = x.x[i]
		Mueve(v, x.a, i, "vista", t + (i - 1) * .1, .4)
	end

	Gesto(v, x.a, "muestra")
	v.nombres[x.a] = x.y
	C.Suena(mesa, "carta" .. math.random(4), .7)
end

function HACE.cinco(v, mesa, x, t)
	v.cinco = {t = t}
	for _, c in ipairs(x.x) do v.cinco[c] = true end
end

function HACE.gana(v, mesa, x, t)
	v.pozo = math.max(v.pozo - x.x, 0)
	Vuela(v, x.x, POZO, LugarFichas(x.a), t + .15, .7, function()
		v.f[x.a] = (v.f[x.a] or 0) + x.x
		v.pozo = v.pozo < v.e.chica and 0 or v.pozo
	end)

	C.Reparte(v, "junta", POKER.Lugar(x.a, 16))
	C.Suena(mesa, "cobra", .9)
	Globo(v, x.a, "+", x.x, "oro")
	v.aviso = {a = x.a, x = x.x, mano = x.y, t = t}

	local suya, a = POKER.Mesa(LocalPlayer())
	if (suya == mesa and a == x.a) then
		v.gane = t
		C.Suena(mesa, "gana", .8)
	end
end

local function Asienta(v)
	for a = 1, R.LUGARES do
		local s = v.e.s[a]
		v.f[a], v.b[a] = s and s.f or 0, s and s.b or 0
	end
	v.pozo = v.e.pozo
end

local function Arma(v)
	v.cartas, v.mesa, v.nombres, v.vuelos, v.globos, v.gesto, v.f, v.b = {}, {}, {}, {}, {}, {}, {}, {}
	v.pozo, v.cinco, v.cartel, v.aviso, v.gane, v.cola, v.sigue = 0, nil, nil, nil, nil, {}, 0

	Asienta(v)
	if (v.e.fase == "espera") then return end

	for i, c in ipairs(v.e.mesa) do v.mesa[i] = {c = c, t = 0, dura = .1} end
	for a = 1, R.LUGARES do
		local s = v.e.s[a]
		if (s and s.tiene) then
			v.cartas[a] = {}
			for i = 1, 2 do v.cartas[a][i] = {donde = s.m and "vista" or "mano", c = s.m and s.m[i], t = 0, dura = .1} end
		end
	end
end

net.Receive("poker_estado", function()
	local id = net.ReadUInt(16)
	local t = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))))
	local mio = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))))
	local v = C.vistas[id]
	local nueva = !v

	v = v or {}
	C.vistas[id] = v
	v.e, v.mio = t.e, mio
	if (nueva) then Arma(v) end

	v.quien = v.quien or {}
	for a = 1, R.LUGARES do
		local s = v.e.s[a]
		local quien = s and s.f and s.ent .. (s.nombre or "") or nil
		if (quien and quien != v.quien[a] and !nueva) then v.f[a] = s.f + s.b end
		v.quien[a] = quien
	end

	v.sigue = math.max(v.sigue, CurTime())
	for _, x in ipairs(t.avisos) do
		v.cola[#v.cola + 1] = {t = v.sigue, x = x}
		v.sigue = v.sigue + POKER.Dura(x)
	end

	v.avisado = nil
end)

hook.Add("Think", "poker_texas", function()
	local ahora = CurTime()

	for id, v in pairs(C.vistas) do
		local mesa = Entity(id)

		while (v.cola[1] and v.cola[1].t <= ahora) do
			local x = table.remove(v.cola, 1).x
			HACE[x.t](v, mesa, x, ahora)
		end

		for i = #v.vuelos, 1, -1 do
			local f = v.vuelos[i]
			if (ahora >= f.t + f.dura) then
				table.remove(v.vuelos, i)
				f.Llega()
			end
		end

		if (!v.cola[1] and !v.vuelos[1] and ahora >= v.sigue) then
			Asienta(v)
			if (v.e.fase == "espera") then v.cartas, v.mesa, v.cinco, v.nombres, v.aviso = {}, {}, nil, {}, nil end
		end

		local suya, a = POKER.Mesa(LocalPlayer())
		if (suya == mesa and !v.avisado and ahora >= v.sigue and v.mio.opciones) then
			v.avisado = true
			surface.PlaySound("poker_texas/turno.wav")
		end
	end
end)

local BOTS = {"Group01/male_07", "Group01/female_02", "Group02/male_04", "mossman", "Group02/male_08", "Group01/female_04", "Group03/male_02", "Group01/female_06"}

function C.Olvida(id)
	local v = C.vistas[id]
	if (!v) then return end

	for _, ent in pairs(v.cuerpos or {}) do SafeRemoveEntity(ent) end
	C.vistas[id] = nil
end

local function Modelo(pide)
	pide = player_manager.AllValidModels()[pide] or pide
	return pide:EndsWith(".mdl") and file.Exists(pide, "GAME") and pide or "models/player/hostage/hostage_04.mdl"
end

local function Muneco(v, mesa, a, modelo, sec, pos, yaw)
	local ent = v.cuerpos[a]

	if (!IsValid(ent)) then
		ent = ClientsideModel(modelo, RENDERGROUP_OPAQUE)
		if (!IsValid(ent)) then return end

		ent.poker = {mesa, a}
		sec = ent:LookupSequence(sec)
		ent:ResetSequence(sec >= 0 and sec or math.max(ent:SelectWeightedSequence(ACT_IDLE), 0))
		ent:SetCycle(a / 9)
		v.cuerpos[a] = ent

		if (a == 0) then
			for i, m in ipairs(ent:GetMaterials()) do
				if (m:find("hostage_sheet")) then ent:SetSubMaterial(i - 1, RUTA .. "crupier") end
			end
		end
	end

	ent:SetPos(mesa:LocalToWorld(pos))
	ent:SetAngles(mesa:LocalToWorldAngles(Angle(0, yaw, 0)))
	ent:FrameAdvance()
	C.Posar(ent, v)
end

function C.Cuida(mesa)
	local v = C.vistas[mesa:EntIndex()]
	if (!v) then return end

	v.cuerpos = v.cuerpos or {}

	if (EyePos():DistToSqr(mesa:GetPos()) > POKER.LEJOS * POKER.LEJOS or mesa:IsDormant()) then
		for a, ent in pairs(v.cuerpos) do SafeRemoveEntity(ent) v.cuerpos[a] = nil end
		return
	end

	local pide = POKER.CRUPIER:GetString()
	if (v.pide != pide) then
		SafeRemoveEntity(v.cuerpos[0])
		v.pide, v.modelo, v.cuerpos[0] = pide, Modelo(pide), nil
	end

	Muneco(v, mesa, 0, v.modelo, "idle_all_01", POKER.Lugar(0, 42.5, 0, 0), 90)

	for a = 1, R.LUGARES do
		local s = v.e.s[a]
		if (s and s.bot) then
			Muneco(v, mesa, a, "models/player/" .. BOTS[a] .. ".mdl", "sit", POKER.Lugar(a, POKER.SILLA, 0, 17.2), POKER.Frente(a))
		elseif (v.cuerpos[a]) then
			SafeRemoveEntity(v.cuerpos[a])
			v.cuerpos[a] = nil
		end
	end

	if (EyePos():DistToSqr(mesa:GetPos()) < 700 * 700) then
		local l = DynamicLight(mesa:EntIndex())
		if (l) then
			l.pos = mesa:LocalToWorld(Vector(0, 0, 92))
			l.r, l.g, l.b = 255, 226, 186
			l.brightness, l.size, l.decay, l.dietime = 1.1, 230, 1000, CurTime() + .3
		end
	end
end

function C.Cuerpo(v, a)
	local s = v.e.s[a]
	local ply = s and s.ent > 0 and Entity(s.ent)
	return IsValid(ply) and !ply:IsDormant() and ply or v.cuerpos and v.cuerpos[a]
end

local function DibujaCarta(v, a, i, c)
	local pos, ang = LugarCarta(v, a, i, c.donde)
	local k = (CurTime() - c.t) / c.dura

	if (k < 1 and c.antes) then
		k = math.Clamp(k, 0, 1)
		local s = 1 - (1 - k) ^ 2.2
		local p0, a0 = LugarCarta(v, a, i, c.antes)

		if (c.donde == "vista") then
			local _, vuelta = LocalToWorld(vector_origin, Angle(0, 0, 180 * (1 - s)), vector_origin, ang)
			pos, ang = LerpVector(s, p0, pos) + Vector(0, 0, math.sin(k * math.pi) * 2.4), vuelta
		else
			local yaw = Lerp(s, a0.y + (c.donde == "mano" and 360 or 0), ang.y)
			pos, ang = LerpVector(s, p0, pos) + Vector(0, 0, math.sin(k * math.pi) * .6), Angle(ang.p, yaw, ang.r)
		end
	elseif (c.donde == "mazo") then
		return
	end

	Sombra(pos, 3.9, 5.5, ang.y, 60)
	if (c.donde == "vista" and v.cinco and v.cinco[c.c]) then C.Brillo(v, pos, ang.y) end

	local p, g = LocalToWorld(pos, ang, base, giro)
	C.Carta(c.donde != "mano" and c.c or nil, p, g)
end

function C.Brillo(v, pos, yaw)
	local k = math.min((CurTime() - v.cinco.t) / .3, 1)
	render.SetColorMaterial()
	render.DrawQuadEasy(LocalToWorld(pos - Vector(0, 0, .015), angle_zero, base, giro), giro:Up(), 4.1, 5.7, Color(255, 200, 80, (190 + 60 * math.sin(CurTime() * 5)) * k), giro.y + yaw)
end

function C.DibujarMesa(mesa)
	mesa:DrawModel()

	local v = C.vistas[mesa:EntIndex()]
	if (!v or EyePos():DistToSqr(mesa:GetPos()) > POKER.LEJOS * POKER.LEJOS) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()

	for a = 1, R.LUGARES do Pone("silla", POKER.Lugar(a, POKER.SILLA + 1.5, 0, 0), Angle(0, POKER.Frente(a), 0)) end

	if (v.e.boton > 0) then
		v.boton = v.boton or POKER.Lugar(v.e.boton, 16.2, -5.5)
		v.boton = LerpVector(math.min(RealFrameTime() * 3, 1), v.boton, POKER.Lugar(v.e.boton, 16.2, -5.5))
		Pone("boton", v.boton, Angle(0, POKER.Frente(v.e.boton) - 90, 0))
	end

	local b = v.baraja and CurTime() - v.baraja or 9

	if (b < 1.25) then
		local abre = math.sin(math.min(b / 1.05, 1) * math.pi)
		for s = -1, 1, 2 do
			local tiembla = abre > .1 and math.sin(CurTime() * 70 + s) * .05 or 0
			Pone("mazo", MAZO + Vector(s * abre * 2.2, 0, abre * .7 + tiembla + (s > 0 and .5 or 0) * (1 - abre)), Angle(0, 75, s * abre * -14))
		end
	else
		Pone("mazo", MAZO, Angle(0, 75, 0))
	end

	for a, dos in pairs(v.cartas) do
		for i, c in ipairs(dos) do DibujaCarta(v, a, i, c) end
	end

	for i, c in ipairs(v.mesa) do
		local k = (CurTime() - c.t) / c.dura

		if (k > 0) then
			k = math.min(k, 1)
			local s = 1 - (1 - k) ^ 2.2
			local fin = Vector(-(i - 3) * 4.05, 3, 30.12)
			local pos = LerpVector(s, MAZO + Vector(0, 0, 1.2), fin) + Vector(0, 0, math.sin(k * math.pi) * 1.8)
			local gana = v.cinco and v.cinco[c.c]

			Sombra(pos, 3.9, 5.5, 0, 60)
			if (gana) then C.Brillo(v, pos, -90) end

			local p, g = LocalToWorld(pos, Angle(0, -90 + (1 - s) * 60, math.Clamp(1 - (k - .35) / .55, 0, 1) * 180), base, giro)
			C.Carta(c.c, p, g)
		end
	end

	for a = 1, R.LUGARES do
		local yaw = POKER.Frente(a)
		Monton(v.f[a] or 0, LugarFichas(a), yaw, math.max(v.e.chica / 5, 1), 26, 3)
		Monton(v.b[a] or 0, LugarApuesta(a), yaw, 1, 1, 3)
	end

	Monton(v.pozo, POZO + Vector(-3.6, 0, 0), 90, math.max(v.e.chica / 5, 1), 14, 4)

	for _, f in ipairs(v.vuelos) do
		local k = math.Clamp((CurTime() - f.t) / f.dura, 0, 1)
		k = k * k * (3 - 2 * k)
		Monton(f.x, LerpVector(k, f.p0, f.p1) + Vector(0, 0, math.sin(k * math.pi) * .5), 90, 1, 1, 3)
	end
end

function C.Cartel(nombre)
	C.carteles = C.carteles or {}
	C.carteles[nombre] = C.carteles[nombre] or Material("poker_texas/" .. nombre)
	return C.carteles[nombre]
end

function C.Salta(va, dura)
	if (va < .14) then return Lerp(va / .14, .3, 1.18), va / .14 end
	if (va < .24) then return Lerp((va - .14) / .1, 1.18, 1), 1 end
	return 1 + (va - .24) * .02, math.Clamp((dura - va) / .3, 0, 1)
end

function C.Cabeza(mesa, v, a)
	local ent = C.Cuerpo(v, a)

	if (IsValid(ent)) then
		local h = ent:LookupBone("ValveBiped.Bip01_Head1")
		local pos = h and ent:GetBonePosition(h)
		if (pos and pos != ent:GetPos()) then return pos + vector_up * 11 end
	end

	return mesa:LocalToWorld(POKER.Lugar(a, POKER.SILLA - 1, 0, 58))
end

local COLOR = {gris = Color(70, 66, 66), azul = Color(32, 70, 122), verde = Color(30, 100, 58), rojo = Color(156, 34, 34), oro = Color(176, 122, 30)}

function C.TextoGlobo(g)
	if (g.que == "+") then return "+" .. C.N(g.x) end
	return g.x and C.T(g.que, C.N(g.x)) or C.T(g.que)
end

function C.Globo(g, x, y, s, alfa)
	local texto = C.TextoGlobo(g)
	surface.SetFont("poker_globo")
	local w = surface.GetTextSize(texto) + 46
	local m = Matrix()
	m:Translate(Vector(x, y))
	m:Scale(Vector(s, s, 1))
	m:Translate(Vector(-x, -y))

	cam.PushModelMatrix(m, true)
	surface.SetAlphaMultiplier(alfa)
		draw.RoundedBox(16, x - w / 2 - 3, y - 75, w + 6, 66, Color(12, 9, 9, 235))
		draw.RoundedBox(14, x - w / 2, y - 72, w, 60, COLOR[g.color])
		draw.SimpleText(texto, "poker_globo", x, y - 42, Color(250, 244, 230), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
	cam.PopModelMatrix()
end

function C.DibujarEfectos(mesa)
	local v = C.vistas[mesa:EntIndex()]
	local ojos = EyePos()
	if (!v or ojos:DistToSqr(mesa:GetPos()) > 420 * 420) then return end

	local mira = Angle(0, EyeAngles().y - 90, math.Clamp(90 - EyeAngles().p * .75, 25, 90))

	local function Cuanto(x, pos)
		if (x <= 0) then return end
		cam.Start3D2D(mesa:LocalToWorld(pos), mira, .028)
			draw.SimpleTextOutlined(C.N(x), "poker_mundo", 0, 0, Color(255, 236, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM, 3, Color(0, 0, 0, 220))
		cam.End3D2D()
	end

	for a = 1, R.LUGARES do Cuanto(v.b[a] or 0, LugarApuesta(a) + Vector(0, 0, 2.6)) end
	Cuanto(v.pozo, POZO + Vector(0, 0, 3.6))

	if (C.Abierta(mesa)) then return end

	mira = Angle(0, EyeAngles().y - 90, 90)

	for a, g in pairs(v.globos) do
		local va = CurTime() - g.t
		if (va < 2) then
			cam.Start3D2D(C.Cabeza(mesa, v, a), mira, .055)
				C.Globo(g, 0, 0, C.Salta(va, 2))
			cam.End3D2D()
		end
	end

	local c = v.cartel
	if (c and CurTime() - c.t < 2.2) then
		local s, alfa = C.Salta(CurTime() - c.t, 2.2)
		cam.Start3D2D(C.Cabeza(mesa, v, c.a) + vector_up * 6, mira, .03 * s)
			surface.SetMaterial(C.Cartel("allin"))
			surface.SetDrawColor(255, 255, 255, 255 * alfa)
			surface.DrawTexturedRect(-512, -256, 1024, 256)
		cam.End3D2D()
	end

	local hay, yo = 0, POKER.Mesa(LocalPlayer())
	for a = 1, R.LUGARES do if (v.e.s[a]) then hay = hay + 1 end end

	if (!yo and ojos:DistToSqr(mesa:GetPos()) < 260 * 260) then
		cam.Start3D2D(mesa:LocalToWorld(Vector(0, 0, 66)), mira, .055)
			surface.SetMaterial(C.Cartel("poker"))
			surface.SetDrawColor(255, 255, 255)
			surface.DrawTexturedRect(-420, -190, 840, 210)
			draw.SimpleTextOutlined(C.T("sentate", hay .. " / 8"), "poker_cartel", 0, 6, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2, color_black)
			draw.SimpleTextOutlined(C.T("ciegas", C.N(v.e.chica), C.N(v.e.grande)) .. "   ·   " .. C.T(v.e.cfg.plata and "por_plata" or "sin_plata"), "poker_cartel", 0, 48, Color(255, 214, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP, 2, color_black)
		cam.End3D2D()
	end
end

