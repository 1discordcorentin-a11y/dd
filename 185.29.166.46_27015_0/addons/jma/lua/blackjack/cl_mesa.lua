-- oink.industries
-- lua source: addons/jma/lua/blackjack/cl_mesa.lua
local C = BLACKJACK.C
local R = BLACKJACK.R

C.vistas = C.vistas or {}

local MODELOS, RUTA = {}, "models/blackjack_casino/"
local CARA, DORSO = {}, Material(RUTA .. "dorso")
local BARRE, PAGA, LLEVA = .8, 1.5, 3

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

local base, giro

local function Pone(nombre, pos, ang, piel, escala)
	local ent = C.Modelo(nombre)
	if (!ent) then return end

	local p, a = LocalToWorld(pos, ang, base, giro)
	ent:SetPos(p)
	ent:SetAngles(a)
	ent:SetModelScale(escala or 1)
	ent:SetSkin(piel or 0)
	ent:SetupBones()
	ent:DrawModel()
end

local function PoneCarta(cual, pos, ang, escala)
	local ent = C.Modelo("carta")
	if (!ent) then return end

	C.cara = C.cara or table.KeyFromValue(ent:GetMaterials(), RUTA .. "carta") - 1
	render.MaterialOverrideByIndex(C.cara, CARA[cual] or DORSO)
	Pone("carta", pos, ang, 0, escala)
	render.MaterialOverrideByIndex(C.cara)
end

function C.Suena(mesa, archivo, volumen, tono, donde)
	if (IsValid(mesa)) then sound.Play("blackjack_casino/" .. archivo .. ".wav", mesa:LocalToWorld(donde or Vector(0, 0, 32)), 66, tono or 100, volumen or .8) end
end

local montones = {}

local function Columna(x)
	if (montones[x]) then return montones[x] end

	local lista, cuenta = {}, BLACKJACK.Cambio(x)

	for i = #BLACKJACK.VALORES, 1, -1 do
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

local function Suave(k)
	k = math.Clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end

local function LugarFichas(a) return BLACKJACK.Lugar(a, 35.2, 4, 31) end

local function LugarSeguro(a)
	local p = BLACKJACK.Lugar(a, 22, 0, 0) + Vector(0, 22, 0)
	local g = math.Clamp(math.atan2(p.x, p.y), -.62, .62)
	return Vector(37.3 * math.sin(g), 37.3 * math.cos(g) - 22, 30.1)
end

local function Mano(a, h, cuantas)
	if (cuantas < 2) then return 22.4, 0, 1 end
	return h < 3 and 23.6 or 19.4, h % 2 == 1 and -2.6 or 2.6, .66
end

local function Sitio(e, a, h, i)
	if (a == 0) then
		local n = #e.casa
		local paso = math.min(4, 14 / math.max(n - 1, 1))
		return Vector(paso * (n - 1) / 2 - paso * (i - 1), 1.2, 30.11 + (paso < 3.7 and i * .05 or 0)), -90, 1
	end

	local m = e.s[a].m[h]
	local r, lado, escala = Mano(a, h, #e.s[a].m)
	local n = #m.c
	local paso = math.min(1.2, (escala < 1 and 2.6 or 5) / math.max(n - 1, 1)) * escala
	local yaw = BLACKJACK.Frente(a)
	if (m.d and i == n) then yaw = yaw + 90 end

	return BLACKJACK.Lugar(a, r - (i - 1) * .3 * escala, lado + (i - 1 - (n - 1) / 2) * paso, 30.11 + i * .05), yaw, escala
end

local function Suma(v, cartas)
	local ya = {}
	for _, c in ipairs(cartas) do
		local k = v.cartas[math.floor(c / 100)]
		if (k and CurTime() >= k.t + k.dura and (!k.gira or CurTime() > k.gira + .3)) then ya[#ya + 1] = c end
	end
	return ya
end

function C.Total(v, cartas)
	local ya = Suma(v, cartas)
	local x, blanda = R.Suma(ya)
	if (x == 0) then return end
	return x, blanda and x < 21 and x - 10 .. " / " .. x or tostring(x), #ya == #cartas
end

function C.Pago(v) return v.e.fase == "pago" and CurTime() - (v.e.fin - BLACKJACK.PAGO) or nil end

function C.Queda(v)
	local e = v.e
	if (e.fase == "apuestas") then return e.cierra > 0 and math.max(e.cierra - CurTime(), 0) or nil, e.cfg.tiempo end
	if (e.fase == "turnos") then return math.max(e.fin - CurTime(), 0), e.cfg.turno end
	if (e.fase == "seguro") then return math.max(e.fin - CurTime(), 0), R.SEGURO end
end

local function Pilas(e)
	local t = {}

	for a = 1, R.LUGARES do
		local s = e.s[a]

		if (s and !s.m[1]) then
			if (s.x > 0) then t[a .. ":1"] = {a = a, x = s.x, pos = BLACKJACK.Lugar(a, 29.4, 0, 30.1)} end
		elseif (s) then
			for h, m in ipairs(s.m) do
				t[a .. ":" .. h] = {a = a, x = m.x, pos = BLACKJACK.Lugar(a, 29.4, (h - 1) * 2.5, 30.1), premio = m.p and m.p > 0 and m.p - m.x or nil}
			end
			if ((s.seguro or 0) > 0) then t[a .. ":s"] = {a = a, x = s.seguro, pos = LugarSeguro(a), premio = R.Natural(e.casa) and s.seguro * 2 or nil} end
		end
	end

	return t
end

local function Fichas(v)
	local va = C.Pago(v)

	for id, p in pairs(Pilas(v.e)) do
		if (!va) then
			local x = p.x
			for _, f in ipairs(v.vuelos) do if (f.va and f.id == id) then x = x - f.x end end
			Monton(x, p.pos)
		elseif (p.premio) then
			local k = Suave((va - LLEVA) / .7)

			if (k < 1) then
				local suyo, al = LugarFichas(p.a), BLACKJACK.Lugar(p.a, 26.9, 0, 0) - BLACKJACK.Lugar(p.a, 29.4, 0, 0)
				Monton(p.x, LerpVector(k, p.pos, suyo))

				local llega = Suave((va - PAGA) / .6)
				if (llega > 0) then Monton(p.premio, LerpVector(k, LerpVector(llega, BLACKJACK.CAJA, p.pos + al), suyo + al)) end
			end
		else
			local k = Suave((va - BARRE - p.a * .04) / .65)
			if (k < 1) then Monton(p.x, LerpVector(k, p.pos, BLACKJACK.CAJA)) end
		end
	end

	for _, f in ipairs(v.vuelos) do
		local k = Suave((CurTime() - f.t) / .3)
		Monton(f.x, LerpVector(k, f.p0, f.p1) + Vector(0, 0, math.sin(k * math.pi) * 2.5))
	end
end

local function Marcha(k)
	local u = k.dura > 0 and math.Clamp((CurTime() - k.t) / k.dura, 0, 1) or 1
	local s = 1 - (1 - u) ^ 2.2
	local vuelta = k.c > 0 and 0 or 180

	if (k.va) then
		vuelta = Lerp(s, vuelta, 180)
	elseif (k.gira) then
		vuelta = 180 * (1 - Suave((CurTime() - k.gira) / .45))
	elseif (k.nueva and k.c > 0) then
		vuelta = 180 * (1 - Suave((u - .3) / .7))
	end

	local alza = math.sin(math.rad(vuelta)) * 2 + math.sin(u * math.pi) * (k.nueva and .5 or .2)
	return LerpVector(s, k.p0, k.p1) + Vector(0, 0, alza), k.y0 + math.AngleDifference(k.y1, k.y0) * s, vuelta, Lerp(s, k.e0, k.e1), u
end

local function Naipes(v)
	for id, k in pairs(v.cartas) do
		if (CurTime() >= k.t or !k.nueva) then
			local pos, yaw, vuelta, escala, u = Marcha(k)

			if (k.va and u >= 1) then
				v.cartas[id] = nil
			else
				PoneCarta(k.c, pos, Angle(0, yaw, vuelta), escala)
			end
		end
	end

	if (v.descarte) then Pone("mazo", BLACKJACK.DESCARTE, Angle(0, 76, 0)) end
end

local function Reparte(v, primera)
	local e, hay, nuevas = v.e, {}, {}

	local function Una(c, a, h, i)
		local id, cual = math.floor(c / 100), c % 100
		local pos, yaw, escala = Sitio(e, a, h, i)
		local k = v.cartas[id]

		if (!k) then
			k = {id = id, c = cual, a = a, p0 = pos, y0 = yaw, e0 = escala, t = CurTime(), dura = 0}
			v.cartas[id] = k
			if (!primera) then nuevas[#nuevas + 1] = k end
		else
			if (k.p1 != pos) then
				local p, y, _, z, u = Marcha(k)
				if (u >= 1) then k.p0, k.y0, k.e0, k.t, k.dura, k.nueva = p, y, z, CurTime(), .3, nil end
			end
			if (k.c == 0 and cual > 0) then k.c, k.gira = cual, CurTime() + .25 end
		end

		k.p1, k.y1, k.e1 = pos, yaw, escala
		hay[id] = true
	end

	for i, c in ipairs(e.casa) do Una(c, 0, 1, i) end
	for a = 1, R.LUGARES do
		for h, m in ipairs(e.s[a] and e.s[a].m or {}) do
			for i, c in ipairs(m.c) do Una(c, a, h, i) end
		end
	end

	table.sort(nuevas, function(x, y) return x.id < y.id end)
	for n, k in ipairs(nuevas) do
		k.p0, k.y0, k.t, k.dura, k.nueva, k.suena = BLACKJACK.ZAPATO, 14, CurTime() + (n - 1) * R.REPARTE, .45, true, true
	end

	for id, k in pairs(v.cartas) do
		if (!hay[id] and !k.va) then
			local p, y, _, z = Marcha(k)
			k.va, k.p0, k.y0, k.e0, k.p1, k.y1, k.e1, k.t, k.dura, k.gira = true, p, y, z, BLACKJACK.DESCARTE + Vector(0, 0, 1.2), 76, 1, CurTime(), .5, nil
			v.junta, v.descarte = CurTime(), true
		end
	end
end

local function Cartas(e, a)
	local n, quietas = 0, 0
	for _, m in ipairs(e.s[a] and e.s[a].m or {}) do n, quietas = n + #m.c, quietas + (m.l and 1 or 0) end
	return n, quietas
end

local function Compara(v, mesa, antes)
	local e = v.e
	local viejo, nuevo, mas, menos = Pilas(antes), Pilas(e), 0, false

	if (e.fase != "pago" and !(antes.fase == "pago" and e.fase == "apuestas")) then
		for id, p in pairs(nuevo) do
			local d = p.x - (viejo[id] and viejo[id].x or 0)
			if (d > 0) then
				v.vuelos[#v.vuelos + 1] = {id = id, x = d, va = true, p0 = LugarFichas(p.a), p1 = p.pos, t = CurTime()}
				v.gesto[p.a] = {tipo = "tira", t = CurTime()}
				mas = mas + 1
			end
		end

		if (e.fase == "apuestas") then
			for id, p in pairs(viejo) do
				local d = p.x - (nuevo[id] and nuevo[id].x or 0)
				if (d > 0) then
					v.vuelos[#v.vuelos + 1] = {id = id, x = d, p0 = p.pos, p1 = LugarFichas(p.a), t = CurTime()}
					menos = true
				end
			end
		end
	end

	if (mas > 0) then
		C.Suena(mesa, mas > 2 and "fichas" .. math.random(3) or "ficha" .. math.random(3), .7, math.random(94, 106))
	elseif (menos) then
		C.Suena(mesa, "fichas1", .5)
	end

	if (antes.fase == "turnos" and mas == 0) then
		for a = 1, R.LUGARES do
			local n0, l0 = Cartas(antes, a)
			local n1, l1 = Cartas(e, a)

			if (n1 > n0) then
				v.gesto[a] = {tipo = "pide", t = CurTime()}
			elseif (l1 > l0) then
				v.gesto[a] = {tipo = "planta", t = CurTime()}
				C.Suena(mesa, "paso", .5, 100, BLACKJACK.Lugar(a, 30))
			end
		end
	end

	local suya, a = BLACKJACK.Mesa(LocalPlayer())
	local t, t0 = e.turno, antes.turno
	if (suya == mesa and t and t.a == a and (!t0 or t0.a != a or t0.h != t.h)) then C.Suena(mesa, "turno", .6) end
	if (e.barajo and antes.fase == "apuestas" and e.fase == "reparte") then C.Suena(mesa, "barajar", .7, 100, BLACKJACK.ZAPATO) end
end

net.Receive("blackjack_estado", function()
	local id = net.ReadUInt(16)
	local e = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))))
	local mio = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))))
	local v = C.vistas[id]
	local antes = v and v.e

	v = v or {vuelos = {}, gesto = {}, hecho = {}, cartas = {}}
	C.vistas[id] = v
	v.e, v.mio = e, mio

	if (antes and antes.fase != "pago" and e.fase == "pago") then v.hecho = {} end
	if (antes) then Compara(v, Entity(id), antes) end
	Reparte(v, !antes)
end)

local function Cuando(v, que, t, Hace)
	if (v.hecho[que] or CurTime() < t) then return end
	v.hecho[que] = true
	if (CurTime() < t + .5) then Hace() end
end

function C.MeToca(v, a)
	local e, s = v.e, v.e.s[a]
	return s and (e.fase == "apuestas" or e.fase == "turnos" and e.turno.a == a or e.fase == "seguro" and s.puesto != nil and s.seguro == nil)
end

local function Ruidos(v, mesa)
	local suya, a = BLACKJACK.Mesa(LocalPlayer())
	local queda = (suya != mesa or C.MeToca(v, a)) and C.Queda(v)
	local seg = queda and math.ceil(queda) or 0

	if (seg != v.seg) then
		if (seg > 0 and seg <= 5 and v.seg) then C.Suena(mesa, "reloj", seg <= 3 and .55 or .35, seg <= 3 and 112 or 100) end
		v.seg = seg
	end

	for _, k in pairs(v.cartas) do
		if (k.suena and CurTime() >= k.t) then
			k.suena = nil
			C.Suena(mesa, "reparte" .. math.random(3), .7, math.random(95, 105), k.p1)
		elseif (k.gira and !k.dada and CurTime() >= k.gira) then
			k.dada = true
			v.gesto[0] = {tipo = "destapa", t = CurTime(), pos = k.p1}
			C.Suena(mesa, "carta" .. math.random(4), .8, 100, k.p1)
		end
	end

	if (v.e.fase != "pago") then return end

	local t = v.e.fin - BLACKJACK.PAGO
	local pierde, gana

	for _, p in pairs(Pilas(v.e)) do
		if (!p.premio) then pierde = true elseif (p.premio > 0) then gana = true end
	end

	if (pierde) then
		Cuando(v, "barre", t + BARRE, function()
			v.gesto[0] = {tipo = "junta", t = CurTime()}
			C.Suena(mesa, "junta", .6)
		end)
	end

	if (gana) then
		Cuando(v, "paga", t + PAGA, function()
			v.gesto[0] = {tipo = "junta", t = CurTime()}
			C.Suena(mesa, "cobra", .8)
		end)
	end

	local s = suya == mesa and v.e.s[a]

	if (s and s.puesto and s.gano > s.puesto) then
		Cuando(v, "gane", t + PAGA + .1, function()
			v.gane = {t = CurTime(), x = s.gano - s.puesto, natural = s.m[1].r == "natural"}
			C.Suena(mesa, "gana", .8)
		end)
	end
end

hook.Add("Think", "blackjack_casino", function()
	for id, v in pairs(C.vistas) do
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

	if (EyePos():DistToSqr(mesa:GetPos()) > BLACKJACK.LEJOS * BLACKJACK.LEJOS or mesa:IsDormant()) then
		SafeRemoveEntity(v.crupier)
		v.crupier = nil
		return
	end

	local pide = BLACKJACK.CRUPIER:GetString()
	if (v.pide != pide) then
		SafeRemoveEntity(v.crupier)
		v.pide, v.crupier = pide, nil
	end

	if (!IsValid(v.crupier)) then
		local ent = ClientsideModel(Modelo(pide), RENDERGROUP_OPAQUE)
		if (!IsValid(ent)) then return end

		ent.blackjack = {mesa, 0}
		local sec = ent:LookupSequence("idle_all_01")
		ent:ResetSequence(sec >= 0 and sec or math.max(ent:SelectWeightedSequence(ACT_IDLE), 0))
		for i, m in ipairs(ent:GetMaterials()) do
			if (m:find("hostage_sheet")) then ent:SetSubMaterial(i - 1, RUTA .. "crupier") end
		end
		v.crupier = ent
	end

	local lado = v.junta and CurTime() - v.junta < .7 and 8 or 0
	v.saca = nil
	for _, k in pairs(v.cartas) do
		if (k.nueva and CurTime() > k.t - .35 and CurTime() < k.t + k.dura) then
			lado = -9
			if (!v.saca or k.t < v.saca.t) then v.saca = k end
		end
	end

	local g = v.gesto[0]
	local agacha = lado != 0 and 1 or g and CurTime() - g.t < .9 and .8 or 0
	v.cx = Lerp(1 - math.exp(-6 * FrameTime()), v.cx or 0, lado)
	v.agacha = Lerp(1 - math.exp(-7 * FrameTime()), v.agacha or 0, agacha)

	v.crupier:SetPos(mesa:LocalToWorld(Vector(v.cx, -28.5, 0)))
	v.crupier:SetAngles(mesa:LocalToWorldAngles(Angle(0, 90, 0)))
	for _, hueso in ipairs({"Spine", "Spine1", "Spine2"}) do
		local id = v.crupier:LookupBone("ValveBiped.Bip01_" .. hueso)
		if (id) then v.crupier:ManipulateBoneAngles(id, Angle(0, 3 + 8 * v.agacha, 0)) end
	end
	v.crupier:FrameAdvance()
	C.Posar(v.crupier, v)

	if (EyePos():DistToSqr(mesa:GetPos()) < 700 * 700) then
		for i, x in ipairs({30, -30}) do
			local l = DynamicLight(mesa:EntIndex() + (i - 1) * 4096)
			if (l) then
				l.pos = mesa:LocalToWorld(Vector(x, 12, 88))
				l.r, l.g, l.b = 255, 226, 186
				l.brightness, l.size, l.decay, l.dietime = 2.8, 260, 1000, CurTime() + .3
			end
		end
	end
end

local function Curva(texto, fuente, radio, escala, color)
	surface.SetFont(fuente)

	local letras, total = {}, 0
	for _, codigo in utf8.codes(texto) do
		local l = utf8.char(codigo)
		local w = surface.GetTextSize(l) * escala
		letras[#letras + 1] = {l, w}
		total = total + w
	end

	local x = -total / 2
	for _, l in ipairs(letras) do
		local g = -(x + l[2] / 2) / radio
		x = x + l[2]

		if (l[1] != " ") then
			local p, a = LocalToWorld(Vector(radio * math.sin(g), radio * math.cos(g) - 22, 30.14), Angle(0, 180 - math.deg(g), 0), base, giro)
			cam.Start3D2D(p, a, escala)
				draw.SimpleText(l[1], fuente, 0, 0, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			cam.End3D2D()
		end
	end
end

function C.Razon(x)
	for q = 1, 20 do
		if (math.abs(x * q - math.Round(x * q)) < .001) then return math.Round(x * q), q end
	end
	return math.Round(x, 2), 1
end

local function Mantel()
	Curva(C.T("m_paga", C.Razon(BLACKJACK.Config.BlackjackPays)), "blackjack_mantel", 36.55, .0265, Color(228, 190, 112))
	local abajo = C.T(BLACKJACK.Config.DealerHitsSoft17 and "m_casa2" or "m_casa")
	if (BLACKJACK.Config.Insurance) then abajo = abajo .. "   ·   " .. C.T("m_seguro") end
	Curva(abajo, "blackjack_mantel", 38.1, .0175, Color(236, 226, 196))
end

function C.DibujarMesa(mesa)
	mesa:DrawModel()

	local v = C.vistas[mesa:EntIndex()]
	if (!v or EyePos():DistToSqr(mesa:GetPos()) > BLACKJACK.LEJOS * BLACKJACK.LEJOS) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()

	for a = 1, R.LUGARES do Pone("silla", BLACKJACK.Lugar(a, BLACKJACK.SILLA + 1.5, 0, 0), Angle(0, BLACKJACK.Frente(a), 0)) end

	render.SuppressEngineLighting(true)
	render.ResetModelLighting(.5, .47, .42)
	render.SetModelLighting(BOX_TOP, 1.35, 1.29, 1.17)
	Fichas(v)
	Naipes(v)
	render.SuppressEngineLighting(false)
end

function C.Cartel(nombre)
	C.carteles = C.carteles or {}
	C.carteles[nombre] = C.carteles[nombre] or Material("blackjack_casino/" .. nombre)
	return C.carteles[nombre]
end

function C.Titulo() return C.Cartel(C.Idioma() == "ru" and "blackjack_ru" or "blackjack") end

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

	return mesa:LocalToWorld(BLACKJACK.Lugar(a, BLACKJACK.SILLA - 1, 0, 58))
end

local function Texto(texto, fuente, x, y, color, ax, ay)
	for i = -1, 1, 2 do
		draw.SimpleText(texto, fuente, x + i * 2, y - 2, color_black, ax, ay)
		draw.SimpleText(texto, fuente, x + i * 2, y + 2, color_black, ax, ay)
	end
	draw.SimpleText(texto, fuente, x, y, color, ax, ay)
end

local VERDE, ROJO, AMARILLO, CREMA = Color(34, 132, 72), Color(160, 34, 34), Color(214, 160, 62), Color(250, 244, 230)

local function Globo(mesa, pos, mira, texto, fondo, borde, tam)
	cam.Start3D2D(mesa:LocalToWorld(pos), mira, tam or .034)
		surface.SetFont("blackjack_globo")
		local w = math.max(surface.GetTextSize(texto) + 26, 58)
		draw.RoundedBox(12, -w / 2 - 3, -26, w + 6, 52, borde)
		draw.RoundedBox(10, -w / 2, -23, w, 46, fondo)
		draw.SimpleText(texto, "blackjack_globo", 0, 0, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	cam.End3D2D()
end

local function Totales(v, mesa, mira)
	local e = v.e
	local oscuro, borde = Color(18, 14, 15, 235), Color(120, 104, 78)
	local x, texto = C.Total(v, e.casa)

	if (x) then
		local n = #e.casa
		Globo(mesa, Vector(-math.min(4, 14 / math.max(n - 1, 1)) * (n - 1) / 2 - 4, 1.2, 31.4), mira, texto, x > 21 and ROJO or oscuro, borde)
	end

	for a = 1, R.LUGARES do
		local s = e.s[a]

		for h, m in ipairs(s and s.m or {}) do
			local x, texto, todas = C.Total(v, m.c)

			if (x) then
				local r, lado, escala = Mano(a, h, #s.m)
				local pos = BLACKJACK.Lugar(a, h < 3 and r + 2.6 * escala + .5 or r - 2.6 * escala - .9, lado, 31.2)
				local toca = e.turno and e.turno.a == a and e.turno.h == h
				local color = oscuro

				if (x > 21) then
					texto, color = C.T("pasado"), ROJO
				elseif (todas and #s.m == 1 and R.Natural(m.c)) then
					texto, color = "Blackjack", AMARILLO
				end

				if (m.r and (C.Pago(v) or 0) > .5) then
					if (m.r == "empata") then texto, color = C.T("empate"), Color(70, 74, 88)
					elseif (m.p > 0) then texto, color = "+" .. C.N(m.p - m.x), VERDE
					elseif (m.r == "pierde") then texto, color = "-" .. C.N(m.x), ROJO end
				end

				Globo(mesa, pos, mira, texto, color, toca and Color(255, 214, 120) or borde, toca and .038 + .002 * math.sin(CurTime() * 6) or nil)
			end
		end
	end
end

function C.DibujarEfectos(mesa)
	local v = C.vistas[mesa:EntIndex()]
	local ojos = EyePos()
	if (!v or ojos:DistToSqr(mesa:GetPos()) > 420 * 420) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()
	Mantel()

	local yo, mio = BLACKJACK.Mesa(LocalPlayer())
	local mira = Angle(0, EyeAngles().y - 90, math.Clamp(90 - EyeAngles().p * .75, 10, 90))
	local va = C.Pago(v)

	Totales(v, mesa, mira)

	if (yo == mesa and (!va or va < LLEVA)) then
		local juntas = {}

		for id, p in pairs(Pilas(v.e)) do
			if (p.a == mio and (!va or p.premio)) then
				local cual = id:EndsWith("s") and 2 or 1
				local j = juntas[cual] or {x = 0, n = 0, alto = 0, pos = Vector()}
				juntas[cual] = j
				j.x, j.n, j.alto, j.pos = j.x + p.x, j.n + 1, math.max(j.alto, #Columna(p.x)), j.pos + p.pos
			end
		end

		for _, j in pairs(juntas) do
			cam.Start3D2D(mesa:LocalToWorld(j.pos / j.n + Vector(0, 0, .6 + j.alto * .2)), mira, .02)
				Texto(C.N(j.x), "blackjack_mundo", 0, 0, Color(255, 236, 190), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
			cam.End3D2D()
		end
	end

	mira = Angle(0, EyeAngles().y - 90, 90)

	for a = 1, R.LUGARES do
		local s = v.e.s[a]

		if (s and s.ent > 0 and yo == mesa and a != mio) then
			local puesto = s.puesto or s.x
			cam.Start3D2D(Cabeza(mesa, s, a), mira, .045)
				Texto(C.Nombre(s), "blackjack_cartel", 0, puesto > 0 and -44 or 0, Color(246, 238, 220), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
				if (puesto > 0) then Texto(C.N(puesto), "blackjack_globo", 0, 0, Color(255, 214, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM) end
			cam.End3D2D()
		end
	end

	if (yo or ojos:DistToSqr(mesa:GetPos()) > 260 * 260) then return end

	local hay = 0
	for a = 1, R.LUGARES do if (v.e.s[a]) then hay = hay + 1 end end

	cam.Start3D2D(mesa:LocalToWorld(Vector(0, 4, 88)), mira, .055)
		surface.SetMaterial(C.Titulo())
		surface.SetDrawColor(255, 255, 255)
		surface.DrawTexturedRect(-420, -190, 840, 210)
		Texto(C.T("sentate", hay .. " / " .. R.LUGARES), "blackjack_cartel", 0, 6, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
		Texto(C.T("hasta", C.N(v.e.cfg.tope)), "blackjack_cartel", 0, 48, Color(255, 214, 120), TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	cam.End3D2D()
end

