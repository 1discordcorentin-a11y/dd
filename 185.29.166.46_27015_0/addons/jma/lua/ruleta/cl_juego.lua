-- oink.industries
-- lua source: addons/jma/lua/ruleta/cl_juego.lua
local C = RULETA.C
local R = RULETA.R
local T = C.T

local CREMA, ORO, NEGRO = Color(246, 238, 220), Color(214, 170, 92), Color(16, 12, 13)
local FONDO, SUAVE = Color(22, 17, 18, 232), Color(196, 186, 168)
local VERDE, AZUL, ROJO, GRIS = Color(30, 100, 58), Color(32, 70, 122), Color(156, 34, 34), Color(58, 52, 53)

local function Fuentes()
	local k = ScrH() / 1080
	local function F(nombre, tam, peso) surface.CreateFont(nombre, {font = "Roboto", size = math.max(math.Round(tam * k), 11), weight = peso, extended = true, antialias = true}) end

	F("ruleta_boton", 25, 700)
	F("ruleta_texto", 21, 500)
	F("ruleta_chico", 17, 500)
	F("ruleta_grande", 36, 800)
	surface.CreateFont("ruleta_titulo", {font = "Georgia", size = math.Round(34 * k), weight = 800, extended = true, antialias = true})
	surface.CreateFont("ruleta_cartel", {font = "Roboto", size = 38, weight = 700, extended = true, antialias = true})
	surface.CreateFont("ruleta_mundo", {font = "Roboto", size = 70, weight = 800, extended = true, antialias = true})
	surface.CreateFont("ruleta_pizarra", {font = "Roboto", size = 124, weight = 800, extended = true, antialias = true})
	surface.CreateFont("ruleta_globo", {font = "Roboto", size = 40, weight = 800, extended = true, antialias = true})
end

Fuentes()
hook.Add("OnScreenSizeChanged", "ruleta_casino", Fuentes)

function C.Pide(que, x, y)
	net.Start("ruleta_pide")
		net.WriteString(que)
		net.WriteDouble(x or 0)
		net.WriteDouble(y or 0)
	net.SendToServer()
end

C.camara = C.camara or {pos = Vector(), ang = Angle(), fov = 78}

function C.Abierta(mesa) return IsValid(C.panel) and C.panel.mesa == mesa end

local ARRIBA = CreateClientConVar("ruleta_arriba", "1", true, false)
local SIGUE = CreateClientConVar("ruleta_sigue", "1", true, false)
local MANTEL = Vector(-20.5, 6, 30)

local function Tecla(k) return !gui.IsGameUIVisible() and !IsValid(vgui.GetKeyboardFocus()) and input.IsKeyDown(k) end

local function MiraRueda(v)
	if (!SIGUE:GetBool()) then return false end
	local u, va = C.Tiempo(v), C.Pago(v)
	return v.e.fase == "giro" and u > -1.1 or va != nil and va < .3
end

local function Mover(panel, ojos, ang)
	local mesa, c = panel.mesa, C.camara
	local _, a = RULETA.Mesa(LocalPlayer())
	local v = C.vistas[mesa:EntIndex()]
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

	local pos, foco, fov, quieto

	if (MiraRueda(v)) then
		local k = math.Clamp((C.Tiempo(v) - R.CAE + 2) / 2.2, 0, 1)
		k = k * k * (3 - 2 * k)
		local cae = math.Clamp((C.Tiempo(v) - R.TOCA - .5) / .9, 0, 1)
		cae = cae * cae * (3 - 2 * cae)
		pos, foco, fov, quieto = RULETA.RUEDA + LerpVector(k, Vector(-7, 25, 72), Vector(-3, 17, 62)), LerpVector(cae * .75, RULETA.RUEDA + Vector(0, .8, 31), C.Bola(v)), Lerp(cae, Lerp(k, 52, 44), 27), true
	elseif (ARRIBA:GetBool()) then
		pos, foco, fov = LerpVector(panel.cerca, Vector(-20.5, 21, 100), Vector(-20.5, 18, 74)), MANTEL, Lerp(panel.cerca, 71, 60)
	else
		pos = RULETA.Lugar(a, 37.6 - 14 * panel.cerca, 0, 53)
		foco, fov = LerpVector(.5 + .3 * panel.cerca, RULETA.Lugar(a, 0, 0, 30), MANTEL), Lerp(panel.cerca, 88, 66)
	end

	local k = 1 - math.exp(-5.5 * dt)
	panel.pos = LerpVector(k, panel.pos or ojos, mesa:LocalToWorld(pos))
	panel.foco = LerpVector(k, panel.foco or ojos + ang:Forward() * 50, mesa:LocalToWorld(foco))
	panel.fov = Lerp(k, panel.fov or 88, fov)
	panel.libre = Lerp(k, panel.libre or 1, quieto and 0 or 1)

	local mira = (panel.foco - panel.pos):Angle()
	mira:Normalize()
	mira.p = math.Clamp(mira.p + panel.suave.p * panel.libre, -80, 88)
	mira.y = mira.y + panel.suave.y * panel.libre
	mira.r = 0

	c.pos, c.ang, c.fov = panel.pos, mira, panel.fov
end

hook.Add("RenderScene", "ruleta_casino", function(ojos, ang)
	local panel = C.panel
	if (!IsValid(panel) or !IsValid(panel.mesa) or !RULETA.Mesa(LocalPlayer()) or !C.vistas[panel.mesa:EntIndex()]) then return end

	Mover(panel, ojos, ang)
	render.RenderView({origin = C.camara.pos, angles = C.camara.ang, fov = C.camara.fov, x = 0, y = 0, w = ScrW(), h = ScrH(), znear = 2, drawviewmodel = false, drawhud = true, dopostprocess = true})

	return true
end)

hook.Add("HUDShouldDraw", "ruleta_casino", function(que)
	if (IsValid(C.panel) and que != "CHudChat") then return false end
end)

hook.Add("ShouldDrawLocalPlayer", "ruleta_casino", function()
	if (IsValid(C.panel)) then return true end
end)

function C.Apunta(mesa, x, y)
	local c, W, H = C.camara, ScrW(), ScrH()
	local t = math.tan(math.rad(c.fov / 2))
	local dir = c.ang:Forward() + c.ang:Right() * t * (x / W * 2 - 1) - c.ang:Up() * t * H / W * (y / H * 2 - 1)
	local p, d = mesa:WorldToLocal(c.pos), mesa:WorldToLocal(mesa:GetPos() + dir)
	if (d.z > -.01) then return end

	local k = (RULETA.ALTO - p.z) / d.z
	return p.x + d.x * k, p.y + d.y * k
end

local FICHA, BANDERA = {}, {}

local function UI(nombre) return CreateMaterial("ruleta_ui_" .. nombre, "UnlitGeneric", {["$basetexture"] = "models/ruleta_casino/" .. nombre, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1}) end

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
	self.ficha = 2
end

function PANEL:Think()
	local mesa = RULETA.Mesa(LocalPlayer())
	if (mesa != self.mesa or !LocalPlayer():Alive()) then self:Remove() return end

	if (self.gira and !input.IsMouseDown(MOUSE_RIGHT)) then
		local x, y = gui.MousePos()
		if (self.sobre and self.gira.id == self.sobre and math.abs(x - self.gira.x) + math.abs(y - self.gira.y) < 6 and RealTime() - self.gira.t < .4) then C.Pide("saca", self.sobre) end
		self.gira = nil
	end
end

function PANEL:Zona(x, y, w, h, Hace)
	if (self.tapado) then return false end
	local mx, my = self:CursorPos()
	table.insert(self.zonas, {x, y, w, h, Hace})
	return mx >= x and mx < x + w and my >= y and my < y + h
end

function PANEL:Boton(x, y, w, h, texto, color, Hace, apagado, fuente)
	local encima = !apagado and self:Zona(x, y, w, h, function(mx) surface.PlaySound("ruleta_casino/ficha1.wav") Hace(mx) end)
	local r = math.Round(h * .2)

	if (encima) then y = y - 2 end

	draw.RoundedBox(r, x + 2, y + 4, w, h, Color(0, 0, 0, 110))
	draw.RoundedBox(r, x, y, w, h, apagado and Color(96, 82, 62) or encima and Color(255, 218, 140) or ORO)
	draw.RoundedBox(r - 1, x + 2, y + 2, w - 4, h - 4, encima and Color(math.min(color.r * 1.35, 255), math.min(color.g * 1.35, 255), math.min(color.b * 1.35, 255)) or apagado and Color(color.r * .6, color.g * .6, color.b * .6) or color)
	surface.SetDrawColor(255, 255, 255, apagado and 10 or 34)
	surface.DrawRect(x + r, y + 3, w - r * 2, 1)

	fuente = fuente or "ruleta_boton"
	surface.SetFont(fuente)
	local tw = surface.GetTextSize(texto)

	if (tw > w - 12) then
		fuente = fuente == "ruleta_boton" and "ruleta_texto" or "ruleta_chico"
		surface.SetFont(fuente)
		if (surface.GetTextSize(texto) > w - 8) then fuente = "ruleta_chico" end
	end

	draw.SimpleText(texto, fuente, x + w / 2 + 1, y + h / 2 + 1, Color(0, 0, 0, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(texto, fuente, x + w / 2, y + h / 2, apagado and ColorAlpha(CREMA, 110) or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return encima
end

function PANEL:OnMousePressed(boton)
	local mx, my = self:CursorPos()

	if (boton == MOUSE_RIGHT) then self.gira = {mx, my, x = mx, y = my, t = RealTime(), id = self.sobre} return end
	if (boton == MOUSE_MIDDLE) then self.vuelta, self.inclina = Angle(), 0 return end
	if (boton != MOUSE_LEFT) then return end

	for i = #self.zonas, 1, -1 do
		local z = self.zonas[i]
		if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then z[5](mx) return end
	end

	if (self.sobre) then C.Pide("pone", self.sobre, RULETA.VALORES[self.ficha]) end
end

function PANEL:OnMouseWheeled(d) self.gira_rueda = d * .2 end

local function Total(s)
	local t = 0
	for _, b in ipairs(s.b) do t = t + b[2] end
	return t
end

function PANEL:Fichas(v, s, k)
	local W, H, e = ScrW(), ScrH(), v.e
	local puede = e.fase == "apuestas"
	local total = Total(s)
	local valores = {}

	for i, valor in ipairs(RULETA.VALORES) do if (valor <= e.cfg.tope) then valores[#valores + 1] = i end end
	self.ficha = math.min(self.ficha, #valores)

	self.baja = math.Approach(self.baja or 0, MiraRueda(v) and 1 or 0, RealFrameTime() * 3)
	local w, h = 700 * k, 148 * k
	local x, y = W / 2 - w / 2, H - (h + 22 * k) * (1 - self.baja) ^ 2 + 20 * k * self.baja
	Caja(x, y, w, h)
	self:Zona(x, y, w, h, function() end)

	local mx, my = self:CursorPos()
	local paso = math.min(74 * k, (w - 24 * k) / #valores)
	local fx = W / 2 - paso * (#valores - 1) / 2

	for n, i in ipairs(valores) do
		local cx, cy = fx + (n - 1) * paso, y + 46 * k
		local tam = 62 * k
		local encima = !self.tapado and math.abs(mx - cx) < paso / 2 and math.abs(my - cy) < tam / 2 + 6 * k

		self:Zona(cx - paso / 2, cy - tam / 2 - 6 * k, paso, tam + 12 * k, function() self.ficha = i surface.PlaySound("ruleta_casino/ficha1.wav") end)
		self.alza[i] = Lerp(math.min(RealFrameTime() * 14, 1), self.alza[i] or 0, i == self.ficha and 1 or encima and .5 or 0)
		cy = cy - self.alza[i] * 12 * k
		tam = tam * (1 + self.alza[i] * .14)

		if (i == self.ficha) then
			draw.NoTexture()
			surface.SetDrawColor(255, 218, 140)
			local puntos = {}
			for q = 0, 31 do puntos[q + 1] = {x = cx + math.cos(q / 16 * math.pi) * (tam / 2 + 3 * k), y = cy + math.sin(q / 16 * math.pi) * (tam / 2 + 3 * k)} end
			surface.DrawPoly(puntos)
		end

		Moneda(i, cx, cy, tam, (!puede or RULETA.VALORES[i] > (v.mio.hay or 0)) and 110 or 255)
	end

	local bw, by = (w - 60 * k) / 4, y + 92 * k
	local function Uno(n, texto, color, que, apagado) self:Boton(x + 12 * k + (n - 1) * (bw + 12 * k), by, bw, 44 * k, texto, color, function() C.Pide(que) end, apagado or !puede, "ruleta_texto") end

	Uno(1, T("deshacer"), GRIS, "deshacer", !v.mio.atras)
	Uno(2, T("limpiar"), GRIS, "limpiar", total == 0)
	Uno(3, T("repetir") .. (v.mio.antes and "  " .. C.N(v.mio.antes) or ""), VERDE, "repetir", total > 0 or !v.mio.antes)
	Uno(4, T("doblar"), AZUL, "doblar", total == 0)

	local w2, h2 = 300 * k, 104 * k
	Caja(26 * k, H - h2 - 22 * k, w2, h2)
	self:Zona(26 * k, H - h2 - 22 * k, w2, h2, function() end)
	draw.SimpleText(T("tu_plata"), "ruleta_texto", 44 * k, H - 98 * k, SUAVE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(C.Plata(v.mio.hay or 0), "ruleta_boton", 308 * k, H - 98 * k, CREMA, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText(T("apostado"), "ruleta_texto", 44 * k, H - 54 * k, SUAVE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(C.N(total), "ruleta_grande", 308 * k, H - 54 * k, ORO, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

function PANEL:Arriba(v, k)
	local W, e = ScrW(), v.e
	local n = C.Salio(v)
	local w, h = 620 * k, 104 * k
	local x, y = W / 2 - w / 2, 18 * k
	local queda = C.Queda(v)
	local texto = e.fase == "apuestas" and T("apuesten") or n and T("salio", n) .. "  ·  " .. T(R.Color(n)) or T("novamas")

	Caja(x, y, w, h)
	draw.SimpleText(texto, "ruleta_boton", W / 2, y + 26 * k, n and ORO or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if (queda) then
		surface.SetDrawColor(10, 8, 8)
		surface.DrawRect(x + 16 * k, y + 46 * k, w - 32 * k, 5 * k)
		surface.SetDrawColor(queda < 5 and Color(226, 70, 60) or ORO)
		surface.DrawRect(x + 16 * k, y + 46 * k, (w - 32 * k) * math.Clamp(queda / e.cfg.tiempo, 0, 1), 5 * k)
		draw.SimpleText(math.ceil(queda), "ruleta_grande", x + w - 18 * k, y + 24 * k, queda < 5 and Color(240, 96, 84) or ORO, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	end

	local lado = 38 * k
	for i, u in ipairs(e.ultimos) do
		if (i > 14) then break end
		local cx = x + 16 * k + (i - 1) * (w - 32 * k) / 14
		surface.SetAlphaMultiplier(1 - (i - 1) * .045)
		draw.RoundedBox(6, cx, y + 58 * k, lado, 36 * k, R.Color(u) == "negro" and GRIS or C.COLOR[R.Color(u)])
		draw.SimpleText(u, "ruleta_texto", cx + lado / 2, y + 76 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end
	surface.SetAlphaMultiplier(1)

	Caja(26 * k, 18 * k, 270 * k, 48 * k)
	draw.SimpleText(T("hasta", C.N(e.cfg.tope)), "ruleta_texto", 44 * k, 42 * k, ORO, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local ay = 84 * k
	surface.SetAlphaMultiplier(math.Clamp(20 - (RealTime() - self.nace), 0, 1))
	for _, parte in ipairs(string.Explode("   ·   ", T("ayuda"))) do
		draw.SimpleTextOutlined(parte, "ruleta_chico", 30 * k, ay, ColorAlpha(CREMA, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 160))
		ay = ay + 21 * k
	end
	surface.SetAlphaMultiplier(1)
end

function PANEL:Resultado(v, k)
	local queda = C.Queda(v)

	if (queda and queda <= 5) then
		local va = math.ceil(queda) - queda
		local l = 170 * k * (1.16 - .16 * math.min(va * 5, 1))
		draw.RoundedBox(20, 161 * k - l / 2 - 5, ScrH() * .5 - l / 2 - 5, l + 10, l + 10, ORO)
		draw.RoundedBox(16, 161 * k - l / 2, ScrH() * .5 - l / 2, l, l, NEGRO)
		draw.SimpleText(math.ceil(queda), "ruleta_pizarra", 161 * k, ScrH() * .5, queda <= 3 and Color(240, 96, 84) or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local n = C.Salio(v)
	local va = n and C.Tiempo(v) - R.DURA + .4
	if (!va or va > 3.2) then return end

	local z, alfa = C.Salta(va, 3.2)
	local x, y, l = 161 * k, ScrH() * .5, 170 * k * z

	surface.SetAlphaMultiplier(alfa)
	draw.RoundedBox(20, x - l / 2 - 5, y - l / 2 - 5, l + 10, l + 10, ORO)
	draw.RoundedBox(16, x - l / 2, y - l / 2, l, l, C.COLOR[R.Color(n)])
	draw.SimpleText(n, "ruleta_pizarra", x, y, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetAlphaMultiplier(1)
end

function PANEL:Botones(v, k)
	local W, e = ScrW(), v.e
	local yo = LocalPlayer()
	local x, w, h, y = W - 266 * k, 240 * k, 42 * k, 18 * k

	local function Uno(texto, Hace)
		self:Boton(x, y, w, h, texto, GRIS, Hace, false, "ruleta_texto")
		y = y + h + 8 * k
	end

	Uno(T("levantarse"), function()
		local _, a = RULETA.Mesa(yo)
		if (e.fase == "giro" and e.s[a].puesto) then self.capa = "salir" else C.Pide("salir") end
	end)
	Uno(T(ARRIBA:GetBool() and "ojos" or "arriba"), C.CambiaVista)
	Uno(T(SIGUE:GetBool() and "camara_si" or "camara_no"), function() RunConsoleCommand("ruleta_sigue", SIGUE:GetBool() and "0" or "1") end)
	Uno(T("reglas"), function() self.capa = "reglas" end)
	if (e.manda == yo:EntIndex() or e.dueno == yo:EntIndex() or yo:IsAdmin()) then Uno(T("ajustes"), function() self.capa = "ajustes" end) end

	for _, i in ipairs(C.IDIOMAS) do
		if (i[1] == C.Idioma()) then
			Uno("      " .. i[2], function() self.capa = "idioma" end)
			Bandera(i[3], x + 18 * k, y - h / 2 - 8 * k - 9 * k, 27 * k)
		end
	end
end

function PANEL:Apunta(v, s, k)
	self.sobre = nil
	if (self.tapado or v.e.fase != "apuestas" or MiraRueda(v) or self.gira and RealTime() - self.gira.t > .4) then return end

	local mx, my = self:CursorPos()
	for _, z in ipairs(self.zonas) do if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then return end end

	local x, y = C.Apunta(self.mesa, mx, my)
	self.sobre = x and R.En(x, y)
	if (!self.sobre) then return end

	local a = R.APUESTAS[self.sobre]
	local titulo = T("a_" .. a.tipo)
	if (#a.n <= 6) then titulo = titulo .. "  " .. table.concat(a.n, " · ") elseif (a.tipo == "columna" or a.tipo == "docena") then titulo = titulo .. "  " .. a.n[1] .. " – " .. a.n[#a.n] end

	local abajo = T("paga", a.paga) .. (a.limite and "   ·   " .. T("hasta", C.N(a.limite)) or "")
	for _, b in ipairs(s.b) do if (b[1] == self.sobre) then abajo = abajo .. "   ·   " .. T("tenes", C.N(b[2])) end end

	surface.SetFont("ruleta_boton")
	local w = surface.GetTextSize(titulo)
	surface.SetFont("ruleta_texto")
	w = math.max(w, (surface.GetTextSize(abajo))) + 32 * k

	local tx, ty = math.Clamp(mx + 26 * k, 8, ScrW() - w - 8), my - 84 * k
	draw.RoundedBox(8, tx, ty, w, 66 * k, Color(16, 12, 13, 238))
	surface.SetDrawColor(ORO)
	surface.DrawRect(tx + 8, ty + 63 * k, w - 16, 2)
	draw.SimpleText(titulo, "ruleta_boton", tx + 16 * k, ty + 21 * k, CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(abajo, "ruleta_texto", tx + 16 * k, ty + 46 * k, ORO, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	Moneda(self.ficha, mx, my, 40 * k, 200)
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

	self:Boton(x + w / 2 - 90 * k, y + h - 64 * k, 180 * k, 42 * k, T("cerrar"), GRIS, function() self.capa = nil end, false, "ruleta_texto")
end

function CAPAS.salir(self, v, a, k)
	local w, h = 620 * k, 220 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	Tabla(x, y, w, h)
	draw.SimpleText(T("salir"), "ruleta_boton", x + w / 2, y + 48 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(T("salir2"), "ruleta_texto", x + w / 2, y + 88 * k, SUAVE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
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

	local w, h = 760 * k, 342 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	Tabla(x, y, w, h)
	draw.SimpleText(T("ajustes"), "ruleta_titulo", x + w / 2, y + 38 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local bx, bw = x + w - 410 * k, 376 * k

	local function Fila(n, titulo)
		draw.SimpleText(titulo, "ruleta_texto", x + 34 * k, y + (98 + (n - 1) * 58) * k, CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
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
		draw.SimpleText(texto, "ruleta_boton", bx + bw / 2, fy + 22 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	Pasos(1, T("limite"), "tope", RULETA.TOPES, C.N(Va("tope")))
	Pasos(2, T("tiempo"), "tiempo", RULETA.TIEMPOS, T("segundos", Va("tiempo")))

	draw.SimpleText(T("despues"), "ruleta_texto", x + w / 2, y + 218 * k, SUAVE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if (jefe) then self:Boton(x + 34 * k, y + h - 74 * k, 230 * k, 48 * k, T("guardar"), ROJO, function() C.Pide("guardar") end, false, "ruleta_texto") end
	self:Boton(x + w - 234 * k, y + h - 74 * k, 200 * k, 48 * k, T("cerrar"), GRIS, function() self.capa, self.va = nil, nil end, false, "ruleta_texto")
end

local TABLA = {{"a_pleno", 1, "Straight"}, {"a_caballo", 2, "Split"}, {"a_calle", 3, "Street"}, {"a_cuadro", 4, "Corner"}, {"a_seisena", 6, "SixLine"}, {"a_docena", 12, "Dozen"}, {"a_columna", 12, "Column"}, {"simples", 18, "EvenMoney"}}

function CAPAS.reglas(self, v, a, k)
	local w, h = 940 * k, 760 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	Tabla(x, y, w, h)

	surface.SetMaterial(C.Titulo())
	surface.SetDrawColor(255, 255, 255)
	surface.DrawTexturedRect(x + w / 2 - 250 * k, y + 8 * k, 500 * k, 125 * k)

	local ry = y + 146 * k
	for i, f in ipairs(TABLA) do
		if (i % 2 == 1) then draw.RoundedBox(6, x + 36 * k, ry, w - 72 * k, 38 * k, Color(48, 35, 36)) end
		draw.SimpleText(T(f[1]), "ruleta_texto", x + 54 * k, ry + 19 * k, CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		draw.SimpleText(T("numeros") .. ": " .. f[2], "ruleta_texto", x + w - 250 * k, ry + 19 * k, SUAVE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		draw.SimpleText(T("paga", RULETA.Config.Payouts[f[3]]), "ruleta_texto", x + w - 54 * k, ry + 19 * k, ORO, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		ry = ry + 38 * k
	end

	ry = ry + 14 * k
	for _, p in ipairs(C.TEXTO[C.Idioma()].pasos) do ry = ry + Parrafo(p, "ruleta_texto", x + 40 * k, ry, w - 80 * k, CREMA) + 8 * k end

	self:Boton(x + w - 236 * k, y + h - 62 * k, 200 * k, 44 * k, T("cerrar"), GRIS, function() self.capa = nil end, false, "ruleta_texto")
end

function PANEL:Paint(W, H)
	local v = IsValid(self.mesa) and C.vistas[self.mesa:EntIndex()]
	local _, a = RULETA.Mesa(LocalPlayer())

	self.zonas, self.sobre = {}, nil
	local s = v and v.ang and a and v.e.s[a]
	if (!s) then return end

	local k = H / 1080
	self.tapado = self.capa != nil

	self:Arriba(v, k)
	self:Resultado(v, k)
	self:Fichas(v, s, k)
	self:Botones(v, k)
	self:Apunta(v, s, k)

	if (v.gane and CurTime() - v.gane.t < 3) then
		local z, alfa = C.Salta(CurTime() - v.gane.t, 3)
		surface.SetMaterial(C.Cartel("gana_" .. C.Idioma()))
		surface.SetDrawColor(255, 255, 255, 255 * alfa)
		surface.DrawTexturedRect(W / 2 - 440 * k * z, H * .44 - 110 * k * z, 880 * k * z, 220 * k * z)
		draw.SimpleTextOutlined("+" .. C.Plata(v.gane.x), "ruleta_globo", W / 2, H * .44 + 118 * k, Color(255, 226, 150, 255 * alfa), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 220 * alfa))
	end

	if (C.nota and RealTime() - C.nota.t < 5) then
		surface.SetFont("ruleta_boton")
		local w = surface.GetTextSize(C.nota.texto) + 50 * k
		surface.SetAlphaMultiplier(math.Clamp(5 - (RealTime() - C.nota.t), 0, 1))
		draw.RoundedBox(8, W / 2 - w / 2, H - 236 * k, w, 48 * k, Color(70, 20, 22, 240))
		draw.SimpleText(C.nota.texto, "ruleta_boton", W / 2, H - 212 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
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

vgui.Register("RuletaCasino", PANEL, "EditablePanel")

function C.CambiaVista() RunConsoleCommand("ruleta_arriba", ARRIBA:GetBool() and "0" or "1") end

function C.Cerrar()
	if (IsValid(C.panel)) then C.panel:Remove() end
end

net.Receive("ruleta_vista", function()
	if (!net.ReadBool()) then C.Cerrar() return end

	timer.Create("ruleta_abrir", .05, 60, function()
		local mesa, a = RULETA.Mesa(LocalPlayer())
		local v = mesa and C.vistas[mesa:EntIndex()]
		if (!v or !v.e.s[a]) then return end

		timer.Remove("ruleta_abrir")
		C.Cerrar()
		C.nota = nil
		C.panel = vgui.Create("RuletaCasino")
		C.panel.mesa = mesa
		surface.PlaySound("ruleta_casino/entra.wav")
	end)
end)

net.Receive("ruleta_aviso", function()
	local que, x = net.ReadString(), net.ReadDouble()
	local texto = x > 0 and T(que, (que == "tope" or que == "tope_lugar") and C.N(x) or C.Plata(x)) or T(que)

	if (IsValid(C.panel)) then
		C.nota = {texto = texto, t = RealTime()}
	else
		chat.AddText(ORO, "[Roulette] ", CREMA, texto)
	end
end)

hook.Add("PlayerBindPress", "ruleta_casino", function(_, tecla, baja)
	if (!IsValid(C.panel)) then return end

	if (baja and tecla:find("+use", 1, true)) then C.CambiaVista() return true end

	local n = tonumber(tecla:match("^slot(%d)"))
	if (n) then
		if (baja and n > 0) then C.panel.ficha = n end
		return true
	end

	if (tecla:find("^inv") or tecla:find("+use", 1, true) or tecla:find("+jump", 1, true) or tecla:find("+duck", 1, true)) then return true end
end)

hook.Add("CreateMove", "ruleta_casino", function(cmd)
	if (IsValid(C.panel)) then
		cmd:ClearMovement()
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)
		cmd:RemoveKey(IN_USE)
	end
end)

