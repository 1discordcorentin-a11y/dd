-- oink.industries
-- lua source: addons/jma/lua/isla/cl_juego.lua
local M = ISLA
local C = M.C
local T = C.T

local CREMA, ORO, NEGRO = Color(246, 238, 220), Color(214, 172, 92), Color(12, 18, 32)
local FONDO, SUAVE = Color(17, 27, 48, 238), Color(176, 184, 200)
local VERDE, AZUL, ROJO, GRIS = Color(32, 112, 68), Color(38, 82, 146), Color(164, 40, 38), Color(48, 60, 86)
C.COLOR = {CREMA = CREMA, ORO = ORO, NEGRO = NEGRO, FONDO = FONDO, SUAVE = SUAVE, VERDE = VERDE, AZUL = AZUL, ROJO = ROJO, GRIS = GRIS}

local function Fuentes()
	local k = ScrH() / 1080
	local function F(nombre, tam, peso) surface.CreateFont(nombre, {font = "Roboto", size = math.max(math.Round(tam * k), 11), weight = peso, extended = true, antialias = true}) end

	F("isla_boton", 25, 700)
	F("isla_texto", 21, 500)
	F("isla_chico", 17, 500)
	F("isla_grande", 36, 800)
	surface.CreateFont("isla_titulo", {font = "Georgia", size = math.Round(34 * k), weight = 800, extended = true, antialias = true})
	surface.CreateFont("isla_cartel", {font = "Roboto", size = 38, weight = 700, extended = true, antialias = true})
	surface.CreateFont("isla_mundo", {font = "Roboto", size = 96, weight = 800, extended = true, antialias = true})
	F("isla_mini", 14, 600)
end

Fuentes()
hook.Add("OnScreenSizeChanged", "isla_brava", Fuentes)

function C.Pide(que, x)
	net.Start("isla_pide")
		net.WriteString(que)
		net.WriteString(util.TableToJSON({x}))
	net.SendToServer()
end

function C.Abierta(mesa) return IsValid(C.panel) and C.panel.mesa == mesa end

C.camara = C.camara or {pos = Vector(), ang = Angle(), fov = 78}

local ARRIBA = CreateClientConVar("isla_arriba", "1", true, false)
local GUIA = CreateClientConVar("isla_guia", "1", true, false)
local LEIDO = CreateClientConVar("isla_manual", "0", true, false)

local function Tecla(k) return !gui.IsGameUIVisible() and !IsValid(vgui.GetKeyboardFocus()) and input.IsKeyDown(k) end

local function Ancho(alto) return math.deg(math.atan(math.tan(math.rad(alto / 2)) * ScrW() / ScrH())) * 2 end

local BORDE, CABEZAS = 32, 68

function C.Alcance(foco, dir, largo)
	local corta = math.huge
	for _, eje in ipairs({"x", "y"}) do
		local va = -dir[eje]
		if (math.abs(va) > .001) then corta = math.min(corta, ((va > 0 and BORDE or -BORDE) - foco[eje]) / va) end
	end
	if (corta >= largo) then return largo end

	local alta = math.Clamp((foco.z - dir.z * corta - CABEZAS) / 9, 0, 1)
	return Lerp(alta * alta * (3 - 2 * alta), corta, largo)
end

local function Mover(panel, ojos, ang)
	local mesa, c = panel.mesa, C.camara
	local v = C.vistas[mesa:EntIndex()]
	local _, a = M.Mesa(LocalPlayer())
	local ya = SysTime()
	local dt = math.min(ya - (panel.antes or ya), .5)
	panel.antes = ya

	local x, y = gui.MousePos()
	local gx, gy = ((Tecla(KEY_D) and 1 or 0) - (Tecla(KEY_A) and 1 or 0)) * dt * 85, ((Tecla(KEY_W) and 1 or 0) - (Tecla(KEY_S) and 1 or 0)) * dt * 55
	if (panel.gira) then
		gx, gy = gx - (x - panel.gira[1]) * .22, gy + (y - panel.gira[2]) * .16
		panel.gira[1], panel.gira[2] = x, y
	end

	panel.vuelta.y = math.Clamp(panel.vuelta.y + gx, -170, 170)
	panel.vuelta.p = math.Clamp(panel.vuelta.p + gy, -30, 26)
	panel.suave = LerpAngle(1 - math.exp(-14 * dt), panel.suave, panel.vuelta)
	panel.cerca = Lerp(1 - math.exp(-9 * dt), panel.cerca, panel.inclina)
	panel.centro = LerpVector(1 - math.exp(-7 * dt), panel.centro, panel.busca * panel.inclina)

	local pos, foco, fov, gira
	if (ARRIBA:GetBool()) then
		local dir = Angle(61 + panel.suave.p, M.Frente(a) + panel.suave.y, 0):Forward()
		foco = M.Lugar(a, v.e.fase == "sala" and 9 or 7.5 * (1 - panel.cerca), 0, 31) + panel.centro
		pos, fov = foco - dir * C.Alcance(foco, dir, Lerp(panel.cerca, 69, 27)), Ancho(42)
	else
		pos, foco = M.Lugar(a, Lerp(panel.cerca, 33, 22), 0, Lerp(panel.cerca, 60, 52)), M.Lugar(a, Lerp(panel.cerca, 7, 2), 0, 31)
		fov, gira = Ancho(56), true
	end

	local k = 1 - math.exp((panel.gira and !gira and -16 or -7) * dt)
	panel.pos = LerpVector(k, panel.pos or ojos, mesa:LocalToWorld(pos))
	panel.foco = LerpVector(k, panel.foco or ojos + ang:Forward() * 50, mesa:LocalToWorld(foco))
	panel.fov = Lerp(k, panel.fov or 88, fov)
	panel.libre = Lerp(k, panel.libre or 0, gira and 1 or 0)

	local mira = (panel.foco - panel.pos):Angle()
	mira:Normalize()
	mira.p = math.Clamp(mira.p + panel.suave.p * panel.libre, -80, 88)
	mira.y = mira.y - panel.suave.y * .6 * panel.libre
	mira.r = 0

	c.pos, c.ang, c.fov = panel.pos, mira, panel.fov
end

hook.Add("RenderScene", "isla_brava", function(ojos, ang)
	local panel = C.panel
	if (!IsValid(panel) or !IsValid(panel.mesa) or !M.Mesa(LocalPlayer()) or !C.vistas[panel.mesa:EntIndex()]) then return end

	Mover(panel, ojos, ang)
	render.RenderView({origin = C.camara.pos, angles = C.camara.ang, fov = C.camara.fov, x = 0, y = 0, w = ScrW(), h = ScrH(), znear = 2, drawviewmodel = false, drawhud = true, dopostprocess = true})

	return true
end)

hook.Add("HUDShouldDraw", "isla_brava", function(que)
	if (IsValid(C.panel) and que != "CHudChat") then return false end
end)

hook.Add("ShouldDrawLocalPlayer", "isla_brava", function()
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

local Caja, Parrafo = C.Caja, C.Parrafo
local IZQ, MED, DER = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local PANEL = {}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)
	self.nace, self.vuelta, self.suave, self.zonas, self.lugares = RealTime(), Angle(), Angle(), {}, {}
	self.inclina, self.cerca, self.centro, self.busca = 0, 0, Vector(), Vector()
end

local function Libre(v, a) return v.e.fase == "juega" and v.e.turno == a and !v.e.trato end

local function Modo(self, v, a)
	local e = v.e
	if (e.turno != a) then return end
	if (e.fase == "funda") then return e.funda.v and "camino" or "pueblo" end
	if (e.fase == "ladron") then return "ladron" end
	if (!Libre(v, a)) then return end
	if (e.gratis > 0) then return "camino" end
	return self.modo
end

function PANEL:Think()
	local mesa, a = M.Mesa(LocalPlayer())
	if (mesa != self.mesa or !LocalPlayer():Alive()) then self:Remove() return end

	if (self.gira and !input.IsMouseDown(MOUSE_RIGHT)) then self.gira = nil end
	if (self.agita and !self.agita.tecla and !input.IsMouseDown(MOUSE_LEFT)) then self:Suelta() end
	if (self.agita and RealTime() > (self.agita.suena or 0)) then
		self.agita.suena = RealTime() + .92
		surface.PlaySound("isla_brava/cubilete.wav")
	end

	local v = C.vistas[mesa:EntIndex()]
	if (!v or !v.e.j[a]) then self.lugares, self.encima, self.modo = {}, nil, nil return end

	if (!Libre(v, a)) then self.modo = nil end
	local modo = !self.capa and CurTime() >= v.e.espera and Modo(self, v, a)
	local id = modo and modo .. v.e.n
	if (id == self.cuales) then return end

	self.cuales, self.lugares, self.encima = id, {}, nil
	if (modo == "ladron") then
		for h = 1, #M.HEX do if (h != v.e.lad) then table.insert(self.lugares, {que = modo, i = h, a = a}) end end
	elseif (modo) then
		for _, i in ipairs(M.Lugares(v.e, a, modo)) do table.insert(self.lugares, {que = modo, i = i, a = a}) end
	end
end

function PANEL:Agita(tecla)
	local v, _, a = C.vistas[self.mesa:EntIndex()], M.Mesa(LocalPlayer())
	if (self.agita or !v or v.e.fase != "tirar" or v.e.turno != a or CurTime() < v.e.espera) then return end
	self.agita = {t = RealTime(), tecla = tecla}
end

function PANEL:Fuerza() return self.agita and .5 - .5 * math.cos(math.min(RealTime() - self.agita.t, 40) * 2.4) or 0 end

function PANEL:Suelta()
	if (!self.agita) then return end
	C.Pide("tirar", math.Round(self:Fuerza(), 2))
	self.agita = nil
end

function PANEL:Zona(x, y, w, h, Hace)
	if (self.tapado) then return false end
	local mx, my = self:CursorPos()
	table.insert(self.zonas, {x, y, w, h, Hace})
	return mx >= x and mx < x + w and my >= y and my < y + h
end

function PANEL:Boton(x, y, w, h, texto, color, Hace, apagado, fuente)
	local encima = !apagado and self:Zona(x, y, w, h, function() surface.PlaySound("isla_brava/carta1.wav") Hace() end)
	local r = math.Round(math.min(h * .2, 12))

	if (encima) then y = y - 2 end

	draw.RoundedBox(r, x + 2, y + 4, w, h, Color(0, 0, 0, 110))
	draw.RoundedBox(r, x, y, w, h, apagado and Color(90, 84, 70) or encima and Color(255, 222, 146) or ORO)
	draw.RoundedBox(r - 1, x + 2, y + 2, w - 4, h - 4, encima and Color(math.min(color.r * 1.35, 255), math.min(color.g * 1.35, 255), math.min(color.b * 1.35, 255)) or apagado and Color(color.r * .6, color.g * .6, color.b * .6) or color)
	surface.SetDrawColor(255, 255, 255, apagado and 10 or 34)
	surface.DrawRect(x + r, y + 3, w - r * 2, 1)

	fuente = fuente or "isla_boton"
	surface.SetFont(fuente)
	if (surface.GetTextSize(texto) > w - 12) then
		fuente = fuente == "isla_boton" and "isla_texto" or "isla_chico"
		surface.SetFont(fuente)
		if (surface.GetTextSize(texto) > w - 8) then fuente = "isla_chico" end
	end

	draw.SimpleText(texto, fuente, x + w / 2 + 1, y + h / 2 + 1, Color(0, 0, 0, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(texto, fuente, x + w / 2, y + h / 2, apagado and ColorAlpha(CREMA, 110) or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	return encima
end


local function Lugar3D(p)
	if (p.que == "ladron") then return M.Hex(p.i, M.TABLA + .4) end
	return p.que == "camino" and M.Lado(p.i, M.TABLA + .4) or M.Esq(p.i, M.TABLA + (p.que == "ciudad" and 1.6 or .4))
end

local function Cerca(mesa, pos, mx, my)
	local s = mesa:LocalToWorld(pos):ToScreen()
	return s.visible and math.Distance(s.x, s.y, mx, my) or math.huge
end

function PANEL:Apunta(mesa, v)
	self.encima, self.ojea, self.muelle = nil, nil, nil
	if (self.capa or self.gira or vgui.GetHoveredPanel() != self) then return end

	local mx, my = self:CursorPos()
	for _, z in ipairs(self.zonas) do if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then return end end

	local uno = mesa:LocalToWorld(Vector(0, 0, M.TABLA)):ToScreen()
	local otro = mesa:LocalToWorld(M.Lugar(select(2, M.Mesa(LocalPlayer())), 0, M.R, M.TABLA)):ToScreen()
	local radio = math.max(math.Distance(uno.x, uno.y, otro.x, otro.y), 12)

	local mejor = math.huge
	for _, p in ipairs(self.lugares) do
		local d = Cerca(mesa, Lugar3D(p), mx, my)
		if (d < mejor and d < radio * (p.que == "ladron" and .85 or .5)) then mejor, self.encima = d, p end
	end

	mejor = radio * .85
	for h = 1, #M.HEX do
		local d = Cerca(mesa, M.Hex(h, M.TABLA + .4), mx, my)
		if (d < mejor) then mejor, self.ojea = d, h end
	end
	for i, p in ipairs(M.PUERTOS) do
		local d = Cerca(mesa, M.Lado(p.l, M.TABLA + .6) + Angle(0, p.giro, 0):Forward() * 2.8, mx, my)
		if (d < math.min(mejor, radio * .7)) then mejor, self.ojea, self.muelle = d, nil, i end
	end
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

	if (self.encima and !self.capa) then
		C.Pide(self.encima.que, self.encima.i)
		self.modo, self.cuales, self.lugares, self.encima = nil, nil, {}, nil
	end
end

function PANEL:OnMouseWheeled(d)
	if (self.capa) then return end
	if (d > 0 and self.inclina < 1) then
		local mesa, c = self.mesa, C.camara
		local mx, my = self:CursorPos()
		local rayo = util.AimVector(c.ang, c.fov, mx, my, ScrW(), ScrH())
		local p = util.IntersectRayWithPlane(c.pos, rayo, mesa:LocalToWorld(Vector(0, 0, M.TABLA)), mesa:GetUp())
		if (p) then
			p = mesa:WorldToLocal(p)
			self.busca = Vector(math.Clamp(p.x, -17, 17), math.Clamp(p.y, -17, 17), 0)
		end
	end
	self.inclina = math.Clamp(self.inclina + d * .2, 0, 1)
end

function PANEL:Abre(capa, x)
	self.capa, self.dato = capa, x
end

function PANEL:Cierra() self.capa, self.dato = nil, nil end

function PANEL:Jefe(v)
	for a = 1, M.LUGARES do if (v.e.s[a] and v.e.s[a].ent == v.e.manda) then return a end end
	return 1
end


function C.Icono(nombre, x, y, tam, alfa)
	surface.SetMaterial(C.Cartel(nombre))
	surface.SetDrawColor(255, 255, 255, alfa or 255)
	surface.DrawTexturedRect(x, y, tam, tam)
end

function PANEL:Naipe(nombre, x, y, w, apagado, cuantos)
	local h = w * 1.43
	draw.RoundedBox(6, x + 3, y + 4, w, h, Color(0, 0, 0, 100))
	surface.SetMaterial(C.Carta(nombre))
	local l = apagado and 92 or 255
	surface.SetDrawColor(l, l, l)
	surface.DrawTexturedRect(x, y, w, h)
	if (cuantos) then
		local r = w * .23
		draw.RoundedBox(r, x + w - r * 1.55, y - r * .45, r * 2, r * 2, ORO)
		draw.RoundedBox(r - 2, x + w - r * 1.55 + 2, y - r * .45 + 2, r * 2 - 4, r * 2 - 4, NEGRO)
		draw.SimpleText(cuantos, w > 60 and "isla_boton" or "isla_texto", x + w - r * .55, y + r * .55, CREMA, MED, MED)
	end
	return h
end

function C.Fila(t, x, y, tam)
	for r = 1, 5 do
		for _ = 1, t[r] or 0 do
			C.Icono("r_" .. r, x, y, tam)
			x = x + tam * .86
		end
	end
	return x
end

function PANEL:Jugadores(v, yo, k)
	local e = v.e
	local w, h, y = 318 * k, 92 * k, 18 * k

	for i = 1, M.LUGARES do
		local a = e.orden[i] or !e.orden[1] and i
		local s, j = a and e.s[a], a and e.j[a]

		if (s) then
			local x = 24 * k
			local col = C.Color(a)
			local toca = e.fase != "sala" and e.fase != "final" and e.turno == a

			Caja(x, y, w, h, toca and ORO or nil)
			draw.RoundedBox(6, x + 7 * k, y + 8 * k, 10 * k, h - 16 * k, col)
			draw.SimpleText(s.nombre:sub(1, 18), "isla_boton", x + 28 * k, y + 24 * k, a == yo and ORO or CREMA, IZQ, MED)

			if (j) then
				local ocultos = 0
				if (a == yo) then for _, d in ipairs(v.mio.d or {}) do if (d.q == M.MONUMENTO) then ocultos = ocultos + 1 end end end
				local px = x + w - 14 * k
				draw.SimpleText(" / " .. e.cfg.puntos, "isla_chico", px, y + 27 * k, SUAVE, DER, MED)
				surface.SetFont("isla_chico")
				draw.SimpleText(M.Publicos(e, a) + ocultos, "isla_grande", px - surface.GetTextSize(" / " .. e.cfg.puntos), y + 23 * k, ORO, DER, MED)

				local ix, iy = x + 28 * k, y + 50 * k
				for _, d in ipairs({{"d_1", C.Cartas(v, a), j.n > 7}, {"d_2", j.d}}) do
					surface.SetMaterial(C.Carta(d[1]))
					surface.SetDrawColor(255, 255, 255)
					surface.DrawTexturedRect(ix, iy, 21 * k, 30 * k)
					draw.SimpleText(d[2], "isla_texto", ix + 27 * k, iy + 15 * k, d[3] and Color(255, 130, 110) or CREMA, IZQ, MED)
					ix = ix + 60 * k
				end
				for _, d in ipairs({{"e_1", j.guardias, e.tropa == a}, {"camino", j.largo, e.ruta == a}}) do
					if (d[3]) then draw.RoundedBox(6, ix - 4 * k, iy - 3 * k, 72 * k, 36 * k, Color(120, 90, 30)) end
					C.Icono(d[1], ix, iy, 30 * k)
					draw.SimpleText(d[2], "isla_texto", ix + 36 * k, iy + 15 * k, d[3] and Color(255, 226, 150) or CREMA, IZQ, MED)
					ix = ix + 78 * k
				end
			elseif (s.maquina) then
				draw.SimpleText(T("maquina"), "isla_texto", x + 28 * k, y + 62 * k, SUAVE, IZQ, MED)
			end
			if (j and s.ido) then draw.SimpleText(T("ausente"), "isla_chico", x + w + 8 * k, y + h / 2, SUAVE, IZQ, MED) end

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
			surface.SetFont("isla_chico")
			draw.RoundedBox(5, 22 * k, y - 11 * k, surface.GetTextSize(d.texto) + 16 * k, 22 * k, Color(12, 18, 32, 190 * alfa))
			draw.SimpleTextOutlined(d.texto, "isla_chico", 30 * k, y, ColorAlpha(d.a and v.e.s[d.a] and C.Tinta(d.a) or CREMA, 255 * alfa), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 200 * alfa))
			y = y - 23 * k
		end
	end
end


local function Dice(v, a)
	local e = v.e
	if (e.fase == "sala") then return T("sala") end
	if (e.fase == "final") then return T("d_gana", C.Nombre(v, e.puestos[1].a)) end
	if (e.fase == "descarta") then return T(e.faltan[a] and "tenes_descartar" or "descartan"), e.faltan[a] != nil end
	if (e.trato) then return e.trato.de == a and T("tu_oferta") or T("oferta_de", C.Nombre(v, e.trato.de)), true end
	if (e.turno == a) then return T(e.fase == "funda" and "tu_funda" or e.fase == "ladron" and "movelo" or "tu_turno"), true end
	return T("turno_de", C.Nombre(v, e.turno))
end

function PANEL:Arriba(v, a, k)
	local W, e = ScrW(), v.e
	local w, h = 620 * k, (e.fase == "sala" or e.fase == "final") and 54 * k or 74 * k
	local x, y = W / 2 - w / 2, 18 * k
	local texto, mio = Dice(v, a)

	Caja(x, y, w, h, mio and ORO or nil)
	draw.SimpleText(texto, "isla_boton", W / 2, y + 27 * k, mio and ORO or CREMA, MED, MED)
	if (e.fase == "sala" or e.fase == "final") then return end

	local fin, total = e.trato and e.trato.fin or e.fin, e.trato and M.Config.TradeTime or e.fase == "descarta" and M.Config.DiscardTime or e.cfg.turno
	local queda = math.max(fin - CurTime(), 0)

	draw.SimpleText(math.ceil(queda), "isla_boton", x + w - 18 * k, y + 27 * k, queda < 8 and Color(240, 96, 84) or SUAVE, DER, MED)
	if (e.vuelta > 0) then draw.SimpleText(T("vuelta", math.floor((e.vuelta - 1) / math.max(#e.orden, 1)) + 1), "isla_chico", x + 18 * k, y + 27 * k, SUAVE, IZQ, MED) end
	surface.SetDrawColor(8, 12, 24)
	surface.DrawRect(x + 16 * k, y + 54 * k, w - 32 * k, 6 * k)
	surface.SetDrawColor(queda < 8 and Color(226, 70, 60) or ORO)
	surface.DrawRect(x + 16 * k, y + 54 * k, (w - 32 * k) * math.Clamp(queda / total, 0, 1), 6 * k)
end

local function Falta(tiene, cuesta)
	local t, n = {}, 0
	for r = 1, 5 do t[r] = math.max((cuesta[r] or 0) - tiene[r], 0) n = n + t[r] end
	return t, n
end

local function Usable(v, q)
	for _, d in ipairs(v.mio.d or {}) do if (d.q == q and d.v < v.e.vuelta) then return !v.e.usada end end
	return false
end

function C.Puede(v, a, que)
	local e = v.e
	local r = C.Mano(v, a)
	if (que == "carta") then
		if (e.mazo < 1) then return false, "sin_mazo" end
	else
		if (M.Quedan(e, a)[que] < 1) then return false, "sin_piezas" end
		if (!M.Lugares(e, a, que)[1]) then return false, "sin_lugares_" .. que end
	end
	if (!M.Alcanza(r, M.CUESTA[que])) then return false, "falta", (Falta(r, M.CUESTA[que])) end
	return true
end

function C.Guia(v, a, modo)
	local e = v.e
	local otro = C.Nombre(v, e.turno)

	if (e.fase == "sala") then return T("g_sala") end
	if (e.fase == "final") then return T("g_final") end
	if (e.fase == "descarta") then return e.faltan[a] and T("g_descarta", e.faltan[a]) or T("g_descarta_otro") end
	if (e.trato) then return T(e.trato.de == a and "g_ofrece" or e.trato.r[a] and "g_contesto" or "g_oferta") end
	if (e.turno != a) then return T(e.fase == "funda" and "g_espera_funda" or e.fase == "ladron" and "g_espera_ladron" or "g_espera", otro) end

	if (e.fase == "funda") then return T(e.funda.v and "g_funda_camino" or e.funda.i > #e.orden and "g_funda_pueblo2" or "g_funda_pueblo") end
	if (e.fase == "tirar") then return T(Usable(v, M.GUARDIA) and "g_tirar_guardia" or "g_tirar") end
	if (e.fase == "rueda") then return T("g_rueda") end
	if (e.fase == "ladron") then return T("g_ladron") end
	if (e.fase == "roba") then return T("g_roba") end

	if (e.gratis > 0) then return T("g_gratis", e.gratis) end
	if (modo) then return T("g_modo_" .. modo) end
	if (C.Puede(v, a, "ciudad")) then return T("g_ciudad") end
	if (C.Puede(v, a, "pueblo")) then return T("g_pueblo") end
	local sitio = M.Lugares(e, a, "pueblo")[1]
	if (!sitio and C.Puede(v, a, "camino")) then return T("g_camino") end
	if (C.Puede(v, a, "carta")) then return T("g_carta") end

	local r = C.Mano(v, a)
	for i = 1, 5 do if (r[i] >= M.Tasa(e, a, i)) then return T("g_banco", M.Tasa(e, a, i), C.Recurso(i):lower()) end end

	local meta = sitio and "pueblo" or "camino"
	return T("g_falta_" .. meta, C.Lista((Falta(r, M.CUESTA[meta]))))
end

function PANEL:Guia(v, a, k, abajo)
	if (!GUIA:GetBool() or v.e.fase == "sala" and !v.e.s[a]) then return end

	local texto = C.Guia(v, a, self.modo)
	local w = 760 * k
	local x = ScrW() / 2 - w / 2
	surface.SetFont("isla_texto")
	local h = (self.guiaAlto or 26 * k) + 24 * k
	local y = abajo - h - 12 * k

	Caja(x, y, w, h, Color(70, 128, 150))
	draw.RoundedBox(16 * k, x + 12 * k, y + h / 2 - 16 * k, 32 * k, 32 * k, Color(70, 128, 150))
	draw.SimpleText("?", "isla_boton", x + 28 * k, y + h / 2, CREMA, MED, MED)
	self.guiaAlto = Parrafo(texto, "isla_texto", x + 58 * k, y + 12 * k, w - 74 * k, CREMA)
end

function PANEL:Botones(v, a, k)
	local W, e = ScrW(), v.e
	local x, w, h, y = W - 266 * k, 242 * k, 42 * k, 18 * k
	local juegan = e.fase != "sala" and e.fase != "final"

	local function Uno(texto, Hace, color, apagado)
		self:Boton(x, y, w, h, texto, color or GRIS, Hace, apagado, "isla_texto")
		y = y + h + 8 * k
	end

	Uno(T("levantarse"), function() if (juegan) then self:Abre("salir") else C.Pide("salir") end end)
	Uno(T("manual_boton"), function() self:Abre("manual") end, VERDE)
	Uno(T(GUIA:GetBool() and "guia_si" or "guia_no"), function() RunConsoleCommand("isla_guia", GUIA:GetBool() and "0" or "1") end)
	Uno(T(ARRIBA:GetBool() and "ojos" or "arriba"), C.CambiaVista)

	for _, i in ipairs(C.IDIOMAS) do
		if (i[1] == C.Idioma()) then
			Uno("      " .. i[2], function() self:Abre("idioma") end)
			C.Bandera(i[3], x + 18 * k, y - h / 2 - 8 * k - 9 * k, 27 * k)
		end
	end
end

function PANEL:Ojea(v, k)
	if (self.capa or !self.ojea and !self.muelle) then return end

	local W, H, w = ScrW(), ScrH(), 330 * k
	local x, y, h = W - w - 24 * k, H - 172 * k, 148 * k

	Caja(x, y, w, h)
	if (self.muelle) then
		local que = v.e.pu[self.muelle]
		C.Icono(que > 0 and "r_" .. que or "puerto", x + 12 * k, y + 14 * k, 72 * k)
		draw.SimpleText(T("puerto"), "isla_boton", x + 96 * k, y + 28 * k, ORO, IZQ, MED)
		Parrafo(que > 0 and T("que_puerto2", C.Recurso(que):lower()) or T("que_puerto3"), "isla_chico", x + 96 * k, y + 48 * k, w - 108 * k, CREMA)
		return
	end

	local h1 = v.e.h[self.ojea]
	C.Icono(M.TERRENOS[h1.t], x + 8 * k, y + 14 * k, 84 * k)
	draw.SimpleText(T(M.TERRENOS[h1.t]), "isla_boton", x + 100 * k, y + 28 * k, ORO, IZQ, MED)
	if (h1.t == 0) then
		Parrafo(T("que_volcan"), "isla_chico", x + 100 * k, y + 48 * k, w - 112 * k, CREMA)
		return
	end
	local ty = y + 48 * k
	ty = ty + Parrafo(T("que_terreno", C.Recurso(h1.t):lower(), h1.n, M.Puntitos(h1.n)), "isla_chico", x + 100 * k, ty, w - 112 * k, CREMA)
	if (v.e.lad == self.ojea) then Parrafo(T("que_tapado"), "isla_chico", x + 100 * k, ty + 4 * k, w - 112 * k, Color(255, 140, 120)) end
end

function PANEL:Tirar(v, a, k, abajo)
	local w, h = 460 * k, 118 * k
	local x, y = ScrW() / 2 - w / 2, abajo - h
	local fuerza = self:Fuerza()
	local tx, ty = self.agita and math.sin(RealTime() * 60) * 2 or 0, self.agita and math.cos(RealTime() * 53) * 2 or 0

	Caja(x, y, w, h)
	self:Boton(x + 14 * k + tx, y + 12 * k + ty, w - 28 * k, 62 * k, T(self.agita and "soltar" or "tirar"), ROJO, function() self:Agita() end, CurTime() < v.e.espera)
	surface.SetDrawColor(8, 12, 24)
	surface.DrawRect(x + 14 * k, y + 84 * k, w - 28 * k, 7 * k)
	surface.SetDrawColor(ORO)
	surface.DrawRect(x + 14 * k, y + 84 * k, (w - 28 * k) * fuerza, 7 * k)
	draw.SimpleText(T("ayuda_tirar"), "isla_chico", x + w / 2, y + 104 * k, SUAVE, MED, MED)
	return y
end

local OBRAS = {"camino", "pueblo", "ciudad", "carta"}

function PANEL:Obras(v, a, k, abajo)
	local e = v.e
	local w, h, sep = 150 * k, 104 * k, 8 * k
	local total = w * 4 + 190 * k * 2 + sep * 5
	local x, y = ScrW() / 2 - total / 2, abajo - h
	local espera = CurTime() < e.espera

	Caja(x - 10 * k, y - 10 * k, total + 20 * k, h + 20 * k)
	for _, que in ipairs(OBRAS) do
		local puede, motivo, falta = C.Puede(v, a, que)
		local activo = self.modo == que
		local function Hace()
			surface.PlaySound("isla_brava/carta1.wav")
			if (!puede) then
				C.nota = {texto = motivo == "falta" and T("te_falta", C.Lista(falta)) or T(motivo), t = RealTime()}
			elseif (que == "carta") then
				C.Pide("carta")
			else
				self.modo = !activo and que or nil
			end
		end
		local encima = !espera and self:Zona(x, y, w, h, Hace)

		draw.RoundedBox(9, x, y, w, h, activo and Color(255, 244, 200) or puede and (encima and Color(255, 222, 146) or ORO) or Color(70, 76, 92))
		draw.RoundedBox(8, x + 2, y + 2, w - 4, h - 4, activo and Color(64, 96, 60) or puede and Color(32, 84, 62) or Color(26, 34, 54))
		C.Icono(que == "carta" and "e_1" or que, x + 6 * k, y + 6 * k, 58 * k, puede and 255 or 110)
		draw.SimpleText(T(que == "carta" and "carta_corta" or que), "isla_texto", x + w - 9 * k, y + 22 * k, puede and CREMA or SUAVE, DER, MED)
		if (que == "carta") then
			draw.SimpleText(T("quedan", e.mazo), "isla_mini", x + w - 9 * k, y + 46 * k, SUAVE, DER, MED)
		else
			draw.SimpleText(T("quedan", M.Quedan(e, a)[que]), "isla_mini", x + w - 9 * k, y + 46 * k, SUAVE, DER, MED)
		end

		local n = M.Suma(M.CUESTA[que])
		local tam = 27 * k
		local ix, tengo = x + w / 2 - n * tam / 2, C.Mano(v, a)
		for r = 1, 5 do
			for i = 1, M.CUESTA[que][r] do
				C.Icono("r_" .. r, ix, y + h - 34 * k, tam, i <= tengo[r] and 255 or 70)
				ix = ix + tam
			end
		end
		x = x + w + sep
	end

	self:Boton(x, y, 190 * k, h, T("comerciar"), AZUL, function() self:Abre("trato") end, espera or C.Cartas(v, a) < 1)
	x = x + 190 * k + sep
	self:Boton(x, y, 190 * k, h, T("terminar"), ROJO, function() C.Pide("terminar") end, espera)
	return y - 10 * k
end

function PANEL:Mano(v, a, k)
	local H = ScrH()
	local mano, dev = C.Mano(v, a), {}
	for _, d in ipairs(v.mio.d or {}) do dev[d.q] = (dev[d.q] or 0) + 1 end

	local cw, sep = 74 * k, 10 * k
	local n = 5 + table.Count(dev)
	local w = n * (cw + sep) - sep + (n > 5 and 24 * k or 0)
	local x, y = ScrW() / 2 - w / 2, H - 140 * k

	Caja(x - 14 * k, y - 16 * k, w + 28 * k, 144 * k)
	for r = 1, 5 do
		local mueve = Libre(v, a) and mano[r] > 0
		local encima = mueve and self:Zona(x, y, cw, cw * 1.43, function()
			surface.PlaySound("isla_brava/carta2.wav")
			self:Abre("trato")
			self.arma = {da = {0, 0, 0, 0, 0}, pide = {0, 0, 0, 0, 0}}
			self.arma.da[r] = 1
		end)
		self:Naipe("c_" .. r, x, y - (encima and 5 * k or 0), cw, mano[r] < 1, mano[r])
		draw.SimpleText(C.Recurso(r), "isla_mini", x + cw / 2, y + cw * 1.43 + 10 * k, mano[r] > 0 and CREMA or SUAVE, MED, MED)
		x = x + cw + sep
	end

	x = x + 24 * k
	for q = 1, 5 do
		if (dev[q]) then
			local lista = Usable(v, q) and v.e.turno == a and (v.e.fase == "juega" or v.e.fase == "tirar" and q == M.GUARDIA) and q != M.MONUMENTO
			local encima = self:Zona(x, y, cw, cw * 1.43, function() surface.PlaySound("isla_brava/carta3.wav") self:Abre("carta", q) end)
			if (lista) then draw.RoundedBox(8, x - 3, y - 3 - (encima and 5 * k or 0), cw + 6, cw * 1.43 + 6, Color(255, 226, 150, 160 + 90 * math.sin(RealTime() * 4))) end
			self:Naipe("v_" .. q, x, y - (encima and 5 * k or 0), cw, false, dev[q] > 1 and dev[q] or nil)
			draw.SimpleText(T(M.CARTAS[q]), "isla_mini", x + cw / 2, y + cw * 1.43 + 10 * k, ORO, MED, MED)
			x = x + cw + sep
		end
	end
	return y - 28 * k
end

local function Cambio(x, y, k, izq, tizq, der, tder)
	draw.SimpleText(tizq, "isla_chico", x, y, SUAVE, IZQ, MED)
	surface.SetFont("isla_chico")
	local fin = C.Fila(izq, x + surface.GetTextSize(tizq) + 10 * k, y - 20 * k, 40 * k) + 22 * k
	draw.SimpleText(tder, "isla_chico", fin, y, SUAVE, IZQ, MED)
	return C.Fila(der, fin + surface.GetTextSize(tder) + 10 * k, y - 20 * k, 40 * k)
end

function PANEL:Trato(v, a, k, abajo)
	local e, t = v.e, v.e.trato
	local w = 820 * k
	local x = ScrW() / 2 - w / 2

	if (t.de == a) then
		local otros = {}
		for _, b in ipairs(e.orden) do if (b != a and (!t.con or t.con == b)) then otros[#otros + 1] = b end end
		local h = (64 + #otros * 50) * k
		local y = abajo - h

		Caja(x, y, w, h, ORO)
		Cambio(x + 18 * k, y + 32 * k, k, t.da, T("das"), t.pide, T("recibis"))
		self:Boton(x + w - 176 * k, y + 10 * k, 160 * k, 42 * k, T("cancelar"), ROJO, function() C.Pide("cancelar") end, false, "isla_texto")

		for i, b in ipairs(otros) do
			local r = t.r[b]
			local fy = y + (60 + (i - 1) * 50) * k
			draw.RoundedBox(6, x + 12 * k, fy, w - 24 * k, 44 * k, Color(12, 20, 38))
			draw.SimpleText(C.Nombre(v, b):sub(1, 16), "isla_texto", x + 26 * k, fy + 22 * k, C.Tinta(b), IZQ, MED)

			if (r and r.q == "contra") then
				Cambio(x + 200 * k, fy + 22 * k, k * .82, r.da, T("das"), r.pide, T("recibis"))
			else
				draw.SimpleText(T(!r and "pensando" or r.q == "si" and "acepta" or "no_acepta"), "isla_texto", x + 200 * k, fy + 22 * k, !r and SUAVE or r.q == "si" and Color(140, 222, 150) or Color(226, 120, 108), IZQ, MED)
			end
			if (r and r.q != "no") then
				self:Boton(x + w - 196 * k, fy + 4 * k, 176 * k, 36 * k, T("cerrar_trato"), VERDE, function() C.Pide("cerrar", b) end, r.da and !M.Alcanza(v.mio.r or {}, r.da), "isla_texto")
			end
		end
		return y
	end

	local r = t.r[a]
	local mia = !t.con or t.con == a
	local h = (mia and !r and 128 or 64) * k
	local y = abajo - h

	Caja(x, y, w, h, mia and !r and ORO or nil)
	local fin = Cambio(x + 18 * k, y + 32 * k, k, t.da, T("recibis"), t.pide, T("das"))
	if (!mia or r) then
		draw.SimpleText(!mia and T("oferta_para", C.Nombre(v, t.con)) or T("ya_contestaste", C.Nombre(v, t.de)), "isla_chico", math.max(fin + 16 * k, x + w - 20 * k), y + 32 * k, SUAVE, DER, MED)
		return y
	end

	local bw = (w - 60 * k) / 3
	self:Boton(x + 18 * k, y + 68 * k, bw, 48 * k, T("no_quiero"), ROJO, function() C.Pide("contestar", {q = "no"}) end)
	self:Boton(x + 30 * k + bw, y + 68 * k, bw, 48 * k, T("contraofertar"), AZUL, function()
		self:Abre("trato")
		self.arma = {contra = true, da = table.Copy(t.pide), pide = table.Copy(t.da)}
	end)
	self:Boton(x + 42 * k + bw * 2, y + 68 * k, bw, 48 * k, T("aceptar"), VERDE, function() C.Pide("contestar", {q = "si"}) end, !M.Alcanza(v.mio.r or {}, t.pide))
	return y
end

function PANEL:Elegir(t, x, y, w, k, Tope, alto)
	local cw = alto or 84 * k
	local paso = w / 5

	for r = 1, 5 do
		local cx = x + (r - 1) * paso + (paso - cw) / 2
		local tope = Tope(r)
		local puede = t[r] < tope
		local encima = puede and self:Zona(cx, y, cw, cw * 1.43, function() surface.PlaySound("isla_brava/carta3.wav") t[r] = t[r] + 1 end)

		if (t[r] > 0) then draw.RoundedBox(8, cx - 3, y - 3, cw + 6, cw * 1.43 + 6, ORO) end
		self:Naipe("c_" .. r, cx, y - (encima and 3 * k or 0), cw, t[r] < 1 and !puede, t[r] > 0 and t[r] or nil)

		local by = y + cw * 1.43 + 8 * k
		self:Boton(cx, by, cw * .46, 30 * k, "-", ROJO, function() t[r] = t[r] - 1 end, t[r] < 1, "isla_texto")
		self:Boton(cx + cw * .54, by, cw * .46, 30 * k, "+", VERDE, function() t[r] = t[r] + 1 end, !puede, "isla_texto")
	end
	return y + cw * 1.43 + 38 * k
end

local function Salta(va, dura)
	if (va < .14) then return Lerp(va / .14, .3, 1.18), va / .14 end
	if (va < .24) then return Lerp((va - .14) / .1, 1.18, 1), 1 end
	return 1 + (va - .24) * .02, math.Clamp((dura - va) / .3, 0, 1)
end


function PANEL:Jugada(v, k)
	local j = v.jugada
	local va = j and CurTime() - j.t
	if (!va or va > 2.4) then return end

	local u = math.min(va / .2, 1, (2.4 - va) / .3)
	local w = 190 * k * (.7 + .3 * u)
	local x, y = ScrW() / 2 - w / 2, ScrH() * .22

	surface.SetAlphaMultiplier(u)
	local h = self:Naipe("v_" .. j.c, x, y, w)
	draw.SimpleTextOutlined(T(M.CARTAS[j.c]), "isla_grande", ScrW() / 2, y + h + 26 * k, ORO, MED, MED, 2, Color(0, 0, 0, 220))
	draw.SimpleTextOutlined(C.Nombre(v, j.a), "isla_texto", ScrW() / 2, y + h + 58 * k, C.Tinta(j.a), MED, MED, 1, Color(0, 0, 0, 220))
	surface.SetAlphaMultiplier(1)
end

function PANEL:Paint(W, H)
	local v = IsValid(self.mesa) and C.vistas[self.mesa:EntIndex()]
	local _, a = M.Mesa(LocalPlayer())

	self.zonas = {}
	if (!v or !a or !v.e.s[a]) then return end

	local k, e = H / 1080, v.e
	local juega = e.j[a] and e.fase != "sala" and e.fase != "final"

	if (self.capa == "trato" or self.capa == "carta" or self.capa == "cosecha" or self.capa == "acaparar") then
		local contra = self.capa == "trato" and self.arma and self.arma.contra
		if (contra and (!e.trato or e.trato.de == a or e.trato.r[a]) or !contra and (e.trato or !juega or e.turno != a and self.capa != "carta" or e.fase == "descarta")) then self:Cierra() self.arma = nil end
	end
	if (!juega and self.capa == "salir") then self:Cierra() end
	if (self.agita and (e.fase != "tirar" or e.turno != a)) then self.agita = nil end

	local grande = self.capa or e.fase == "sala" and "sala" or e.fase == "final" and CurTime() - (v.gane and v.gane.t or 0) > 3 and "final" or juega and (e.fase == "descarta" and e.faltan[a] and "descarta" or e.fase == "roba" and e.turno == a and "roba")
	self.tapado = self.capa != nil

	self:Arriba(v, a, k)
	self:Diario(v, k, self:Jugadores(v, a, k))
	self:Botones(v, a, k)

	if (juega and grande != "descarta") then
		local abajo = self:Mano(v, a, k)
		if (e.trato) then abajo = self:Trato(v, a, k, abajo)
		elseif (e.turno == a and e.fase == "tirar") then abajo = self:Tirar(v, a, k, abajo)
		elseif (Libre(v, a) and e.gratis < 1) then abajo = self:Obras(v, a, k, abajo - 10 * k) end
		if (!grande) then self:Guia(v, a, k, abajo) end
	end

	self:Ojea(v, k)
	self:Jugada(v, k)

	local n = v.anuncio
	if (n and CurTime() - n.t < n.dura and !self.capa and !v.gane) then
		local z, alfa = Salta(CurTime() - n.t, n.dura)
		local y = H * .15 - (z - 1) * 60 * k
		surface.SetFont("isla_grande")
		local w = surface.GetTextSize(n.texto) + 56 * k
		draw.RoundedBox(10, W / 2 - w / 2, y - 29 * k, w, 58 * k, Color(12, 18, 32, 215 * alfa))
		draw.SimpleText(n.texto, "isla_grande", W / 2, y, ColorAlpha(C.Tinta(n.a), 255 * alfa), MED, MED)
	end

	if (v.gane and CurTime() - v.gane.t < 5) then
		local z, alfa = Salta(CurTime() - v.gane.t, 5)
		if (v.gane.a == a) then
			surface.SetMaterial(C.Cartel("gana_" .. C.Idioma()))
			surface.SetDrawColor(255, 255, 255, 255 * alfa)
			surface.DrawTexturedRect(W / 2 - 480 * k * z, H * .2 - 120 * k * z, 960 * k * z, 240 * k * z)
		else
			draw.SimpleTextOutlined(T("d_gana", C.Nombre(v, v.gane.a)), "isla_grande", W / 2, H * .2, ColorAlpha(ORO, 255 * alfa), MED, MED, 2, Color(0, 0, 0, 230 * alfa))
		end
	end

	if (grande) then
		if (self.capa) then
			surface.SetDrawColor(0, 0, 0, 120)
			surface.DrawRect(0, 0, W, H)
		end
		self.tapado = false
		C.CAPAS[grande](self, v, a, k)
	end

	if (C.nota and RealTime() - C.nota.t < 4) then
		surface.SetFont("isla_boton")
		local w = surface.GetTextSize(C.nota.texto) + 50 * k
		surface.SetAlphaMultiplier(math.Clamp(4 - (RealTime() - C.nota.t), 0, 1))
		draw.RoundedBox(8, W / 2 - w / 2, 108 * k, w, 48 * k, Color(70, 20, 22, 240))
		draw.SimpleText(C.nota.texto, "isla_boton", W / 2, 132 * k, CREMA, MED, MED)
		surface.SetAlphaMultiplier(1)
	end
end

vgui.Register("IslaBrava", PANEL, "EditablePanel")

function C.CambiaVista() RunConsoleCommand("isla_arriba", ARRIBA:GetBool() and "0" or "1") end

function C.Cerrar()
	if (IsValid(C.panel)) then C.panel:Remove() end
end

net.Receive("isla_vista", function()
	if (!net.ReadBool()) then C.Cerrar() return end

	timer.Create("isla_abrir", .05, 60, function()
		local mesa, a = M.Mesa(LocalPlayer())
		local v = mesa and C.vistas[mesa:EntIndex()]
		if (!v or !v.e.s[a]) then return end

		timer.Remove("isla_abrir")
		C.Cerrar()
		C.nota = nil
		C.panel = vgui.Create("IslaBrava")
		C.panel.mesa = mesa
		surface.PlaySound("isla_brava/entra.wav")
		if (!LEIDO:GetBool()) then
			LEIDO:SetBool(true)
			C.panel:Abre("manual")
		end
	end)
end)

net.Receive("isla_aviso", function()
	local texto = T(net.ReadString())

	if (IsValid(C.panel)) then
		C.nota = {texto = texto, t = RealTime()}
	else
		chat.AddText(ORO, "[Embershore] ", CREMA, texto)
	end
end)

hook.Add("PlayerBindPress", "isla_brava", function(_, tecla, baja)
	local panel = C.panel
	if (!IsValid(panel)) then return end

	if (baja and tecla:find("+use", 1, true)) then C.CambiaVista() return true end

	if (tecla:find("+jump", 1, true)) then
		if (!baja) then
			if (panel.agita and panel.agita.tecla) then panel:Suelta() end
		elseif (!panel.capa) then
			panel:Agita(true)
		end
		return true
	end

	if (tecla:find("^slot") or tecla:find("^inv") or tecla:find("+duck", 1, true)) then return true end
end)

hook.Add("CreateMove", "isla_brava", function(cmd)
	if (IsValid(C.panel)) then
		cmd:ClearMovement()
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)
		cmd:RemoveKey(IN_USE)
	end
end)

