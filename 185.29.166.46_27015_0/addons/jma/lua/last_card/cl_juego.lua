-- oink.industries
-- lua source: addons/jma/lua/last_card/cl_juego.lua
local L = LASTCARD
local C = L.C
local T = C.T

local CREMA, TINTA, FONDO, SUAVE = Color(252, 245, 230), Color(26, 22, 36), Color(30, 26, 42, 242), Color(178, 170, 196)
local ROJO, AMBAR, VERDE, AZUL, GRIS, RENGLON = Color(206, 46, 46), Color(240, 150, 22), Color(36, 138, 78), Color(38, 98, 176), Color(74, 66, 96), Color(46, 40, 62)
C.PALETA = {CREMA = CREMA, TINTA = TINTA, FONDO = FONDO, SUAVE = SUAVE, ROJO = ROJO, AMBAR = AMBAR, VERDE = VERDE, AZUL = AZUL, GRIS = GRIS, RENGLON = RENGLON}

local IZQ, MED, DER = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT

local function Fuentes()
	local k = ScrH() / 1080
	local function F(nombre, tam, peso) surface.CreateFont(nombre, {font = "Roboto", size = math.max(math.Round(tam * k), 11), weight = peso, extended = true, antialias = true}) end

	F("lastcard_boton", 26, 800)
	F("lastcard_texto", 21, 600)
	F("lastcard_chico", 17, 600)
	F("lastcard_grande", 38, 900)
	surface.CreateFont("lastcard_cartel", {font = "Roboto", size = 42, weight = 800, extended = true, antialias = true})
	surface.CreateFont("lastcard_mundo", {font = "Roboto", size = 120, weight = 900, extended = true, antialias = true})
end

Fuentes()
hook.Add("OnScreenSizeChanged", "last_card", Fuentes)

function C.Pide(que, x)
	net.Start("lastcard_pide")
		net.WriteString(que)
		net.WriteString(util.TableToJSON({x}))
	net.SendToServer()
end

function C.Abierta(mesa) return IsValid(C.panel) and C.panel.mesa == mesa end

C.camara = C.camara or {pos = Vector(), ang = Angle(), fov = 78}

local ARRIBA = CreateClientConVar("lastcard_arriba", "0", true, false)

local function Tecla(k) return !gui.IsGameUIVisible() and !IsValid(vgui.GetKeyboardFocus()) and input.IsKeyDown(k) end

local function Mover(panel, ojos, ang)
	local mesa, c = panel.mesa, C.camara
	local _, a = L.Mesa(LocalPlayer())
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

	panel.vuelta.y = math.Clamp(panel.vuelta.y, -95, 95)
	panel.vuelta.p = math.Clamp(panel.vuelta.p, -60, 45)
	panel.suave = LerpAngle(1 - math.exp(-14 * dt), panel.suave, panel.vuelta)
	panel.cerca = Lerp(1 - math.exp(-9 * dt), panel.cerca, panel.inclina)

	local pos, foco, fov
	if (ARRIBA:GetBool()) then
		pos, foco, fov = LerpVector(panel.cerca, L.Lugar(a, 40, 0, 100), L.Lugar(a, 24, 0, 72)), LerpVector(panel.cerca, L.Lugar(a, 9, 0, 30), L.Lugar(a, 8, 0, 30)), 58
	else
		pos, foco, fov = LerpVector(panel.cerca, L.Lugar(a, 45, 0, 60), L.Lugar(a, 27, 0, 54)), LerpVector(panel.cerca, L.Lugar(a, -8, 0, 39), L.Lugar(a, 4, 0, 30)), Lerp(panel.cerca, 87, 70)
	end

	local k = 1 - math.exp(-5 * dt)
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

hook.Add("RenderScene", "last_card", function(ojos, ang)
	local panel = C.panel
	if (!IsValid(panel) or !IsValid(panel.mesa) or !L.Mesa(LocalPlayer()) or !C.vistas[panel.mesa:EntIndex()]) then return end

	Mover(panel, ojos, ang)
	render.RenderView({origin = C.camara.pos, angles = C.camara.ang, fov = C.camara.fov, x = 0, y = 0, w = ScrW(), h = ScrH(), znear = 2, drawviewmodel = false, drawhud = true, dopostprocess = true})

	return true
end)

hook.Add("HUDShouldDraw", "last_card", function(que)
	if (IsValid(C.panel) and que != "CHudChat") then return false end
end)

hook.Add("ShouldDrawLocalPlayer", "last_card", function()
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

function C.Corta(texto, fuente, ancho)
	surface.SetFont(fuente)
	if (surface.GetTextSize(texto) <= ancho) then return texto end

	local n = utf8.len(texto) or #texto
	while (n > 1) do
		n = n - 1
		local corto = utf8.sub(texto, 1, n) .. "…"
		if (surface.GetTextSize(corto) <= ancho) then return corto end
	end
	return texto
end

function C.Caja(x, y, w, h, borde)
	draw.RoundedBox(10, x + 2, y + 4, w, h, Color(0, 0, 0, 90))
	if (borde) then draw.RoundedBox(10, x - 2, y - 2, w + 4, h + 4, borde) end
	draw.RoundedBox(9, x, y, w, h, borde and TINTA or FONDO)
end

function C.Tabla(x, y, w, h)
	draw.RoundedBox(20, x + 3, y + 8, w, h, Color(0, 0, 0, 130))
	draw.RoundedBox(20, x, y, w, h, CREMA)
	draw.RoundedBox(16, x + 5, y + 5, w - 10, h - 10, TINTA)
end

function C.Icono(c, x, y, tam, color)
	surface.SetMaterial(C.Cartel("i" .. c))
	surface.SetDrawColor(color or C.COLORES[c])
	surface.DrawTexturedRect(x - tam / 2, y - tam / 2, tam, tam)
end

local NAIPE, PUNTOS = {}, {}

for _, e in ipairs({{.5, -.5, -90}, {.5, .5, 0}, {-.5, .5, 90}, {-.5, -.5, 180}}) do
	local r, rx = .046, .0665
	for i = 0, 4 do
		local g = math.rad(e[3] + i * 22.5)
		local x = e[1] - rx * (e[1] > 0 and 1 or -1) + math.cos(g) * rx
		local y = e[2] - r * (e[2] > 0 and 1 or -1) + math.sin(g) * r
		PUNTOS[#PUNTOS + 1] = {x, y}
	end
end

function C.Naipe(figura, x, y, h, giro, luz)
	NAIPE[figura] = NAIPE[figura] or CreateMaterial("lastcard_naipe_" .. figura, "UnlitGeneric", {["$basetexture"] = "models/last_card/" .. (figura == 0 and "dorso" or "c_" .. figura), ["$vertexcolor"] = 1, ["$vertexalpha"] = 1})

	local w = h * .692
	local s, c = math.sin(math.rad(giro)), math.cos(math.rad(giro))
	local sombra, poli = {}, {}

	for i, p in ipairs(PUNTOS) do
		local px, py = p[1] * w, p[2] * h
		local qx, qy = x + px * c - py * s, y + px * s + py * c
		poli[i] = {x = qx, y = qy, u = p[1] + .5, v = p[2] + .5}
		sombra[i] = {x = qx + h * .012, y = qy + h * .022}
	end

	draw.NoTexture()
	surface.SetDrawColor(0, 0, 0, 90)
	surface.DrawPoly(sombra)
	surface.SetMaterial(NAIPE[figura])
	surface.SetDrawColor(luz, luz, luz)
	surface.DrawPoly(poli)
end

local PANEL = {}

function PANEL:Init()
	self:SetSize(ScrW(), ScrH())
	self:MakePopup()
	self:SetKeyboardInputEnabled(false)
	self.nace, self.vuelta, self.suave, self.zonas, self.cartas = RealTime(), Angle(), Angle(), {}, {}
	self.inclina, self.cerca, self.gira_rueda = 0, 0, 0
end

function PANEL:Think()
	local mesa = L.Mesa(LocalPlayer())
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
	local encima = !apagado and self:Zona(x, y, w, h, function() surface.PlaySound("last_card/carta2.wav") Hace() end)
	local r = math.Round(math.min(h * .28, 14))
	local hondo = math.max(math.Round(h * .09), 3)
	local k = apagado and .5 or encima and 1.18 or 1
	local function Tono(q) return Color(math.min(color.r * q, 255), math.min(color.g * q, 255), math.min(color.b * q, 255)) end

	draw.RoundedBox(r, x - 2, y - 2, w + 4, h + 4, TINTA)
	draw.RoundedBox(r - 1, x, y, w, h, Tono(k * .62))
	draw.RoundedBox(r - 1, x, y, w, h - hondo, Tono(k))

	fuente = fuente or "lastcard_boton"
	surface.SetFont(fuente)
	if (surface.GetTextSize(texto) > w - 14) then
		fuente = fuente == "lastcard_boton" and "lastcard_texto" or "lastcard_chico"
		surface.SetFont(fuente)
		if (surface.GetTextSize(texto) > w - 10) then fuente = "lastcard_chico" end
	end

	local my = y + (h - hondo) / 2
	draw.SimpleText(texto, fuente, x + w / 2 + 1, my + 2, Color(0, 0, 0, 120), MED, MED)
	draw.SimpleText(texto, fuente, x + w / 2, my, apagado and ColorAlpha(CREMA, 110) or CREMA, MED, MED)
	return encima
end

function PANEL:OnMousePressed(boton)
	local mx, my = self:CursorPos()

	if (boton == MOUSE_RIGHT) then
		if (self.elige) then self.elige = nil return end
		self.gira = {mx, my}
		return
	end
	if (boton == MOUSE_MIDDLE) then self.vuelta, self.inclina = Angle(), 0 return end
	if (boton != MOUSE_LEFT) then return end

	for i = #self.zonas, 1, -1 do
		local z = self.zonas[i]
		if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then z[5]() return end
	end

	if (self.elige) then self.elige = nil return end
	if (self.sobre) then self:Toca(self.sobre) elseif (self.mazo) then C.Pide("roba") end
end

function PANEL:OnMouseWheeled(d) self.gira_rueda = d * .2 end
function PANEL:Abre(capa) self.capa, self.elige = capa, nil end
function PANEL:Cierra() self.capa = nil end

function PANEL:Sirve(v, id)
	return C.Libre(v, v.yo) and (!v.mio.robada or v.mio.robada == id) and L.Vale(v.e, id)
end

function PANEL:Juega(v, id, color)
	local c = self.cartas[id]
	if (c) then
		local hacia = gui.ScreenToVector(c.x, c.y)
		v.suelta = {id = id, p = self.mesa:WorldToLocal(C.camara.pos + hacia * 20), g = Angle(-55, L.Frente(v.yo), 0)}
	end

	self.elige, self.sobre = nil, nil
	C.Pide("juega", {id, color})
end

function PANEL:Toca(id)
	local v = C.vistas[self.mesa:EntIndex()]
	if (!v) then return end

	if (!self:Sirve(v, id)) then
		if (self.cartas[id]) then self.cartas[id].no = RealTime() end
		surface.PlaySound("last_card/pasa.wav")
	elseif (L.CARTAS[id].c == 5) then
		self.elige = id
		surface.PlaySound("last_card/carta1.wav")
	else
		self:Juega(v, id)
	end
end

local function Orden(p, q)
	local a, b = L.CARTAS[p], L.CARTAS[q]
	if (a.c != b.c) then return a.c < b.c end
	if (a.v != b.v) then return a.v < b.v end
	return p < q
end

function PANEL:Mano(v, k)
	local W, H = ScrW(), ScrH()
	local mano = table.Copy(v.mio.mano or {})
	local ahora = CurTime()
	table.sort(mano, Orden)

	local tengo, nuevas = {}, 0
	for _, id in ipairs(mano) do tengo[id] = true end
	for id in pairs(self.cartas) do if (!tengo[id]) then self.cartas[id] = nil end end

	local sale = self.mesa:LocalToWorld(L.MAZO):ToScreen()
	local repartiendo = v.reparte and ahora < v.reparte
	for _, id in ipairs(v.mio.mano or {}) do
		if (!self.cartas[id]) then
			local nace = ahora
			if (repartiendo) then
				local lugar = table.KeyFromValue(v.orden, v.yo) or 1
				nace = v.baraja + 1.1 + (nuevas * #v.orden + lugar - 1) * .07 + .12
			elseif (self.lista) then
				nace = ahora + nuevas * .13 + .12
			end
			nuevas = nuevas + 1
			self.cartas[id] = {x = sale.x, y = sale.y, g = 0, h = 60 * k, nace = nace}
		end
	end
	self.lista = true

	local visibles = {}
	for _, id in ipairs(mano) do if (ahora >= self.cartas[id].nace) then visibles[#visibles + 1] = id end end

	local n = #visibles
	local alto = (n > 14 and 196 or 224) * k
	local ancho = alto * .692
	local paso = math.min(ancho * .74, W * .5 / math.max(n, 1))
	local abre = math.min(3, 30 / math.max(n, 1))
	local mx, my = self:CursorPos()
	local toca = C.Libre(v, v.yo)
	local antes = self.sobre
	self.sobre = nil

	if (!self.tapado and !self.elige and !self.gira and vgui.GetHoveredPanel() == self) then
		local libre = true
		for _, z in ipairs(self.zonas) do if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then libre = false end end

		for i = n, 1, -1 do
			local c = self.cartas[visibles[i]]
			local s, q = math.sin(math.rad(-c.g)), math.cos(math.rad(-c.g))
			local dx, dy = mx - c.x, my - c.y
			local px, py = dx * q - dy * s, dx * s + dy * q
			if (libre and math.abs(px) < c.h * .346 and py > -c.h / 2 and py < c.h / 2 + 70 * k) then self.sobre = visibles[i] break end
		end
	end
	if (self.sobre and self.sobre != antes) then surface.PlaySound("last_card/reparte" .. math.random(3) .. ".wav") end

	local dt = 1 - math.exp(-13 * RealFrameTime())
	local function Una(i)
		local id = visibles[i]
		local c = self.cartas[id]
		local lejos = i - (n + 1) / 2
		local g = lejos * abre
		local sirve = toca and self:Sirve(v, id)
		local sube = (sirve and 26 or 0) + ((self.sobre == id or self.elige == id) and 34 or 0)
		local no = c.no and math.max(0, 1 - (RealTime() - c.no) / .35) or 0

		c.x = Lerp(dt, c.x, W / 2 + lejos * paso)
		c.y = Lerp(dt, c.y, H - alto * .47 - sube * k + math.abs(g) ^ 1.5 * .55 * k)
		c.g = Lerp(dt, c.g, g)
		c.h = Lerp(dt, c.h, alto * ((self.sobre == id or self.elige == id) and 1.12 or 1))

		if (sirve) then
			local r = math.rad(c.g)
			local col = C.CLAROS[L.CARTAS[id].c] or CREMA
			surface.SetMaterial(C.Cartel("brillo"))
			surface.SetDrawColor(col.r, col.g, col.b, 150 + 50 * math.sin(RealTime() * 4))
			surface.DrawTexturedRectRotated(c.x, c.y, c.h * 1.05, c.h * 1.45, -c.g)
		end
		C.Naipe(L.Figura(id), c.x + math.sin(RealTime() * 60) * no * 7 * k, c.y, c.h, c.g, toca and !sirve and 128 or 255)
	end

	for i = 1, n do if (visibles[i] != self.sobre) then Una(i) end end
	for i = 1, n do if (visibles[i] == self.sobre) then Una(i) end end

	return alto
end

function PANEL:Jugadores(v, k)
	local e = v.e
	local w, h, y = 300 * k, 58 * k, 24 * k

	for a = 1, L.LUGARES do
		local s, j = e.s[a], e.j[a]

		if (s) then
			local x = 24 * k
			local toca = e.fase == "juego" and e.turno == a
			local n = v.n[a] or 0

			C.Caja(x, y, w, h, toca and (C.CLAROS[v.color or 0] or CREMA) or nil)
			draw.SimpleText(C.Corta(C.Nombre(v, a), "lastcard_texto", w - (j and 150 or 120) * k), "lastcard_texto", x + 16 * k, y + (j and e.cfg.meta > 0 and 20 or 29) * k, a == v.yo and C.CLAROS[2] or CREMA, IZQ, MED)

			if (j and e.fase != "sala") then
				if (e.cfg.meta > 0) then draw.SimpleText(T("puntos", j.puntos), "lastcard_chico", x + 16 * k, y + 42 * k, SUAVE, IZQ, MED) end

				local g, u = v.globos[a], v.ultima
				local texto, va, dura, color = nil, 0, 0
				if (g and CurTime() - g.t < 1.6) then texto, va, dura, color = g.texto, CurTime() - g.t, 1.6, g.color
				elseif (u and u.a == a and CurTime() - u.t < 2) then texto, va, dura, color = T("ultima"), CurTime() - u.t, 2, AMBAR end

				if (texto) then
					local z, alfa = C.Salta(va, dura)
					surface.SetFont("lastcard_texto")
					local tw = surface.GetTextSize(texto) + 30 * k
					surface.SetAlphaMultiplier(alfa)
						draw.RoundedBox(9, x + w + 10 * k - 2, y + h / 2 - 19 * k * z - 2, tw + 4, 38 * k * z + 4, TINTA)
						draw.RoundedBox(8, x + w + 10 * k, y + h / 2 - 19 * k * z, tw, 38 * k * z, color)
						draw.SimpleText(texto, "lastcard_texto", x + w + 10 * k + tw / 2, y + h / 2, CREMA, MED, MED)
					surface.SetAlphaMultiplier(1)
				elseif (s.ido) then
					draw.SimpleTextOutlined(T("ausente"), "lastcard_chico", x + w + 12 * k, y + h / 2, CREMA, IZQ, MED, 1, color_black)
				end

				local ultima = n == 1 and math.floor(RealTime() * 3) % 2 == 0
				surface.SetMaterial(C.Cartel("naipe"))
				surface.SetDrawColor(ultima and C.CLAROS[1] or CREMA)
				surface.DrawTexturedRect(x + w - 66 * k, y + 2 * k, 54 * k, 54 * k)
				draw.SimpleText(n, "lastcard_boton", x + w - 39 * k, y + 29 * k, TINTA, MED, MED)
			elseif (s.maquina) then
				draw.SimpleText(T("maquina"), "lastcard_chico", x + w - 14 * k, y + 29 * k, SUAVE, DER, MED)
			end
			y = y + h + 9 * k
		end
	end
	return y
end

function PANEL:Diario(v, k, desde)
	local y = ScrH() - 34 * k
	for i, d in ipairs(v.diario) do
		local alfa = math.Clamp(14 - (CurTime() - d.t), 0, 1) * (1 - (i - 1) * .11)
		if (alfa > 0 and y > desde + 20 * k) then
			draw.SimpleTextOutlined(d.texto, "lastcard_chico", 30 * k, y, ColorAlpha(d.a == v.yo and C.CLAROS[2] or CREMA, 255 * alfa), IZQ, MED, 1, Color(0, 0, 0, 200 * alfa))
			y = y - 23 * k
		end
	end
end

local function Dice(v)
	local e = v.e
	if (e.fase == "sala") then return T("sala") end
	if (e.fase == "reparte" or v.reparte and CurTime() < v.reparte) then return T("reparte") end
	if (e.fase == "ronda" or e.fase == "final") then return T("d_gana", C.Nombre(v, e.gana), e.sumo) end
	if (e.ocupado and v.diario[1]) then return v.diario[1].texto end
	if (e.turno != v.yo) then return T("turno_de", C.Nombre(v, e.turno)) end
	if (e.obliga) then return T("te_comes", e.pena), true end
	if (e.pena > 0) then return T("responde", e.pena), true end
	if (v.mio.robada) then return T("sirve_robada"), true end
	return T("tu_turno"), true
end

function PANEL:Arriba(v, k)
	local W, e = ScrW(), v.e
	local juega = e.fase == "juego" and v.color
	local w, h = 640 * k, 74 * k
	local x, y = W / 2 - w / 2, 20 * k
	local texto, mio = Dice(v)
	local color = juega and C.COLORES[v.color] or GRIS

	C.Caja(x, y, w, h, mio and CREMA or nil)
	if (juega) then
		draw.RoundedBoxEx(9, x, y, h, h, color, true, false, true, false)
		C.Icono(v.color, x + h / 2, y + h / 2, 52 * k, CREMA)
	end

	local cx = juega and x + h + (w - h * 1.9) / 2 or W / 2
	draw.SimpleText(C.Corta(texto, "lastcard_boton", w - (juega and h * 2 or 20 * k)), "lastcard_boton", cx, y + (juega and 32 or 37) * k, mio and C.CLAROS[2] or CREMA, MED, MED)

	if (!juega) then return end

	if (e.cfg.turno > 0 and C.Libre(v, e.turno)) then
		local queda = math.max(e.fin - CurTime(), 0)
		draw.SimpleText(math.ceil(queda), "lastcard_boton", x + w - 34 * k, y + 32 * k, queda < 6 and C.CLAROS[1] or SUAVE, MED, MED)
		draw.RoundedBox(3, x + h + 18 * k, y + 56 * k, w - h - 36 * k, 6 * k, TINTA)
		draw.RoundedBox(3, x + h + 18 * k, y + 56 * k, (w - h - 36 * k) * math.Clamp(queda / e.cfg.turno, 0, 1), 6 * k, queda < 6 and ROJO or C.CLAROS[v.color])
	end

	if (e.pena > 0) then
		draw.RoundedBox(12, x + w + 14 * k, y + 9 * k, 100 * k, 56 * k, ROJO)
		draw.SimpleText("+" .. e.pena, "lastcard_grande", x + w + 64 * k, y + 36 * k, CREMA, MED, MED)
	end
end

function PANEL:Botones(v, k)
	local e = v.e
	local w, h = 236 * k, 44 * k
	local x, y = ScrW() - w - 24 * k, 24 * k

	local function Uno(texto, Hace, color)
		self:Boton(x, y, w, h, texto, color or GRIS, Hace, false, "lastcard_texto")
		y = y + h + 11 * k
	end

	Uno(T("levantarse"), function() if (e.fase != "sala" and e.fase != "final") then self:Abre("salir") else C.Pide("salir") end end)
	Uno(T(ARRIBA:GetBool() and "ojos" or "arriba"), C.CambiaVista)
	Uno(T("reglas"), function() self:Abre("reglas") end)

	for _, i in ipairs(C.IDIOMAS) do
		if (i[1] == C.Idioma()) then
			Uno("      " .. i[2], function() self:Abre("idioma") end)
			C.Bandera(i[3], x + 18 * k, y - h, 27 * k)
		end
	end
end

function PANEL:Acciones(v, k)
	local e, libre = v.e, C.Libre(v, v.yo)
	local w, h = 330 * k, 62 * k
	local x, y = ScrW() - w - 30 * k, ScrH() - 92 * k
	local cx, j = x + w / 2, e.j[v.yo]
	if (!j) then return end

	local puedo = false
	for _, id in ipairs(v.mio.mano) do puedo = puedo or self:Sirve(v, id) end

	if (libre and v.mio.robada) then
		local m = (w - 12 * k) / 2
		self:Boton(x, y, m, h, T("guardarla"), GRIS, function() C.Pide("pasa") end)
		self:Boton(x + m + 12 * k, y, m, h, T("jugarla"), VERDE, function() self:Toca(v.mio.robada) end)
	elseif (libre) then
		self:Boton(x, y, w, h, e.pena > 0 and T("comerse", e.pena) or T("robar"), e.pena > 0 and ROJO or AZUL, function() C.Pide("roba") end)
	end

	local mia = e.expuesto == v.yo
	local late = 1 + .04 * math.sin(RealTime() * 9)
	local gw, gh = w * late, 84 * k * late
	local function Grande(texto, abajo, color, que)
		self:Boton(cx - gw / 2, y - 92 * k - gh / 2, gw, gh, texto, color, function() C.Pide(que) end)
		draw.SimpleTextOutlined(C.Corta(abajo, "lastcard_chico", w + 20 * k), "lastcard_chico", cx, y - 26 * k, CREMA, MED, MED, 1, Color(0, 0, 0, 220))
	end

	if (!j.dijo and (mia or puedo and #v.mio.mano == 2)) then
		Grande(T("ultima"), T(mia and "ultima_ya" or "ultima_antes"), AMBAR, "grita")
	elseif (e.expuesto and !mia and CurTime() > e.expuesto_t + 1) then
		Grande(T("cazar"), T("no_grito", C.Nombre(v, e.expuesto)), ROJO, "caza")
	end
end

function PANEL:Mazo(v, k)
	self.mazo = false
	if (self.tapado or self.elige or self.sobre or !C.Libre(v, v.yo) or v.mio.robada) then return end

	local p = self.mesa:LocalToWorld(L.MAZO + Vector(0, 0, 1)):ToScreen()
	local mx, my = self:CursorPos()
	for _, z in ipairs(self.zonas) do if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then return end end
	if (!p.visible or math.Distance(mx, my, p.x, p.y) > 70 * k) then return end

	self.mazo = true
	draw.SimpleTextOutlined(T("robar"), "lastcard_texto", p.x, p.y - 74 * k, CREMA, MED, MED, 2, Color(0, 0, 0, 220))
end

function PANEL:Elegir(v, k)
	if (!self:Sirve(v, self.elige)) then self.elige = nil return end

	local W, H = ScrW(), ScrH()
	local tam, sep = 150 * k, 16 * k
	local w, h = tam * 4 + sep * 5, tam + 92 * k
	local x, y = W / 2 - w / 2, H * .5 - h / 2

	self:Zona(x, y, w, h, function() end)
	C.Tabla(x, y, w, h)
	draw.SimpleText(T("elegi_color"), "lastcard_boton", W / 2, y + 38 * k, CREMA, MED, MED)

	for c = 1, 4 do
		local bx, by = x + sep + (c - 1) * (tam + sep), y + 70 * k
		local encima = self:Zona(bx, by, tam, tam, function() self:Juega(v, self.elige, c) end)
		draw.RoundedBox(18, bx - 3, by - 3, tam + 6, tam + 6, encima and CREMA or TINTA)
		draw.RoundedBox(16, bx, by, tam, tam, encima and C.CLAROS[c] or C.COLORES[c])
		C.Icono(c, bx + tam / 2, by + tam / 2, tam * (encima and .72 or .62), CREMA)
	end
end

function PANEL:Avisos(v, k)
	local W, H, ahora = ScrW(), ScrH(), CurTime()

	if (v.ultima and v.ultima.a == v.yo and ahora - v.ultima.t < 1.8) then
		local z, alfa = C.Salta(ahora - v.ultima.t, 1.8)
		surface.SetMaterial(C.Cartel("ultima_" .. C.Idioma()))
		surface.SetDrawColor(255, 255, 255, 255 * alfa)
		surface.DrawTexturedRect(W / 2 - 420 * k * z, H * .26 - 105 * k * z, 840 * k * z, 210 * k * z)
	end

	if (v.gane and ahora - v.gane.t < 2.6) then
		local z, alfa = C.Salta(ahora - v.gane.t, 2.6)
		if (v.gane.a == v.yo) then
			surface.SetMaterial(C.Cartel("gana_" .. C.Idioma()))
			surface.SetDrawColor(255, 255, 255, 255 * alfa)
			surface.DrawTexturedRect(W / 2 - 480 * k * z, H * .28 - 120 * k * z, 960 * k * z, 240 * k * z)
		else
			draw.SimpleTextOutlined(T("gana_otro", C.Nombre(v, v.gane.a)), "lastcard_grande", W / 2, H * .43, ColorAlpha(CREMA, 255 * alfa), MED, MED, 3, Color(20, 16, 28, 240 * alfa))
		end
	end

	if (C.nota and RealTime() - C.nota.t < 5) then
		surface.SetFont("lastcard_boton")
		local w = surface.GetTextSize(C.nota.texto) + 50 * k
		surface.SetAlphaMultiplier(math.Clamp(5 - (RealTime() - C.nota.t), 0, 1))
			draw.RoundedBox(10, W / 2 - w / 2, 160 * k, w, 48 * k, ROJO)
			draw.SimpleText(C.nota.texto, "lastcard_boton", W / 2, 184 * k, CREMA, MED, MED)
		surface.SetAlphaMultiplier(1)
	end
end

function PANEL:Paint(W, H)
	local v = IsValid(self.mesa) and C.vistas[self.mesa:EntIndex()]

	self.zonas = {}
	if (!v or !v.yo or !v.e.s[v.yo]) then return end

	local k, e = H / 1080, v.e
	if (e.fase == "sala" and self.capa == "salir") then self.capa = nil end
	if (e.fase != "juego") then self.elige = nil end

	local fin = v.gane and CurTime() - v.gane.t > 2.8
	local grande = self.capa or e.fase == "sala" and "sala" or (e.fase == "ronda" or e.fase == "final") and fin and "puestos"
	self.tapado = self.capa != nil

	self:Arriba(v, k)
	local y = self:Jugadores(v, k)
	self:Diario(v, k, y)
	self:Botones(v, k)

	if (e.fase == "juego" or e.fase == "reparte") then
		self:Acciones(v, k)
		self:Mano(v, k)
		self:Mazo(v, k)
		if (self.elige) then self:Elegir(v, k) end
	else
		self.cartas, self.lista = {}, nil
	end
	self:Avisos(v, k)

	if (grande) then
		if (self.capa) then
			surface.SetDrawColor(0, 0, 0, 130)
			surface.DrawRect(0, 0, W, H)
		end
		self.tapado = false
		C.CAPAS[grande](self, v, k)
	end
end

vgui.Register("LastCardJuego", PANEL, "EditablePanel")

function C.CambiaVista() RunConsoleCommand("lastcard_arriba", ARRIBA:GetBool() and "0" or "1") end

function C.Cerrar()
	if (IsValid(C.panel)) then C.panel:Remove() end
end

net.Receive("lastcard_vista", function()
	if (!net.ReadBool()) then C.Cerrar() return end

	timer.Create("lastcard_abrir", .05, 60, function()
		local mesa, a = L.Mesa(LocalPlayer())
		local v = mesa and C.vistas[mesa:EntIndex()]
		if (!v or !v.e.s[a]) then return end

		timer.Remove("lastcard_abrir")
		C.Cerrar()
		C.nota = nil
		C.panel = vgui.Create("LastCardJuego")
		C.panel.mesa = mesa
		surface.PlaySound("last_card/entra.wav")
	end)
end)

net.Receive("lastcard_aviso", function()
	local texto = T(net.ReadString())

	if (IsValid(C.panel)) then
		C.nota = {texto = texto, t = RealTime()}
	else
		chat.AddText(C.CLAROS[2], "[Last Card] ", CREMA, texto)
	end
end)

hook.Add("PlayerBindPress", "last_card", function(_, tecla, baja)
	local panel = C.panel
	if (!IsValid(panel)) then return end

	if (baja and tecla:find("+use", 1, true)) then C.CambiaVista() return true end

	if (tecla:find("+jump", 1, true)) then
		local v = C.vistas[panel.mesa:EntIndex()]
		if (baja and v and !panel.capa and !panel.elige and C.Libre(v, v.yo)) then C.Pide(v.mio.robada and "pasa" or "roba") end
		return true
	end

	if (tecla:find("^slot") or tecla:find("^inv") or tecla:find("+duck", 1, true)) then return true end
end)

hook.Add("CreateMove", "last_card", function(cmd)
	if (IsValid(C.panel)) then
		cmd:ClearMovement()
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)
		cmd:RemoveKey(IN_USE)
	end
end)

