-- oink.industries
-- lua source: addons/jma/lua/blackjack/cl_juego.lua
local C = BLACKJACK.C
local R = BLACKJACK.R
local T = C.T

local CREMA, ORO, NEGRO = Color(246, 238, 220), Color(214, 170, 92), Color(16, 12, 13)
local FONDO, SUAVE = Color(22, 17, 18, 232), Color(196, 186, 168)
local VERDE, AZUL, ROJO, GRIS = Color(30, 100, 58), Color(32, 70, 122), Color(156, 34, 34), Color(58, 52, 53)

local function Fuentes()
	local k = ScrH() / 1080
	local function F(nombre, tam, peso) surface.CreateFont(nombre, {font = "Roboto", size = math.max(math.Round(tam * k), 11), weight = peso, extended = true, antialias = true}) end

	F("blackjack_boton", 25, 700)
	F("blackjack_texto", 21, 500)
	F("blackjack_chico", 17, 500)
	F("blackjack_grande", 36, 800)
	surface.CreateFont("blackjack_titulo", {font = "Georgia", size = math.Round(34 * k), weight = 800, extended = true, antialias = true})
	surface.CreateFont("blackjack_cartel", {font = "Roboto", size = 38, weight = 700, extended = true, antialias = true})
	surface.CreateFont("blackjack_mundo", {font = "Roboto", size = 70, weight = 800, extended = true, antialias = true})
	surface.CreateFont("blackjack_pizarra", {font = "Roboto", size = 124, weight = 800, extended = true, antialias = true})
	surface.CreateFont("blackjack_mantel", {font = "Times New Roman", size = 88, weight = 800, extended = true, antialias = true})
	surface.CreateFont("blackjack_globo", {font = "Roboto", size = 40, weight = 800, extended = true, antialias = true})
end

Fuentes()
hook.Add("OnScreenSizeChanged", "blackjack_casino", Fuentes)

function C.Pide(que, x)
	net.Start("blackjack_pide")
		net.WriteString(que)
		net.WriteDouble(x or 0)
	net.SendToServer()
end

C.camara = C.camara or {pos = Vector(), ang = Angle(), fov = 78}

function C.Abierta(mesa) return IsValid(C.panel) and C.panel.mesa == mesa end

local ARRIBA = CreateClientConVar("blackjack_arriba", "1", true, false)
local MANTEL = Vector(0, 15, 30)

local function Tecla(k) return !gui.IsGameUIVisible() and !IsValid(vgui.GetKeyboardFocus()) and input.IsKeyDown(k) end

local function Mover(panel, ojos, ang)
	local mesa, c = panel.mesa, C.camara
	local _, a = BLACKJACK.Mesa(LocalPlayer())
	local dt = RealFrameTime()

	panel.inclina = math.Approach(panel.inclina, math.Clamp(panel.inclina + (Tecla(KEY_W) and .1 or 0) - (Tecla(KEY_S) and .1 or 0) + panel.gira_rueda, 0, 1), dt * (panel.gira_rueda != 0 and 100 or 1.6))
	panel.gira_rueda = 0
	panel.vuelta.y = panel.vuelta.y + ((Tecla(KEY_A) and 1 or 0) - (Tecla(KEY_D) and 1 or 0)) * dt * 85

	local x, y = gui.MousePos()
	if (panel.gira) then
		panel.vuelta.y = panel.vuelta.y - (x - panel.gira[1]) * .16
		panel.vuelta.p = panel.vuelta.p + (y - panel.gira[2]) * .14
		panel.gira[1], panel.gira[2] = x, y
	end

	panel.vuelta.y = math.Clamp(panel.vuelta.y, -150, 150)
	panel.vuelta.p = math.Clamp(panel.vuelta.p, -75, 50)
	panel.suave = LerpAngle(1 - math.exp(-14 * dt), panel.suave, panel.vuelta)
	panel.cerca = Lerp(1 - math.exp(-9 * dt), panel.cerca, panel.inclina)

	local pos, foco, fov

	if (ARRIBA:GetBool()) then
		pos, foco, fov = LerpVector(panel.cerca, Vector(0, 46, 94), BLACKJACK.Lugar(a, 30, 0, 74)), LerpVector(panel.cerca, MANTEL, BLACKJACK.Lugar(a, 22, 0, 30)), Lerp(panel.cerca, 68, 56)
	else
		pos = BLACKJACK.Lugar(a, 45.4 - 12 * panel.cerca, 0, 53)
		foco, fov = LerpVector(panel.cerca, LerpVector(.45, BLACKJACK.Lugar(a, 14, 0, 30), Vector(0, 2, 34)), BLACKJACK.Lugar(a, 20, 0, 30)), Lerp(panel.cerca, 84, 62)
	end

	local k = 1 - math.exp(-5.5 * dt)
	panel.pos = LerpVector(k, panel.pos or ojos, mesa:LocalToWorld(pos))
	panel.foco = LerpVector(k, panel.foco or ojos + ang:Forward() * 50, mesa:LocalToWorld(foco))
	panel.fov = Lerp(k, panel.fov or 88, fov)

	local mira = (panel.foco - panel.pos):Angle()
	mira:Normalize()
	mira.p = math.Clamp(mira.p + panel.suave.p, -80, 88)
	mira.y = mira.y + panel.suave.y
	mira.r = 0

	c.pos, c.ang, c.fov = panel.pos, mira, panel.fov
end

hook.Add("RenderScene", "blackjack_casino", function(ojos, ang)
	local panel = C.panel
	if (!IsValid(panel) or !IsValid(panel.mesa) or !BLACKJACK.Mesa(LocalPlayer()) or !C.vistas[panel.mesa:EntIndex()]) then return end

	Mover(panel, ojos, ang)
	render.RenderView({origin = C.camara.pos, angles = C.camara.ang, fov = C.camara.fov, x = 0, y = 0, w = ScrW(), h = ScrH(), znear = 2, drawviewmodel = false, drawhud = true, dopostprocess = true})

	return true
end)

hook.Add("HUDShouldDraw", "blackjack_casino", function(que)
	if (IsValid(C.panel) and que != "CHudChat") then return false end
end)

hook.Add("ShouldDrawLocalPlayer", "blackjack_casino", function()
	if (IsValid(C.panel)) then return true end
end)

local FICHA, BANDERA = {}, {}

local function UI(nombre) return CreateMaterial("blackjack_ui_" .. nombre, "UnlitGeneric", {["$basetexture"] = "models/blackjack_casino/" .. nombre, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1}) end

local function Moneda(i, x, y, tam, luz)
	FICHA[i] = FICHA[i] or UI("f_" .. i)

	local puntos = {}
	for k = 0, 31 do
		local g = k / 32 * math.pi * 2
		puntos[k + 1] = {x = x + math.cos(g) * tam / 2, y = y + math.sin(g) * tam / 2, u = .25 + math.cos(g) * .245, v = .5 + math.sin(g) * .49}
	end

	luz = luz or 255
	surface.SetMaterial(FICHA[i])
	surface.SetDrawColor(luz, luz, luz)
	surface.DrawPoly(puntos)
end

local function Bandera(id, x, y, w)
	BANDERA[id] = BANDERA[id] or Material("flags16/" .. id .. ".png")
	surface.SetMaterial(BANDERA[id])
	surface.SetDrawColor(255, 255, 255)
	surface.DrawTexturedRect(x, y, w, w * 11 / 16)
end

local renglones = {}

local function Parrafo(texto, fuente, x, y, ancho, color)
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

local function Caja(x, y, w, h)
	draw.RoundedBox(8, x + 2, y + 4, w, h, Color(0, 0, 0, 90))
	draw.RoundedBox(8, x, y, w, h, FONDO)
end

local function Tabla(x, y, w, h)
	draw.RoundedBox(14, x + 3, y + 7, w, h, Color(0, 0, 0, 130))
	draw.RoundedBox(14, x, y, w, h, ORO)
	draw.RoundedBox(13, x + 2, y + 2, w - 4, h - 4, NEGRO)
	draw.RoundedBox(11, x + 5, y + 5, w - 10, h - 10, Color(34, 24, 25))
end

local PANEL = {}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)
	self.nace, self.vuelta, self.suave, self.zonas = RealTime(), Angle(), Angle(), {}
	self.inclina, self.cerca, self.gira_rueda, self.alza = 0, 0, 0, {}
end

function PANEL:Think()
	local mesa = BLACKJACK.Mesa(LocalPlayer())
	if (mesa != self.mesa or !LocalPlayer():Alive()) then self:Remove() return end

	if (self.gira and !input.IsMouseDown(MOUSE_RIGHT)) then self.gira = nil end
end

function PANEL:Zona(x, y, w, h, Hace)
	if (self.tapado) then return false end
	local mx, my = self:CursorPos()
	table.insert(self.zonas, {x, y, w, h, Hace})
	return mx >= x and mx < x + w and my >= y and my < y + h
end

function PANEL:Boton(x, y, w, h, texto, color, Hace, apagado, fuente)
	local encima = !apagado and self:Zona(x, y, w, h, function(mx) surface.PlaySound("blackjack_casino/ficha1.wav") Hace(mx) end)
	local r = math.Round(h * .2)

	if (encima) then y = y - 2 end

	draw.RoundedBox(r, x + 2, y + 4, w, h, Color(0, 0, 0, 110))
	draw.RoundedBox(r, x, y, w, h, apagado and Color(96, 82, 62) or encima and Color(255, 218, 140) or ORO)
	draw.RoundedBox(r - 1, x + 2, y + 2, w - 4, h - 4, encima and Color(math.min(color.r * 1.35, 255), math.min(color.g * 1.35, 255), math.min(color.b * 1.35, 255)) or apagado and Color(color.r * .6, color.g * .6, color.b * .6) or color)
	surface.SetDrawColor(255, 255, 255, apagado and 10 or 34)
	surface.DrawRect(x + r, y + 3, w - r * 2, 1)

	fuente = fuente or "blackjack_boton"
	surface.SetFont(fuente)
	local tw = surface.GetTextSize(texto)

	if (tw > w - 12) then
		fuente = fuente == "blackjack_boton" and "blackjack_texto" or "blackjack_chico"
		surface.SetFont(fuente)
		if (surface.GetTextSize(texto) > w - 8) then fuente = "blackjack_chico" end
	end

	draw.SimpleText(texto, fuente, x + w / 2 + 1, y + h / 2 + 1, Color(0, 0, 0, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(texto, fuente, x + w / 2, y + h / 2, apagado and ColorAlpha(CREMA, 110) or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return encima
end

function PANEL:OnMousePressed(boton)
	local mx, my = self:CursorPos()

	if (boton == MOUSE_RIGHT) then self.gira = {mx, my} return end
	if (boton == MOUSE_MIDDLE) then self.vuelta, self.inclina = Angle(), 0 return end
	if (boton != MOUSE_LEFT) then return end

	for i = #self.zonas, 1, -1 do
		local z = self.zonas[i]
		if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then z[5](mx) return end
	end
end

function PANEL:OnMouseWheeled(d) self.gira_rueda = d * .2 end

local function Suena() surface.PlaySound("blackjack_casino/ficha1.wav") end

function PANEL:Valores(e)
	local valores = {}
	for i, valor in ipairs(BLACKJACK.VALORES) do if (valor <= e.cfg.tope) then valores[#valores + 1] = i end end
	return valores
end

function PANEL:Fichas(v, s, k)
	local W, H, e = ScrW(), ScrH(), v.e
	local valores = self:Valores(e)
	local w, h = 700 * k, 148 * k
	local x, y = W / 2 - w / 2, H - h - 22 * k

	Caja(x, y, w, h)

	local mx, my = self:CursorPos()
	local paso = math.min(74 * k, (w - 24 * k) / #valores)
	local fx = W / 2 - paso * (#valores - 1) / 2

	for n, i in ipairs(valores) do
		local cx, cy = fx + (n - 1) * paso, y + 46 * k
		local tam = 62 * k
		local puede = s.x + BLACKJACK.VALORES[i] <= math.min(v.mio.hay or 0, e.cfg.tope)
		local encima = !self.tapado and math.abs(mx - cx) < paso / 2 and math.abs(my - cy) < tam / 2 + 6 * k

		self:Zona(cx - paso / 2, cy - tam / 2 - 6 * k, paso, tam + 12 * k, function() Suena() C.Pide("pone", BLACKJACK.VALORES[i]) end)
		self.alza[i] = Lerp(math.min(RealFrameTime() * 14, 1), self.alza[i] or 0, encima and puede and 1 or 0)
		Moneda(i, cx, cy - self.alza[i] * 8 * k, tam * (1 + self.alza[i] * .1), puede and 255 or 110)
	end

	local bw, by = (w - 60 * k) / 4, y + 92 * k
	local function Uno(n, texto, color, que, apagado) self:Boton(x + 12 * k + (n - 1) * (bw + 12 * k), by, bw, 44 * k, texto, color, function() C.Pide(que) end, apagado, "blackjack_texto") end

	Uno(1, T("deshacer"), GRIS, "deshacer", !v.mio.atras)
	Uno(2, T("limpiar"), GRIS, "limpiar", s.x == 0)
	Uno(3, T("repetir") .. (v.mio.antes and "  " .. C.N(v.mio.antes) or ""), VERDE, "repetir", s.x > 0 or !v.mio.antes)
	Uno(4, T("doblar"), AZUL, "doblar", s.x == 0)
end

local JUGADAS = {{"pide", VERDE}, {"planta", ROJO}, {"dobla", AZUL}, {"divide", Color(112, 62, 128)}}

function PANEL:Jugada(v, s, k)
	local W, H, e = ScrW(), ScrH(), v.e
	local h = e.turno.h
	local m = s.m[h]
	local w, alto = 860 * k, 142 * k
	local x, y = W / 2 - w / 2, H - alto - 22 * k
	local _, total = C.Total(v, m.c)

	Caja(x, y, w, alto)
	draw.SimpleText(T("tu_turno") .. (#s.m > 1 and "  " .. h .. " / " .. #s.m or "") .. (total and "   ·   " .. total or ""), "blackjack_boton", W / 2, y + 28 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local bw = (w - 60 * k) / 4
	for n, j in ipairs(JUGADAS) do
		local puede = R.Puede(s, h, j[1]) and (n < 3 or (v.mio.hay or 0) >= m.x)
		self:Boton(x + 12 * k + (n - 1) * (bw + 12 * k), y + 56 * k, bw, 70 * k, n .. "   " .. T(j[1]), j[2], function() C.Pide(j[1]) end, !puede)
	end
end

function PANEL:Seguro(v, s, k)
	local W, H = ScrW(), ScrH()
	local w, h = 760 * k, 168 * k
	local x, y = W / 2 - w / 2, H - h - 22 * k
	local x2 = math.floor(s.x / 2)

	Caja(x, y, w, h)
	draw.SimpleText(T("seguro"), "blackjack_boton", W / 2, y + 26 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(T("seguro2"), "blackjack_texto", W / 2, y + 58 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	self:Boton(x + 16 * k, y + 84 * k, w / 2 - 24 * k, 66 * k, "1   " .. T("asegurar") .. "  " .. C.N(x2), VERDE, function() C.Pide("seguro", 1) end, (v.mio.hay or 0) < x2)
	self:Boton(x + w / 2 + 8 * k, y + 84 * k, w / 2 - 24 * k, 66 * k, "2   " .. T("sin_seguro"), GRIS, function() C.Pide("seguro", 0) end)
end

function PANEL:Plata(v, s, k)
	local H = ScrH()
	local w, h = 300 * k, 104 * k

	Caja(26 * k, H - h - 22 * k, w, h)
	draw.SimpleText(T("tu_plata"), "blackjack_texto", 44 * k, H - 98 * k, SUAVE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(C.Plata(v.mio.hay or 0), "blackjack_boton", 308 * k, H - 98 * k, CREMA, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText(T("apostado"), "blackjack_texto", 44 * k, H - 54 * k, SUAVE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(C.N(s.puesto or s.x), "blackjack_grande", 308 * k, H - 54 * k, ORO, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function Dice(v, a)
	local e, s = v.e, v.e.s[a]

	if (e.fase == "apuestas") then return T("apuesten") end
	if (e.fase == "reparte") then return T(e.barajo and "barajan" or "reparten") end
	if (e.fase == "seguro") then return T("seguro") end
	if (e.fase == "turnos") then return e.turno.a == a and T("tu_turno") or T("turno_de", C.Nombre(e.s[e.turno.a])), e.turno.a == a end

	local x, _, todas = C.Total(v, e.casa)
	if (e.fase == "casa" or !x) then return T("juega_casa") end

	return todas and R.Natural(e.casa) and T("casa_bj") or x > 21 and T("casa_paso") or T("casa_tiene", x)
end

function PANEL:Arriba(v, a, k)
	local W, e, s = ScrW(), v.e, v.e.s[a]
	local w, h = 620 * k, 88 * k
	local x, y = W / 2 - w / 2, 18 * k
	local queda, total = C.Queda(v)
	local texto, mio = Dice(v, a)
	local abajo, color = nil, SUAVE

	if (e.fase == "pago" and s.puesto) then
		local d = s.gano - s.puesto
		abajo = d > 0 and T("ganaste", C.Plata(d)) or d < 0 and T("perdiste", C.Plata(-d)) or T("recuperas")
		color = d > 0 and Color(120, 230, 130) or d < 0 and Color(240, 110, 100) or CREMA
	elseif (e.fase != "apuestas" and !s.puesto) then
		abajo = T("espera")
	end

	Caja(x, y, w, h)
	draw.SimpleText(texto, "blackjack_boton", W / 2, y + 27 * k, mio and ORO or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if (queda) then
		draw.SimpleText(math.ceil(queda), "blackjack_grande", x + w - 18 * k, y + 26 * k, queda < 5 and Color(240, 96, 84) or ORO, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	if (abajo) then
		draw.SimpleText(abajo, "blackjack_texto", W / 2, y + 62 * k, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	elseif (queda) then
		surface.SetDrawColor(10, 8, 8)
		surface.DrawRect(x + 16 * k, y + 60 * k, w - 32 * k, 6 * k)
		surface.SetDrawColor(queda < 5 and Color(226, 70, 60) or ORO)
		surface.DrawRect(x + 16 * k, y + 60 * k, (w - 32 * k) * math.Clamp(queda / total, 0, 1), 6 * k)
	end

	Caja(26 * k, 18 * k, 270 * k, 48 * k)
	draw.SimpleText(T("hasta", C.N(e.cfg.tope)), "blackjack_texto", 44 * k, 42 * k, ORO, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local ay = 84 * k
	surface.SetAlphaMultiplier(math.Clamp(20 - (RealTime() - self.nace), 0, 1))
	for _, parte in ipairs(string.Explode("   ·   ", T("ayuda"))) do
		draw.SimpleTextOutlined(parte, "blackjack_chico", 30 * k, ay, ColorAlpha(CREMA, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 160))
		ay = ay + 21 * k
	end
	surface.SetAlphaMultiplier(1)
end

function PANEL:Cuenta(v, a, k)
	local queda = C.MeToca(v, a) and C.Queda(v)
	if (!queda or queda > 5) then return end

	local va = math.ceil(queda) - queda
	local l = 150 * k * (1.16 - .16 * math.min(va * 5, 1))
	draw.RoundedBox(20, 161 * k - l / 2 - 5, ScrH() * .5 - l / 2 - 5, l + 10, l + 10, ORO)
	draw.RoundedBox(16, 161 * k - l / 2, ScrH() * .5 - l / 2, l, l, NEGRO)
	draw.SimpleText(math.ceil(queda), "blackjack_pizarra", 161 * k, ScrH() * .5, queda <= 3 and Color(240, 96, 84) or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:Botones(v, k)
	local W, e = ScrW(), v.e
	local yo = LocalPlayer()
	local x, w, h, y = W - 266 * k, 240 * k, 42 * k, 18 * k

	local function Uno(texto, Hace)
		self:Boton(x, y, w, h, texto, GRIS, Hace, false, "blackjack_texto")
		y = y + h + 8 * k
	end

	Uno(T("levantarse"), function()
		local _, a = BLACKJACK.Mesa(yo)
		if (e.fase != "apuestas" and e.fase != "pago" and e.s[a].puesto) then self.capa = "salir" else C.Pide("salir") end
	end)
	Uno(T(ARRIBA:GetBool() and "ojos" or "arriba"), C.CambiaVista)
	Uno(T("reglas"), function() self.capa = "reglas" end)
	if (e.manda == yo:EntIndex() or e.dueno == yo:EntIndex() or yo:IsAdmin()) then Uno(T("ajustes"), function() self.capa = "ajustes" end) end

	for _, i in ipairs(C.IDIOMAS) do
		if (i[1] == C.Idioma()) then
			Uno("      " .. i[2], function() self.capa = "idioma" end)
			Bandera(i[3], x + 18 * k, y - h / 2 - 8 * k - 9 * k, 27 * k)
		end
	end
end

local CAPAS = {}

function CAPAS.idioma(self, v, a, k)
	local w, h = 460 * k, (96 + #C.IDIOMAS * 56) * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	Tabla(x, y, w, h)

	for n, i in ipairs(C.IDIOMAS) do
		local by = y + (24 + (n - 1) * 56) * k
		self:Boton(x + 24 * k, by, w - 48 * k, 48 * k, i[2], i[1] == C.Idioma() and VERDE or GRIS, function() C.CambiaIdioma(i[1]) self.capa = nil end)
		Bandera(i[3], x + 44 * k, by + 13 * k, 32 * k)
	end

	self:Boton(x + w / 2 - 90 * k, y + h - 64 * k, 180 * k, 42 * k, T("cerrar"), GRIS, function() self.capa = nil end, false, "blackjack_texto")
end

function CAPAS.salir(self, v, a, k)
	local w, h = 620 * k, 220 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	Tabla(x, y, w, h)
	draw.SimpleText(T("salir"), "blackjack_boton", x + w / 2, y + 48 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(T("salir2"), "blackjack_texto", x + w / 2, y + 88 * k, SUAVE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	self:Boton(x + 40 * k, y + h - 86 * k, 255 * k, 54 * k, T("me_voy"), ROJO, function() C.Pide("salir") end)
	self:Boton(x + w - 295 * k, y + h - 86 * k, 255 * k, 54 * k, T("me_quedo"), VERDE, function() self.capa = nil end)
end

function CAPAS.ajustes(self, v, a, k)
	local e, c = v.e, v.e.cfg
	local yo = LocalPlayer()
	local jefe = e.dueno == yo:EntIndex() or yo:IsAdmin()
	self.va = self.va or {}

	local function Va(que)
		if (self.va[que] != nil) then return self.va[que] end
		if (e.pide[que] != nil) then return e.pide[que] end
		return c[que]
	end

	local w, h = 760 * k, 400 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	Tabla(x, y, w, h)
	draw.SimpleText(T("ajustes"), "blackjack_titulo", x + w / 2, y + 38 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local bx, bw = x + w - 410 * k, 376 * k

	local function Fila(n, titulo)
		draw.SimpleText(titulo, "blackjack_texto", x + 34 * k, y + (98 + (n - 1) * 58) * k, CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		return y + (76 + (n - 1) * 58) * k
	end

	local function Pasos(n, titulo, que, lista, texto)
		local fy = Fila(n, titulo)
		local function Corre(d)
			self.va[que] = lista[math.Clamp(table.KeyFromValue(lista, Va(que)) + d, 1, #lista)]
			C.Pide(que, self.va[que])
		end

		self:Boton(bx, fy, 50 * k, 44 * k, "<", GRIS, function() Corre(-1) end)
		self:Boton(bx + bw - 50 * k, fy, 50 * k, 44 * k, ">", GRIS, function() Corre(1) end)
		draw.RoundedBox(6, bx + 56 * k, fy, bw - 112 * k, 44 * k, NEGRO)
		draw.SimpleText(texto, "blackjack_boton", bx + bw / 2, fy + 22 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	Pasos(1, T("limite"), "tope", BLACKJACK.TOPES, C.N(Va("tope")))
	Pasos(2, T("tiempo"), "tiempo", BLACKJACK.TIEMPOS, T("segundos", Va("tiempo")))
	Pasos(3, T("turno"), "turno", BLACKJACK.TURNOS, T("segundos", Va("turno")))

	draw.SimpleText(T("despues"), "blackjack_texto", x + w / 2, y + 276 * k, SUAVE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if (jefe) then self:Boton(x + 34 * k, y + h - 74 * k, 230 * k, 48 * k, T("guardar"), ROJO, function() C.Pide("guardar") end, false, "blackjack_texto") end
	self:Boton(x + w - 234 * k, y + h - 74 * k, 200 * k, 48 * k, T("cerrar"), GRIS, function() self.capa, self.va = nil, nil end, false, "blackjack_texto")
end

function CAPAS.reglas(self, v, a, k)
	local w, h = 940 * k, 700 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	local cfg = BLACKJACK.Config
	Tabla(x, y, w, h)

	surface.SetMaterial(C.Titulo())
	surface.SetDrawColor(255, 255, 255)
	surface.DrawTexturedRect(x + w / 2 - 250 * k, y + 8 * k, 500 * k, 125 * k)

	local paga, por = C.Razon(cfg.BlackjackPays)
	local filas = {{T("r_bj"), paga .. " : " .. por}, {T("r_gana"), "1 : 1"}}
	if (cfg.Insurance) then filas[3] = {T("r_seguro"), "2 : 1"} end
	filas[#filas + 1] = {T(cfg.DealerHitsSoft17 and "m_casa2" or "m_casa"), ""}
	filas[#filas + 1] = {T("r_mazos"), cfg.Decks}
	if (cfg.MaxHands > 1) then filas[#filas + 1] = {T("r_manos"), cfg.MaxHands} end

	local ry = y + 146 * k
	for i, f in ipairs(filas) do
		if (i % 2 == 1) then draw.RoundedBox(6, x + 36 * k, ry, w - 72 * k, 38 * k, Color(48, 35, 36)) end
		draw.SimpleText(f[1], "blackjack_texto", x + 54 * k, ry + 19 * k, CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(f[2], "blackjack_boton", x + w - 54 * k, ry + 19 * k, ORO, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		ry = ry + 38 * k
	end

	ry = ry + 18 * k
	for _, p in ipairs(C.TEXTO[C.Idioma()].pasos) do ry = ry + Parrafo(p, "blackjack_texto", x + 40 * k, ry, w - 80 * k, CREMA) + 10 * k end

	self:Boton(x + w - 236 * k, y + h - 62 * k, 200 * k, 44 * k, T("cerrar"), GRIS, function() self.capa = nil end, false, "blackjack_texto")
end

function PANEL:Paint(W, H)
	local v = IsValid(self.mesa) and C.vistas[self.mesa:EntIndex()]
	local _, a = BLACKJACK.Mesa(LocalPlayer())

	self.zonas = {}
	local s = v and a and v.e.s[a]
	if (!s) then return end

	local k = H / 1080
	self.tapado = self.capa != nil

	self:Arriba(v, a, k)
	self:Cuenta(v, a, k)
	self:Plata(v, s, k)
	self:Botones(v, k)

	if (v.e.fase == "apuestas") then
		self:Fichas(v, s, k)
	elseif (v.e.fase == "turnos" and v.e.turno.a == a) then
		self:Jugada(v, s, k)
	elseif (v.e.fase == "seguro" and s.puesto and !s.seguro) then
		self:Seguro(v, s, k)
	end

	if (v.gane and CurTime() - v.gane.t < 3) then
		local z, alfa = C.Salta(CurTime() - v.gane.t, 3)
		surface.SetMaterial(C.Cartel(v.gane.natural and "natural" or "gana_" .. C.Idioma()))
		surface.SetDrawColor(255, 255, 255, 255 * alfa)
		surface.DrawTexturedRect(W / 2 - 440 * k * z, H * .44 - 110 * k * z, 880 * k * z, 220 * k * z)
		draw.SimpleTextOutlined("+" .. C.Plata(v.gane.x), "blackjack_globo", W / 2, H * .44 + 118 * k, Color(255, 226, 150, 255 * alfa), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 220 * alfa))
	end

	if (C.nota and RealTime() - C.nota.t < 5) then
		surface.SetFont("blackjack_boton")
		local w = surface.GetTextSize(C.nota.texto) + 50 * k
		surface.SetAlphaMultiplier(math.Clamp(5 - (RealTime() - C.nota.t), 0, 1))
		draw.RoundedBox(8, W / 2 - w / 2, H - 236 * k, w, 48 * k, Color(70, 20, 22, 240))
		draw.SimpleText(C.nota.texto, "blackjack_boton", W / 2, H - 212 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	end

	if (self.capa) then
		surface.SetDrawColor(0, 0, 0, 120)
		surface.DrawRect(0, 0, W, H)
		self.tapado = false
		CAPAS[self.capa](self, v, a, k)
		self.tapado = true
	end
end

function PANEL:Tecla(n)
	local v, _, a = C.vistas[self.mesa:EntIndex()], BLACKJACK.Mesa(LocalPlayer())
	if (!v or self.capa or !a or !C.MeToca(v, a)) then return end

	if (v.e.fase == "apuestas") then
		local i = self:Valores(v.e)[n]
		if (i) then Suena() C.Pide("pone", BLACKJACK.VALORES[i]) end
	elseif (v.e.fase == "turnos") then
		if (JUGADAS[n]) then Suena() C.Pide(JUGADAS[n][1]) end
	elseif (n < 3) then
		Suena()
		C.Pide("seguro", 2 - n)
	end
end

vgui.Register("BlackjackCasino", PANEL, "EditablePanel")

function C.CambiaVista() RunConsoleCommand("blackjack_arriba", ARRIBA:GetBool() and "0" or "1") end

function C.Cerrar()
	if (IsValid(C.panel)) then C.panel:Remove() end
end

net.Receive("blackjack_vista", function()
	if (!net.ReadBool()) then C.Cerrar() return end

	timer.Create("blackjack_abrir", .05, 60, function()
		local mesa, a = BLACKJACK.Mesa(LocalPlayer())
		local v = mesa and C.vistas[mesa:EntIndex()]
		if (!v or !v.e.s[a]) then return end

		timer.Remove("blackjack_abrir")
		C.Cerrar()
		C.nota = nil
		C.panel = vgui.Create("BlackjackCasino")
		C.panel.mesa = mesa
		surface.PlaySound("blackjack_casino/entra.wav")
	end)
end)

net.Receive("blackjack_aviso", function()
	local que, x = net.ReadString(), net.ReadDouble()
	local texto = x > 0 and T(que, que == "tope" and C.N(x) or C.Plata(x)) or T(que)

	if (IsValid(C.panel)) then
		C.nota = {texto = texto, t = RealTime()}
	else
		chat.AddText(ORO, "[Blackjack] ", CREMA, texto)
	end
end)

hook.Add("PlayerBindPress", "blackjack_casino", function(_, tecla, baja)
	if (!IsValid(C.panel)) then return end

	if (baja and tecla:find("+use", 1, true)) then C.CambiaVista() return true end

	local n = tonumber(tecla:match("^slot(%d)"))
	if (n) then
		if (baja and n > 0) then C.panel:Tecla(n) end
		return true
	end

	if (tecla:find("^inv") or tecla:find("+use", 1, true) or tecla:find("+jump", 1, true) or tecla:find("+duck", 1, true)) then return true end
end)

hook.Add("CreateMove", "blackjack_casino", function(cmd)
	if (IsValid(C.panel)) then
		cmd:ClearMovement()
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)
		cmd:RemoveKey(IN_USE)
	end
end)

