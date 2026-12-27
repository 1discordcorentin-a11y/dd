-- oink.industries
-- lua source: addons/jma/lua/magnate/cl_juego.lua
local M = MAGNATE
local C = M.C
local T = C.T

local CREMA, ORO, NEGRO = Color(246, 238, 220), Color(214, 172, 92), Color(12, 18, 32)
local FONDO, SUAVE = Color(17, 27, 48, 238), Color(176, 184, 200)
local HUECO = Color(52, 62, 86)
local VERDE, AZUL, ROJO, GRIS = Color(32, 112, 68), Color(38, 82, 146), Color(164, 40, 38), Color(48, 60, 86)
C.COLOR = {CREMA = CREMA, ORO = ORO, NEGRO = NEGRO, FONDO = FONDO, SUAVE = SUAVE, VERDE = VERDE, AZUL = AZUL, ROJO = ROJO, GRIS = GRIS}

local function Fuentes()
	local k = ScrH() / 1080
	local function F(nombre, tam, peso) surface.CreateFont(nombre, {font = "Roboto", size = math.max(math.Round(tam * k), 11), weight = peso, extended = true, antialias = true}) end

	F("magnate_boton", 25, 700)
	F("magnate_texto", 21, 500)
	F("magnate_chico", 17, 500)
	F("magnate_grande", 36, 800)
	surface.CreateFont("magnate_titulo", {font = "Georgia", size = math.Round(34 * k), weight = 800, extended = true, antialias = true})
	surface.CreateFont("magnate_carta", {font = "Georgia", size = math.Round(29 * k), weight = 600, extended = true, antialias = true})
	surface.CreateFont("magnate_carta3", {font = "Georgia", size = 34, weight = 600, extended = true, antialias = true})
	surface.CreateFont("magnate_cartel", {font = "Roboto", size = 38, weight = 700, extended = true, antialias = true})
	surface.CreateFont("magnate_mundo", {font = "Roboto", size = 96, weight = 800, extended = true, antialias = true})
	surface.CreateFont("magnate_tablero", {font = "Roboto", size = 62, weight = 800, extended = true, antialias = true})
end

Fuentes()
hook.Add("OnScreenSizeChanged", "magnate_juego", Fuentes)

function C.Pide(que, x)
	net.Start("magnate_pide")
		net.WriteString(que)
		net.WriteString(util.TableToJSON({x}))
	net.SendToServer()
end

function C.Abierta(mesa) return IsValid(C.panel) and C.panel.mesa == mesa end

C.camara = C.camara or {pos = Vector(), ang = Angle(), fov = 78}

local ARRIBA = CreateClientConVar("magnate_arriba", "1", true, false)
local SIGUE = CreateClientConVar("magnate_seguir", "1", true, false)

local function Tecla(k) return !gui.IsGameUIVisible() and !IsValid(vgui.GetKeyboardFocus()) and input.IsKeyDown(k) end

local function Busca(panel, v, a)
	local lado = M.Lado(a)
	if (v.e.fase == "sala" or panel.capa) then return end

	if (SIGUE:GetBool() and C.Rodando(v)) then
		return M.Punto(lado, 0, 25, 58), Vector(0, 0, 31), 56
	end

	local quien, va = C.Anda(v)
	if (!SIGUE:GetBool() and !panel.sigue) then return end
	if (panel.sigue and v.e.j[panel.sigue] and !v.e.j[panel.sigue].quebro) then
		quien, va = panel.sigue, true
	elseif (quien) then
		panel.queda = {quien, CurTime() + .9}
	elseif (panel.queda and CurTime() < panel.queda[2]) then
		quien = panel.queda[1]
	end
	if (!quien) then return end

	local p = C.Ficha(v, quien)
	local afuera = Vector(p.x, p.y, 0)
	local l = math.max(math.abs(p.x), math.abs(p.y), 1)
	afuera = afuera * (1 / l)
	return Vector(p.x, p.y, 0) + afuera * 17 + Vector(0, 0, 48), Vector(p.x, p.y, 32) - afuera * 3, 58
end

local function Mover(panel, ojos, ang)
	local mesa, c = panel.mesa, C.camara
	local v = C.vistas[mesa:EntIndex()]
	local _, a = M.Mesa(LocalPlayer())
	local ya = SysTime()
	local dt = math.min(ya - (panel.antes or ya), .5)
	panel.antes = ya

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

	local pos, foco, fov = Busca(panel, v, a)
	local sigue = pos != nil
	local lado = M.Lado(a)

	if (pos) then
		foco, pos = foco, LerpVector(panel.cerca * .45, pos, foco)
	elseif (ARRIBA:GetBool()) then
		pos, foco, fov = LerpVector(panel.cerca, M.Punto(lado, 0, 38, 105), M.Punto(lado, 0, 34, 58)), LerpVector(panel.cerca, M.Punto(lado, 0, 6, 30), M.Punto(lado, 0, 17, 30)), Lerp(panel.cerca, 60, 60)
	else
		pos = M.Lugar(a, 44.5 - 13 * panel.cerca, 0, 54)
		foco, fov = LerpVector(panel.cerca, LerpVector(.5, M.Lugar(a, 10, 0, 30), Vector(0, 0, 30)), M.Lugar(a, 22, 0, 30)), Lerp(panel.cerca, 80, 64)
	end

	local k = 1 - math.exp((sigue and -6 or -4.6) * dt)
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

hook.Add("RenderScene", "magnate_juego", function(ojos, ang)
	local panel = C.panel
	if (!IsValid(panel) or !IsValid(panel.mesa) or !M.Mesa(LocalPlayer()) or !C.vistas[panel.mesa:EntIndex()]) then return end

	Mover(panel, ojos, ang)
	render.RenderView({origin = C.camara.pos, angles = C.camara.ang, fov = C.camara.fov, x = 0, y = 0, w = ScrW(), h = ScrH(), znear = 2, drawviewmodel = false, drawhud = true, dopostprocess = true})

	return true
end)

hook.Add("HUDShouldDraw", "magnate_juego", function(que)
	if (IsValid(C.panel) and que != "CHudChat") then return false end
end)

hook.Add("ShouldDrawLocalPlayer", "magnate_juego", function()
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

function C.Caja(x, y, w, h, borde)
	draw.RoundedBox(8, x + 2, y + 4, w, h, Color(0, 0, 0, 90))
	if (borde) then draw.RoundedBox(8, x - 2, y - 2, w + 4, h + 4, borde) end
	draw.RoundedBox(8, x, y, w, h, FONDO)
end

function C.Tabla(x, y, w, h)
	draw.RoundedBox(14, x + 3, y + 7, w, h, Color(0, 0, 0, 130))
	draw.RoundedBox(14, x, y, w, h, ORO)
	draw.RoundedBox(13, x + 2, y + 2, w - 4, h - 4, NEGRO)
	draw.RoundedBox(11, x + 5, y + 5, w - 10, h - 10, Color(22, 34, 60))
end

function C.Pieza(v, a, x, y, tam, apagada)
	local s = v.e.s[a]
	local col = M.COLORES[s.ficha]
	draw.RoundedBox(tam / 2, x, y, tam, tam, apagada and Color(60, 62, 70) or col)
	draw.RoundedBox(tam / 2 - 3, x + 3, y + 3, tam - 6, tam - 6, Color(col.r * .35, col.g * .35, col.b * .35))
	surface.SetMaterial(C.Cartel("ficha_" .. M.FICHAS[s.ficha]))
	surface.SetDrawColor(255, 255, 255, apagada and 90 or 255)
	surface.DrawTexturedRect(x - tam * .02, y - tam * .08, tam * 1.04, tam * 1.04)
end

function C.Color10(g)
	if (g <= 8) then return M.CIUDADES[g].color end
	return g == 9 and Color(214, 220, 232) or Color(64, 176, 190)
end

local Caja, Parrafo = C.Caja, C.Parrafo
local PANEL = {}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)
	self.nace, self.vuelta, self.suave, self.zonas = RealTime(), Angle(), Angle(), {}
	self.inclina, self.cerca, self.gira_rueda = 0, 0, 0
end

function PANEL:Think()
	local mesa = M.Mesa(LocalPlayer())
	if (mesa != self.mesa or !LocalPlayer():Alive()) then self:Remove() return end

	local v = C.vistas[mesa:EntIndex()]
	if (self.contra and v and !v.e.trato) then
		self.arma, self.contra = self.contra, nil
		self:Abre("trato")
	end

	if (self.gira and !input.IsMouseDown(MOUSE_RIGHT)) then self.gira = nil end
	if (self.agita and !self.agita.tecla and !input.IsMouseDown(MOUSE_LEFT)) then self:Suelta() end

	if (self.agita and RealTime() > (self.agita.suena or 0)) then
		self.agita.suena = RealTime() + .92
		surface.PlaySound("magnate_juego/cubilete.wav")
	end
end

function PANEL:Agita(tecla)
	local v, _, a = C.vistas[self.mesa:EntIndex()], M.Mesa(LocalPlayer())
	if (self.agita or !v or v.e.fase != "tirar" or v.e.turno != a or v.e.trato or CurTime() < v.e.espera) then return end
	self.agita = {t = RealTime(), tecla = tecla}
end

function PANEL:Fuerza() return self.agita and .5 - .5 * math.cos(math.min(RealTime() - self.agita.t, 40) * 2.4) or 0 end

function PANEL:Suelta()
	if (!self.agita) then return end
	C.Pide("tirar", math.Round(self:Fuerza(), 2))
	self.agita = nil
end

function PANEL:Apunta(mesa)
	self.casilla = nil
	if (self.capa or self.gira or vgui.GetHoveredPanel() != self) then return end

	local mx, my = self:CursorPos()
	for _, z in ipairs(self.zonas) do if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then return end end

	for c = 0, 39 do
		local p, adentro = C.Esquinas(c), true
		local signo

		for i = 1, 4 do
			p[i] = mesa:LocalToWorld(p[i]):ToScreen()
			if (!p[i].visible) then adentro = false end
		end

		for i = 1, 4 do
			local q, r = p[i], p[i % 4 + 1]
			local lado = (r.x - q.x) * (my - q.y) - (r.y - q.y) * (mx - q.x) > 0
			if (signo == nil) then signo = lado elseif (lado != signo) then adentro = false end
		end

		if (adentro) then self.casilla = c return end
	end
end

function PANEL:Zona(x, y, w, h, Hace)
	if (self.tapado) then return false end
	local mx, my = self:CursorPos()
	table.insert(self.zonas, {x, y, w, h, Hace})
	return mx >= x and mx < x + w and my >= y and my < y + h
end

function PANEL:Boton(x, y, w, h, texto, color, Hace, apagado, fuente)
	local encima = !apagado and self:Zona(x, y, w, h, function() surface.PlaySound("magnate_juego/carta1.wav") Hace() end)
	local r = math.Round(math.min(h * .2, 12))

	if (encima) then y = y - 2 end

	draw.RoundedBox(r, x + 2, y + 4, w, h, Color(0, 0, 0, 110))
	draw.RoundedBox(r, x, y, w, h, apagado and Color(90, 84, 70) or encima and Color(255, 222, 146) or ORO)
	draw.RoundedBox(r - 1, x + 2, y + 2, w - 4, h - 4, encima and Color(math.min(color.r * 1.35, 255), math.min(color.g * 1.35, 255), math.min(color.b * 1.35, 255)) or apagado and Color(color.r * .6, color.g * .6, color.b * .6) or color)
	surface.SetDrawColor(255, 255, 255, apagado and 10 or 34)
	surface.DrawRect(x + r, y + 3, w - r * 2, 1)

	fuente = fuente or "magnate_boton"
	surface.SetFont(fuente)
	if (surface.GetTextSize(texto) > w - 12) then
		fuente = fuente == "magnate_boton" and "magnate_texto" or "magnate_chico"
		surface.SetFont(fuente)
		if (surface.GetTextSize(texto) > w - 8) then fuente = "magnate_chico" end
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
		if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then z[5]() return end
	end

	if (self.casilla and M.CASILLAS[self.casilla].g) then
		surface.PlaySound("magnate_juego/carta2.wav")
		self:Abre("titulo", self.casilla)
	end
end

function PANEL:OnMouseWheeled(d) self.gira_rueda = d * .2 end

function PANEL:Abre(capa, x)
	self.vuelve = capa == "titulo" and self.capa == "mias" and "mias" or nil
	self.capa, self.dato = capa, x
end

function PANEL:Cierra()
	self.capa, self.vuelve = self.vuelve, nil
end

function PANEL:Jefe(v)
	for a = 1, M.LUGARES do if (v.e.s[a] and v.e.s[a].ent == v.e.manda) then return a end end
	return M.BANCO
end

function PANEL:Jugadores(v, yo, k)
	local e = v.e
	local w, h, y = 318 * k, 66 * k, 86 * k

	for a = 1, M.LUGARES do
		local s, j = e.s[a], e.j[a]

		if (s) then
			local x = 24 * k
			local toca = e.fase != "sala" and e.fase != "final" and e.turno == a
			local encima = e.fase != "sala" and self:Zona(x, y, w, h, function() self.sigue = self.sigue != a and a or nil surface.PlaySound("magnate_juego/carta1.wav") end)

			Caja(x, y, w, h, toca and ORO or self.sigue == a and Color(120, 170, 230) or encima and Color(90, 104, 136) or nil)
			C.Pieza(v, a, x + 7 * k, y + 7 * k, 52 * k, j and j.quebro)
			draw.SimpleText(s.nombre:sub(1, 18), "magnate_texto", x + 68 * k, y + 20 * k, j and j.quebro and Color(120, 124, 136) or a == yo and ORO or CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

			if (j and j.quebro) then
				draw.SimpleText(T("quebro"), "magnate_texto", x + w - 12 * k, y + 20 * k, Color(200, 90, 84), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			elseif (j) then
				draw.SimpleText(C.Plata(C.Muestra(v, a)), "magnate_boton", x + w - 12 * k, y + 20 * k, Color(140, 222, 150), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)

				local px = x + 68 * k
				for g = 1, 10 do
					local n, total = M.Cuantas(e, a, g), #M.GRUPOS[g]
					for i = 1, total do
						surface.SetDrawColor(i <= n and C.Color10(g) or HUECO)
						surface.DrawRect(px, y + 40 * k, 6 * k, 14 * k)
						px = px + 7 * k
					end
					px = px + 3 * k
				end
				if (j.preso) then draw.RoundedBox(6, x + 40 * k, y + 42 * k, 22 * k, 20 * k, ROJO) for i = 0, 3 do surface.SetDrawColor(240, 240, 240) surface.DrawRect(x + (43 + i * 4.6) * k, y + 45 * k, 2, 14 * k) end end
			elseif (s.maquina) then
				draw.SimpleText(T("maquina"), "magnate_chico", x + w - 12 * k, y + 46 * k, SUAVE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
			end
			if (j and s.ido and !j.quebro) then draw.SimpleText(T("ausente"), "magnate_chico", x + w + 8 * k, y + h / 2, SUAVE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end

			y = y + h + 8 * k
		end
	end
	return y
end

function PANEL:Diario(v, k, desde)
	local y = ScrH() - 34 * k
	for i, d in ipairs(v.diario) do
		local alfa = math.Clamp(22 - (CurTime() - d.t), 0, 1) * (1 - (i - 1) * .09)
		if (alfa > 0 and y > desde + 20 * k) then
			draw.SimpleTextOutlined(d.texto, "magnate_chico", 30 * k, y, ColorAlpha(d.a and v.e.s[d.a] and C.Color(v, d.a) or CREMA, 255 * alfa), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 200 * alfa))
			y = y - 23 * k
		end
	end
end

local function Dice(v, a)
	local e = v.e
	if (e.fase == "sala") then return T("sala") end
	if (e.fase == "final") then return T("d_gana", C.Nombre(v, e.puestos[1])) end
	if (e.trato) then return T("trato_en_juego", C.Nombre(v, e.trato.de), C.Nombre(v, e.trato.a)), e.trato.a == a end
	if (e.fase == "remate") then return T("rematan", C.Propia(e.remate.c)) end
	if (e.fase == "deuda") then return e.deuda.de == a and T("debes") or T("debe", C.Nombre(v, e.deuda.de)), e.deuda.de == a end
	if (e.turno == a) then return T(e.fase == "fin" and "podes" or e.fase == "compra" and "en_venta" or "tu_turno"), true end
	return T("turno_de", C.Nombre(v, e.turno))
end

function PANEL:Arriba(v, a, k)
	local W, e = ScrW(), v.e
	local w, h = 620 * k, (e.fase == "sala" or e.fase == "final") and 54 * k or 74 * k
	local x, y = W / 2 - w / 2, 18 * k
	local texto, mio = Dice(v, a)

	Caja(x, y, w, h, mio and ORO or nil)
	draw.SimpleText(texto, "magnate_boton", W / 2, y + (e.fase == "mueve" and !e.trato and 37 or 27) * k, mio and ORO or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	if (e.fase == "sala" or e.fase == "final") then return end

	local fin, total = e.trato and e.trato.fin or e.fin, e.trato and M.Config.TradeTime or e.fase == "remate" and M.Config.AuctionTime or e.fase == "deuda" and math.max(e.cfg.turno, 60) or e.cfg.turno
	local queda = math.max(fin - CurTime(), 0)

	if (e.fase != "mueve" or e.trato) then
		draw.SimpleText(math.ceil(queda), "magnate_boton", x + w - 18 * k, y + 27 * k, queda < 8 and Color(240, 96, 84) or SUAVE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		surface.SetDrawColor(8, 12, 24)
		surface.DrawRect(x + 16 * k, y + 54 * k, w - 32 * k, 6 * k)
		surface.SetDrawColor(queda < 8 and Color(226, 70, 60) or ORO)
		surface.DrawRect(x + 16 * k, y + 54 * k, (w - 32 * k) * math.Clamp(queda / total, 0, 1), 6 * k)
	end

	local cosas = {T("vuelta", e.vuelta)}
	if (e.hasta) then local r = math.max(e.hasta - CurTime(), 0) cosas[#cosas + 1] = string.format("%d:%02d", math.floor(r / 60), r % 60) end
	if (e.cfg.pozo) then cosas[#cosas + 1] = T("en_pozo", C.Plata(e.pozo or 0)) end
	Caja(24 * k, 18 * k, 318 * k, 48 * k)
	draw.SimpleText(table.concat(cosas, "   ·   "), "magnate_texto", 40 * k, 42 * k, ORO, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function PANEL:Botones(v, a, k)
	local W, e = ScrW(), v.e
	local x, w, h, y = W - 266 * k, 242 * k, 42 * k, 18 * k
	local juegan = e.fase != "sala" and e.fase != "final"
	local vivo = e.j[a] and !e.j[a].quebro

	local function Uno(texto, Hace, color, apagado)
		self:Boton(x, y, w, h, texto, color or GRIS, Hace, apagado, "magnate_texto")
		y = y + h + 8 * k
	end

	Uno(T("levantarse"), function() if (juegan and vivo) then self:Abre("salir") else C.Pide("salir") end end)
	if (juegan and vivo) then
		Uno(T("mias"), function() self:Abre("mias") end, VERDE)
		Uno(T("intercambiar"), function() self:Abre("trato") end, AZUL)
	end
	Uno(T(ARRIBA:GetBool() and "ojos" or "arriba"), C.CambiaVista)
	if (juegan) then Uno(T(SIGUE:GetBool() and "seguir_si" or "seguir_no"), function() RunConsoleCommand("magnate_seguir", SIGUE:GetBool() and "0" or "1") self.sigue = nil end) end
	Uno(T("reglas"), function() self:Abre("reglas") end)

	for _, i in ipairs(C.IDIOMAS) do
		if (i[1] == C.Idioma()) then
			Uno("      " .. i[2], function() self:Abre("idioma") end)
			C.Bandera(i[3], x + 18 * k, y - h / 2 - 8 * k - 9 * k, 27 * k)
		end
	end
end

function PANEL:Imagen(c, x, y, h, dorso, luz)
	luz = luz or 255
	draw.RoundedBox(6, x + 3, y + 5, h * .727, h, Color(0, 0, 0, 110))
	surface.SetMaterial(C.Imagen(c, dorso))
	surface.SetDrawColor(luz, luz, luz)
	surface.DrawTexturedRect(x, y, h * .727, h)
end

function PANEL:Ojea(v, k)
	local c = self.casilla
	if (!c or self.capa) then return end

	local q, p = M.CASILLAS[c], v.e.p[c]
	local W, H = ScrW(), ScrH()

	if (!q.g) then
		if (q.t == "noticias" or q.t == "correo") then return end
		local w = 340 * k
		local x, y = W - w - 24 * k, H - 150 * k
		Caja(x, y, w, 126 * k)
		draw.SimpleText(T(q.t), "magnate_boton", x + 16 * k, y + 26 * k, ORO, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		Parrafo(T("que_" .. q.t, C.Plata(q.x or M.Config.Salary)), "magnate_texto", x + 16 * k, y + 48 * k, w - 32 * k, CREMA)
		return
	end

	local h = 380 * k
	local x, y = W - h * .727 - 24 * k, H - h - 24 * k
	self:Imagen(c, x, y, h, p and p.hip)
	Caja(x, y - 74 * k, h * .727, 64 * k)
	draw.SimpleText(p and C.Nombre(v, p.de) or T("libre"), "magnate_texto", x + 14 * k, y - 56 * k, p and C.Color(v, p.de) or SUAVE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local abajo
	if (!p) then abajo = T("cuesta", C.Plata(q.x))
	elseif (p.hip) then abajo = T("hipotecada")
	elseif (q.t == "servicio") then abajo = T("cobra_dados", M.Completo(v.e, p.de, 10) and 10 or 4)
	else abajo = T("cobra", C.Plata(M.Renta(v.e, c, 0))) end
	draw.SimpleText(abajo, "magnate_texto", x + 14 * k, y - 28 * k, CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

function PANEL:Tirar(v, a, k)
	local W, H, j = ScrW(), ScrH(), v.e.j[a]
	local w, h = 620 * k, (j.preso and 250 or 154) * k
	local x, y = W / 2 - w / 2, H - h - 22 * k
	local espera = CurTime() < v.e.espera

	Caja(x, y, w, h)
	if (j.preso) then
		draw.SimpleText(T("estas_preso", j.preso + 1), "magnate_texto", W / 2, y + 26 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		self:Boton(x + 16 * k, y + 48 * k, w / 2 - 24 * k, 52 * k, T("pagar_fianza", C.Plata(M.Config.Bail)), AZUL, function() C.Pide("fianza") end, espera or j.plata < M.Config.Bail, "magnate_texto")
		self:Boton(x + w / 2 + 8 * k, y + 48 * k, w / 2 - 24 * k, 52 * k, T("usar_carta"), AZUL, function() C.Pide("usar") end, espera or j.libre < 1, "magnate_texto")
	end

	local by = y + h - 138 * k
	local bw, bh = w - 32 * k, 82 * k
	local fuerza = self:Fuerza()
	local tiembla = self.agita and Vector(math.sin(RealTime() * 60) * 2, math.cos(RealTime() * 53) * 2) or Vector()

	self:Boton(x + 16 * k + tiembla.x, by + tiembla.y, bw, bh, T(self.agita and "soltar" or "tirar"), ROJO, function() self:Agita() end, espera)
	surface.SetDrawColor(8, 12, 24)
	surface.DrawRect(x + 16 * k, by + bh + 14 * k, bw, 8 * k)
	surface.SetDrawColor(ORO)
	surface.DrawRect(x + 16 * k, by + bh + 14 * k, bw * fuerza, 8 * k)
	draw.SimpleText(T("ayuda_tirar"), "magnate_chico", W / 2, by + bh + 36 * k, SUAVE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:Comprar(v, a, k)
	local W, H, j = ScrW(), ScrH(), v.e.j[a]
	local c = j.pos
	local q = M.CASILLAS[c]
	local w, h = 700 * k, 300 * k
	local x, y = W / 2 - w / 2, H - h - 22 * k

	Caja(x, y, w, h)
	self:Imagen(c, x + 16 * k, y + 16 * k, h - 32 * k)
	local tx = x + 234 * k
	draw.SimpleText(C.Propia(c), "magnate_titulo", tx, y + 40 * k, CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(T("cuesta", C.Plata(q.x)), "magnate_boton", tx, y + 80 * k, ORO, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(j.plata >= q.x and T("te_queda", C.Plata(j.plata - q.x)) or T("te_falta", C.Plata(q.x - j.plata)), "magnate_texto", tx, y + 112 * k, j.plata >= q.x and SUAVE or Color(240, 110, 100), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	self:Boton(tx, y + 144 * k, w - 250 * k, 62 * k, T("comprar"), VERDE, function() C.Pide("comprar") end, j.plata < q.x)
	self:Boton(tx, y + 220 * k, w - 250 * k, 54 * k, T(v.e.cfg.remate and "a_remate" or "no_comprar"), GRIS, function() C.Pide("no_comprar") end, false, "magnate_texto")
end

function PANEL:Fin(v, a, k)
	local W, H = ScrW(), ScrH()
	local w, h = 620 * k, 100 * k
	local x, y = W / 2 - w / 2, H - h - 22 * k
	Caja(x, y, w, h)
	self:Boton(x + 16 * k, y + 16 * k, 180 * k, 68 * k, T("construir"), AZUL, function() self:Abre("mias") end, false, "magnate_texto")
	self:Boton(x + 208 * k, y + 16 * k, w - 224 * k, 68 * k, T("terminar"), VERDE, function() C.Pide("terminar") end, CurTime() < v.e.espera)
end

function PANEL:Remate(v, a, k)
	local W, H, r, j = ScrW(), ScrH(), v.e.remate, v.e.j[a]
	local w, h = 760 * k, 300 * k
	local x, y = W / 2 - w / 2, H - h - 22 * k
	local mio = r.de == a
	local fuera = !j or j.quebro or r.fuera[a]

	Caja(x, y, w, h, mio and ORO or nil)
	self:Imagen(r.c, x + 16 * k, y + 16 * k, h - 32 * k)
	local tx, tw = x + 234 * k, w - 250 * k
	draw.SimpleText(C.Propia(r.c), "magnate_titulo", tx, y + 38 * k, CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
	draw.SimpleText(C.Plata(r.x), "magnate_grande", x + w - 18 * k, y + 82 * k, ORO, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
	draw.SimpleText(r.de and T("va_ganando", C.Nombre(v, r.de)) or T("sin_ofertas"), "magnate_texto", tx, y + 82 * k, r.de and C.Color(v, r.de) or SUAVE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local queda = math.max(v.e.fin - CurTime(), 0)
	surface.SetDrawColor(8, 12, 24)
	surface.DrawRect(tx, y + 110 * k, tw, 8 * k)
	surface.SetDrawColor(queda < 4 and Color(226, 70, 60) or ORO)
	surface.DrawRect(tx, y + 110 * k, tw * math.min(queda / M.Config.AuctionTime, 1), 8 * k)

	if (fuera) then
		draw.SimpleText(T("no_pujas"), "magnate_texto", tx + tw / 2, y + 190 * k, SUAVE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		return
	end

	local bw = (tw - 36 * k) / 4
	for i, n in ipairs({1, 10, 50, 100}) do
		self:Boton(tx + (i - 1) * (bw + 12 * k), y + 136 * k, bw, 66 * k, "+" .. n, VERDE, function() C.Pide("puja", r.x + n) end, mio or r.x + n > j.plata)
	end
	self:Boton(tx, y + 220 * k, tw, 54 * k, T("no_pujo"), GRIS, function() C.Pide("planta") end, mio, "magnate_texto")
end

function PANEL:Deuda(v, a, k)
	local W, H, d, j = ScrW(), ScrH(), v.e.deuda, v.e.j[a]
	local w, h = 720 * k, 190 * k
	local x, y = W / 2 - w / 2, H - h - 22 * k

	Caja(x, y, w, h, ROJO)
	draw.SimpleText(T("deuda", C.Plata(d.x), C.Nombre(v, d.a)), "magnate_boton", W / 2, y + 32 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(T("deuda2", C.Plata(d.x - j.plata)), "magnate_texto", W / 2, y + 66 * k, Color(240, 130, 118), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	local bw = (w - 56 * k) / 3
	self:Boton(x + 16 * k, y + 100 * k, bw, 66 * k, T("mias"), VERDE, function() self:Abre("mias") end, false, "magnate_texto")
	self:Boton(x + 28 * k + bw, y + 100 * k, bw, 66 * k, T("intercambiar"), AZUL, function() self:Abre("trato") end, false, "magnate_texto")
	self:Boton(x + 40 * k + bw * 2, y + 100 * k, bw, 66 * k, T("quebrar"), ROJO, function() self:Abre("quebrar") end, false, "magnate_texto")
end

function PANEL:Carta(v, k)
	local c = v.carta
	if (!c) then return end

	local va = CurTime() - c.t - .55
	local dura = M.LEE - .8
	if (va < 0 or va > dura) then return end

	local u = math.min(va / .25, 1, (dura - va) / .25)
	local W, H = ScrW(), ScrH()
	local w, h = 640 * k * (.7 + .3 * u), 443 * k * (.7 + .3 * u)
	local x, y = W / 2 - w / 2, H * .44 - h / 2

	surface.SetAlphaMultiplier(u)
	draw.RoundedBox(14, x + 6, y + 10, w, h, Color(0, 0, 0, 140))
	surface.SetMaterial(C.Mazo(c.mazo))
	surface.SetDrawColor(255, 255, 255)
	surface.DrawTexturedRect(x, y, w, h)
	draw.SimpleText(T(c.mazo), "magnate_titulo", W / 2, y + h * .153, Color(250, 242, 222), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(C.Nombre(v, c.a), "magnate_texto", W / 2, y + h * .30, Color(120, 108, 92), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	Parrafo(C.TextoCarta(c.mazo, c.i), "magnate_carta", x + w * .09, y + h * .38, w * .82, Color(32, 34, 46))
	surface.SetAlphaMultiplier(1)
end

function C.Mazo(que)
	C.mazos = C.mazos or {}
	C.mazos[que] = C.mazos[que] or CreateMaterial("magnate_ui_c_" .. que, "UnlitGeneric", {["$basetexture"] = "models/magnate_juego/c_" .. que, ["$vertexcolor"] = 1, ["$vertexalpha"] = 1})
	return C.mazos[que]
end

local function Salta(va, dura)
	if (va < .14) then return Lerp(va / .14, .3, 1.18), va / .14 end
	if (va < .24) then return Lerp((va - .14) / .1, 1.18, 1), 1 end
	return 1 + (va - .24) * .02, math.Clamp((dura - va) / .3, 0, 1)
end

function PANEL:Paint(W, H)
	local v = IsValid(self.mesa) and C.vistas[self.mesa:EntIndex()]
	local _, a = M.Mesa(LocalPlayer())

	self.zonas = {}
	if (!v or !a or !v.e.s[a]) then return end

	local k, e = H / 1080, v.e
	local vivo = e.j[a] and !e.j[a].quebro

	if (e.trato and self.capa == "trato") then self.capa = nil end
	if (e.fase == "sala" and self.capa and self.capa != "reglas" and self.capa != "idioma") then self.capa = nil end
	if (self.agita and (e.fase != "tirar" or e.turno != a)) then self.agita = nil end

	local grande = self.capa or e.trato and (e.trato.de == a or e.trato.a == a) and "oferta" or e.fase == "sala" and "sala" or e.fase == "final" and CurTime() - (v.gane and v.gane.t or 0) > 3 and "final"
	self.tapado = self.capa != nil

	self:Arriba(v, a, k)
	local y = self:Jugadores(v, a, k)
	self:Diario(v, k, y)
	self:Botones(v, a, k)

	if (!grande and vivo) then
		if (e.fase == "remate") then self:Remate(v, a, k)
		elseif (e.fase == "deuda") then if (e.deuda.de == a) then self:Deuda(v, a, k) end
		elseif (e.turno == a) then
			if (e.fase == "tirar") then self:Tirar(v, a, k)
			elseif (e.fase == "compra") then self:Comprar(v, a, k)
			elseif (e.fase == "fin") then self:Fin(v, a, k) end
		end
	end

	self:Ojea(v, k)
	self:Carta(v, k)

	local n = v.anuncio
	if (n and CurTime() - n.t < 1.5 and !grande and !v.gane) then
		local z, alfa = Salta(CurTime() - n.t, 1.5)
		draw.SimpleTextOutlined(n.texto, "magnate_grande", W / 2, H * .16 - (z - 1) * 60 * k, ColorAlpha(e.s[n.a] and C.Color(v, n.a) or CREMA, 255 * alfa), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 230 * alfa))
	end

	if (v.gane and CurTime() - v.gane.t < 5) then
		local z, alfa = Salta(CurTime() - v.gane.t, 5)
		if (v.gane.a == a) then
			surface.SetMaterial(C.Cartel("gana_" .. C.Idioma()))
			surface.SetDrawColor(255, 255, 255, 255 * alfa)
			surface.DrawTexturedRect(W / 2 - 480 * k * z, H * .2 - 120 * k * z, 960 * k * z, 240 * k * z)
		else
			draw.SimpleTextOutlined(T("d_gana", C.Nombre(v, v.gane.a)), "magnate_grande", W / 2, H * .2, ColorAlpha(ORO, 255 * alfa), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 230 * alfa))
		end
	end

	if (C.nota and RealTime() - C.nota.t < 5) then
		surface.SetFont("magnate_boton")
		local w = surface.GetTextSize(C.nota.texto) + 50 * k
		surface.SetAlphaMultiplier(math.Clamp(5 - (RealTime() - C.nota.t), 0, 1))
		draw.RoundedBox(8, W / 2 - w / 2, 108 * k, w, 48 * k, Color(70, 20, 22, 240))
		draw.SimpleText(C.nota.texto, "magnate_boton", W / 2, 132 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	end

	if (grande) then
		if (self.capa) then
			surface.SetDrawColor(0, 0, 0, 120)
			surface.DrawRect(0, 0, W, H)
		end
		self.tapado = false
		C.CAPAS[grande](self, v, a, k)
	end
end

vgui.Register("MagnateJuego", PANEL, "EditablePanel")

function C.CambiaVista() RunConsoleCommand("magnate_arriba", ARRIBA:GetBool() and "0" or "1") end

function C.Cerrar()
	if (IsValid(C.panel)) then C.panel:Remove() end
end

net.Receive("magnate_vista", function()
	if (!net.ReadBool()) then C.Cerrar() return end

	timer.Create("magnate_abrir", .05, 60, function()
		local mesa, a = M.Mesa(LocalPlayer())
		local v = mesa and C.vistas[mesa:EntIndex()]
		if (!v or !v.e.s[a]) then return end

		timer.Remove("magnate_abrir")
		C.Cerrar()
		C.nota = nil
		C.panel = vgui.Create("MagnateJuego")
		C.panel.mesa = mesa
		surface.PlaySound("magnate_juego/entra.wav")
	end)
end)

net.Receive("magnate_aviso", function()
	local texto = T(net.ReadString())

	if (IsValid(C.panel)) then
		C.nota = {texto = texto, t = RealTime()}
	else
		chat.AddText(ORO, "[Magnate] ", CREMA, texto)
	end
end)

hook.Add("PlayerBindPress", "magnate_juego", function(_, tecla, baja)
	local panel = C.panel
	if (!IsValid(panel)) then return end

	if (baja and tecla:find("+use", 1, true)) then C.CambiaVista() return true end

	if (tecla:find("+jump", 1, true)) then
		local v, _, a = C.vistas[panel.mesa:EntIndex()], M.Mesa(LocalPlayer())
		if (!baja) then
			if (panel.agita and panel.agita.tecla) then panel:Suelta() end
		elseif (v and !panel.capa and v.e.turno == a) then
			if (v.e.fase == "tirar") then panel:Agita(true) elseif (v.e.fase == "fin") then C.Pide("terminar") end
		end
		return true
	end

	if (tecla:find("^slot") or tecla:find("^inv") or tecla:find("+duck", 1, true)) then return true end
end)

hook.Add("CreateMove", "magnate_juego", function(cmd)
	if (IsValid(C.panel)) then
		cmd:ClearMovement()
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)
		cmd:RemoveKey(IN_USE)
	end
end)

