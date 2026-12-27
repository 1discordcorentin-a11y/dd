-- oink.industries
-- lua source: addons/jma/lua/ajedrez/cl_juego.lua
local M = AJEDREZ
local R, C = M.R, M.C
local T = C.T

local CREMA, ORO, NEGRO = Color(246, 238, 220), Color(214, 172, 92), Color(12, 18, 32)
local FONDO, SUAVE = Color(17, 27, 48, 238), Color(176, 184, 200)
local HUECO = Color(52, 62, 86)
local VERDE, AZUL, ROJO, GRIS = Color(32, 112, 68), Color(38, 82, 146), Color(164, 40, 38), Color(48, 60, 86)
C.COLOR = {CREMA = CREMA, ORO = ORO, NEGRO = NEGRO, FONDO = FONDO, SUAVE = SUAVE, VERDE = VERDE, AZUL = AZUL, ROJO = ROJO, GRIS = GRIS}

local function Fuentes()
	local k = ScrH() / 1080
	local function F(nombre, tam, peso) surface.CreateFont(nombre, {font = "Roboto", size = math.max(math.Round(tam * k), 11), weight = peso, extended = true, antialias = true}) end

	F("ajedrez_boton", 25, 700)
	F("ajedrez_texto", 21, 500)
	F("ajedrez_chico", 17, 500)
	F("ajedrez_grande", 36, 800)
	surface.CreateFont("ajedrez_titulo", {font = "Georgia", size = math.Round(34 * k), weight = 800, extended = true, antialias = true})
	F("ajedrez_reloj", 46, 800)
	surface.CreateFont("ajedrez_cartel", {font = "Roboto", size = 38, weight = 700, extended = true, antialias = true})
end

Fuentes()
hook.Add("OnScreenSizeChanged", "ajedrez_clasico", Fuentes)

function C.Pide(que, x)
	net.Start("ajedrez_pide")
		net.WriteString(que)
		net.WriteString(util.TableToJSON({x}))
	net.SendToServer()
end

function C.Abierta(mesa) return IsValid(C.panel) and C.panel.mesa == mesa end

C.camara = C.camara or {pos = Vector(), ang = Angle(), fov = 78}

local ARRIBA = CreateClientConVar("ajedrez_arriba", "1", true, false)
local function Tecla(k) return !gui.IsGameUIVisible() and !IsValid(vgui.GetKeyboardFocus()) and input.IsKeyDown(k) end

local function Ancho(alto) return math.deg(math.atan(math.tan(math.rad(alto / 2)) * ScrW() / ScrH())) * 2 end

local function Rey(v)
	local f, e = v.fin, v.e
	if (!f or !f.t or f.t < 0 or e.gana == 0 or (e.por != "mate" and e.por != "rinde")) then return end
	if (CurTime() - f.t < 3.6) then return M.Punto(v.pos.rey[e.blancas == e.gana and 8 or 0], e.blancas) end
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
	panel.vuelta.p = math.Clamp(panel.vuelta.p + gy, -42, 27)
	panel.suave = LerpAngle(1 - math.exp(-14 * dt), panel.suave, panel.vuelta)
	panel.cerca = Lerp(1 - math.exp(-9 * dt), panel.cerca, panel.inclina)

	local rey, arriba = Rey(v), ARRIBA:GetBool()
	local pos, foco, fov, gira

	if (rey) then
		foco = rey + Vector(0, 0, 1.5)
		pos, fov = foco - Angle(34, (rey.y > 0 and 90 or -90) + 28 + (CurTime() - v.fin.t) * 6, 0):Forward() * 24, Ancho(38)
	elseif (arriba) then
		local alta = math.Clamp((panel.suave.p + 11) / 11, 0, 1) ^ 3
		local dir = Angle(61 + panel.suave.p, M.Frente(a) + panel.suave.y, 0):Forward()
		foco = M.Lugar(a, v.e.fase == "sala" and Lerp(alta, 1.6, 10) or 1.6, 0, M.ALTO)
		pos, fov = foco - dir * math.min(Lerp(panel.cerca, 46, 27), Lerp(alta, 15 / math.max(math.abs(dir.y), .01), 46)), Ancho(42)
	else
		pos, foco = M.Lugar(a, Lerp(panel.cerca, 24.5, 17), 0, Lerp(panel.cerca, 55, 50)), M.Lugar(a, Lerp(panel.cerca, 1, 0), 0, M.ALTO)
		fov, gira = Ancho(52), true
	end

	local k = 1 - math.exp((panel.gira and arriba and -16 or rey and -3.4 or -7) * dt)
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

hook.Add("RenderScene", "ajedrez_clasico", function(ojos, ang)
	local panel = C.panel
	if (!IsValid(panel) or !IsValid(panel.mesa) or !M.Mesa(LocalPlayer()) or !C.vistas[panel.mesa:EntIndex()]) then return end

	Mover(panel, ojos, ang)
	render.RenderView({origin = C.camara.pos, angles = C.camara.ang, fov = C.camara.fov, x = 0, y = 0, w = ScrW(), h = ScrH(), znear = 2, drawviewmodel = false, drawhud = true, dopostprocess = true})

	return true
end)

hook.Add("HUDShouldDraw", "ajedrez_clasico", function(que)
	if (IsValid(C.panel) and que != "CHudChat") then return false end
end)

hook.Add("ShouldDrawLocalPlayer", "ajedrez_clasico", function()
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

local Caja = C.Caja
local PANEL = {}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)
	self.nace, self.vuelta, self.suave, self.zonas = RealTime(), Angle(), Angle(), {}
	self.inclina, self.cerca, self.pueden = 0, 0, {}
end

function PANEL:Think()
	local mesa = M.Mesa(LocalPlayer())
	if (mesa != self.mesa or !LocalPlayer():Alive()) then self:Remove() return end

	if (self.gira and !input.IsMouseDown(MOUSE_RIGHT)) then self.gira = nil end
	if (self.arrastra and !input.IsMouseDown(MOUSE_LEFT)) then self:Suelta() end

	local v, _, a = C.vistas[mesa:EntIndex()], M.Mesa(LocalPlayer())
	if (!v) then return end

	if ((self.elegida or self.corona) and !self:Puedo(v)) then self:Limpia() end

	local toca = v.e.fase == "juega" and C.Toca(v) == a and !v.previa
	if (toca and !self.tocaba and v.e.jugadas[1] and !system.HasFocus()) then surface.PlaySound("ajedrez_clasico/turno.wav") end
	self.tocaba = toca

	local x = toca and v.e.desde and C.Queda(v, a)
	if (x and x > 0 and x < 10 and math.ceil(x) != self.segundo) then
		self.segundo = math.ceil(x)
		surface.PlaySound("ajedrez_clasico/reloj" .. self.segundo % 2 + 1 .. ".wav")
	end
end

function PANEL:Limpia() self.elegida, self.arrastra, self.corona, self.pueden = nil, nil, nil, {} end

function PANEL:Puedo(v)
	local _, a = M.Mesa(LocalPlayer())
	return v.e.fase == "juega" and !v.previa and !v.cola[1] and #v.hechas == #v.e.jugadas and C.Toca(v) == a
end

function PANEL:Mia(v, s)
	local x = v.pos.b[s]
	return x and x > 0 and (x > 8) == (v.pos.turno == 8) and self:Puedo(v)
end

function PANEL:Elige(v, s)
	self.elegida, self.pueden = s, {}
	for _, m in ipairs(v.legales) do
		if (R.De(m) == s and !table.HasValue(self.pueden, R.A(m))) then table.insert(self.pueden, R.A(m)) end
	end
	surface.PlaySound("ajedrez_clasico/alza" .. math.random(2) .. ".wav")
end

function PANEL:Juega(v, a, desde, corona)
	for _, m in ipairs(v.legales) do
		if (R.De(m) == self.elegida and R.A(m) == a and (R.Corona(m) == 0 or R.Corona(m) == corona)) then
			C.Mueve(v, m, desde)
			v.previa = CurTime()
			C.Pide("jugar", m)
			self:Limpia()
			return
		end
	end
	self.corona, self.arrastra = {a = a, desde = desde}, nil
end

function PANEL:Suelta()
	local v, n = C.vistas[self.mesa:EntIndex()], self.arrastra
	self.arrastra = nil
	if (!v or !n.va or !self:Puedo(v)) then return end
	if (self.casilla and table.HasValue(self.pueden, self.casilla)) then self:Juega(v, self.casilla, n.pos) end
end

function PANEL:Apunta(v, mesa)
	self.casilla = nil
	if (self.capa or self.corona or self.gira or vgui.GetHoveredPanel() != self) then return end

	local mx, my = self:CursorPos()
	for _, z in ipairs(self.zonas) do if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then return end end

	local pos, ang = C.camara.pos, C.camara.ang
	local f, d, u = ang:Forward(), ang:Right(), ang:Up()
	local medio, borde = (pos + f * 100):ToScreen(), (pos + f * 100 + d * 20 + u * 20):ToScreen()
	local rayo = f + d * (mx - medio.x) / (borde.x - medio.x) * .2 + u * (my - medio.y) / (borde.y - medio.y) * .2

	local o = mesa:WorldToLocal(pos)
	local r = mesa:WorldToLocal(pos + rayo) - o
	if (r.z > -.01) then return end

	local abajo = (M.TABLA - o.z) / r.z
	local piso = M.Donde(o.x + r.x * abajo, o.y + r.y * abajo, v.e.blancas)
	local n = self.arrastra

	if (n) then
		n.va = n.va or math.abs(mx - n.x) + math.abs(my - n.y) > 8 or RealTime() - n.t > .22
		local alto = (M.TABLA + 1.6 - o.z) / r.z
		local p = o + r * alto
		n.pos = Vector(math.Clamp(p.x, -13.4, 13.4), math.Clamp(p.y, -13.4, 13.4), M.TABLA + 1.6)
		if (n.va) then self.casilla = M.Donde(n.pos.x, n.pos.y, v.e.blancas) return end
	end

	local cerca, toca = math.huge
	for s = 0, 119 do
		local x = v.pos.b[s]
		if (x and x > 0 and (!self.elegida or self:Mia(v, s) or table.HasValue(self.pueden, s))) then
			local p = M.Punto(s, v.e.blancas)
			local arriba = (p.z + M.ALTOS[x % 8] - o.z) / r.z
			local t = math.Clamp(((p.x - o.x) * r.x + (p.y - o.y) * r.y) / math.max(r.x * r.x + r.y * r.y, .0001), arriba, abajo)
			local dx, dy = o.x + r.x * t - p.x, o.y + r.y * t - p.y
			local radio = .95 - (o.z + r.z * t - p.z) / M.ALTOS[x % 8] * .5
			if (dx * dx + dy * dy < radio * radio and t < cerca) then cerca, toca = t, s end
		end
	end

	if (self.elegida and piso and table.HasValue(self.pueden, piso) and !(toca and table.HasValue(self.pueden, toca))) then toca = piso end
	self.casilla = toca or piso
end

function PANEL:Zona(x, y, w, h, Hace)
	if (self.tapado) then return false end
	local mx, my = self:CursorPos()
	table.insert(self.zonas, {x, y, w, h, Hace})
	return mx >= x and mx < x + w and my >= y and my < y + h
end

function PANEL:Boton(x, y, w, h, texto, color, Hace, apagado, fuente)
	local encima = !apagado and self:Zona(x, y, w, h, function() surface.PlaySound("ajedrez_clasico/toca.wav") Hace() end)
	local r = math.Round(math.min(h * .2, 12))

	if (encima) then y = y - 2 end

	draw.RoundedBox(r, x + 2, y + 4, w, h, Color(0, 0, 0, 110))
	draw.RoundedBox(r, x, y, w, h, apagado and Color(90, 84, 70) or encima and Color(255, 222, 146) or ORO)
	draw.RoundedBox(r - 1, x + 2, y + 2, w - 4, h - 4, encima and Color(math.min(color.r * 1.35, 255), math.min(color.g * 1.35, 255), math.min(color.b * 1.35, 255)) or apagado and Color(color.r * .6, color.g * .6, color.b * .6) or color)
	surface.SetDrawColor(255, 255, 255, apagado and 10 or 34)
	surface.DrawRect(x + r, y + 3, w - r * 2, 1)

	fuente = fuente or "ajedrez_boton"
	surface.SetFont(fuente)
	if (surface.GetTextSize(texto) > w - 12) then
		fuente = fuente == "ajedrez_boton" and "ajedrez_texto" or "ajedrez_chico"
		surface.SetFont(fuente)
		if (surface.GetTextSize(texto) > w - 8) then fuente = "ajedrez_chico" end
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

	local v, s = C.vistas[self.mesa:EntIndex()], self.casilla
	if (!v or self.capa or self.corona) then return end

	if (s and self.elegida and table.HasValue(self.pueden, s)) then self:Juega(v, s) return end
	if (!s or !self:Mia(v, s) or v.pos.b[s] == 0) then self:Limpia() return end

	if (self.elegida != s) then self:Elige(v, s) end
	self.arrastra = {s = s, x = mx, y = my, t = RealTime(), pos = M.Punto(s, v.e.blancas, M.TABLA + 1.6)}
end

function PANEL:OnMouseWheeled(d) self.inclina = math.Clamp(self.inclina + d * .2, -.35, 1) end

function PANEL:Abre(capa)
	self:Limpia()
	self.capa = capa
end

function PANEL:Cierra() self.capa = nil end

local function Icono(x, a, px, py, tam)
	surface.SetMaterial(C.Cartel("p" .. a .. "_" .. x))
	surface.SetDrawColor(255, 255, 255)
	surface.DrawTexturedRect(px, py, tam, tam)
end
C.Icono = Icono

function PANEL:Tarjeta(v, a, x, y, k)
	local e, s = v.e, v.e.s[a]
	local w, h = 420 * k, 112 * k
	if (!s) then return end

	local toca = e.fase == "juega" and C.Toca(v) == a
	local blancas = e.blancas == a
	Caja(x, y, w, h, toca and ORO or nil)

	draw.RoundedBox(8, x + 10 * k, y + 10 * k, 58 * k, 58 * k, blancas and Color(74, 62, 48) or Color(206, 190, 160))
	Icono(6, blancas and 0 or 1, x + 12 * k, y + 11 * k, 54 * k)
	draw.SimpleText(s.nombre:sub(1, 17), "ajedrez_boton", x + 80 * k, y + 25 * k, CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local abajo = T(blancas and "blancas" or "negras")
	if (s.maquina) then abajo = T("maquina") .. "  ·  " .. T("nivel" .. s.nivel) end
	if (s.ido) then abajo = T("ausente", C.Hora(math.max(s.ido - CurTime(), 20)):gsub("^0:", "") .. " s") end
	draw.SimpleText(abajo, "ajedrez_chico", x + 80 * k, y + 52 * k, s.ido and Color(240, 130, 118) or SUAVE, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local queda = C.Queda(v, a)
	if (queda) then
		local apuro = queda < 20
		draw.RoundedBox(8, x + w - 136 * k, y + 10 * k, 126 * k, 58 * k, toca and (apuro and Color(150, 34, 30) or Color(228, 220, 200)) or Color(10, 16, 30))
		draw.SimpleText(C.Hora(queda), queda >= 3600 and "ajedrez_boton" or "ajedrez_reloj", x + w - 73 * k, y + 39 * k, toca and !apuro and NEGRO or apuro and Color(255, 214, 206) or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	end

	local lista, ventaja = table.Copy(v.comidas[a]), 0
	table.sort(lista, function(p, q) return p % 8 > q % 8 end)
	for s = 0, 119 do
		local x = v.pos.b[s]
		if (x and x > 0) then ventaja = ventaja + ((x < 8) == blancas and 1 or -1) * M.VALE[x % 8] end
	end

	local px, antes, ancho = x + 14 * k, nil, 22 * k
	for i, p in ipairs(lista) do ancho = ancho + (lista[i - 1] and lista[i - 1] != p and 24 or 15) * k end
	if (lista[1]) then draw.RoundedBox(6, x + 10 * k, y + 74 * k, ancho, 32 * k, blancas and Color(196, 180, 150) or Color(92, 78, 60)) end
	for _, p in ipairs(lista) do
		if (antes and antes != p) then px = px + 9 * k end
		Icono(p % 8, p > 8 and 1 or 0, px, y + 75 * k, 31 * k)
		px, antes = px + 15 * k, p
	end
	if (ventaja > 0) then draw.SimpleText("+" .. ventaja, "ajedrez_texto", px + (antes and 32 or 2) * k, y + 92 * k, Color(140, 222, 150), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
end

local function Anota(san)
	local l = T("letras"):Split(" ")
	return (san:gsub("[KQRBN]", {K = l[1], Q = l[2], R = l[3], B = l[4], N = l[5]}))
end

function PANEL:Lista(v, x, y, w, h, k)
	local fila, filas = 27 * k, math.ceil(#v.san / 2)
	local entran = math.min(math.floor((h - 20 * k) / fila), 9)
	if (filas < 1 or entran < 1) then return end
	Caja(x, y, w, math.min(filas, entran) * fila + 20 * k)

	for i = math.max(filas - entran, 0) + 1, filas do
		local fy = y + 10 * k + (i - math.max(filas - entran, 0) - .5) * fila
		draw.SimpleText(i .. ".", "ajedrez_chico", x + 44 * k, fy, SUAVE, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		for l = 0, 1 do
			local n = i * 2 - 1 + l
			if (v.san[n]) then draw.SimpleText(Anota(v.san[n]), "ajedrez_texto", x + (58 + l * 92) * k, fy, n == #v.san and ORO or CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER) end
		end
	end
end

function PANEL:Botones(v, a, k)
	local W, e = ScrW(), v.e
	local x, w, h, y = W - 266 * k, 242 * k, 42 * k, 18 * k
	local juega = e.fase == "juega"

	local function Uno(texto, Hace, color, apagado)
		self:Boton(x, y, w, h, texto, color or GRIS, Hace, apagado, "ajedrez_texto")
		y = y + h + 8 * k
	end

	Uno(T("levantarse"), function() if (juega) then self:Abre("salir") else C.Pide("salir") end end)
	Uno(T(ARRIBA:GetBool() and "ojos" or "arriba"), C.CambiaVista)
	Uno(T("reglas"), function() self:Abre("reglas") end)

	for _, i in ipairs(C.IDIOMAS) do
		if (i[1] == C.Idioma()) then
			Uno("      " .. i[2], function() self:Abre("idioma") end)
			C.Bandera(i[3], x + 18 * k, y - h / 2 - 8 * k - 9 * k, 27 * k)
		end
	end

	if (!juega) then return end

	y = y + 10 * k
	local otro = e.s[3 - a]
	if (otro and otro.maquina) then Uno(T("deshacer"), function() self:Limpia() C.Pide("deshacer") end, AZUL, #e.jugadas < (C.Toca(v) == a and 2 or 1)) end
	Uno(T(e.ofrece == a and "ofreciste" or "ofrecer_tablas"), function() C.Pide("tablas") end, AZUL, e.ofrece != nil or #e.jugadas < 2)
	Uno(T("rendirse"), function() self:Abre("rendirse") end, ROJO)
	self:Lista(v, x, y + 8 * k, w, ScrH() - y - 32 * k, k)
end

function PANEL:Arriba(v, a, k)
	local e, W = v.e, ScrW()
	local texto, mio

	if (e.fase == "sala") then texto = T("sala")
	elseif (e.fase == "final") then return
	else
		local toca = C.Toca(v)
		mio = toca == a
		texto = mio and T("tu_turno") or T(e.s[toca].maquina and "piensa" or "turno_de", C.Nombre(v, toca))
		if (!mio and e.s[toca].maquina) then texto = texto .. ("."):rep(math.floor(CurTime() * 2.5) % 4) end
	end

	surface.SetFont("ajedrez_boton")
	local w = math.max(surface.GetTextSize(texto) + 60 * k, 260 * k)
	Caja(W / 2 - w / 2, 18 * k, w, 50 * k, mio and ORO or nil)
	draw.SimpleText(texto, "ajedrez_boton", W / 2, 43 * k, mio and ORO or CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:Corona(v, k)
	local W, H = ScrW(), ScrH()
	local w, h = 560 * k, 210 * k
	local x, y = W / 2 - w / 2, H - h - 30 * k

	self:Zona(0, 0, W, H, function() self:Limpia() end)
	self:Zona(x, y, w, h, function() end)
	C.Tabla(x, y, w, h)
	draw.SimpleText(T("corona"), "ajedrez_texto", W / 2, y + 28 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	for i, t in ipairs({5, 4, 3, 2}) do
		local bx, tam = x + (22 + (i - 1) * 131) * k, 122 * k
		local encima = self:Zona(bx, y + 58 * k, tam, tam, function() self:Juega(v, self.corona.a, self.corona.desde, t) end)
		draw.RoundedBox(10, bx - 2, y + 56 * k, tam + 4, tam + 4 * k, encima and ORO or Color(52, 64, 94))
		draw.RoundedBox(9, bx, y + 58 * k, tam, tam, encima and Color(150, 128, 92) or Color(108, 96, 80))
		Icono(t, v.pos.turno == 8 and 1 or 0, bx + 6 * k, y + 63 * k, tam - 12 * k)
	end
end

function PANEL:Oferta(v, a, k)
	local W, H = ScrW(), ScrH()
	local w, h = 560 * k, 136 * k
	local x, y = W / 2 - w / 2, H - h - 60 * k
	Caja(x, y, w, h, ORO)
	draw.SimpleText(T("te_ofrecen", C.Nombre(v, 3 - a)), "ajedrez_boton", W / 2, y + 32 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	self:Boton(x + 16 * k, y + 64 * k, w / 2 - 24 * k, 54 * k, T("rechazar"), GRIS, function() C.Pide("no_tablas") end)
	self:Boton(x + w / 2 + 8 * k, y + 64 * k, w / 2 - 24 * k, 54 * k, T("aceptar"), VERDE, function() C.Pide("tablas") end)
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
	local _, a = M.Mesa(LocalPlayer())

	self.zonas = {}
	if (!v or !a or !v.e.s[a]) then return end

	local k, e = H / 1080, v.e
	if (e.fase != "juega" and (self.capa == "salir" or self.capa == "rendirse")) then self.capa = nil end

	local fin = e.fase == "final" and v.fin and v.fin.t and CurTime() - v.fin.t
	local grande = self.capa or e.fase == "sala" and "sala" or fin and (fin < 0 or fin > 3.8) and "final"
	self.tapado = self.capa != nil or self.corona != nil

	self:Arriba(v, a, k)
	if (e.fase != "sala") then
		self:Tarjeta(v, 3 - a, 24 * k, 18 * k, k)
		self:Tarjeta(v, a, 24 * k, H - 136 * k, k)
	end
	self:Botones(v, a, k)

	if (e.fase == "juega") then
		if (e.ofrece == 3 - a and !grande and !self.corona) then self:Oferta(v, a, k) end
		if (v.empezo and CurTime() - v.empezo < 9 and !grande and !self.corona) then
			surface.SetAlphaMultiplier(math.Clamp(9 - (CurTime() - v.empezo), 0, 1))
			draw.SimpleTextOutlined(T("ayuda"), "ajedrez_chico", W / 2, H - 24 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, Color(0, 0, 0, 200))
			surface.SetAlphaMultiplier(1)
		end
	end

	local va = v.aviso and CurTime() - v.aviso
	if (va and va < 1.3 and !grande and !fin) then
		local z, alfa = Salta(va, 1.3)
		draw.SimpleTextOutlined(T("jaque"), "ajedrez_grande", W / 2, H * .13 - (z - 1) * 60 * k, Color(255, 96, 80, 255 * alfa), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 2, Color(0, 0, 0, 230 * alfa))
	end

	if (fin and fin > 0) then
		if (e.por == "mate") then Letrero("mate", H * .2, fin - .2, e.gana == a and 1.9 or 3.5, k) end
		if (e.gana == a) then Letrero("gana", H * .2, fin - (e.por == "mate" and 2.1 or .2), e.por == "mate" and 1.6 or 3.4, k) end
	end

	if (C.nota and RealTime() - C.nota.t < 5) then
		surface.SetFont("ajedrez_boton")
		local w = surface.GetTextSize(C.nota.texto) + 50 * k
		surface.SetAlphaMultiplier(math.Clamp(5 - (RealTime() - C.nota.t), 0, 1))
		draw.RoundedBox(8, W / 2 - w / 2, 80 * k, w, 48 * k, Color(70, 20, 22, 240))
		draw.SimpleText(C.nota.texto, "ajedrez_boton", W / 2, 104 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	end

	self.tapado = false
	if (self.corona) then self:Corona(v, k) end
	if (grande) then
		if (self.capa) then
			surface.SetDrawColor(0, 0, 0, 120)
			surface.DrawRect(0, 0, W, H)
		end
		C.CAPAS[grande](self, v, a, k)
	end
end

vgui.Register("AjedrezJuego", PANEL, "EditablePanel")

function C.CambiaVista() RunConsoleCommand("ajedrez_arriba", ARRIBA:GetBool() and "0" or "1") end

function C.Cerrar()
	if (IsValid(C.panel)) then C.panel:Remove() end
end

net.Receive("ajedrez_vista", function()
	if (!net.ReadBool()) then C.Cerrar() return end

	timer.Create("ajedrez_abrir", .05, 60, function()
		local mesa, a = M.Mesa(LocalPlayer())
		local v = mesa and C.vistas[mesa:EntIndex()]
		if (!v or !v.e.s[a]) then return end

		timer.Remove("ajedrez_abrir")
		C.Cerrar()
		C.nota = nil
		C.panel = vgui.Create("AjedrezJuego")
		C.panel.mesa = mesa
		surface.PlaySound("ajedrez_clasico/entra.wav")
	end)
end)

net.Receive("ajedrez_aviso", function()
	local texto = T(net.ReadString())

	if (IsValid(C.panel)) then
		C.nota = {texto = texto, t = RealTime()}
	else
		chat.AddText(ORO, "[Chess] ", CREMA, texto)
	end
end)

hook.Add("PlayerBindPress", "ajedrez_clasico", function(_, tecla, baja)
	local panel = C.panel
	if (!IsValid(panel)) then return end

	if (baja and tecla:find("+use", 1, true)) then C.CambiaVista() return true end

	if (tecla:find("^slot") or tecla:find("^inv") or tecla:find("+duck", 1, true) or tecla:find("+jump", 1, true)) then return true end
end)

hook.Add("CreateMove", "ajedrez_clasico", function(cmd)
	if (IsValid(C.panel)) then
		cmd:ClearMovement()
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)
		cmd:RemoveKey(IN_USE)
	end
end)

