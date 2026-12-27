-- oink.industries
-- lua source: addons/jma/lua/pool/cl_juego.lua
local M = POOLBAR
local F, R, C = M.F, M.R, M.C
local T = C.T

local CREMA, ORO, NEGRO = Color(246, 234, 208), Color(216, 168, 88), Color(24, 13, 8)
local SUAVE, NEON = Color(196, 176, 146), Color(255, 92, 70)
local VERDE, AZUL, ROJO, GRIS = Color(30, 98, 60), Color(36, 78, 120), Color(150, 36, 28), Color(74, 46, 28)
C.COLOR = {CREMA = CREMA, ORO = ORO, NEGRO = NEGRO, SUAVE = SUAVE, VERDE = VERDE, AZUL = AZUL, ROJO = ROJO, GRIS = GRIS, HUECO = Color(18, 10, 6, 215)}
local HUECO = C.COLOR.HUECO
local IZQ, MED, DER = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT

local function Fuentes()
	local k = ScrH() / 1080
	local function F(nombre, tam, peso) surface.CreateFont(nombre, {font = "Roboto", size = math.max(math.Round(tam * k), 11), weight = peso, extended = true, antialias = true}) end

	F("pool_boton", 25, 700)
	F("pool_texto", 21, 500)
	F("pool_chico", 17, 500)
	F("pool_grande", 36, 800)
	surface.CreateFont("pool_titulo", {font = "Georgia", size = math.Round(34 * k), weight = 800, extended = true, antialias = true})
	F("pool_reloj", 50, 800)
	surface.CreateFont("pool_titulo2", {font = "Georgia", size = math.Round(60 * k), weight = 800, extended = true, antialias = true})
	surface.CreateFont("pool_cartel", {font = "Roboto", size = 38, weight = 700, extended = true, antialias = true})
end

Fuentes()
hook.Add("OnScreenSizeChanged", "pool_bar", Fuentes)

function C.Pide(que, x)
	net.Start("pool_pide")
		net.WriteString(que)
		net.WriteString(util.TableToJSON({x}))
	net.SendToServer()
end

function C.Abierta(mesa) return IsValid(C.panel) and C.panel.mesa == mesa end

C.camara = C.camara or {pos = Vector(), ang = Angle(), fov = 78}

local ARRIBA = CreateClientConVar("pool_arriba", "0", true, false)
local function Tecla(k) return !gui.IsGameUIVisible() and !IsValid(vgui.GetKeyboardFocus()) and input.IsKeyDown(k) end

local function Ancho(alto) return math.deg(math.atan(math.tan(math.rad(alto / 2)) * ScrW() / ScrH())) * 2 end

function C.SinLampara(mesa)
	return C.Abierta(mesa) and (C.panel.alto or mesa:WorldToLocal(C.camara.pos).z > 61)
end

local function Modo(panel, v)
	local e, a = v.e, panel.a
	if (e.fase == "sala") then return "sala" end
	if (e.fase == "final") then return "ancho" end

	local toca = C.Toca(v, a)
	if (ARRIBA:GetBool() or toca and panel.pone) then return "alto" end
	if (toca or v.sim and v.tiro.a == a and CurTime() < v.tiro.t0 + .5) then return "tiro" end
	return "ancho"
end

local function Costado(panel, v)
	if (v.fin) then panel.base = 154 + math.sin((CurTime() - v.fin) * .35) * 14 return end
	if (v.e.fase != "juega" or !v.mira) then panel.base = panel.base or 118 return end

	local ang = v.sim and math.deg(math.atan2(v.tira.dy, v.tira.dx)) or v.mira[1]
	local uno, otro = math.abs(math.sin(math.rad(ang + 60))), math.abs(math.sin(math.rad(ang - 60)))
	if (!panel.costado or math.abs(uno - otro) > .25) then panel.costado = uno > otro and 60 or -60 end
	panel.base = ang + panel.costado
end

local function Mover(panel, ojos, ang)
	local mesa, c = panel.mesa, C.camara
	local v = C.vistas[mesa:EntIndex()]
	local ya = SysTime()
	local dt = math.min(ya - (panel.antes or ya), .5)
	panel.antes = ya

	local x, y = gui.MousePos()
	if (panel.gira) then
		panel.vuelta.y = panel.vuelta.y - (x - panel.gira[1]) * .22
		panel.vuelta.p = math.Clamp(panel.vuelta.p + (y - panel.gira[2]) * .14, -22, 34)
		panel.gira[1], panel.gira[2] = x, y
	end

	local modo = Modo(panel, v)
	if (modo != "tiro" and modo != "alto") then panel.vuelta.y = panel.vuelta.y + ((Tecla(KEY_D) and 1 or 0) - (Tecla(KEY_A) and 1 or 0)) * dt * 70 end
	panel.suave = LerpAngle(1 - math.exp(-12 * dt), panel.suave, panel.vuelta)
	panel.cerca = Lerp(1 - math.exp(-9 * dt), panel.cerca, panel.inclina)

	local techo = C.Cielo(v) - 6
	local pos, mira, fov

	if (modo == "tiro") then
		local b = v.sim and M.Lee(v.tiro.antes)[0] or v.bolas[0] or {0, 0}
		local r = math.rad(v.ang)
		local dir = Vector(math.cos(r), math.sin(r), 0)
		local bola = Vector(b[1], b[2], M.ALTO + F.R)
		pos = bola - dir * Lerp(panel.cerca, 46, 25) + Vector(0, 0, Lerp(panel.cerca, 27, 11) + math.max(panel.suave.p, -8) * .8)
		mira, fov = (bola + dir * 15 - pos):Angle(), 46
		panel.lugar = pos
	elseif (modo == "alto") then
		local h = math.Clamp(techo - M.ALTO, 40, 88)
		pos, mira, fov = Vector(0, 0, M.ALTO + h), Angle(89.9, 90, 0), math.deg(math.atan(41 / h)) * 2
	else
		local sala = modo == "sala"
		if (sala) then panel.base = 151 else Costado(panel, v) end
		panel.gira2 = LerpAngle(1 - math.exp(-3 * dt), Angle(0, panel.gira2 or panel.base, 0), Angle(0, panel.base, 0)).y
		local d = Angle((sala and 13 or 33) + panel.suave.p * .8, panel.gira2 + panel.suave.y, 0):Forward()
		local foco = Vector(0, 0, M.ALTO - (sala and 9 or 4))
		pos, fov = foco - d * Lerp(panel.cerca, sala and 128 or 112, 76), sala and 52 or 46
		pos.z = math.min(pos.z, techo)
		mira = (foco - pos):Angle()
	end

	local medio = mesa:LocalToWorld(Vector(0, 0, M.ALTO + 14))
	local va = mesa:LocalToWorld(pos)
	if (modo != "alto") then
		local tr = util.TraceHull({start = medio, endpos = va, mins = Vector(-4, -4, -4), maxs = Vector(4, 4, 4), mask = MASK_SOLID_BRUSHONLY})
		va = tr.HitPos
	end

	local k = 1 - math.exp(-(modo == "tiro" and panel.modo == "tiro" and panel.llego and 22 or 6) * dt)
	if (panel.modo != modo) then
		panel.modo, panel.llego = modo, false
		if (modo == "ancho") then panel.gira2 = panel.base end
	end
	panel.pos = LerpVector(k, panel.pos or ojos, va)
	panel.ang = LerpAngle(k, panel.ang or ang, mesa:LocalToWorldAngles(mira))
	panel.fov = Lerp(k, panel.fov or 60, Ancho(fov))
	if (panel.pos:DistToSqr(va) < 2) then panel.llego = true end

	panel.alto = modo == "alto"
	panel.ojos = !panel.alto and panel.lugar != nil and panel.pos:DistToSqr(mesa:LocalToWorld(panel.lugar)) < 1500
	c.pos, c.ang, c.fov = panel.pos, panel.ang, panel.fov
end

hook.Add("RenderScene", "pool_bar", function(ojos, ang)
	local panel = C.panel
	if (!IsValid(panel) or !IsValid(panel.mesa) or !M.Mesa(LocalPlayer()) or !C.vistas[panel.mesa:EntIndex()]) then return end

	Mover(panel, ojos, ang)
	render.RenderView({origin = C.camara.pos, angles = C.camara.ang, fov = C.camara.fov, x = 0, y = 0, w = ScrW(), h = ScrH(), znear = 2, drawviewmodel = false, drawhud = true, dopostprocess = true})

	return true
end)

hook.Add("HUDShouldDraw", "pool_bar", function(que)
	if (IsValid(C.panel) and que != "CHudChat") then return false end
end)

hook.Add("ShouldDrawLocalPlayer", "pool_bar", function()
	if (IsValid(C.panel)) then return true end
end)

local BANDERA = {}

function C.Bandera(id, x, y, w)
	BANDERA[id] = BANDERA[id] or Material("flags16/" .. id .. ".png")
	surface.SetMaterial(BANDERA[id])
	surface.SetDrawColor(255, 255, 255)
	surface.DrawTexturedRect(x, y, w, w * 11 / 16)
end

local renglones = {}

function C.Parrafo(texto, fuente, x, y, ancho, color)
	local id = texto .. fuente .. math.Round(ancho)
	local lista = renglones[id]
	surface.SetFont(fuente)
	local _, alto = surface.GetTextSize("Ág")

	if (!lista) then
		lista = {""}
		for palabra in texto:gmatch("%S+") do
			local prueba = lista[#lista] == "" and palabra or lista[#lista] .. " " .. palabra
			if (surface.GetTextSize(prueba) > ancho) then lista[#lista + 1] = palabra else lista[#lista] = prueba end
		end
		renglones[id] = lista
	end

	for i, r in ipairs(lista) do draw.SimpleText(r, fuente, x, y + (i - 1) * alto * 1.12, color) end
	return #lista * alto * 1.12
end

local MADERA = Material("pool_bar/tabla")

function C.Caja(x, y, w, h, borde)
	draw.RoundedBox(8, x + 2, y + 5, w, h, Color(0, 0, 0, 110))
	draw.RoundedBox(8, x, y, w, h, borde or Color(120, 84, 44))
	draw.RoundedBox(7, x + 2, y + 2, w - 4, h - 4, NEGRO)
	surface.SetMaterial(MADERA)
	surface.SetDrawColor(borde and Color(255, 238, 214) or Color(196, 176, 160))
	surface.DrawTexturedRectUV(x + 4, y + 4, w - 8, h - 8, 0, 0, (w - 8) / 700, (h - 8) / 700)
end

function C.Tabla(x, y, w, h)
	draw.RoundedBox(12, x + 4, y + 9, w, h, Color(0, 0, 0, 150))
	draw.RoundedBox(12, x, y, w, h, ORO)
	draw.RoundedBox(11, x + 1, y + 1, w - 2, h - 2, Color(110, 72, 32))
	draw.RoundedBox(10, x + 3, y + 3, w - 6, h - 6, NEGRO)
	surface.SetMaterial(MADERA)
	surface.SetDrawColor(236, 220, 200)
	surface.DrawTexturedRectUV(x + 6, y + 6, w - 12, h - 12, 0, 0, (w - 12) / 800, (h - 12) / 800)
	surface.SetDrawColor(ORO.r, ORO.g, ORO.b, 90)
	surface.DrawOutlinedRect(x + 13, y + 13, w - 26, h - 26, 1)
	for _, p in ipairs({{x + 13, y + 13}, {x + w - 13, y + 13}, {x + 13, y + h - 13}, {x + w - 13, y + h - 13}}) do
		draw.RoundedBox(5, p[1] - 5, p[2] - 5, 10, 10, Color(70, 44, 20))
		draw.RoundedBox(4, p[1] - 4, p[2] - 4, 8, 8, ORO)
	end
end

local Caja = C.Caja

function C.Bola(i, x, y, tam, alfa)
	surface.SetMaterial(C.Cartel("b" .. i))
	surface.SetDrawColor(255, 255, 255, alfa or 255)
	surface.DrawTexturedRect(x, y, tam, tam)
end

local PANEL = {}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)
	self.nace, self.vuelta, self.suave, self.zonas = RealTime(), Angle(), Angle(), {}
	self.inclina, self.cerca, self.mando = 0, 0, 0
end

function PANEL:Libre(v) return C.Toca(v, self.a) and v.bolas[0] != nil and v.mira != nil end

function PANEL:Avisa(v, ya)
	local m = v.mira
	local dice = string.format("%.3f %.2f %.2f %.2f", m[1], m[2], m[3], m[4])
	if (!ya and (dice == self.dicho and RealTime() - self.mando < .5 or RealTime() - self.mando < .07)) then return end
	self.dicho, self.mando = dice, RealTime()

	net.Start("pool_apunta", true)
		for i = 1, 4 do net.WriteFloat(m[i]) end
	net.SendToServer()
end

function PANEL:Think()
	local mesa, a = M.Mesa(LocalPlayer())
	if (mesa != self.mesa or !LocalPlayer():Alive()) then self:Remove() return end
	self.a = a

	if (self.gira and !input.IsMouseDown(self.gira[3])) then self.gira = nil end

	local v = C.vistas[mesa:EntIndex()]
	if (!v) then return end

	local toca = C.Toca(v, a)
	if (toca and (!self.tocaba or !v.mira)) then
		if (!system.HasFocus()) then surface.PlaySound("pool_bar/turno.wav") end
		self.pone, self.elige, self.carga, self.arrastra = v.e.mano != nil, nil, nil, nil
		local b = v.bolas[0]
		local ang = v.mira and v.mira[1] or 0
		if (b) then
			local cerca, meta = math.huge
			for i, p in pairs(v.bolas) do
				local d = (p[1] - b[1]) ^ 2 + (p[2] - b[2]) ^ 2
				if (i != 0 and d < cerca and R.Vale(C.Mesa(v), a, i)) then cerca, meta = d, p end
			end
			if (v.e.saque) then ang = 0 elseif (meta) then ang = math.deg(math.atan2(meta[2] - b[2], meta[1] - b[1])) end
		end
		v.mira = {ang, 0, 0, 0}
	end
	self.tocaba = toca

	if (!toca) then
		self.pone, self.carga, self.arrastra, self.efecto, self.frota = nil, nil, nil, nil, nil
		return
	end

	if (v.e.vence) then
		local x = math.ceil(v.e.vence - CurTime())
		if (x > 0 and x < 6 and x != self.segundo) then
			self.segundo = x
			surface.PlaySound("pool_bar/reloj" .. x % 2 + 1 .. ".wav")
		end
	end

	if (!self:Libre(v)) then return end
	local m, x, y = v.mira, self:CursorPos()
	local fino = input.IsShiftDown()

	if (self.carga) then
		m[2] = math.Clamp((y - self.carga) / (430 * ScrH() / 1080), 0, 1)
		if (!input.IsMouseDown(MOUSE_LEFT)) then self:Tira(v) end
	elseif (self.efecto) then
		local r = self.efecto[3]
		local lado, alto = (x - self.efecto[1]) / r * .5, (self.efecto[2] - y) / r * .5
		local largo = math.sqrt(lado * lado + alto * alto)
		if (largo > .5) then lado, alto = lado / largo * .5, alto / largo * .5 end
		if (largo < .04) then lado, alto = 0, 0 end
		m[3], m[4] = lado, alto
		if (!input.IsMouseDown(MOUSE_LEFT)) then self.efecto = nil surface.PlaySound("pool_bar/tiza.wav") end
	elseif (self.frota) then
		local f = self.frota
		x, y = math.Clamp(x, f.x, f.x + f.w), math.Clamp(y, f.y, f.y + f.h)
		f.va = f.va + math.abs(x - f.mx) + math.abs(y - f.my)
		f.mx, f.my = x, y
		if (f.va > f.w * .3 and RealTime() - f.t > .1) then
			f.va, f.t = 0, RealTime()
			C.Pide("tiza")
		end
		if (!input.IsMouseDown(MOUSE_LEFT) or v.e.tiza[self.a] >= 1) then self.frota = nil end
	elseif (self.arrastra) then
		if (!input.IsMouseDown(MOUSE_LEFT)) then
			self.arrastra = nil
		elseif (self.modo == "tiro") then
			m[1] = m[1] - (x - self.arrastra) * (fino and .012 or .11)
			self.arrastra = x
		elseif (self.punto) then
			local b = v.bolas[0]
			if ((self.punto.x - b[1]) ^ 2 + (self.punto.y - b[2]) ^ 2 > 2) then m[1] = math.deg(math.atan2(self.punto.y - b[2], self.punto.x - b[1])) end
		end
	end

	m[1] = math.NormalizeAngle(m[1] + ((Tecla(KEY_A) and 1 or 0) - (Tecla(KEY_D) and 1 or 0)) * FrameTime() * (fino and .8 or 6))
	if (!self.pone) then self:Avisa(v) end
end

function PANEL:Tira(v)
	local m = v.mira
	self.carga = nil
	if (m[2] < .04) then m[2] = 0 return end

	local b, x = v.bolas[0], {m[1], m[2], m[3], m[4], self:Tronera(v)}
	if (v.e.mano) then x[6], x[7] = b[1], b[2] end
	C.Pide("tira", x)
	self.elige = nil
	v.e.rueda = true
end

function PANEL:Tronera(v)
	if (self.elige) then return self.elige end
	local b, dx, dy, t, i = C.Guia(v, self.a)
	if (i) then
		local c = v.bolas[i]
		return (R.Tronera(c[1], c[2], c[1] - b[1] - dx * t, c[2] - b[2] - dy * t))
	end
	return (R.Tronera(b[1], b[2], dx, dy))
end

function PANEL:Apunta(v, mesa)
	self.punto, self.boca = nil, nil
	if (self.capa or self.gira or vgui.GetHoveredPanel() != self) then return end

	local mx, my = self:CursorPos()
	local pos, ang = C.camara.pos, C.camara.ang
	local f, d, u = ang:Forward(), ang:Right(), ang:Up()
	local medio, borde = (pos + f * 100):ToScreen(), (pos + f * 100 + d * 20 + u * 20):ToScreen()
	local rayo = f + d * (mx - medio.x) / (borde.x - medio.x) * .2 + u * (my - medio.y) / (borde.y - medio.y) * .2

	local o = mesa:WorldToLocal(pos)
	local r = mesa:WorldToLocal(pos + rayo) - o
	if (r.z > -.01) then return end

	local p = o + r * ((M.ALTO + F.R - o.z) / r.z)
	self.punto = p

	if (self.pone and C.Toca(v, self.a) and v.bolas[0]) then
		local x, y = math.Clamp(p.x, F.R - F.L, v.e.mano == "cabecera" and -R.PIE or F.L - F.R), math.Clamp(p.y, F.R - F.W, F.W - F.R)
		x, y = F.Redondo(x), F.Redondo(y)
		self.mal = !F.Libre(v.bolas, x, y, 0)
		v.bolas[0] = {x, y}
		return
	end

	if (!R.EnOcho(C.Mesa(v), self.a) or self:Encima(mx, my)) then return end
	for k, h in ipairs(F.HOYOS) do
		if ((h[1] - p.x) ^ 2 + (h[2] - p.y) ^ 2 < 20) then self.boca = k end
	end
end

function PANEL:Encima(mx, my)
	for _, z in ipairs(self.zonas) do if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then return true end end
end

function PANEL:Zona(x, y, w, h, Hace)
	if (self.tapado) then return false end
	local mx, my = self:CursorPos()
	table.insert(self.zonas, {x, y, w, h, Hace})
	return mx >= x and mx < x + w and my >= y and my < y + h
end

function PANEL:Boton(x, y, w, h, texto, color, Hace, apagado, fuente)
	local encima = !apagado and self:Zona(x, y, w, h, function() surface.PlaySound("pool_bar/toca.wav") Hace() end)
	local r = math.Round(math.min(h * .2, 12))

	if (encima) then y = y - 2 end

	draw.RoundedBox(r, x + 2, y + 4, w, h, Color(0, 0, 0, 110))
	draw.RoundedBox(r, x, y, w, h, apagado and Color(96, 74, 48) or encima and Color(255, 222, 146) or ORO)
	draw.RoundedBox(r - 1, x + 2, y + 2, w - 4, h - 4, encima and Color(math.min(color.r * 1.35, 255), math.min(color.g * 1.35, 255), math.min(color.b * 1.35, 255)) or apagado and Color(color.r * .6, color.g * .6, color.b * .6) or color)
	surface.SetDrawColor(255, 255, 255, apagado and 10 or 34)
	surface.DrawRect(x + r, y + 3, w - r * 2, 1)

	fuente = fuente or "pool_boton"
	surface.SetFont(fuente)
	if (surface.GetTextSize(texto) > w - 12) then
		fuente = fuente == "pool_boton" and "pool_texto" or "pool_chico"
		surface.SetFont(fuente)
		if (surface.GetTextSize(texto) > w - 8) then fuente = "pool_chico" end
	end

	draw.SimpleText(texto, fuente, x + w / 2 + 1, y + h / 2 + 1, Color(0, 0, 0, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(texto, fuente, x + w / 2, y + h / 2, apagado and ColorAlpha(CREMA, 110) or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return encima
end

function PANEL:OnMousePressed(boton)
	local mx, my = self:CursorPos()

	if (boton == MOUSE_RIGHT) then self.gira = {mx, my, MOUSE_RIGHT} return end
	if (boton == MOUSE_MIDDLE) then self.vuelta, self.inclina = Angle(), 0 return end
	if (boton != MOUSE_LEFT) then return end

	for i = #self.zonas, 1, -1 do
		local z = self.zonas[i]
		if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then z[5]() return end
	end

	local v = C.vistas[self.mesa:EntIndex()]
	if (!v or self.capa) then return end
	if (!self:Libre(v)) then self.gira = {mx, my, MOUSE_LEFT} return end

	if (self.pone) then
		if (self.mal or !self.punto) then return end
		self.pone = nil
		local b = v.bolas[0]
		C.Pide("bola", {b[1], b[2]})
		C.Suena(self.mesa, "toque1", .5, 90, Vector(b[1], b[2], M.ALTO))
	elseif (self.boca) then
		self.elige = self.boca
		surface.PlaySound("pool_bar/toca.wav")
	else
		self.arrastra = mx
	end
end

function PANEL:OnMouseWheeled(d) self.inclina = math.Clamp(self.inclina + d * .2, -.35, 1) end

function PANEL:Abre(capa) self.capa, self.arrastra = capa, nil end
function PANEL:Cierra() self.capa = nil end

function PANEL:Tarjeta(v, a, x, y, k)
	local e, s = v.e, v.e.s[a]
	if (!s) then return end

	local w, h = 420 * k, (e.juego == "9" and 70 or 112) * k
	if (a == self.a) then y = y - h end

	local toca = e.fase == "juega" and e.turno == a
	Caja(x, y, w, h, toca and ORO or nil)

	draw.SimpleText(s.nombre:sub(1, 20), "pool_boton", x + 18 * k, y + 27 * k, CREMA, IZQ, MED)
	draw.SimpleText(e.puntos[a], "pool_grande", x + w - 22 * k, y + 28 * k, ORO, DER, MED)

	local g, m = C.Grupo(v, a), C.Mesa(v)
	local abajo
	if (s.ido) then abajo = T("ausente", math.max(math.ceil(s.ido - CurTime()), 0) .. " s")
	elseif (s.maquina) then abajo = T("maquina") .. "  ·  " .. T("nivel" .. s.nivel) end

	if (e.juego == "8" and e.fase != "sala") then
		local tipo = g and (e.fase == "juega" and R.Quedan(m.bolas, g) == 0 and T("va_ocho") or T(g == 1 and "lisas" or "rayadas")) or T("abierta")
		abajo = abajo and abajo .. "  ·  " .. tipo or tipo
		for n = 1, 7 do
			local px = x + (16 + (n - 1) * 44) * k
			if (g) then
				local i = g == 1 and n or n + 8
				if (C.Hay(v, i)) then C.Bola(i, px, y + 66 * k, 38 * k) else draw.RoundedBox(19 * k, px + 2, y + 68 * k, 34 * k, 34 * k, HUECO) end
			else
				draw.RoundedBox(19 * k, px + 2, y + 68 * k, 34 * k, 34 * k, HUECO)
			end
		end
		draw.RoundedBox(20 * k, x + w - 57 * k, y + 65 * k, 40 * k, 40 * k, Color(120, 84, 44))
		C.Bola(8, x + w - 56 * k, y + 66 * k, 38 * k, g and R.Quedan(m.bolas, g) == 0 and 255 or 90)
	end
	if (abajo) then draw.SimpleText(abajo, "pool_chico", x + 18 * k, y + 51 * k, s.ido and Color(255, 140, 120) or SUAVE, IZQ, MED) end

	if (toca and e.vence and !v.sim) then
		local queda = math.max(e.vence - CurTime(), 0)
		local total = tonumber(e.cfg.reloj) or 60
		local poco = queda < 10
		draw.RoundedBox(4, x + 10 * k, y + h - 7 * k, w - 20 * k, 5 * k, HUECO)
		draw.RoundedBox(4, x + 10 * k, y + h - 7 * k, (w - 20 * k) * math.Clamp(queda / total, 0, 1), 5 * k, poco and NEON or ORO)
		draw.SimpleText(math.ceil(queda), "pool_reloj", x + w + 16 * k, y + h / 2, poco and NEON or CREMA, IZQ, MED)
	end
end

function PANEL:Botones(v, a, k)
	local W, e = ScrW(), v.e
	local x, w, h, y = W - 266 * k, 242 * k, 42 * k, 18 * k
	local juega = e.fase == "juega"

	local function Uno(texto, Hace, color, apagado)
		self:Boton(x, y, w, h, texto, color or GRIS, Hace, apagado, "pool_texto")
		y = y + h + 8 * k
	end

	Uno(T("levantarse"), function() if (juega) then self:Abre("salir") else C.Pide("salir") end end)
	Uno(T("reglas"), function() self:Abre("reglas") end)

	for _, i in ipairs(C.IDIOMAS) do
		if (i[1] == C.Idioma()) then
			Uno("      " .. i[2], function() self:Abre("idioma") end)
			C.Bandera(i[3], x + 18 * k, y - h / 2 - 8 * k - 9 * k, 27 * k)
		end
	end

	if (!juega) then return end

	Uno(T(ARRIBA:GetBool() and "ojos" or "arriba"), C.CambiaVista)
	if (e.mano and self:Libre(v)) then Uno(T("mover"), function() self.pone = true end, VERDE, self.pone) end
	Uno(T("rendirse"), function() self:Abre("rendirse") end, ROJO)
end

function PANEL:Tiza(queda, x, y, w, h, k)
	local poca = queda < .5
	local f, my = self.frota, y + 40 * k

	Caja(x, y, w, h, (f or poca) and ORO or nil)
	draw.RoundedBox(4, x + 5 * k, my - 13 * k, 52 * k, 26 * k, Color(206, 160, 98))
	draw.RoundedBox(0, x + 52 * k, my - 13 * k, 20 * k, 26 * k, Color(238, 232, 214))
	draw.RoundedBox(6, x + 71 * k, my - 13 * k, 12 * k, 26 * k, Color(Lerp(queda, 96, 58), Lerp(queda, 66, 128), Lerp(queda, 46, 206)))

	local tx, ty, t = f and f.mx or x + w - 32 * k, f and f.my or my, 17 * k
	draw.RoundedBox(4, tx - t + 2, ty - t + 3, t * 2, t * 2, Color(0, 0, 0, 130))
	draw.RoundedBox(4, tx - t, ty - t, t * 2, t * 2, Color(34, 74, 132))
	draw.RoundedBox(4, tx - t + 3 * k, ty - t + 3 * k, t * 2 - 6 * k, t * 2 - 6 * k, Color(70, 136, 208))
	draw.RoundedBox(8 * k, tx - 8 * k, ty - 8 * k, 16 * k, 16 * k, Color(48, 104, 172))

	draw.RoundedBox(4, x + 12 * k, y + h - 20 * k, w - 24 * k, 9 * k, HUECO)
	draw.RoundedBox(4, x + 12 * k, y + h - 20 * k, (w - 24 * k) * queda, 9 * k, poca and NEON or Color(86, 150, 216))
	draw.SimpleTextOutlined(T(poca and "frota" or "tiza"), "pool_texto", x + w / 2, y - 18 * k, poca and ORO or CREMA, MED, MED, 1, Color(0, 0, 0, 200))

	self:Zona(x, y, w, h, function()
		local mx, my = self:CursorPos()
		if (queda < 1) then self.frota = {x = x, y = y, w = w, h = h, mx = mx, my = my, va = 0, t = 0} end
	end)
end

function PANEL:Mando(v, k)
	local W, H, m = ScrW(), ScrH(), v.mira
	local x, y, w, h = 34 * k, H / 2 - 260 * k, 74 * k, 520 * k

	Caja(x, y, w, h, ORO)
	self:Zona(x, y, w, h, function() self.carga = select(2, self:CursorPos()) end)

	local bx, by, bw, bh = x + 24 * k, y + 22 * k, w - 48 * k, h - 44 * k
	draw.RoundedBox(6, bx, by, bw, bh, HUECO)
	for i = 0, 39 do
		local p = i / 39
		if (p < m[2]) then
			surface.SetDrawColor(Lerp(p, 236, 214), Lerp(p, 196, 44), Lerp(p, 92, 30))
			surface.DrawRect(bx + 3, by + 3 + p * (bh - 9), bw - 6, bh / 40 - 2)
		end
	end
	for i = 0, 4 do
		surface.SetDrawColor(ORO.r, ORO.g, ORO.b, 130)
		surface.DrawRect(x + 9 * k, by + i / 4 * (bh - 1), 11 * k, 1)
		surface.DrawRect(x + w - 20 * k, by + i / 4 * (bh - 1), 11 * k, 1)
	end
	local my = by + m[2] * (bh - 14 * k)
	draw.RoundedBox(5, x + 7 * k, my + 2, w - 14 * k, 14 * k, Color(0, 0, 0, 150))
	draw.RoundedBox(5, x + 7 * k, my, w - 14 * k, 14 * k, self.carga and Color(255, 226, 150) or ORO)

	if (self.carga) then
		draw.SimpleTextOutlined(math.Round(m[2] * 100) .. "%", "pool_grande", x + w + 16 * k, my + 7 * k, CREMA, IZQ, MED, 2, Color(0, 0, 0, 200))
	else
		draw.SimpleTextOutlined(T("fuerza"), "pool_texto", x + w / 2, y - 18 * k, CREMA, MED, MED, 1, Color(0, 0, 0, 200))
	end

	local r = 62 * k
	local cx, cy = W - 145 * k, H - 104 * k
	Caja(cx - r - 14 * k, cy - r - 14 * k, r * 2 + 28 * k, r * 2 + 28 * k, self.efecto and ORO or nil)
	C.Bola(0, cx - r, cy - r, r * 2)
	surface.SetDrawColor(60, 40, 24, 70)
	surface.DrawRect(cx - r * .8, cy, r * 1.6, 1)
	surface.DrawRect(cx, cy - r * .8, 1, r * 1.6)
	local px, py, pr = cx + m[3] * 2 * r * .82, cy - m[4] * 2 * r * .82, 11 * k
	draw.RoundedBox(pr, px - pr, py - pr, pr * 2, pr * 2, Color(38, 88, 150))
	draw.RoundedBox(pr - 3, px - pr + 3, py - pr + 3, pr * 2 - 6, pr * 2 - 6, Color(86, 150, 216))
	draw.SimpleTextOutlined(T("efecto"), "pool_texto", cx, cy - r - 32 * k, CREMA, MED, MED, 1, Color(0, 0, 0, 200))
	self:Zona(cx - r, cy - r, r * 2, r * 2, function() self.efecto = {cx, cy, r * .82} end)
	if (v.e.tiza) then self:Tiza(v.e.tiza[self.a], cx - r - 14 * k, cy - r - 146 * k, r * 2 + 28 * k, 96 * k, k) end
end

function PANEL:Arriba(v, a, k)
	local e, W = v.e, ScrW()
	local texto, otro, mio

	if (e.fase == "sala") then texto = T("sala")
	elseif (e.fase == "final") then return
	else
		mio = e.turno == a
		if (mio and !v.sim) then
			texto = T("tu_turno")
			if (self.pone) then otro = T(e.mano == "cabecera" and "pone_linea" or "pone_libre")
			elseif (R.EnOcho(C.Mesa(v), a)) then otro = T("elige_tronera") end
		else
			local quien = v.sim and v.tiro.a or e.turno
			texto = T(e.s[quien] and e.s[quien].maquina and !v.sim and "piensa" or "turno_de", C.Nombre(v, quien))
			if (mio and v.sim and quien == a) then texto = T("tu_tiro") end
		end
	end

	surface.SetFont("pool_boton")
	local w = surface.GetTextSize(texto) + 60 * k
	if (otro) then
		surface.SetFont("pool_texto")
		w = math.max(w, surface.GetTextSize(otro) + 60 * k)
	end
	w = math.max(w, 260 * k)
	Caja(W / 2 - w / 2, 18 * k, w, (otro and 78 or 50) * k, mio and ORO or nil)
	draw.SimpleText(texto, "pool_boton", W / 2, 43 * k, mio and ORO or CREMA, MED, MED)
	if (otro) then draw.SimpleText(otro, "pool_texto", W / 2, 72 * k, CREMA, MED, MED) end

	if (e.juego == "9" and e.fase == "juega") then
		local y, baja = (otro and 104 or 76) * k, R.Baja(v.bolas)
		Caja(W / 2 - 212 * k, y, 424 * k, 54 * k)
		for i = 1, 9 do
			local px = W / 2 + (-204 + (i - 1) * 45.5) * k
			if (i == baja) then draw.RoundedBox(22 * k, px, y + 5 * k, 44 * k, 44 * k, ORO) end
			if (C.Hay(v, i)) then C.Bola(i, px + 3 * k, y + 8 * k, 38 * k) else draw.RoundedBox(17 * k, px + 5 * k, y + 10 * k, 34 * k, 34 * k, HUECO) end
		end
	end
end

local function Salta(va, dura)
	if (va < .14) then return Lerp(va / .14, .3, 1.18), va / .14 end
	if (va < .24) then return Lerp((va - .14) / .1, 1.18, 1), 1 end
	return 1 + (va - .24) * .02, math.Clamp((dura - va) / .3, 0, 1)
end

local function Letrero(nombre, y, va, dura, k)
	if (va < 0 or va > dura) then return end
	local z, alfa = Salta(va, dura)
	surface.SetMaterial(C.Cartel(nombre .. "_" .. C.Idioma()))
	surface.SetDrawColor(255, 255, 255, 255 * alfa)
	surface.DrawTexturedRect(ScrW() / 2 - 480 * k * z, y - 120 * k * z, 960 * k * z, 240 * k * z)
end

function PANEL:Paint(W, H)
	local v = IsValid(self.mesa) and C.vistas[self.mesa:EntIndex()]
	local a = self.a

	self.zonas = {}
	if (!v or !a or !v.e.s[a]) then return end

	local k, e = H / 1080, v.e
	if (e.fase != "juega" and (self.capa == "salir" or self.capa == "rendirse")) then self.capa = nil end

	local fin = v.fin and CurTime() - v.fin
	local grande = self.capa or e.fase == "sala" and "sala" or fin and fin > (e.gana == a and 3.4 or 1.6) and "final"
	self.tapado = self.capa != nil

	self:Arriba(v, a, k)
	if (e.fase != "sala") then
		self:Tarjeta(v, 3 - a, 24 * k, 18 * k, k)
		self:Tarjeta(v, a, 24 * k, H - 24 * k, k)
	end
	self:Botones(v, a, k)
	if (self:Libre(v) and !self.pone) then self:Mando(v, k) end

	if (v.empezo and CurTime() - v.empezo < 14 and e.fase == "juega" and !grande) then
		surface.SetAlphaMultiplier(math.Clamp(14 - (CurTime() - v.empezo), 0, 1))
		draw.SimpleTextOutlined(T("ayuda"), "pool_texto", W / 2, H - 26 * k, CREMA, MED, MED, 1, Color(0, 0, 0, 220))
		surface.SetAlphaMultiplier(1)
	end

	local va = v.aviso and CurTime() - v.aviso.t
	if (va and va < 3 and !grande and !fin) then
		local z, alfa = Salta(va, 3)
		local falta = v.aviso.que:find("^falta")
		local color = falta and NEON or ORO
		local y = H * .27 - (z - 1) * 60 * k
		local arriba = T(falta and "falta" or v.aviso.que == "toca_lisas" and "lisas" or "rayadas")
		local abajo = falta and T(v.aviso.que) .. "  ·  " .. C.Nombre(v, v.aviso.a) or C.Nombre(v, v.aviso.a)
		draw.SimpleTextOutlined(arriba, "pool_titulo2", W / 2, y, ColorAlpha(color, 255 * alfa), MED, MED, 2, Color(0, 0, 0, 230 * alfa))
		draw.SimpleTextOutlined(abajo, "pool_boton", W / 2, y + 48 * k, ColorAlpha(CREMA, 255 * alfa), MED, MED, 1, Color(0, 0, 0, 230 * alfa))
	end

	if (fin and e.gana == a) then Letrero("gana", H * .24, fin - .1, 3.2, k) end

	if (C.nota and RealTime() - C.nota.t < 5) then
		surface.SetFont("pool_boton")
		local w = surface.GetTextSize(C.nota.texto) + 50 * k
		surface.SetAlphaMultiplier(math.Clamp(5 - (RealTime() - C.nota.t), 0, 1))
		draw.RoundedBox(8, W / 2 - w / 2, 80 * k, w, 48 * k, Color(70, 20, 22, 240))
		draw.SimpleText(C.nota.texto, "pool_boton", W / 2, 104 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	end

	self.tapado = false
	if (grande) then
		if (self.capa) then
			surface.SetDrawColor(0, 0, 0, 130)
			surface.DrawRect(0, 0, W, H)
		end
		C.CAPAS[grande](self, v, a, k)
	end
end

vgui.Register("PoolJuego", PANEL, "EditablePanel")

function C.CambiaVista() RunConsoleCommand("pool_arriba", ARRIBA:GetBool() and "0" or "1") end

function C.Cerrar()
	if (IsValid(C.panel)) then C.panel:Remove() end
end

net.Receive("pool_vista", function()
	if (!net.ReadBool()) then C.Cerrar() return end

	timer.Create("pool_abrir", .05, 60, function()
		local mesa, a = M.Mesa(LocalPlayer())
		local v = mesa and C.vistas[mesa:EntIndex()]
		if (!v or !v.e.s[a]) then return end

		timer.Remove("pool_abrir")
		C.Cerrar()
		C.nota = nil
		C.panel = vgui.Create("PoolJuego")
		C.panel.mesa, C.panel.a = mesa, a
		surface.PlaySound("pool_bar/entra.wav")
	end)
end)

net.Receive("pool_aviso", function()
	local texto = T(net.ReadString())

	if (IsValid(C.panel)) then
		C.nota = {texto = texto, t = RealTime()}
	else
		chat.AddText(ORO, "[Pool] ", CREMA, texto)
	end
end)

hook.Add("PlayerBindPress", "pool_bar", function(_, tecla, baja)
	local panel = C.panel
	if (!IsValid(panel)) then return end

	if (baja and tecla:find("+use", 1, true)) then C.CambiaVista() return true end

	if (tecla:find("^slot") or tecla:find("^inv") or tecla:find("+duck", 1, true) or tecla:find("+jump", 1, true)) then return true end
end)

hook.Add("CreateMove", "pool_bar", function(cmd)
	if (IsValid(C.panel)) then
		cmd:ClearMovement()
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)
		cmd:RemoveKey(IN_USE)
	end
end)

