-- oink.industries
-- lua source: addons/jma/lua/poker/cl_juego.lua
local C = POKER.C
local R = POKER.R
local T = C.T

local CREMA, ORO, NEGRO = Color(246, 238, 220), Color(214, 170, 92), Color(16, 12, 13)
local FONDO, SUAVE = Color(22, 17, 18, 232), Color(196, 186, 168)
local VERDE, AZUL, ROJO, GRIS, MARRON = Color(30, 100, 58), Color(32, 70, 122), Color(156, 34, 34), Color(58, 52, 53), Color(150, 100, 24)

local function Fuentes()
	local k = ScrH() / 1080
	local function F(nombre, tam, peso) surface.CreateFont(nombre, {font = "Roboto", size = math.max(math.Round(tam * k), 11), weight = peso, extended = true, antialias = true}) end

	F("poker_boton", 25, 700)
	F("poker_texto", 21, 500)
	F("poker_chico", 17, 500)
	F("poker_grande", 36, 800)
	surface.CreateFont("poker_titulo", {font = "Georgia", size = math.Round(34 * k), weight = 800, extended = true, antialias = true})
	surface.CreateFont("poker_cartel", {font = "Roboto", size = 38, weight = 700, extended = true, antialias = true})
	surface.CreateFont("poker_mundo", {font = "Roboto", size = 70, weight = 800, extended = true, antialias = true})
	surface.CreateFont("poker_globo", {font = "Roboto", size = 40, weight = 800, extended = true, antialias = true})
end

Fuentes()
hook.Add("OnScreenSizeChanged", "poker_texas", Fuentes)

function C.Pide(que, x)
	net.Start("poker_pide")
		net.WriteString(que)
		net.WriteDouble(x or 0)
	net.SendToServer()
end

C.camara = C.camara or {pos = Vector(), ang = Angle(), fov = 78}

function C.Abierta(mesa) return IsValid(C.panel) and C.panel.mesa == mesa end

local ARRIBA = CreateClientConVar("poker_arriba", "0", true, false)

local function Tecla(k) return !gui.IsGameUIVisible() and !IsValid(vgui.GetKeyboardFocus()) and input.IsKeyDown(k) end

local function Mover(panel, ojos, ang)
	local mesa, c = panel.mesa, C.camara
	local _, a = POKER.Mesa(LocalPlayer())
	local dt = RealFrameTime()
	local arriba = ARRIBA:GetBool()

	panel.inclina = math.Approach(panel.inclina, math.Clamp(panel.inclina + (Tecla(KEY_W) and .1 or 0) - (Tecla(KEY_S) and .1 or 0) + panel.rueda, 0, 1), dt * (panel.rueda != 0 and 100 or 1.6))
	panel.rueda = 0
	panel.vuelta.y = panel.vuelta.y + ((Tecla(KEY_A) and 1 or 0) - (Tecla(KEY_D) and 1 or 0)) * dt * 85

	local x, y = gui.MousePos()
	if (panel.gira) then
		panel.vuelta.y = panel.vuelta.y - (x - panel.gira[1]) * .16
		panel.vuelta.p = panel.vuelta.p + (y - panel.gira[2]) * .14
		panel.gira = {x, y}
	end

	panel.vuelta.y = math.Clamp(panel.vuelta.y, -150, 150)
	panel.vuelta.p = math.Clamp(panel.vuelta.p, -75, 50)
	panel.suave = LerpAngle(1 - math.exp(-14 * dt), panel.suave, panel.vuelta)
	panel.cerca = Lerp(1 - math.exp(-9 * dt), panel.cerca, panel.inclina)

	local pos, foco

	if (arriba) then
		local suyo = POKER.Lugar(a, 20, 0, 30)
		local s = suyo.y < -1 and -1 or 1
		pos, foco = LerpVector(panel.cerca, Vector(0, s * 30, 104), Vector(suyo.x * .8, s * 24, 72)), LerpVector(panel.cerca, Vector(0, s * 7, 30), Vector(suyo.x * .8, s * 8, 30))
	else
		pos, foco = POKER.Lugar(a, 37.6 - 15 * panel.cerca, 0, 52.5 - 1.5 * panel.cerca), LerpVector(panel.cerca, POKER.Lugar(a, -14, 0, 35), POKER.Lugar(a, 4, 0, 30))
	end

	pos, foco = mesa:LocalToWorld(pos), mesa:LocalToWorld(foco)

	panel.pos = LerpVector(1 - math.exp(-7 * dt), panel.pos or ojos, pos)
	local mira = (foco - panel.pos):Angle()
	mira:Normalize()
	mira.p = math.Clamp(mira.p + panel.suave.p + (y / ScrH() - .5) * 1.6, -80, 88)
	mira.y = mira.y + panel.suave.y - (x / ScrW() - .5) * 2.4
	mira.r = 0

	local k = math.Clamp((RealTime() - panel.nace) / .6, 0, 1)
	k = k * k * (3 - 2 * k)

	c.pos, c.ang, c.fov = panel.pos, LerpAngle(k, ang, mira), Lerp(panel.cerca, arriba and 72 or 88, arriba and 56 or 64)
end

hook.Add("RenderScene", "poker_texas", function(ojos, ang)
	local panel = C.panel
	if (!IsValid(panel) or !IsValid(panel.mesa) or !POKER.Mesa(LocalPlayer())) then return end

	Mover(panel, ojos, ang)
	render.RenderView({origin = C.camara.pos, angles = C.camara.ang, fov = C.camara.fov, x = 0, y = 0, w = ScrW(), h = ScrH(), znear = 2, drawviewmodel = false, drawhud = true, dopostprocess = true})

	return true
end)

hook.Add("HUDShouldDraw", "poker_texas", function(que)
	if (IsValid(C.panel) and que != "CHudChat") then return false end
end)

hook.Add("ShouldDrawLocalPlayer", "poker_texas", function()
	if (IsValid(C.panel)) then return true end
end)

local function EnPantalla(pos)
	local c = C.camara
	cam.Start3D(c.pos, c.ang, c.fov)
	local p = pos:ToScreen()
	cam.End3D()

	return p.x, p.y, p.visible
end

local FICHA, NAIPE, BANDERA = {}, {}, {}

local function UI(nombre) return CreateMaterial("poker_ui_" .. nombre, "UnlitGeneric", {["$basetexture"] = "models/poker_texas/" .. nombre, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1}) end

local function Naipe(c, x, y, h, apagada)
	NAIPE[c] = NAIPE[c] or UI("c_" .. c)
	local w = math.Round(h * .692)
	local r = math.max(math.Round(h * .045), 2)

	draw.RoundedBox(r, x + 2, y + 3, w, h, Color(0, 0, 0, 120))
	draw.RoundedBox(r, x, y, w, h, apagada and Color(140, 137, 132) or Color(249, 247, 242))
	surface.SetMaterial(NAIPE[c])
	surface.SetDrawColor(apagada and 143 or 255, apagada and 143 or 255, apagada and 143 or 255)
	surface.DrawTexturedRectUV(x + r / 2, y + r / 2, w - r, h - r, .02, .02, .98, .98)
	return w
end

local function Moneda(i, x, y, tam)
	FICHA[i] = FICHA[i] or UI("f_" .. i)

	local puntos = {}
	for k = 0, 31 do
		local g = k / 32 * math.pi * 2
		puntos[k + 1] = {x = x + math.cos(g) * tam / 2, y = y + math.sin(g) * tam / 2, u = .25 + math.cos(g) * .245, v = .5 + math.sin(g) * .49}
	end

	surface.SetMaterial(FICHA[i])
	surface.SetDrawColor(255, 255, 255)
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
	self.nace, self.vuelta, self.suave, self.zonas, self.alza = RealTime(), Angle(), Angle(), {}, {0, 0}
	self.inclina, self.cerca, self.rueda = 0, 0, 0
end

function PANEL:Think()
	local mesa = POKER.Mesa(LocalPlayer())
	if (mesa != self.mesa or !LocalPlayer():Alive()) then self:Remove() return end
	if (self.gira and !input.IsMouseDown(MOUSE_RIGHT)) then self.gira = nil end
	if (self.arrastra) then
		if (input.IsMouseDown(MOUSE_LEFT)) then self.arrastra((self:CursorPos())) else self.arrastra = nil end
	end
end

function PANEL:Zona(x, y, w, h, Hace)
	if (self.tapado) then return false end
	local mx, my = self:CursorPos()
	table.insert(self.zonas, {x, y, w, h, Hace})
	return mx >= x and mx < x + w and my >= y and my < y + h
end

function PANEL:OnMousePressed(boton)
	if (boton == MOUSE_RIGHT) then self.gira = {gui.MousePos()} return end
	if (boton == MOUSE_MIDDLE) then self.vuelta, self.inclina = Angle(), 0 return end
	if (boton != MOUSE_LEFT) then return end

	local mx, my = self:CursorPos()
	for i = #self.zonas, 1, -1 do
		local z = self.zonas[i]
		if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then z[5](mx) return end
	end
end

function PANEL:OnMouseWheeled(d)
	if (self.sobreMonto) then
		self.monto = self.monto + d * self.sobreMonto
	else
		self.rueda = d * .14
	end
end

function PANEL:Boton(x, y, w, h, texto, color, Hace, apagado, fuente)
	local encima = !apagado and self:Zona(x, y, w, h, function(mx) surface.PlaySound("poker_texas/ficha1.wav") Hace(mx) end)
	local r = math.Round(h * .2)

	if (encima) then y = y - 2 end

	draw.RoundedBox(r, x + 2, y + 4, w, h, Color(0, 0, 0, 110))
	draw.RoundedBox(r, x, y, w, h, apagado and Color(96, 82, 62) or encima and Color(255, 218, 140) or ORO)
	draw.RoundedBox(r - 1, x + 2, y + 2, w - 4, h - 4, encima and Color(math.min(color.r * 1.35, 255), math.min(color.g * 1.35, 255), math.min(color.b * 1.35, 255)) or apagado and Color(color.r * .6, color.g * .6, color.b * .6) or color)
	surface.SetDrawColor(255, 255, 255, apagado and 10 or 34)
	surface.DrawRect(x + r, y + 3, w - r * 2, 1)

	fuente = fuente or "poker_boton"
	surface.SetFont(fuente)
	local tw = surface.GetTextSize(texto)

	if (tw > w - 12) then
		fuente = fuente == "poker_boton" and "poker_texto" or "poker_chico"
		surface.SetFont(fuente)
		if (surface.GetTextSize(texto) > w - 8) then fuente = "poker_chico" end
	end

	draw.SimpleText(texto, fuente, x + w / 2 + 1, y + h / 2 + 1, Color(0, 0, 0, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(texto, fuente, x + w / 2, y + h / 2, apagado and ColorAlpha(CREMA, 110) or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return encima
end

function PANEL:Nombres(v, a, k)
	local mesa, e = self.mesa, v.e
	local listo, arriba = CurTime() >= v.sigue, ARRIBA:GetBool()
	local tira = v.mesa[1] and 330 * k or 0

	for b = 1, R.LUGARES do
		local s = e.s[b]

		if (b != a and s) then
			local x, y, ve = EnPantalla(arriba and mesa:LocalToWorld(POKER.Lugar(b, 27, 0, 32)) or C.Cabeza(mesa, v, b))

			if (ve and (arriba or x > -40 and x < ScrW() + 40)) then
				local nombre = C.Nombre(s)
				local abajo = !s.f and T("mirando") or s.des and T("descansa") or C.N(v.f[b] or 0)
				local toca = listo and e.fase == "jugando" and e.turno == b
				local afuera = e.fase == "jugando" and !s.tiene

				surface.SetFont("poker_texto")
				local w = math.Clamp(surface.GetTextSize(nombre), 90 * k, 220 * k) + 34 * k
				local h = 54 * k

				if (arriba) then x, y = math.Clamp(x, w / 2 + 8, ScrW() - w / 2 - 8), y + h / 2 end
				local techo = x - w / 2 < 320 * k and 165 or x + w / 2 > ScrW() - 240 * k and 285 or tira > 0 and math.abs(x - ScrW() / 2) < tira + w / 2 and 270 or 60
				if (!arriba and y - h < techo * k) then local _, pecho = EnPantalla(C.Cabeza(mesa, v, b) - Vector(0, 0, 18)) y = pecho + h end
				y = math.Clamp(y - h, techo * k, ScrH() - (arriba and 200 or 420) * k)
				x = x - w / 2

				if (toca) then draw.RoundedBox(10, x - 3, y - 3, w + 6, h + 6, ColorAlpha(ORO, 170 + 80 * math.sin(RealTime() * 5))) end
				draw.RoundedBox(8, x, y, w, h, FONDO)

				surface.SetAlphaMultiplier(afuera and .5 or 1)
				render.SetScissorRect(x + 6, y, x + w - 6, y + h, true)
				draw.SimpleText(nombre, "poker_texto", x + w / 2, y + 16 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				render.SetScissorRect(0, 0, 0, 0, false)
				draw.SimpleText(abajo, "poker_texto", x + w / 2, y + 38 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
				surface.SetAlphaMultiplier(1)

				if (toca and !s.bot) then
					surface.SetDrawColor(ORO)
					surface.DrawRect(x + 5, y + h - 4, (w - 10) * math.Clamp((e.limite - CurTime()) / POKER.TURNO, 0, 1), 3)
				end

				local mano = C.Mano(v.nombres[b])
				if (mano) then draw.SimpleTextOutlined(mano, "poker_texto", x + w / 2, y + h + 13 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 200)) end

				local g = v.globos[b]
				if (g and CurTime() - g.t < 2) then
					local z, alfa = C.Salta(CurTime() - g.t, 2)
					C.Globo(g, x + w / 2, y + 2 * k, z * k * .9, alfa)
				end
			end
		end
	end
end

function PANEL:Arriba(v, k)
	local W, e = ScrW(), v.e
	local total = v.pozo + (v.viaja or 0)
	for b = 1, R.LUGARES do total = total + (v.b[b] or 0) end

	local laterales = CurTime() >= v.sigue and #e.pozos > 1 and total > 0
	local h = (laterales and 108 + (#e.pozos - 1) * 24 or 108) * k

	Caja(26 * k, 24 * k, 290 * k, h)
	draw.SimpleText(T("pozo"), "poker_texto", 44 * k, 40 * k, SUAVE)
	draw.SimpleText(C.N(total), "poker_grande", 298 * k, 54 * k, ORO, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText(T("ciegas", C.N(e.chica), C.N(e.grande)), "poker_texto", 44 * k, 80 * k, CREMA)
	draw.SimpleText(T(e.cfg.plata and "por_plata" or "sin_plata"), "poker_chico", 44 * k, 106 * k, SUAVE)

	if (laterales) then
		for i = 2, #e.pozos do
			draw.SimpleText(T("lateral"), "poker_chico", 44 * k, (106 + (i - 1) * 24) * k, CREMA)
			draw.SimpleText(C.N(e.pozos[i]), "poker_chico", 298 * k, (106 + (i - 1) * 24) * k, ORO, TEXT_ALIGN_RIGHT)
		end
	end

	local y = 24 * k + h + 14 * k
	surface.SetAlphaMultiplier(math.Clamp(16 - (RealTime() - self.nace), 0, 1))
	for _, parte in ipairs(string.Explode("   ·   ", T("ayuda"))) do
		draw.SimpleTextOutlined(parte, "poker_chico", 30 * k, y, ColorAlpha(CREMA, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 160))
		y = y + 21 * k
	end
	surface.SetAlphaMultiplier(1)

	local n = #v.mesa
	if (n > 0) then
		local alto = 158 * k
		local w = math.Round(alto * .692)
		local x = W / 2 - (5 * w + 4 * 9 * k) / 2

		Caja(x - 12 * k, 14 * k, 5 * w + 60 * k, alto + 22 * k)

		for i = 1, 5 do
			local c = v.mesa[i]
			local cx = x + (i - 1) * (w + 9 * k)

			if (c and CurTime() > c.t + c.dura) then
				local gana = v.cinco and v.cinco[c.c]
				if (gana) then draw.RoundedBox(8, cx - 4, 25 * k - 4, w + 8, alto + 8, Color(255, 200, 80, 200 + 50 * math.sin(CurTime() * 5))) end
				Naipe(c.c, cx, 25 * k, alto, v.cinco and !gana)
			else
				draw.RoundedBox(6, cx, 25 * k, w, alto, Color(255, 255, 255, 10))
			end
		end
	end

	local g = v.aviso
	if (g and CurTime() - g.t < 5) then
		local mano = C.Mano(g.mano)
		local nombre = C.Nombre(e.s[g.a] or nil)
		if (mano and C.Idioma() != "de" and C.Idioma() != "ru") then mano = mano:sub(1, 1):lower() .. mano:sub(2) end
		local texto = mano and T("gana_con", nombre, C.N(g.x), mano) or T("gana", nombre, C.N(g.x))
		local alfa = math.Clamp((CurTime() - g.t) / .2, 0, 1) * math.Clamp((5 - (CurTime() - g.t)) / .4, 0, 1)

		surface.SetFont("poker_boton")
		local w = surface.GetTextSize(texto) + 54 * k
		surface.SetAlphaMultiplier(alfa)
		draw.RoundedBox(8, W / 2 - w / 2, 212 * k, w, 48 * k, FONDO)
		surface.SetDrawColor(ORO)
		surface.DrawRect(W / 2 - w / 2 + 10, 256 * k, w - 20, 2)
		draw.SimpleText(texto, "poker_boton", W / 2, 235 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	end
end

local FOCO, LEJOS = math.tan(math.rad(15)), 40

function PANEL:Cartas(v, a, k)
	local dos = v.cartas[a]
	if (!dos or !v.mio.cartas) then return end

	local W, H = ScrW(), ScrH()
	local px = W / 2 / FOCO / LEJOS
	local alto = 288 * k
	local ancho = alto * .692
	local mx, my = self:CursorPos()
	local luz = 1.32

	cam.Start3D(vector_origin, angle_zero, 30, 0, 0, W, H, 1, 200)
	render.SuppressEngineLighting(true)
	render.SetLightingOrigin(vector_origin)
	render.ResetModelLighting(luz, luz * .985, luz * .95)

	for i = 1, 2 do
		local c = dos[i]

		if ((c.donde == "mano" or c.donde == "vista") and CurTime() >= c.t + (c.donde == "mano" and c.dura or 0)) then
			local llega = c.donde == "mano" and math.Clamp((CurTime() - c.t - c.dura) / .32, 0, 1) or 1
			local x, y = W / 2 + (i - 1.5) * ancho * .92, H - alto * .5 + 34 * k
			local encima = !self.tapado and !self.gira and math.abs(mx - x) < ancho / 2 and my > y - alto / 2 - 20 * k

			self.alza[i] = Lerp(math.min(RealFrameTime() * 14, 1), self.alza[i], encima and 1 or 0)
			y = y - self.alza[i] * 46 * k + (1 - llega) ^ 2 * 200 * k

			local ang = vector_up:AngleEx(Vector(-1, 0, 0))
			ang:RotateAroundAxis(Vector(-1, 0, 0), (i - 1.5) * -8 * (1 - self.alza[i]))
			ang:RotateAroundAxis(vector_up, (1 - llega) ^ 2 * 180)
			C.Carta(v.mio.cartas[i], Vector(LEJOS - i * .15, -(x - W / 2) / px, -(y - H / 2) / px), ang, alto / 5.2 / px)
		end
	end

	render.SuppressEngineLighting(false)
	cam.End3D()

	if (dos[2].donde != "mano" and dos[2].donde != "vista" or CurTime() < dos[2].t + .4) then return end

	local todas = {v.mio.cartas[1], v.mio.cartas[2]}
	for _, c in ipairs(v.mesa) do if (CurTime() > c.t + c.dura) then todas[#todas + 1] = c.c end end

	local id = table.concat(todas, ",")
	if (self.manoDe != id) then self.manoDe, self.mano = id, select(3, R.Mano(todas)) end

	local texto = C.Mano(self.mano)
	surface.SetFont("poker_texto")
	local w = surface.GetTextSize(texto) + 36 * k
	draw.RoundedBox(8, W / 2 - w / 2, H - 306 * k, w, 34 * k, FONDO)
	draw.SimpleText(texto, "poker_texto", W / 2, H - 289 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:Estado(v, a, k)
	local W, H, e = ScrW(), ScrH(), v.e
	local s = e.s[a]
	local listo = CurTime() >= v.sigue
	local toca = listo and v.mio.opciones
	local texto

	if (toca) then texto = T("teca")
	elseif (e.fase == "jugando" and listo and e.turno > 0) then texto = T("juega", C.Nombre(e.s[e.turno]))
	elseif (e.fase == "espera") then
		local hay = 0
		for b = 1, R.LUGARES do if (e.s[b] and (e.s[b].f or 0) > 0 and !e.s[b].des) then hay = hay + 1 end end
		texto = !s.f and T("sinfichas") or s.des and T("descansas") or hay > 1 and T("proxima") or T("esperando")
	end

	if (texto) then
		surface.SetFont("poker_boton")
		local w = surface.GetTextSize(texto) + 56 * k
		local y = H - 366 * k

		if (toca) then draw.RoundedBox(10, W / 2 - w / 2 - 3, y - 3, w + 6, 50 * k + 6, ColorAlpha(ORO, 170 + 80 * math.sin(RealTime() * 5))) end
		draw.RoundedBox(8, W / 2 - w / 2, y, w, 50 * k, FONDO)
		draw.SimpleText(texto, "poker_boton", W / 2, y + 23 * k, toca and Color(255, 218, 140) or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

		if (toca) then
			local queda = math.Clamp((e.limite - CurTime()) / POKER.TURNO, 0, 1)
			surface.SetDrawColor(queda < .25 and Color(226, 70, 60) or ORO)
			surface.DrawRect(W / 2 - w / 2 + 8, y + 44 * k, (w - 16) * queda, 3)
		end
	end

	local g = v.globos[a]
	if (g and CurTime() - g.t < 2) then
		local z, alfa = C.Salta(CurTime() - g.t, 2)
		C.Globo(g, W / 2, H - 378 * k, z * k, alfa)
	end

	local x, y = 26 * k, H - 134 * k
	Caja(x, y, 330 * k, 108 * k)
	draw.SimpleText(T("fichas"), "poker_texto", x + 18 * k, y + 14 * k, SUAVE)
	draw.SimpleText(C.N(v.f[a] or 0), "poker_grande", x + 312 * k, y + 26 * k, ORO, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

	local puede = (s.f or 0) < e.grande * POKER.COMPRA[#POKER.COMPRA] and !(e.fase == "jugando" and s.tiene)
	self:Boton(x + 12 * k, y + 56 * k, 150 * k, 40 * k, T("comprar"), VERDE, function() self.capa, self.miro = "compra", nil end, !puede, "poker_chico")
	self:Boton(x + 168 * k, y + 56 * k, 150 * k, 40 * k, T(s.des and "volver" or "descansar"), s.des and AZUL or GRIS, function() C.Pide("descansar") end, !s.f, "poker_chico")

	if (e.fase == "fin" and s.tiene and !s.m and listo) then
		self:Boton(W / 2 - 130 * k, H - 366 * k, 260 * k, 48 * k, T("mostrar"), AZUL, function() C.Pide("mostrar") end)
	end
end

function PANEL:Jugada(v, a, k)
	local o, e = v.mio.opciones, v.e
	self.sobreMonto = nil

	if (CurTime() < v.sigue or !o) then self.monto = nil return end

	local W, H = ScrW(), ScrH()
	local w = 610 * k
	local x, y = W - w - 26 * k, H - 92 * k
	local bw = (w - 20 * k) / 3

	local function Manda(que, monto)
		C.Pide(que, monto)
		v.mio.opciones = nil
	end

	Caja(x - 14 * k, y - (o.maximo and 140 or 14) * k, w + 28 * k, (o.maximo and 218 or 92) * k)

	self:Boton(x, y, bw, 62 * k, T("novoy"), GRIS, function() Manda("novoy") end, o.falta == 0)

	local todo = o.falta > 0 and o.falta >= (e.s[a].f or 0)
	self:Boton(x + bw + 10 * k, y, bw, 62 * k, o.falta == 0 and T("paso") or todo and T("allin") or T("pago", C.N(o.falta)), o.falta == 0 and AZUL or VERDE, function() Manda("paga") end)

	if (!o.maximo) then
		self:Boton(x + (bw + 10 * k) * 2, y, bw, 62 * k, T("allin"), MARRON, function() end, true)
		return
	end

	self.monto = math.Clamp(self.monto or o.minimo, o.minimo, o.maximo)
	local m = self.monto

	self:Boton(x + (bw + 10 * k) * 2, y, bw, 62 * k, m >= o.maximo and T("allin") or T(e.apuesta == 0 and "apuesto" or "subo", C.N(m)), m >= o.maximo and MARRON or ROJO, function() Manda("sube", m) end)

	local pozo = v.pozo + o.falta
	for b = 1, R.LUGARES do pozo = pozo + (v.b[b] or 0) end

	local ay, aw = y - 126 * k, (w - 30 * k) / 4
	for i, d in ipairs({{"minimo", o.minimo}, {"medio", e.apuesta + pozo / 2}, {"pozo", e.apuesta + pozo}, {"todo", o.maximo}}) do
		self:Boton(x + (i - 1) * (aw + 10 * k), ay, aw, 40 * k, T(d[1]), Color(44, 36, 37), function() self.monto = math.Clamp(math.floor(d[2] / e.chica) * e.chica, o.minimo, o.maximo) end, false, "poker_texto")
	end

	local by, rango = y - 42 * k, math.max(o.maximo - o.minimo, 1)
	local mx, my = self:CursorPos()

	if (!self.tapado and mx > x - 14 * k and my > y - 140 * k) then self.sobreMonto = e.grande end

	local function Lleva(cx)
		local f = math.Clamp((cx - x - 14 * k) / (w - 28 * k), 0, 1)
		self.monto = f >= .995 and o.maximo or f <= .005 and o.minimo or math.Clamp(math.Round((o.minimo + rango * f ^ 2) / e.chica) * e.chica, o.minimo, o.maximo)
	end

	self:Zona(x, by - 22 * k, w, 44 * k, function(cx) Lleva(cx) self.arrastra = Lleva end)

	local f = ((m - o.minimo) / rango) ^ .5
	draw.RoundedBox(5, x + 6 * k, by - 5 * k, w - 12 * k, 10 * k, Color(10, 8, 8))
	draw.RoundedBox(5, x + 6 * k, by - 5 * k, math.max((w - 28 * k) * f + 8 * k, 8), 10 * k, ORO)

	local cual = 1
	for i, valor in ipairs(POKER.VALORES) do if (m >= valor) then cual = i end end
	Moneda(cual, x + 14 * k + (w - 28 * k) * f, by, 44 * k)
end

function PANEL:Botones(v, k)
	local W, e = ScrW(), v.e
	local yo = LocalPlayer()
	local x, w, h, y = W - 236 * k, 210 * k, 42 * k, 24 * k

	local function Uno(texto, Hace)
		self:Boton(x, y, w, h, texto, GRIS, Hace, false, "poker_texto")
		y = y + h + 8 * k
	end

	Uno(T("levantarse"), function()
		local _, a = POKER.Mesa(yo)
		if (e.fase == "jugando" and e.s[a].tiene) then self.capa = "salir" else C.Pide("salir") end
	end)
	Uno(T(ARRIBA:GetBool() and "ojos" or "arriba"), C.CambiaVista)
	Uno(T("reglas"), function() self.capa = "reglas" end)
	if (e.manda == yo:EntIndex() or yo:IsAdmin()) then Uno(T("ajustes"), function() self.capa = "ajustes" end) end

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

	self:Boton(x + w / 2 - 90 * k, y + h - 64 * k, 180 * k, 42 * k, T("cerrar"), GRIS, function() self.capa = nil end, false, "poker_texto")
end

function CAPAS.salir(self, v, a, k)
	local w, h = 620 * k, 220 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	Tabla(x, y, w, h)
	draw.SimpleText(T("salir"), "poker_boton", x + w / 2, y + 48 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(T("salir2"), "poker_texto", x + w / 2, y + 88 * k, SUAVE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	self:Boton(x + 40 * k, y + h - 86 * k, 255 * k, 54 * k, T("me_voy"), ROJO, function() C.Pide("salir") end)
	self:Boton(x + w - 295 * k, y + h - 86 * k, 255 * k, 54 * k, T("me_quedo"), VERDE, function() self.capa = nil end)
end

function CAPAS.compra(self, v, a, k)
	local e, s = v.e, v.e.s[a]
	local w, h = 760 * k, 520 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2 + 30 * k
	local tope = e.grande * POKER.COMPRA[#POKER.COMPRA]
	Tabla(x, y, w, h)

	surface.SetMaterial(C.Cartel("poker"))
	surface.SetDrawColor(255, 255, 255)
	surface.DrawTexturedRect(x + w / 2 - 330 * k, y + 2 * k, 660 * k, 165 * k)

	draw.SimpleText(T("compra"), "poker_titulo", x + w / 2, y + 168 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(T(e.cfg.plata and "compra_plata" or "compra_libre"), "poker_texto", x + w / 2, y + 204 * k, SUAVE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if (e.cfg.plata and v.mio.plata) then draw.SimpleText(T("tenes", C.Plata(v.mio.plata)), "poker_texto", x + w / 2, y + 232 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end

	local bw = (w - 100 * k) / 3

	for i, n in ipairs(POKER.COMPRA) do
		local monto = math.min(n * e.grande, tope - (s.f or 0))
		local bx, by = x + 30 * k + (i - 1) * (bw + 20 * k), y + 256 * k
		local puede = monto > 0 and (!e.cfg.plata or (v.mio.plata or 0) >= monto) and !(e.fase == "jugando" and s.tiene)
		local encima = puede and self:Zona(bx, by, bw, 150 * k, function() C.Pide("compra", n) surface.PlaySound("poker_texas/fichas2.wav") self.capa = nil end)

		draw.RoundedBox(10, bx, by, bw, 150 * k, encima and Color(255, 218, 140) or puede and ORO or Color(80, 68, 54))
		draw.RoundedBox(9, bx + 2, by + 2, bw - 4, 150 * k - 4, encima and Color(70, 48, 40) or Color(46, 33, 33))

		surface.SetAlphaMultiplier(puede and 1 or .4)
		local cual = 1
		for j, valor in ipairs(POKER.VALORES) do if (monto >= valor * 4) then cual = j end end
		for j = i + 1, 1, -1 do Moneda(math.max(cual - (j - 1) % 3, 1), bx + bw / 2 + (j - (i + 2) / 2) * 42 * k, by + 58 * k, 74 * k) end
		draw.SimpleText(e.cfg.plata and C.Plata(monto) or C.N(monto), "poker_boton", bx + bw / 2, by + 122 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	end

	draw.SimpleText(T("ciegas", C.N(e.chica), C.N(e.grande)), "poker_texto", x + 32 * k, y + h - 48 * k, SUAVE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	self:Boton(x + w - 230 * k, y + h - 72 * k, 200 * k, 46 * k, T("mirar"), GRIS, function() self.capa, self.miro = nil, true end, false, "poker_texto")
	if (e.manda == LocalPlayer():EntIndex() or LocalPlayer():IsAdmin()) then self:Boton(x + w - 442 * k, y + h - 72 * k, 200 * k, 46 * k, T("ajustes"), GRIS, function() self.capa = "ajustes" end, false, "poker_texto") end
end

function CAPAS.ajustes(self, v, a, k)
	local e, c = v.e, v.e.cfg
	local yo = LocalPlayer()
	local jefe = e.dueno == yo:EntIndex() or yo:IsAdmin()
	self.va = self.va or {}
	local va = setmetatable({}, {__index = function(_, que)
		if (self.va[que] != nil) then return self.va[que] end
		if (e.pide[que] != nil) then return e.pide[que] end
		return c[que]
	end})
	local w, h = 720 * k, (va.plata and 480 or 452) * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	Tabla(x, y, w, h)
	draw.SimpleText(T("ajustes"), "poker_titulo", x + w / 2, y + 38 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local function Fila(n, titulo) draw.SimpleText(titulo, "poker_texto", x + 34 * k, y + (98 + (n - 1) * 58) * k, CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) return y + (76 + (n - 1) * 58) * k end
	local bx, bw = x + w - 390 * k, 356 * k

	local function Pasos(n, titulo, texto, Va, puede)
		local fy = Fila(n, titulo)
		self:Boton(bx, fy, 50 * k, 44 * k, "<", GRIS, function() Va(-1) end, !puede)
		self:Boton(bx + bw - 50 * k, fy, 50 * k, 44 * k, ">", GRIS, function() Va(1) end, !puede)
		draw.RoundedBox(6, bx + 56 * k, fy, bw - 112 * k, 44 * k, NEGRO)
		draw.SimpleText(texto, "poker_boton", bx + bw / 2, fy + 22 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local fy = Fila(1, T("modo"))
	self:Boton(bx, fy, bw / 2 - 4 * k, 44 * k, T("por_plata"), va.plata and VERDE or GRIS, function() self.va.plata = true C.Pide("plata", 1) end, !e.hay, "poker_texto")
	self:Boton(bx + bw / 2 + 4 * k, fy, bw / 2 - 4 * k, 44 * k, T("sin_plata"), !va.plata and VERDE or GRIS, function() self.va.plata = false C.Pide("plata", 0) end, false, "poker_texto")

	local nivel = va.nivel
	Pasos(2, T("ciega"), C.N(POKER.NIVELES[nivel]) .. " / " .. C.N(POKER.NIVELES[nivel] * 2), function(d)
		self.va.nivel = math.Clamp(nivel + d, 1, #POKER.NIVELES)
		C.Pide("nivel", self.va.nivel)
	end, true)

	local maq = va.maquinas
	Pasos(3, T("maquinas"), va.plata and "-" or maq, function(d)
		self.va.maquinas = math.Clamp(maq + d, 0, 7)
		C.Pide("maquinas", self.va.maquinas)
	end, !va.plata)

	local com = va.comision
	Pasos(4, T("comision"), com .. " %", function(d)
		self.va.comision = POKER.COMISION[math.Clamp(table.KeyFromValue(POKER.COMISION, com) + d, 1, #POKER.COMISION)]
		C.Pide("comision", self.va.comision)
	end, jefe and va.plata)

	draw.SimpleText(T("despues"), "poker_texto", x + w / 2, y + 322 * k, SUAVE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if (va.plata) then draw.SimpleText(T("solo_bots"), "poker_texto", x + w / 2, y + 350 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end
	if (jefe and va.plata and e.cobrado > 0) then draw.SimpleText(T("cobrado", C.Plata(e.cobrado)), "poker_texto", x + w / 2, y + 378 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER) end

	if (jefe) then self:Boton(x + 34 * k, y + h - 74 * k, 230 * k, 48 * k, T("guardar"), ROJO, function() C.Pide("guardar") end, false, "poker_texto") end
	self:Boton(x + w - 234 * k, y + h - 74 * k, 200 * k, 48 * k, T("cerrar"), GRIS, function() self.capa, self.va = nil, nil end, false, "poker_texto")
end

local function N(palo, num) return (palo - 1) * 13 + num - 1 end

local MUESTRA = {
	{N(1, 14), N(1, 13), N(1, 12), N(1, 11), N(1, 10)}, {N(2, 9), N(2, 8), N(2, 7), N(2, 6), N(2, 5)}, {N(1, 8), N(2, 8), N(3, 8), N(4, 8), N(2, 13)}, {N(1, 13), N(2, 13), N(3, 13), N(4, 10), N(2, 10)}, {N(3, 14), N(3, 11), N(3, 8), N(3, 5), N(3, 3)},
	{N(4, 9), N(2, 8), N(1, 7), N(3, 6), N(4, 5)}, {N(1, 12), N(2, 12), N(4, 12), N(3, 9), N(1, 4)}, {N(2, 11), N(4, 11), N(1, 6), N(3, 6), N(2, 14)}, {N(1, 10), N(2, 10), N(3, 13), N(4, 7), N(1, 3)}, {N(2, 14), N(4, 12), N(3, 9), N(1, 6), N(4, 3)}
}
local BRILLA = {5, 5, 4, 5, 5, 5, 3, 4, 2, 1}

function CAPAS.reglas(self, v, a, k)
	local w, h = 1120 * k, 900 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	local t = C.TEXTO[C.Idioma()]
	Tabla(x, y, w, h)
	draw.SimpleText(T("reglas"), "poker_titulo", x + w / 2, y + 38 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local ry = y + 70 * k
	ry = ry + Parrafo(t.pasos[1], "poker_texto", x + 36 * k, ry, w - 72 * k, SUAVE) + 12 * k

	for i = 1, 10 do
		local cx = x + 36 * k + (i > 5 and w / 2 - 14 * k or 0)
		local cy = ry + (i - 1) % 5 * 88 * k

		draw.SimpleText(i, "poker_titulo", cx + 14 * k, cy + 38 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		for j, c in ipairs(MUESTRA[i]) do Naipe(c, cx + 38 * k + (j - 1) * 55 * k, cy, 76 * k, j > BRILLA[i]) end
		Parrafo(t.nombre[11 - i], "poker_boton", cx + 324 * k, cy + 24 * k, w / 2 - 362 * k, CREMA)
	end

	ry = ry + 5 * 88 * k + 10 * k
	surface.SetDrawColor(ORO.r, ORO.g, ORO.b, 90)
	surface.DrawRect(x + 36 * k, ry, w - 72 * k, 1)
	ry = ry + 12 * k

	for i = 2, #t.pasos do ry = ry + Parrafo(t.pasos[i], "poker_texto", x + 36 * k, ry, w - 72 * k, CREMA) + 7 * k end

	self:Boton(x + w - 236 * k, y + h - 62 * k, 200 * k, 44 * k, T("cerrar"), GRIS, function() self.capa = nil end, false, "poker_texto")
end

function PANEL:Paint(W, H)
	local v = IsValid(self.mesa) and C.vistas[self.mesa:EntIndex()]
	local _, a = POKER.Mesa(LocalPlayer())

	self.zonas = {}
	if (!v or !a or !v.e.s[a]) then return end

	local k = H / 1080
	local capa = self.capa or !v.e.s[a].f and !self.miro and v.e.fase != nil and "compra" or nil
	self.tapado = capa != nil

	self:Nombres(v, a, k)
	self:Arriba(v, k)
	self:Estado(v, a, k)
	self:Cartas(v, a, k)
	self:Jugada(v, a, k)
	self:Botones(v, k)

	local c = v.cartel
	if (c and CurTime() - c.t < 1.9) then
		local s, alfa = C.Salta(CurTime() - c.t, 1.9)
		surface.SetMaterial(C.Cartel("allin"))
		surface.SetDrawColor(255, 255, 255, 255 * alfa)
		surface.DrawTexturedRect(W / 2 - 420 * k * s, H * .36 - 105 * k * s, 840 * k * s, 210 * k * s)
	end

	if (v.gane and CurTime() - v.gane < 3) then
		local s, alfa = C.Salta(CurTime() - v.gane, 3)
		surface.SetMaterial(C.Cartel("gana_" .. C.Idioma()))
		surface.SetDrawColor(255, 255, 255, 255 * alfa)
		surface.DrawTexturedRect(W / 2 - 480 * k * s, H * .40 - 120 * k * s, 960 * k * s, 240 * k * s)
	end

	if (C.nota and RealTime() - C.nota.t < 5) then
		surface.SetFont("poker_boton")
		local w = surface.GetTextSize(C.nota.texto) + 50 * k
		surface.SetAlphaMultiplier(math.Clamp(5 - (RealTime() - C.nota.t), 0, 1))
		draw.RoundedBox(8, W / 2 - w / 2, H * .5 - 24 * k, w, 48 * k, Color(70, 20, 22, 240))
		draw.SimpleText(C.nota.texto, "poker_boton", W / 2, H * .5, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	end

	if (capa) then
		surface.SetDrawColor(0, 0, 0, 120)
		surface.DrawRect(0, 0, W, H)
		self.tapado = false
		CAPAS[capa](self, v, a, k)
		self.tapado = true
		if (capa == "compra") then
			self.tapado = false
			self:Botones(v, k)
			self.tapado = true
		end
	end
end

vgui.Register("PokerTexas", PANEL, "EditablePanel")

function C.CambiaVista() RunConsoleCommand("poker_arriba", ARRIBA:GetBool() and "0" or "1") end

function C.Cerrar()
	if (IsValid(C.panel)) then C.panel:Remove() end
end

net.Receive("poker_vista", function()
	if (!net.ReadBool()) then C.Cerrar() return end

	timer.Create("poker_abrir", .05, 60, function()
		local mesa, a = POKER.Mesa(LocalPlayer())
		local v = mesa and C.vistas[mesa:EntIndex()]
		if (!v or !v.e.s[a]) then return end

		timer.Remove("poker_abrir")
		C.Cerrar()
		C.nota = nil
		C.panel = vgui.Create("PokerTexas")
		C.panel.mesa = mesa
		surface.PlaySound("poker_texas/entra.wav")
	end)
end)

net.Receive("poker_aviso", function()
	local que, x = net.ReadString(), net.ReadDouble()
	local texto = x > 0 and T(que, C.Plata(x)) or T(que)

	if (IsValid(C.panel)) then
		C.nota = {texto = texto, t = RealTime()}
	else
		chat.AddText(ORO, "[Texas Hold'em] ", CREMA, texto)
	end
end)

hook.Add("PlayerBindPress", "poker_texas", function(_, tecla, baja)
	if (!IsValid(C.panel)) then return end

	if (baja and tecla:find("+use", 1, true)) then C.CambiaVista() return true end
	if (tecla:find("^slot") or tecla:find("^inv") or tecla:find("+use", 1, true) or tecla:find("+jump", 1, true) or tecla:find("+duck", 1, true)) then return true end
end)

hook.Add("CreateMove", "poker_texas", function(cmd)
	if (IsValid(C.panel)) then
		cmd:ClearMovement()
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)
		cmd:RemoveKey(IN_USE)
	end
end)

