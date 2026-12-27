-- oink.industries
-- lua source: addons/jma/lua/ruleta/cl_mesa.lua
local C = RULETA.C
local R = RULETA.R

C.vistas = C.vistas or {}
C.COLOR = {rojo = Color(176, 26, 32), negro = Color(26, 24, 27), verde = Color(18, 122, 68)}

local MODELOS, RUTA = {}, "models/ruleta_casino/"
local BARRE, PAGA, LLEVA = .9, 1.9, 3.4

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

function C.Suena(mesa, archivo, volumen, tono, donde)
	if (IsValid(mesa)) then sound.Play("ruleta_casino/" .. archivo .. ".wav", mesa:LocalToWorld(donde or Vector(0, 0, 32)), 66, tono or 100, volumen or .8) end
end

local montones = {}

local function Columna(x)
	if (montones[x]) then return montones[x] end

	local lista, cuenta = {}, RULETA.Cambio(x)

	for i = #RULETA.VALORES, 1, -1 do
		for _ = 1, cuenta[i] do if (#lista < 16) then lista[#lista + 1] = i end end
	end

	if (table.Count(montones) > 400) then montones = {} end
	montones[x] = lista
	return lista
end

local function Monton(x, pos, tope)
	if (x <= 0) then return end

	local lista = Columna(x)
	local desde = math.max(#lista - (tope or 16), 0)

	render.SetColorMaterial()
	render.DrawQuadEasy(LocalToWorld(Vector(pos.x, pos.y, 30.1), angle_zero, base, giro), giro:Up(), 2.9, 2.9, Color(0, 0, 0, 70), giro.y)

	for q = desde + 1, #lista do
		Pone("ficha", pos + Vector(util.SharedRandom("fx", -.05, .05, q), util.SharedRandom("fy", -.05, .05, q), (q - desde - 1) * .2), Angle(0, q * 67, 0), lista[q] - 1)
	end
end

local function LugarFichas(a) return RULETA.Lugar(a, 27, 4, 31) end

local function Puestos(v)
	local lugares, total = {}, 0

	for a = 1, R.LUGARES do
		local s = v.e.s[a]
		for _, b in ipairs(s and s.b or {}) do
			lugares[b[1]] = lugares[b[1]] or {}
			table.insert(lugares[b[1]], {a = a, x = b[2]})
			total = total + 1
		end
	end

	return lugares, total
end

local function Donde(id, i, n)
	local p = R.APUESTAS[id]
	local x, y = p.x, p.y
	if (n > 1) then
		local g = (i - 1) / n * math.pi * 2
		x, y = x + math.cos(g) * 1.3, y + math.sin(g) * 1.3
	end
	return Vector(x, y, 30.1)
end

local function Suave(k)
	k = math.Clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

function C.Pago(v) return v.e.fase == "pago" and CurTime() - (v.e.fin - RULETA.PAGO) or nil end

local function Fichas(v)
	local lugares, total = Puestos(v)
	local tope = total > 40 and 3 or nil
	local va = C.Pago(v)
	local n = va and v.e.giro.n

	for id, lista in pairs(lugares) do
		for i, b in ipairs(lista) do
			local pos, x = Donde(id, i, #lista), b.x

			if (!va) then
				for _, f in ipairs(v.vuelos) do if (f.a == b.a and f.id == id and f.va) then x = x - f.x end end
				Monton(x, pos, tope)
			elseif (R.APUESTAS[id].hay[n]) then
				local k = Suave((va - LLEVA) / .7)

				if (k < 1) then
					local suyo = LugarFichas(b.a)
					Monton(x, LerpVector(k, pos, suyo), tope)

					local llega = Suave((va - PAGA) / .6)
					if (llega > 0) then Monton(x * R.APUESTAS[id].paga, LerpVector(k, LerpVector(llega, RULETA.CAJA, pos + Vector(-2.4, 0, 0)), suyo + Vector(-2.4, 0, 0)), tope) end
				end
			else
				local k = Suave((va - BARRE - (i % 3) * .06) / .65)
				if (k < 1) then Monton(x, LerpVector(k, pos, RULETA.CAJA), tope) end
			end
		end
	end

	for _, f in ipairs(v.vuelos) do
		local k = Suave((CurTime() - f.t) / .3)
		Monton(f.x, LerpVector(k, f.p0, f.p1) + Vector(0, 0, math.sin(k * math.pi) * 2.5))
	end
end

local function Compara(v, mesa, antes)
	if (v.e.fase != "apuestas") then return end

	for a = 1, R.LUGARES do
		local viejo, nuevo = {}, {}
		for _, b in ipairs(antes.s[a] and antes.s[a].b or {}) do viejo[b[1]] = b[2] end
		for _, b in ipairs(v.e.s[a] and v.e.s[a].b or {}) do nuevo[b[1]] = b[2] end

		local mas, menos
		for id, x in pairs(nuevo) do
			local d = x - (viejo[id] or 0)
			if (d > 0) then
				v.vuelos[#v.vuelos + 1] = {a = a, id = id, x = d, va = true, p0 = LugarFichas(a), p1 = Donde(id, 1, 1), t = CurTime()}
				mas = (mas or 0) + 1
			end
		end

		if (antes.fase == "apuestas") then
			for id, x in pairs(viejo) do
				local d = x - (nuevo[id] or 0)
				if (d > 0) then
					v.vuelos[#v.vuelos + 1] = {a = a, id = id, x = d, p0 = Donde(id, 1, 1), p1 = LugarFichas(a), t = CurTime()}
					menos = true
				end
			end
		end

		if (mas) then
			v.gesto[a] = {tipo = "tira", t = CurTime()}
			C.Suena(mesa, mas > 2 and "fichas" .. math.random(3) or "ficha" .. math.random(3), .7, math.random(94, 106))
		elseif (menos) then
			C.Suena(mesa, "fichas1", .5)
		end
	end
end

net.Receive("ruleta_estado", function()
	local id = net.ReadUInt(16)
	local e = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))))
	local mio = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))))
	local v = C.vistas[id]
	local antes = v and v.e

	v = v or {vuelos = {}, gesto = {}, hecho = {}}
	C.vistas[id] = v
	v.e, v.mio = e, mio

	if (!antes) then
		v.reposa = e.ultimos[1] or 0
	else
		if (e.giro and (!antes.giro or antes.giro.s != e.giro.s or antes.giro.t != e.giro.t)) then
			v.reposa, v.hecho = antes.giro and antes.giro.n or antes.ultimos[1] or 0, {}
		end
		Compara(v, Entity(id), antes)
	end
end)

local function Cuando(v, que, t, Hace)
	if (v.hecho[que] or CurTime() < t) then return end
	v.hecho[que] = true
	if (CurTime() < t + .5) then Hace() end
end

local function Ruidos(v, mesa)
	local queda = C.Queda(v)
	local seg = queda and math.ceil(queda) or 0

	if (seg != v.seg) then
		if (seg > 0 and seg <= 5 and v.seg) then C.Suena(mesa, "reloj", seg <= 3 and .55 or .35, seg <= 3 and 112 or 100) end
		v.seg = seg
	end

	local g = v.e.giro
	if (!g) then return end

	local aca = RULETA.RUEDA + Vector(0, 0, 32)
	Cuando(v, "rueda", g.t, function() C.Suena(mesa, "rodando", .5, 100, aca) end)
	Cuando(v, "rombo", g.t + R.CAE + .62 * (R.TOCA - R.CAE), function() C.Suena(mesa, "rombo", .8, math.random(94, 106), aca) end)

	if (v.saltos and v.semilla == g.s) then
		local t = g.t + R.TOCA
		for i = 0, #v.saltos do
			if (i > 0) then t = t + v.saltos[i][1] end
			Cuando(v, "salto" .. i, t, function() C.Suena(mesa, "casilla" .. math.random(4), .9 - i * .13, math.random(92, 108), aca) end)
		end
	end

	Cuando(v, "campana", g.t + R.DURA - .4, function() C.Suena(mesa, "campana", .7, 100, aca) end)

	if (v.e.fase != "pago") then return end

	local t = v.e.fin - RULETA.PAGO
	local pierde, gana

	for a = 1, R.LUGARES do
		for _, b in ipairs(v.e.s[a] and v.e.s[a].b or {}) do
			if (R.APUESTAS[b[1]].hay[g.n]) then gana = true else pierde = true end
		end
	end

	Cuando(v, "marca", t + .45, function() C.Suena(mesa, "ficha2", .8, 80) end)

	if (pierde) then
		Cuando(v, "barre", t + BARRE, function()
			v.gesto[0] = {tipo = "junta", t = CurTime()}
			C.Suena(mesa, "empuja", .8)
			C.Suena(mesa, "junta", .6)
		end)
	end

	if (gana) then
		Cuando(v, "paga", t + PAGA, function()
			v.gesto[0] = {tipo = "junta", t = CurTime()}
			C.Suena(mesa, "cobra", .8)
		end)
	end

	local suya, a = RULETA.Mesa(LocalPlayer())
	local s = suya == mesa and v.e.s[a]

	if (s and (s.gano or 0) > 0) then
		Cuando(v, "gane", t + PAGA + .2, function()
			v.gane = {t = CurTime(), x = s.gano}
			C.Suena(mesa, "gana", .8)
		end)
	end
end

hook.Add("Think", "ruleta_casino", function()
	for id, v in pairs(C.vistas) do
		C.Rueda(v, FrameTime())
		Ruidos(v, Entity(id))

		for i = #v.vuelos, 1, -1 do
			if (CurTime() >= v.vuelos[i].t + .3) then table.remove(v.vuelos, i) end
		end
	end
end)

function C.Olvida(id)
	local v = C.vistas[id]
	if (!v) then return end

	SafeRemoveEntity(v.crupier)
	C.vistas[id] = nil
end

local function Modelo(pide)
	pide = player_manager.AllValidModels()[pide] or pide
	return pide:EndsWith(".mdl") and file.Exists(pide, "GAME") and pide or "models/player/hostage/hostage_04.mdl"
end

function C.Cuida(mesa)
	local v = C.vistas[mesa:EntIndex()]
	if (!v) then return end

	if (EyePos():DistToSqr(mesa:GetPos()) > RULETA.LEJOS * RULETA.LEJOS or mesa:IsDormant()) then
		SafeRemoveEntity(v.crupier)
		v.crupier = nil
		return
	end

	local pide = RULETA.CRUPIER:GetString()
	if (v.pide != pide) then
		SafeRemoveEntity(v.crupier)
		v.pide, v.crupier = pide, nil
	end

	if (!IsValid(v.crupier)) then
		local ent = ClientsideModel(Modelo(pide), RENDERGROUP_OPAQUE)
		if (!IsValid(ent)) then return end

		ent.ruleta = {mesa, 0}
		local sec = ent:LookupSequence("idle_all_01")
		ent:ResetSequence(sec >= 0 and sec or math.max(ent:SelectWeightedSequence(ACT_IDLE), 0))
		for i, m in ipairs(ent:GetMaterials()) do
			if (m:find("hostage_sheet")) then ent:SetSubMaterial(i - 1, RUTA .. "crupier") end
		end
		v.crupier = ent
	end

	local u = C.Tiempo(v)
	v.paso = Lerp(1 - math.exp(-5 * FrameTime()), v.paso or 0, u > -1.4 and u < .5 and 1 or 0)
	v.cx = 4 + 14 * v.paso

	v.crupier:SetPos(mesa:LocalToWorld(Vector(v.cx, -38.7, 0)))
	v.crupier:SetAngles(mesa:LocalToWorldAngles(Angle(0, 90 - 28 * v.paso, 0)))
	v.crupier:FrameAdvance()
	C.Posar(v.crupier, v)

	if (EyePos():DistToSqr(mesa:GetPos()) < 700 * 700) then
		for i, x in ipairs({40, -22}) do
			local l = DynamicLight(mesa:EntIndex() + (i - 1) * 4096)
			if (l) then
				l.pos = mesa:LocalToWorld(Vector(x, 4, 88))
				l.r, l.g, l.b = 255, 226, 186
				l.brightness, l.size, l.decay, l.dietime = i == 1 and 2.2 or 3.4, 260, 1000, CurTime() + .3
			end
		end
	end
end

local function Cuadro(x0, y0, x1, y1, x2, y2, x3, y3, color)
	local function P(x, y) return (LocalToWorld(Vector(x, y, 30.11), angle_zero, base, giro)) end
	render.DrawQuad(P(x0, y0), P(x1, y1), P(x2, y2), P(x3, y3), color)
end

local function Pinta(n, color)
	if (n == 0) then
		Cuadro(14.8, -6.4, 12, -6.4, 12, 9.8, 14.8, 9.8, color)
		Cuadro(17, 1.7, 14.8, -6.4, 14.8, 9.8, 17, 1.7, color)
		return
	end

	local x, y = R.Donde(n)
	Cuadro(x + 2.5, y - 2.7, x - 2.5, y - 2.7, x - 2.5, y + 2.7, x + 2.5, y + 2.7, color)
end

function C.DibujarMesa(mesa)
	mesa:DrawModel()

	local v = C.vistas[mesa:EntIndex()]
	if (!v or !v.ang or EyePos():DistToSqr(mesa:GetPos()) > RULETA.LEJOS * RULETA.LEJOS) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()

	for a = 1, R.LUGARES do Pone("silla", RULETA.Lugar(a, RULETA.SILLA + 1.5, 0, 0), Angle(0, RULETA.Frente(a), 0)) end

	Pone("rueda", RULETA.RUEDA, Angle(0, v.ang, 0))
	Pone("bola", C.Bola(v), angle_zero)

	render.SetColorMaterial()

	local id = C.Abierta(mesa) and C.panel.sobre
	if (id) then
		local p = R.APUESTAS[id]
		for _, n in ipairs(p.n) do Pinta(n, Color(255, 226, 150, 26)) end
		if (p.w > 2.6 or p.x < -45) then Cuadro(p.x + p.w, p.y - p.h, p.x - p.w, p.y - p.h, p.x - p.w, p.y + p.h, p.x + p.w, p.y + p.h, Color(255, 226, 150, 26)) end
	end

	local va = C.Pago(v)
	if (va) then Pinta(v.e.giro.n, Color(255, 206, 84, 60 + 40 * math.sin(CurTime() * 6))) end

	Fichas(v)

	if (va and va > .1) then
		local x, y = R.Donde(v.e.giro.n)
		local k = Suave((va - .1) / .4)
		Pone("marcador", LerpVector(k, RULETA.CAJA, Vector(x, y - 1.3, 30.1)) + Vector(0, 0, math.sin(k * math.pi) * 4), angle_zero)
	end
end

function C.Cartel(nombre)
	C.carteles = C.carteles or {}
	C.carteles[nombre] = C.carteles[nombre] or Material("ruleta_casino/" .. nombre)
	return C.carteles[nombre]
end

function C.Titulo()
	local id = C.Idioma()
	return C.Cartel("ruleta_" .. ((id == "es" or id == "pt" or id == "ru") and id or "en"))
end

function C.Salta(va, dura)
	if (va < .14) then return Lerp(va / .14, .3, 1.18), va / .14 end
	if (va < .24) then return Lerp((va - .14) / .1, 1.18, 1), 1 end
	return 1 + (va - .24) * .02, math.Clamp((dura - va) / .3, 0, 1)
end

function C.Nombre(s)
	local ply = s and s.ent > 0 and Entity(s.ent)
	return IsValid(ply) and ply:IsPlayer() and ply:Nick() or "..."
end

local function Cabeza(mesa, s, a)
	local ent = s.ent > 0 and Entity(s.ent)

	if (IsValid(ent) and !ent:IsDormant()) then
		local h = ent:LookupBone("ValveBiped.Bip01_Head1")
		local pos = h and ent:GetBonePosition(h)
		if (pos and pos != ent:GetPos()) then return pos + vector_up * 11 end
	end

	return mesa:LocalToWorld(RULETA.Lugar(a, RULETA.SILLA - 1, 0, 58))
end

function C.Salio(v)
	return v.e.giro and v.e.fase != "apuestas" and C.Tiempo(v) > R.DURA - .4 and v.e.giro.n or nil
end

local function Texto(texto, fuente, x, y, color, ax, ay)
	for i = -1, 1, 2 do
		draw.SimpleText(texto, fuente, x + i * 2, y - 2, color_black, ax, ay)
		draw.SimpleText(texto, fuente, x + i * 2, y + 2, color_black, ax, ay)
	end
	draw.SimpleText(texto, fuente, x, y, color, ax, ay)
end

function C.Queda(v)
	return v.e.fase == "apuestas" and v.e.cierra > 0 and math.max(v.e.cierra - CurTime(), 0) or nil
end

local function Pizarra(v)
	local ultimos = {}
	for i, n in ipairs(v.e.ultimos) do ultimos[i] = n end
	if (v.e.fase == "giro" and C.Salio(v)) then table.insert(ultimos, 1, v.e.giro.n) end

	surface.SetDrawColor(12, 11, 13)
	surface.DrawRect(-250, -390, 500, 780)
	draw.SimpleText(C.T("ultimos"), "ruleta_cartel", 0, -358, Color(214, 170, 92), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetDrawColor(214, 170, 92, 160)
	surface.DrawRect(-210, -328, 420, 3)

	if (!ultimos[1]) then return end

	draw.RoundedBox(26, -100, -308, 200, 170, C.COLOR[R.Color(ultimos[1])])
	draw.SimpleText(ultimos[1], "ruleta_pizarra", 0, -223, Color(250, 244, 230), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	for i = 2, math.min(#ultimos, 10) do
		local color = R.Color(ultimos[i])
		local x = color == "rojo" and -120 or color == "negro" and 120 or 0
		draw.SimpleText(ultimos[i], "ruleta_mundo", x, -96 + (i - 2) * 56, color == "rojo" and Color(240, 74, 70) or color == "verde" and Color(70, 210, 120) or Color(236, 232, 222), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
end

function C.DibujarEfectos(mesa)
	local v = C.vistas[mesa:EntIndex()]
	local ojos = EyePos()
	if (!v or ojos:DistToSqr(mesa:GetPos()) > 420 * 420) then return end

	cam.Start3D2D(mesa:LocalToWorld(Vector(22.6, -17.75, 46.8)), mesa:LocalToWorldAngles(Angle(0, 180, 90)), .02)
		Pizarra(v)
	cam.End3D2D()

	local yo, mio = RULETA.Mesa(LocalPlayer())
	local mira = Angle(0, EyeAngles().y - 90, math.Clamp(90 - EyeAngles().p * .75, 10, 90))
	local va = C.Pago(v)

	if (yo == mesa and v.e.s[mio] and (!va or va < LLEVA)) then
		local lugares = Puestos(v)
		for id, lista in pairs(lugares) do
			for i, b in ipairs(lista) do
				if (b.a == mio and (!va or R.APUESTAS[id].hay[v.e.giro.n])) then
					cam.Start3D2D(mesa:LocalToWorld(Donde(id, i, #lista) + Vector(0, 0, .6 + math.min(#Columna(b.x), 16) * .2)), mira, .02)
						Texto(C.N(b.x), "ruleta_mundo", 0, 0, Color(255, 236, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
					cam.End3D2D()
				end
			end
		end
	end

	mira = Angle(0, EyeAngles().y - 90, 90)

	for a = 1, R.LUGARES do
		local s = v.e.s[a]

		if (s and s.ent > 0 and !(yo == mesa and a == mio)) then
			local suma = 0
			for _, b in ipairs(s.b) do suma = suma + b[2] end

			local gano = va and va > PAGA and (s.gano or 0) > 0
			local texto = gano and "+" .. C.N(s.gano) or suma > 0 and C.N(suma)

			if (yo == mesa or texto) then
				cam.Start3D2D(Cabeza(mesa, s, a), mira, .045)
					if (yo == mesa) then Texto(C.Nombre(s), "ruleta_cartel", 0, texto and -44 or 0, Color(246, 238, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM) end
					if (texto) then Texto(texto, "ruleta_globo", 0, 0, gano and Color(120, 230, 130) or Color(255, 214, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM) end
				cam.End3D2D()
			end
		end
	end

	if (yo) then return end

	local n, queda = C.Salio(v), C.Queda(v)

	if (n or queda) then
		cam.Start3D2D(mesa:LocalToWorld(RULETA.RUEDA + Vector(0, 0, 54)), mira, .06)
			draw.RoundedBox(24, -84, -72, 168, 144, Color(214, 170, 92))
			draw.RoundedBox(20, -78, -66, 156, 132, n and C.COLOR[R.Color(n)] or Color(16, 12, 13))
			draw.SimpleText(n or math.ceil(queda), "ruleta_pizarra", 0, 0, queda and queda < 5 and Color(240, 96, 84) or Color(250, 244, 230), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		cam.End3D2D()
	end

	if (ojos:DistToSqr(mesa:GetPos()) < 260 * 260) then
		local hay = 0
		for a = 1, R.LUGARES do if (v.e.s[a]) then hay = hay + 1 end end

		cam.Start3D2D(mesa:LocalToWorld(Vector(-18, 0, 84)), mira, .055)
			surface.SetMaterial(C.Titulo())
			surface.SetDrawColor(255, 255, 255)
			surface.DrawTexturedRect(-420, -190, 840, 210)
			Texto(C.T("sentate", hay .. " / 8"), "ruleta_cartel", 0, 6, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
			Texto(C.T("hasta", C.N(v.e.cfg.tope)), "ruleta_cartel", 0, 48, Color(255, 214, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		cam.End3D2D()
	end
end

