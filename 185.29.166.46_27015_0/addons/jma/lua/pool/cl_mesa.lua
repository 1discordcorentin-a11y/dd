-- oink.industries
-- lua source: addons/jma/lua/pool/cl_mesa.lua
local M = POOLBAR
local F, R, C = M.F, M.R, M.C

C.vistas = C.vistas or {}

local MODELOS, RUTA = {}, "models/pool_bar/"
local SOMBRA, ANILLO, DISCO, BRILLO = Material("pool_bar/sombra"), Material("pool_bar/anillo"), Material("pool_bar/disco"), Material("pool_bar/brillo")
local ALTO, RADIO = M.ALTO, F.R
local LAMPARA = 73
local FOCOS = {Vector(-12, 0, LAMPARA), Vector(12, 0, LAMPARA)}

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

local function Pone(nombre, pos, ang, piel, escala)
	local ent = C.Modelo(nombre)
	if (!ent) then return end

	local p, a = LocalToWorld(pos, ang, base, giro)
	ent:SetPos(p)
	ent:SetAngles(a)
	ent:SetSkin(piel or 0)
	if (escala) then ent:EnableMatrix("RenderMultiply", escala) end
	ent:SetupBones()
	ent:DrawModel()
end

local function Echa(material, pos, lado, color, normal)
	render.SetMaterial(material)
	render.DrawQuadEasy(LocalToWorld(pos, angle_zero, base, giro), normal or giro:Up(), lado, lado, color, giro.y)
end

function C.Cartel(nombre)
	C.carteles = C.carteles or {}
	C.carteles[nombre] = C.carteles[nombre] or Material("pool_bar/" .. nombre)
	return C.carteles[nombre]
end

function C.Suena(mesa, archivo, volumen, tono, donde)
	if (IsValid(mesa)) then sound.Play("pool_bar/" .. archivo .. ".wav", mesa:LocalToWorld(donde or Vector(0, 0, 32)), 70, tono or 100, volumen or .8) end
end

local function Suave(k)
	k = math.Clamp(k, 0, 1)
	return k * k * (3 - 2 * k)
end
C.Suave = Suave

function C.Nombre(v, a) return v.e.s[a] and v.e.s[a].nombre or "..." end

function C.Frota(v, a) return v.frota and v.frota[2] > CurTime() and !v.sim and (!a or v.frota[1] == a) end
function C.Rueda(v) return v.sim != nil end
function C.Toca(v, a) return v.e.fase == "juega" and !v.sim and !v.e.rueda and v.e.turno == a end

function C.Grupo(v, a) return v.e.grupo[a] > 0 and v.e.grupo[a] or nil end

function C.Mesa(v)
	return {juego = v.e.juego, bolas = v.bolas, grupo = {C.Grupo(v, 1), C.Grupo(v, 2)}, saque = v.e.saque}
end

local function Rota(v, i, wx, wy, wz, dt)
	local w = math.sqrt(wx * wx + wy * wy + wz * wz)
	if (w * dt < .0005) then return end
	v.giro[i]:RotateAroundAxis(Vector(wx / w, wy / w, wz / w), math.deg(w * dt))
end

local function Acomoda(v)
	v.giro = {}
	for i = 0, 15 do
		v.giro[i] = Angle(math.Rand(-40, 40), math.Rand(0, 360), math.Rand(-180, 180))
	end
end

local function Dispara(v, t, tarde)
	local s = F.Nueva(M.Lee(t.antes))
	v.sim = s
	v.tiro = t
	v.hecho = t.n
	v.visto, v.cae, v.golpeo = 0, {}, tarde
	v.antesT = nil
	v.tira = {dx = tonumber(t.dx) / 16777216, dy = tonumber(t.dy) / 16777216, v = tonumber(t.v) / 1024, lado = tonumber(t.lado) / 1024, alto = tonumber(t.alto) / 1024}
	v.bolas = M.Lee(t.antes)
	v.ang = math.deg(math.atan2(v.tira.dy, v.tira.dx))
	v.mira = {v.ang, v.mira and v.mira[2] or 0, v.tira.lado, v.tira.alto}
end

local function Ruidos(v, mesa, s, hasta)
	local suenan = 0
	while (v.visto < #s.ev) do
		v.visto = v.visto + 1
		local e = s.ev[v.visto]
		local pos = Vector(e.x, e.y, ALTO + 1)
		local nuevo = hasta - e.t < .2

		if (e.que == "cae") then
			v.cae[e.i] = {t = e.t, x = e.x, y = e.y, vx = e.vx, vy = e.vy, hoyo = e.j}
			if (nuevo) then C.Suena(mesa, "cae" .. math.random(3), math.Clamp(.4 + e.f / 200, .4, .75), math.random(96, 104), pos) end
		elseif (nuevo and suenan < 3) then
			suenan = suenan + 1
			if (e.que == "bola") then
				C.Suena(mesa, e.f < 34 and "toque" .. math.random(2) or "bola" .. math.random(4), math.Clamp((e.f / 190) ^ .75 * .8, .05, .75), math.random(96, 105), pos)
			elseif (e.f > 5) then
				C.Suena(mesa, "banda" .. math.random(3), math.Clamp((e.f / 210) ^ .8 * .7, .04, .55), math.random(95, 106), pos)
			end
		end
	end
end

local function Corre(v, mesa)
	local s, t = v.sim, v.tiro
	local hasta = CurTime() - t.t0
	if (hasta < 0) then return end

	if (!v.golpeo) then
		v.golpeo = true
		if (hasta < .3) then C.Suena(mesa, "taco" .. math.random(2), math.Clamp(.22 + v.tira.v / 400, .22, .75), 100, Vector(s.x[0], s.y[0], ALTO + 1)) end
	end
	if (s.n == 0) then F.Pega(s, v.tira.dx, v.tira.dy, v.tira.v, v.tira.lado, v.tira.alto) end

	local pasos = 0
	while (s.t < hasta and !s.quieta and pasos < 7000) do
		F.Paso(s)
		pasos = pasos + 1
		if (F.Quieta(s)) then s.quieta = true end
	end

	local dt = math.min(hasta - (v.antesT or hasta), .1)
	v.antesT = hasta
	for i = 0, 15 do
		if (s.va[i]) then Rota(v, i, s.wx[i], s.wy[i], s.wz[i], dt) end
	end

	Ruidos(v, mesa, s, hasta)

	if (s.quieta and CurTime() > t.fin - .2 or hasta > 40) then
		v.sim = nil
		v.bolas = M.Lee(v.e.bolas)
	end
end

function C.Lugar(v, i)
	local s = v.sim
	if (!s) then
		local b = v.bolas[i]
		if (b) then return b[1], b[2], ALTO + RADIO end
		return
	end

	local hasta = CurTime() - v.tiro.t0
	if (s.hay[i]) then
		local d = s.va[i] and hasta > 0 and math.Clamp(hasta - s.t, -.01, .01) or 0
		return s.x[i] + s.vx[i] * d, s.y[i] + s.vy[i] * d, ALTO + RADIO
	end

	local c = v.cae[i]
	if (!c) then return end
	local k = hasta - c.t
	if (k > .42) then return end

	local h = F.HOYOS[c.hoyo]
	local va = 1 - math.exp(-k * 14)
	local x, y = Lerp(va, c.x + c.vx * math.min(k, .02), h[1]), Lerp(va, c.y + c.vy * math.min(k, .02), h[2])
	return x, y, ALTO + RADIO - 60 * k * k - 9 * k
end

function C.Hay(v, i)
	if (v.sim) then return v.sim.hay[i] end
	return v.bolas[i] != nil
end

net.Receive("pool_estado", function()
	local id = net.ReadUInt(16)
	local e = util.JSONToTable(util.Decompress(net.ReadData(net.ReadUInt(16))))
	local v, mesa = C.vistas[id], Entity(id)
	local nueva = !v

	if (!v) then
		v = {actores = {}, bolas = {}, desde = CurTime()}
		C.vistas[id] = v
	end

	local antes = v.e
	v.e = e
	if (e.fase == "sala") then e.tiro = nil end

	if (nueva or antes.partida != e.partida or antes.fase != "sala" and e.fase == "sala") then
		v.sim, v.fin, v.aviso, v.mira, v.ang = nil, nil, nil, e.mira, e.mira and e.mira[1] or 0
		v.hecho = 0
		v.dicho = nueva and e.dice and e.dice.n or 0
		v.empezo = e.fase == "juega" and !nueva and CurTime() or nil
		Acomoda(v)
		if (e.tiro and e.rueda) then Dispara(v, e.tiro, true) else v.bolas, v.hecho = M.Lee(e.bolas), e.tiro and e.tiro.n or 0 end
		if (v.empezo) then C.Suena(mesa, "arma", .8, 100, Vector(20, 0, 32)) end
	elseif (e.tiro and e.tiro.n != v.hecho) then
		if (CurTime() < e.tiro.fin) then
			Dispara(v, e.tiro)
		else
			v.sim, v.hecho, v.bolas = nil, e.tiro.n, M.Lee(e.bolas)
		end
	elseif (!v.sim) then
		v.bolas = M.Lee(e.bolas)
	end

	for a = 1, 2 do
		if (antes and antes.tiza and e.tiza and antes.partida == e.partida and e.tiza[a] > antes.tiza[a]) then
			v.frota = {a, CurTime() + .4}
			if ((v.raspa or 0) < CurTime()) then
				v.raspa = CurTime() + .22
				C.Suena(mesa, "tiza", .7, math.random(92, 108), Vector(0, 0, ALTO + 3))
			end
		end
	end

	if (e.mira and !v.sim and (!v.mira or C.Toca(v, e.turno) and !(IsValid(C.panel) and C.panel.mesa == mesa))) then v.mira = e.mira end
end)

net.Receive("pool_apunta", function()
	local v = C.vistas[net.ReadUInt(16)]
	if (v) then v.mira = {net.ReadFloat(), net.ReadFloat(), net.ReadFloat(), net.ReadFloat()} end
end)

local function Dice(v, mesa)
	local d = v.e.dice
	if (d and !v.sim and d.n != v.dicho) then
		v.dicho = d.n
		if (d.que != "sigue") then
			v.aviso = {que = d.que, a = d.a, t = CurTime()}
			C.Suena(mesa, d.que:find("^falta") and "falta" or "grupo", .6)
		end
	end

	if (v.e.fase == "final" and !v.fin and !v.sim) then
		v.fin = CurTime()
		local yo, a = M.Mesa(LocalPlayer())
		if (yo == mesa) then surface.PlaySound("pool_bar/" .. (v.e.gana == a and "gana" or "pierde") .. ".wav") end
	end
end

hook.Add("Think", "pool_bar", function()
	for id, v in pairs(C.vistas) do
		local mesa = Entity(id)
		if (IsValid(mesa)) then
			if (v.sim) then Corre(v, mesa) end
			Dice(v, mesa)

			v.atras = math.Approach(v.atras or 0, C.Frota(v) and 4.5 or 0, FrameTime() * 22)

			local m = v.mira
			if (m and !v.sim) then
				local propio = IsValid(C.panel) and C.panel.mesa == mesa and C.Toca(v, C.panel.a)
				v.ang = propio and m[1] or LerpAngle(1 - math.exp(-9 * FrameTime()), Angle(0, v.ang or m[1], 0), Angle(0, m[1], 0)).y
			end
		end
	end
end)

function C.Olvida(id)
	local v = C.vistas[id]
	if (!v) then return end

	for _, ent in pairs(v.actores) do SafeRemoveEntity(ent) end
	C.vistas[id] = nil
end

function C.Alza(v, x, y, dx, dy, alto)
	local tan = .035
	local tx = dx > 0 and (x + F.L) / dx or dx < 0 and (x - F.L) / dx or math.huge
	local ty = dy > 0 and (y + F.W) / dy or dy < 0 and (y - F.W) / dy or math.huge
	local punta = RADIO + alto * RADIO
	tan = math.max(tan, (2.5 - punta) / math.max(math.min(tx, ty), 1.5))

	for i, b in pairs(v.bolas) do
		if (i != 0) then
			local px, py = x - b[1], y - b[2]
			local s = px * dx + py * dy
			if (s > 0 and s < 55 and math.abs(px * dy - py * dx) < RADIO + .5) then tan = math.max(tan, (RADIO * 2 + .5 - punta) / math.max(s - .8, 1.6)) end
		end
	end

	return math.min(tan, .42)
end

function C.Jala(v)
	local m = v.mira
	if (!v.sim) then return .9 + (m and m[2] or 0) * 11 + (v.atras or 0) end

	local t = v.tiro
	local falta = t.t0 - CurTime()
	local fuerte = .9 + math.Clamp((v.tira.v - 9) / 330, 0, 1) ^ (1 / 1.7) * 11

	if (falta <= 0) then
		if (falta > -.4) then return -5 * math.min(-falta / .08, 1) end
		return
	end
	if (falta < .09) then return fuerte * falta / .09 end
	if (t.pre < .3) then return .9 + (m and m[2] or 0) * 11 end
	return Lerp(Suave((t.pre - falta) / (t.pre - .2)), .9, fuerte)
end

function C.Apuntado(v)
	if (v.e.fase != "juega") then return end

	local jala = C.Jala(v)
	if (!jala or !v.mira) then return end

	local b = v.sim and M.Lee(v.tiro.antes)[0] or v.bolas[0]
	if (!b) then return end

	local ang = math.rad(v.ang or 0)
	local dx, dy = math.cos(ang), math.sin(ang)
	local lado, alto = v.mira[3], v.mira[4]
	local tan = C.Alza(v, b[1], b[2], dx, dy, alto)
	local dir = Vector(dx, dy, -tan):GetNormalized()
	local toca = Vector(b[1] + dy * lado * RADIO, b[2] - dx * lado * RADIO, ALTO + RADIO * (1 + alto * .9))
	local hueco = RADIO * math.sqrt(1 - math.min(lado * lado + alto * alto, .25))

	return toca - dir * (hueco + jala), dir, b, dx, dy
end

local function Techo(v, mesa)
	if ((v.mide or 0) > RealTime()) then return v.techo end
	v.mide = RealTime() + 4

	local desde = mesa:LocalToWorld(Vector(0, 0, 36))
	local tr = util.TraceLine({start = desde, endpos = desde + vector_up * 330, mask = MASK_SOLID_BRUSHONLY})
	local h = 36 + (tr.HitPos.z - desde.z)
	v.techo = tr.Hit and !tr.HitSky and h > LAMPARA + 14 and h or nil
	v.cielo = tr.Hit and !tr.HitSky and h or 400
	return v.techo
end

function C.Cielo(v) return v.cielo or 400 end

local function Bolas(v)
	if (v.e.fase == "sala") then
		Pone("triangulo", Vector(F.L / 2 + 3.6, 0, ALTO), Angle(0, 0, 0))
		return
	end

	for i = 0, 15 do
		local x, y, z = C.Lugar(v, i)
		if (x) then Pone("bola", Vector(x, y, z), v.giro[i], i) end
	end
end

local function Luces(tope)
	render.SuppressEngineLighting(true)
	render.ResetModelLighting(.36, .34, .32)
	render.SetModelLighting(BOX_TOP, tope, tope * .95, tope * .86)
	for _, lado in ipairs({BOX_FRONT, BOX_BACK, BOX_LEFT, BOX_RIGHT}) do render.SetModelLighting(lado, .60, .57, .52) end
end

function C.DibujarMesa(mesa)
	local v = C.vistas[mesa:EntIndex()]
	local lejos = EyePos():DistToSqr(mesa:GetPos()) > M.LEJOS * M.LEJOS

	if (!v or lejos) then mesa:DrawModel() return end

	base, giro = mesa:GetPos(), mesa:GetAngles()
	local techo = Techo(v, mesa)

	if (techo) then Luces(1.12) end
	mesa:DrawModel()
	if (!techo) then Luces(1.12) end

	Pone("tiza", Vector(-14, 24.6, ALTO + 1.78), Angle(0, 28, 0))
	Pone("tiza", Vector(25, -24.4, ALTO + 1.78), Angle(0, -17, 0))
	Bolas(v)

	for a = 1, 2 do
		local tip, dir = C.Palo(v, a)
		if (tip) then Pone("taco", tip, dir:Angle(), a - 1) end
		if (tip and C.Frota(v, a)) then
			local ang = dir:Angle()
			ang:RotateAroundAxis(ang:Right(), 90)
			ang:RotateAroundAxis(dir, math.sin(CurTime() * 16) * 40)
			Pone("tiza", tip + dir * .95 + ang:Forward() * math.sin(CurTime() * 22) * .16, ang)
		end
	end

	if (techo and !C.SinLampara(mesa)) then
		Pone("lampara", Vector(0, 0, LAMPARA), angle_zero)
		local m = Matrix()
		m:Scale(Vector(1, 1, math.max(techo - LAMPARA - 9, 1)))
		for _, x in ipairs({-12, 12}) do Pone("varilla", Vector(x, 0, LAMPARA + 9), angle_zero, 0, m) end
	end

	render.SuppressEngineLighting(false)
end

function C.Alumbra(mesa, v)
	if (EyePos():DistToSqr(mesa:GetPos()) > 800 * 800) then return end

	local l = DynamicLight(mesa:EntIndex())
	if (!l) then return end
	l.pos = mesa:LocalToWorld(Vector(0, 0, LAMPARA - 6))
	l.r, l.g, l.b = 255, 214, 160
	l.brightness, l.size, l.decay, l.dietime = v.techo and 2.6 or 1.2, 330, 1000, CurTime() + .3
end

local function Texto(texto, fuente, x, y, color, ax, ay)
	for i = -1, 1, 2 do
		draw.SimpleText(texto, fuente, x + i * 2, y - 2, Color(0, 0, 0, color.a), ax, ay)
		draw.SimpleText(texto, fuente, x + i * 2, y + 2, Color(0, 0, 0, color.a), ax, ay)
	end
	draw.SimpleText(texto, fuente, x, y, color, ax, ay)
end

local function Linea(x1, y1, x2, y2, ancho, color)
	local dx, dy = x2 - x1, y2 - y1
	local largo = math.sqrt(dx * dx + dy * dy)
	if (largo < .05) then return end

	render.SetColorMaterial()
	render.DrawQuadEasy(LocalToWorld(Vector((x1 + x2) / 2, (y1 + y2) / 2, ALTO + .125), angle_zero, base, giro), giro:Up(), largo, ancho, color, giro.y + math.deg(math.atan2(dy, dx)) - 90)
end

function C.Guia(v, a)
	local b = v.bolas[0]
	local ang = math.rad(v.ang)
	local dx, dy = math.cos(ang), math.sin(ang)
	local t, i = F.Primera(v.bolas, b[1], b[2], dx, dy)
	return b, dx, dy, t, i, i and R.Vale(C.Mesa(v), a, i)
end

local function Guia(v, a)
	local que = v.e.cfg.guia
	local b, dx, dy, t, i, vale = C.Guia(v, a)
	local blanco = Color(255, 255, 255, 150)
	local tope = que == "none" and math.min(t, 16) or t
	local gx, gy = b[1] + dx * t, b[2] + dy * t

	Linea(b[1] + dx * RADIO, b[2] + dy * RADIO, b[1] + dx * tope, b[2] + dy * tope, .2, blanco)
	if (que == "none") then return end

	Echa(ANILLO, Vector(gx, gy, ALTO + .135), RADIO * 2, i and !vale and Color(255, 70, 56, 235) or Color(255, 255, 255, 215))
	if (!i or !vale) then return end

	local c = v.bolas[i]
	local nx, ny = (c[1] - gx) / (RADIO * 2), (c[2] - gy) / (RADIO * 2)
	local lleno = nx * dx + ny * dy
	local largo = que == "long" and 30 or 9
	Linea(c[1], c[2], c[1] + nx * (RADIO + largo * lleno), c[2] + ny * (RADIO + largo * lleno), .16, Color(255, 226, 120, 210))

	local tx, ty = dx - nx * lleno, dy - ny * lleno
	Linea(gx, gy, gx + tx * largo * .55, gy + ty * largo * .55, .1, Color(255, 255, 255, 110))
end

local function Troneras(v, a)
	if (!R.EnOcho(C.Mesa(v), a)) then return end

	local panel = C.panel
	local cual = panel:Tronera(v)
	for k, h in ipairs(F.HOYOS) do
		local pos = Vector(h[1], h[2], ALTO + 2.05)
		if (k == cual) then
			Echa(ANILLO, pos, 7.6 + math.sin(CurTime() * 5) * .3, Color(255, 206, 80, 255))
		elseif (panel.boca == k) then
			Echa(ANILLO, pos, 7.2, Color(255, 255, 255, 170))
		end
	end
end

local function Brillos(v)
	local ojos = WorldToLocal(EyePos(), angle_zero, base, giro)
	for i = 0, 15 do
		local x, y, z = C.Lugar(v, i)
		if (x) then
			local p = Vector(x, y, z)
			if (z >= ALTO + RADIO - .01) then
				Echa(SOMBRA, Vector(x, y, ALTO + .1), 3.5, Color(0, 0, 0, 190))
				local mira = (ojos - p):GetNormalized()
				for _, foco in ipairs(FOCOS) do
					local n = ((foco - p):GetNormalized() + mira):GetNormalized()
					render.SetMaterial(BRILLO)
					render.DrawQuadEasy(LocalToWorld(p + n * (RADIO + .02), angle_zero, base, giro), LocalToWorld(n, angle_zero, vector_origin, giro), .62, .62, Color(255, 246, 226, 255), 0)
				end
			end
		end
	end
end

local function Cabeza(v, mesa, a)
	local ent = v.actores[a]
	if (IsValid(ent)) then
		local h = ent:LookupBone("ValveBiped.Bip01_Head1")
		local pos = h and ent:GetBonePosition(h)
		if (pos and pos != ent:GetPos()) then return pos + vector_up * 11 end
	end
	return mesa:LocalToWorld(M.Espera(a) + Vector(0, 0, 76))
end

function C.DibujarEfectos(mesa)
	local v = C.vistas[mesa:EntIndex()]
	local ojos = EyePos()
	if (!v or ojos:DistToSqr(mesa:GetPos()) > 520 * 520) then return end

	base, giro = mesa:GetPos(), mesa:GetAngles()
	local e = v.e
	local yo, mio = M.Mesa(LocalPlayer())
	if (yo != mesa) then mio = nil end

	if (e.fase != "sala") then Brillos(v) end

	local panel = C.panel
	if (mio and IsValid(panel)) then
		panel:Apunta(v, mesa)
		if (C.Toca(v, mio)) then
			if (panel.pone) then
				if (e.mano == "cabecera") then
					render.SetColorMaterial()
					render.DrawQuadEasy(LocalToWorld(Vector(-(F.L + R.PIE) / 2, 0, ALTO + .115), angle_zero, base, giro), giro:Up(), F.W * 2, F.L - R.PIE, Color(255, 255, 255, 14), giro.y)
				end
				local b = v.bolas[0]
				if (b) then Echa(ANILLO, Vector(b[1], b[2], ALTO + .145), 3.6 + math.sin(CurTime() * 6) * .15, panel.mal and Color(255, 70, 56, 240) or Color(130, 236, 150, 240)) end
			else
				Guia(v, mio)
				Troneras(v, mio)
			end
		end
	end

	local mira = Angle(0, EyeAngles().y - 90, 90)
	for a = 1, 2 do
		local s = e.s[a]
		if (s and !s.ido and a != mio and !C.SinLampara(mesa) and (yo == mesa or ojos:DistToSqr(mesa:GetPos()) < 300 * 300)) then
			cam.Start3D2D(Cabeza(v, mesa, a), mira, .042)
				Texto(s.nombre, "pool_cartel", 0, 0, Color(232, 190, 104), TEXT_ALIGN_CENTER, TEXT_ALIGN_BOTTOM)
			cam.End3D2D()
		end
	end

	if (yo or ojos:DistToSqr(mesa:GetPos()) > 300 * 300) then return end

	local hay = 0
	for a = 1, 2 do if (e.s[a]) then hay = hay + 1 end end

	cam.Start3D2D(mesa:LocalToWorld(Vector(0, 0, 56)), mira, .05)
		surface.SetMaterial(C.Cartel("titulo_" .. C.Idioma()))
		surface.SetDrawColor(255, 255, 255)
		surface.DrawTexturedRect(-420, -200, 840, 210)
		Texto(e.fase == "sala" and C.T("sentate", hay .. " / 2") or C.T("jugando"), "pool_cartel", 0, 6, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
	cam.End3D2D()
end

