-- oink.industries
-- lua source: addons/jma/lua/tragamonedas/cl_juego.lua
local C = TRAGA.C
local R = TRAGA.R
local T = C.T

local CREMA, ORO, NEGRO = Color(246, 238, 220), Color(214, 170, 92), Color(16, 12, 13)
local FONDO, SUAVE = Color(22, 17, 18, 232), Color(196, 186, 168)
local VERDE, MORADO, ROJO, GRIS = Color(30, 100, 58), Color(96, 40, 128), Color(176, 30, 34), Color(58, 52, 53)

local function Fuentes()
	local k = ScrH() / 1080
	local function F(nombre, tam, peso) surface.CreateFont(nombre, {font = "Roboto", size = math.max(math.Round(tam * k), 11), weight = peso, extended = true, antialias = true}) end

	F("traga_boton", 25, 700)
	F("traga_texto", 21, 500)
	F("traga_chico", 17, 500)
	F("traga_grande", 36, 800)
	surface.CreateFont("traga_titulo", {font = "Georgia", size = math.Round(34 * k), weight = 800, extended = true, antialias = true})
	surface.CreateFont("traga_led", {font = "Roboto", size = 62, weight = 800, extended = true, antialias = true})
	surface.CreateFont("traga_tecla", {font = "Roboto", size = 46, weight = 900, extended = true, antialias = true})
	surface.CreateFont("traga_pozo", {font = "Roboto", size = 108, weight = 900, extended = true, antialias = true})
	surface.CreateFont("traga_festejo", {font = "Roboto", size = 150, weight = 900, extended = true, antialias = true})
end

Fuentes()
hook.Add("OnScreenSizeChanged", "tragamonedas_casino", Fuentes)

function C.Pide(que, x)
	net.Start("traga_pide")
		net.WriteString(que)
		net.WriteDouble(x or 0)
	net.SendToServer()
end

C.camara = C.camara or {pos = Vector(), ang = Angle(), fov = 78}

local LADO = CreateClientConVar("traga_costado", "0", true, false)
local MUSICA = CreateClientConVar("traga_musica", "1", true, false)
local OJOS = Vector(0, -30, 50)

function C.Musica(tema)
	C.quiere = tema

	if (IsValid(C.musica)) then C.musica:Stop() end
	C.musica = nil
	if (!tema or !MUSICA:GetBool()) then return end

	sound.PlayFile("sound/tragamonedas_casino/musica_" .. tema .. ".wav", "noplay noblock", function(canal)
		if (!IsValid(canal)) then return end
		if (C.quiere != tema or !IsValid(C.panel)) then canal:Stop() return end

		canal:EnableLooping(true)
		canal:SetVolume(.45)
		canal:Play()
		C.musica = canal
	end)
end

local function Tecla(k) return !gui.IsGameUIVisible() and !IsValid(vgui.GetKeyboardFocus()) and input.IsKeyDown(k) end

local function Mover(panel, ojos, ang)
	local mesa, c = panel.mesa, C.camara
	local dt = RealFrameTime()

	panel.inclina = math.Approach(panel.inclina, math.Clamp(panel.inclina + (Tecla(KEY_W) and .1 or 0) - (Tecla(KEY_S) and .1 or 0) + panel.gira_rueda, 0, 1), dt * (panel.gira_rueda != 0 and 100 or 1.6))
	panel.gira_rueda = 0

	local x, y = gui.MousePos()
	if (panel.gira) then
		panel.vuelta.y = panel.vuelta.y - (x - panel.gira[1]) * .16
		panel.vuelta.p = panel.vuelta.p + (y - panel.gira[2]) * .14
		panel.gira[1], panel.gira[2] = x, y
	end

	panel.vuelta.y = math.Clamp(panel.vuelta.y, -120, 120)
	panel.vuelta.p = math.Clamp(panel.vuelta.p, -60, 50)
	panel.suave = LerpAngle(1 - math.exp(-14 * dt), panel.suave, panel.vuelta)
	panel.cerca = Lerp(1 - math.exp(-9 * dt), panel.cerca, panel.inclina)

	local pos, foco, fov
	if (LADO:GetBool()) then
		pos, foco, fov = LerpVector(panel.cerca, Vector(56, -76, 68), Vector(42, -58, 60)), Vector(6, -12, 47), 64
	else
		pos, foco, fov = LerpVector(panel.cerca, Vector(0, -67, 55), Vector(0, -40, 48)), LerpVector(panel.cerca, Vector(0, -9, 48.5), Vector(0, -9, 43)), 76
	end

	local tr = util.TraceLine({start = mesa:LocalToWorld(OJOS), endpos = mesa:LocalToWorld(pos), mask = MASK_SOLID_BRUSHONLY})
	if (tr.Hit) then pos = mesa:WorldToLocal(tr.HitPos + tr.HitNormal * 3) end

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

hook.Add("RenderScene", "tragamonedas_casino", function(ojos, ang)
	local panel = C.panel
	if (!IsValid(panel) or !IsValid(panel.mesa) or !TRAGA.Mesa(LocalPlayer()) or !C.vistas[panel.mesa:EntIndex()]) then return end

	Mover(panel, ojos, ang)
	render.RenderView({origin = C.camara.pos, angles = C.camara.ang, fov = C.camara.fov, x = 0, y = 0, w = ScrW(), h = ScrH(), znear = 2, drawviewmodel = false, drawhud = true, dopostprocess = true})

	return true
end)

hook.Add("HUDShouldDraw", "tragamonedas_casino", function(que)
	if (IsValid(C.panel) and que != "CHudChat") then return false end
end)

hook.Add("ShouldDrawLocalPlayer", "tragamonedas_casino", function()
	if (IsValid(C.panel)) then return LADO:GetBool() and C.camara.pos:DistToSqr(LocalPlayer():EyePos()) > 26 * 26 end
end)

hook.Add("PrePlayerDraw", "tragamonedas_casino", function(ply)
	if (!IsValid(C.panel)) then return end
	if (ply == LocalPlayer()) then
		if (!LADO:GetBool()) then return true end
		return
	end

	local d = ply:WorldSpaceCenter() - C.camara.pos
	if (math.abs(d.z) < 46 and d:Length2DSqr() < 30 * 30) then return true end
end)

local BOTONES = {{-13.4, "salir"}, {-9.6, "reglas"}, {-5.8, "menos"}, {-2, "mas"}, {1.8, "maximo"}, {5.6, "compra"}}
local TECLADO = 2.56 / 7.2

function C.Apunta(mesa, x, y)
	local c, W, H = C.camara, ScrW(), ScrH()
	local t = math.tan(math.rad(c.fov / 2))
	local dir = c.ang:Forward() + c.ang:Right() * t * (x / W * 2 - 1) - c.ang:Up() * t * H / W * (y / H * 2 - 1)
	local p = mesa:WorldToLocal(c.pos)
	local d = (mesa:WorldToLocal(mesa:GetPos() + dir)):GetNormalized()

	local bocha, eje = C.Bocha(C.vistas[mesa:EntIndex()])
	for q = 0, 6 do
		local b = LerpVector(q / 6, bocha, eje)
		local a = b - p
		if ((a - d * a:Dot(d)):LengthSqr() < (q == 0 and 7 or 3)) then return "tira" end
	end

	local k = (33.8 + (p.y + 9.6) * TECLADO - p.z) / (d.z - d.y * TECLADO)
	if (k < 0) then return end

	local tx, ty = p.x + d.x * k, p.y + d.y * k
	if ((tx - 12) ^ 2 + (ty + 13.2) ^ 2 < 6) then return "tira" end
	if (math.abs(ty + 13.2) > 1.5) then return end
	for _, b in ipairs(BOTONES) do if (math.abs(tx - b[1]) < 1.7) then return b[2] end end
end

local BANDERA = {}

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
	self.inclina, self.cerca, self.gira_rueda = 0, 0, 0
end

function PANEL:OnRemove() C.Musica() end

function PANEL:Vista() return IsValid(self.mesa) and C.vistas[self.mesa:EntIndex()] end

function PANEL:Think()
	if (TRAGA.Mesa(LocalPlayer()) != self.mesa or !LocalPlayer():Alive()) then self:Remove() return end
	if (self.gira and !input.IsMouseDown(MOUSE_RIGHT)) then self.gira = nil end

	local v = self:Vista()
	if (!v or !self.auto or self.capa or (self.espera or 0) > RealTime()) then return end
	if (!v.r or C.Terminada(v) or v.info.total == 0 and C.Libre(v)) then self:Tira() end
end

function PANEL:Tira(compra)
	local v = self:Vista()
	if (!v or (self.espera or 0) > RealTime()) then return end

	if (!C.Libre(v)) then
		if (C.Gira(v) and !v.r.corta) then C.Pide("frena") end
		return
	end

	self.espera = RealTime() + .35
	C.Pide(compra and "compra" or "tira")
end

function PANEL:Apuesta(d)
	local v = self:Vista()
	if (!v or !C.Libre(v)) then return end

	local lista, donde = {}, 1
	for i, x in ipairs(TRAGA.APUESTAS) do if (x <= v.e.cfg.tope and (d != 0 or i == 1 or x <= C.Tengo())) then lista[#lista + 1] = x end end
	for i, x in ipairs(lista) do if (x <= v.e.ap) then donde = i end end

	C.Pide("apuesta", lista[d == 0 and #lista or math.Clamp(donde + d, 1, #lista)])
end

function PANEL:Hace(que)
	if (que == "tira") then self:Tira()
	elseif (que == "salir") then
		local v = self:Vista()
		if (v and C.Terminada(v)) then C.Pide("salir") else self.capa = "salir" end
	elseif (que == "menos") then self:Apuesta(-1)
	elseif (que == "mas") then self:Apuesta(1)
	elseif (que == "maximo") then self:Apuesta(0)
	elseif (que == "auto") then self.auto = !self.auto
	elseif (que == "reglas") then self.capa = "reglas"
	elseif (que == "compra") then
		local v = self:Vista()
		if (v and v.e.cfg.compra and C.Libre(v)) then self.capa = "compra" end
	end
end

function PANEL:Zona(x, y, w, h, Hace)
	if (self.tapado) then return false end
	local mx, my = self:CursorPos()
	table.insert(self.zonas, {x, y, w, h, Hace})
	return mx >= x and mx < x + w and my >= y and my < y + h
end

function PANEL:Boton(x, y, w, h, texto, color, Hace, apagado, fuente)
	local encima = !apagado and self:Zona(x, y, w, h, function(mx) surface.PlaySound("tragamonedas_casino/boton.wav") Hace(mx) end)
	local r = math.Round(h * .2)

	if (encima) then y = y - 2 end

	draw.RoundedBox(r, x + 2, y + 4, w, h, Color(0, 0, 0, 110))
	draw.RoundedBox(r, x, y, w, h, apagado and Color(96, 82, 62) or encima and Color(255, 218, 140) or ORO)
	draw.RoundedBox(r - 1, x + 2, y + 2, w - 4, h - 4, encima and Color(math.min(color.r * 1.35, 255), math.min(color.g * 1.35, 255), math.min(color.b * 1.35, 255)) or apagado and Color(color.r * .6, color.g * .6, color.b * .6) or color)
	surface.SetDrawColor(255, 255, 255, apagado and 10 or 34)
	surface.DrawRect(x + r, y + 3, w - r * 2, 1)

	fuente = fuente or "traga_boton"
	surface.SetFont(fuente)
	local tw = surface.GetTextSize(texto)

	if (tw > w - 12) then
		fuente = fuente == "traga_boton" and "traga_texto" or "traga_chico"
		surface.SetFont(fuente)
		if (surface.GetTextSize(texto) > w - 8) then fuente = "traga_chico" end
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

	if (self.tapado) then return end

	local que = C.Apunta(self.mesa, mx, my)
	if (!que) then return end
	if (que != "tira") then surface.PlaySound("tragamonedas_casino/boton.wav") end
	self:Hace(que)
end

function PANEL:OnMouseWheeled(d) self.gira_rueda = d * .25 end

local function Medidor(x, y, w, h, nombre, valor, color)
	draw.RoundedBox(6, x, y, w, h, NEGRO)
	draw.SimpleText(nombre, "traga_chico", x + w / 2, y + h * .25, SUAVE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	surface.SetFont("traga_boton")
	draw.SimpleText(valor, surface.GetTextSize(valor) > w - 10 and "traga_chico" or "traga_boton", x + w / 2, y + h * .67, color, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function PANEL:Abajo(v, k)
	local W, H, e = ScrW(), ScrH(), v.e
	local libre, gira, premio = C.Libre(v), C.Gira(v), C.Premio(v)

	k = math.min(k, (W - 24) / 1740)
	local w, h = 1740 * k, 92 * k
	local x, y = W / 2 - w / 2, H - h - 20 * k

	Caja(x, y, w, h)
	self:Zona(x, y, w, h, function() end)

	local by, bh = y + 14 * k, h - 28 * k
	x = x + 14 * k

	local function Uno(ancho, texto, color, que, apagado, fuente)
		self:Boton(x, by, ancho * k, bh, texto, color, function() self:Hace(que) end, apagado, fuente)
		x = x + (ancho + 8) * k
	end

	local function Mide(ancho, nombre, valor, color)
		Medidor(x, by, ancho * k, bh, nombre, valor, color)
		x = x + (ancho + 8) * k
	end

	Uno(136, T("cobrar"), GRIS, "salir", false, "traga_texto")
	Uno(128, T("premios"), GRIS, "reglas", false, "traga_texto")
	if (TRAGA.Config.BuyBonus) then Uno(190, T("bonus"), MORADO, "compra", !libre or !e.cfg.compra, "traga_texto") else x = x + 198 * k end

	Mide(214, T("credito"), C.Plata(C.Tengo()), CREMA)
	Uno(54, "-", GRIS, "menos", !libre)
	Mide(150, T("apuesta"), C.N(e.ap), ORO)
	Uno(54, "+", GRIS, "mas", !libre)
	Mide(180, T("premio"), C.N(premio), premio > 0 and Color(130, 255, 120) or ORO)

	Uno(136, T("maximo"), GRIS, "maximo", !libre, "traga_texto")
	Uno(118, T("auto"), self.auto and VERDE or GRIS, "auto", false, "traga_texto")
	self:Boton(x, by, 98 * k, bh, T("rapido"), e.rapido and VERDE or GRIS, function() C.Pide("rapido", e.rapido and 0 or 1) end, false, "traga_texto")
	x = x + 106 * k
	Uno(166, T(gira and "parar" or "tirar"), ROJO, "tira", !libre and (!gira or v.r.corta))
end

function C.Tengo()
	local ply = LocalPlayer()

	if (ix) then
		local char = ply:GetCharacter()
		return char and char:GetMoney() or 0
	end

	if (!DarkRP and getwblmoneycl) then return getwblmoneycl() or 0 end

	return ply.getDarkRPVar and ply:getDarkRPVar("money") or 0
end

function PANEL:Arriba(v, k)
	local ay = 24 * k

	surface.SetAlphaMultiplier(math.Clamp(16 - (RealTime() - self.nace), 0, 1))
	for _, parte in ipairs(string.Explode("   ·   ", T("ayuda"))) do
		draw.SimpleTextOutlined(parte, "traga_chico", 30 * k, ay, ColorAlpha(CREMA, 200), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 160))
		ay = ay + 21 * k
	end
	surface.SetAlphaMultiplier(1)

	if (v.r and v.r.m[2] and !C.Terminada(v)) then
		local _, _, i = C.Paso(v)
		if (i > 1 and C.Reloj(v) < v.info.cierre) then
			local w = 430 * k
			local x = ScrW() / 2 - w / 2
			Caja(x, 18 * k, w, 74 * k)
			draw.SimpleText(T("gratis", i - 1, R.TIROS), "traga_boton", x + w / 2, 40 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
			draw.SimpleText(T("gratis_van", C.Plata(C.Premio(v))), "traga_texto", x + w / 2, 70 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		end
	end
end

function PANEL:Botones(v, k)
	local W, e = ScrW(), v.e
	local yo = LocalPlayer()
	local x, w, h, y = W - 266 * k, 240 * k, 42 * k, 18 * k

	local function Uno(texto, Hace)
		self:Boton(x, y, w, h, texto, GRIS, Hace, false, "traga_texto")
		y = y + h + 8 * k
	end

	Uno(T("levantarse"), function() self:Hace("salir") end)
	Uno(T(LADO:GetBool() and "vista2" or "vista1"), C.CambiaVista)
	Uno(T(MUSICA:GetBool() and "musica_si" or "musica_no"), function()
		MUSICA:SetBool(!MUSICA:GetBool())
		C.Musica(C.quiere)
	end)
	if (e.dueno == yo:EntIndex() or yo:IsAdmin()) then Uno(T("ajustes"), function() self.capa = "ajustes" end) end

	for _, i in ipairs(C.IDIOMAS) do
		if (i[1] == C.Idioma()) then
			Uno("      " .. i[2], function() self.capa = "idioma" end)
			Bandera(i[3], x + 18 * k, y - h / 2 - 8 * k - 9 * k, 27 * k)
		end
	end
end

local CAPAS = {}

function CAPAS.idioma(self, v, k)
	local w, h = 460 * k, (96 + #C.IDIOMAS * 56) * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	Tabla(x, y, w, h)

	for n, i in ipairs(C.IDIOMAS) do
		local by = y + (24 + (n - 1) * 56) * k
		self:Boton(x + 24 * k, by, w - 48 * k, 48 * k, i[2], i[1] == C.Idioma() and VERDE or GRIS, function() C.CambiaIdioma(i[1]) self.capa = nil end)
		Bandera(i[3], x + 44 * k, by + 13 * k, 32 * k)
	end

	self:Boton(x + w / 2 - 90 * k, y + h - 64 * k, 180 * k, 42 * k, T("cerrar"), GRIS, function() self.capa = nil end, false, "traga_texto")
end

function CAPAS.salir(self, v, k)
	local w, h = 620 * k, 220 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	Tabla(x, y, w, h)
	draw.SimpleText(T("salir"), "traga_boton", x + w / 2, y + 48 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(T("salir2"), "traga_texto", x + w / 2, y + 88 * k, SUAVE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	self:Boton(x + 40 * k, y + h - 86 * k, 255 * k, 54 * k, T("me_voy"), ROJO, function() C.Pide("salir") end)
	self:Boton(x + w - 295 * k, y + h - 86 * k, 255 * k, 54 * k, T("me_quedo"), VERDE, function() self.capa = nil end)
end

function CAPAS.compra(self, v, k)
	local cuesta = v.e.ap * TRAGA.Config.BuyBonusPrice
	local w, h = 700 * k, 236 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	Tabla(x, y, w, h)
	draw.SimpleText(T("comprar"), "traga_grande", x + w / 2, y + 48 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	draw.SimpleText(T("comprar2", C.Plata(cuesta)), "traga_texto", x + w / 2, y + 98 * k, SUAVE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	self:Boton(x + 40 * k, y + h - 88 * k, 370 * k, 56 * k, T("si_comprar", C.Plata(cuesta)), MORADO, function() self.capa = nil self:Tira(true) end, C.Tengo() < cuesta or !C.Libre(v))
	self:Boton(x + w - 270 * k, y + h - 88 * k, 230 * k, 56 * k, T("cerrar"), GRIS, function() self.capa = nil end)
end

function CAPAS.ajustes(self, v, k)
	local c = v.e.cfg
	local w, h = 760 * k, 300 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	Tabla(x, y, w, h)
	draw.SimpleText(T("ajustes"), "traga_titulo", x + w / 2, y + 38 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	local bx, bw = x + w - 410 * k, 376 * k
	draw.SimpleText(T("tope"), "traga_texto", x + 34 * k, y + 98 * k, CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

	local function Corre(d) C.Pide("tope", TRAGA.APUESTAS[math.Clamp((table.KeyFromValue(TRAGA.APUESTAS, c.tope) or 1) + d, 1, #TRAGA.APUESTAS)]) end
	self:Boton(bx, y + 76 * k, 50 * k, 44 * k, "<", GRIS, function() Corre(-1) end)
	self:Boton(bx + bw - 50 * k, y + 76 * k, 50 * k, 44 * k, ">", GRIS, function() Corre(1) end)
	draw.RoundedBox(6, bx + 56 * k, y + 76 * k, bw - 112 * k, 44 * k, NEGRO)
	draw.SimpleText(C.N(c.tope), "traga_boton", bx + bw / 2, y + 98 * k, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

	if (TRAGA.Config.BuyBonus) then
		draw.SimpleText(T("permite"), "traga_texto", x + 34 * k, y + 156 * k, CREMA, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
		self:Boton(bx, y + 134 * k, bw / 2 - 5 * k, 44 * k, T("si"), c.compra and VERDE or GRIS, function() C.Pide("bonus", 1) end)
		self:Boton(bx + bw / 2 + 5 * k, y + 134 * k, bw / 2 - 5 * k, 44 * k, T("no"), c.compra and GRIS or VERDE, function() C.Pide("bonus", 0) end)
	end

	self:Boton(x + 34 * k, y + h - 74 * k, 250 * k, 48 * k, T("guardar"), ROJO, function() C.Pide("guardar") end, false, "traga_texto")
	self:Boton(x + w - 234 * k, y + h - 74 * k, 200 * k, 48 * k, T("cerrar"), GRIS, function() self.capa = nil end, false, "traga_texto")
end

local function Simbolo(tema, s, x, y, l)
	surface.SetMaterial(C.Cartel("simb_" .. tema))
	surface.SetDrawColor(255, 255, 255)
	local u, w = ((s - 1) % 5 + .5) / 5, (math.floor((s - 1) / 5) + .5) / 2
	surface.DrawTexturedRectUV(x, y, l, l, u - .0972, w - .1943, u + .0972, w + .1943)
end

function CAPAS.reglas(self, v, k)
	local w, h = 1160 * k, 860 * k
	local x, y = ScrW() / 2 - w / 2, ScrH() / 2 - h / 2
	local tema, vale = self.mesa.Tema, v.e.ap / 20 * TRAGA.Config.PayoutScale
	Tabla(x, y, w, h)

	surface.SetMaterial(C.Cartel("titulo_" .. tema))
	surface.SetDrawColor(255, 255, 255)
	surface.DrawTexturedRect(x + w / 2 - 190 * k, y - 22 * k, 380 * k, 190 * k)

	local cw, ch = (w - 76 * k) / 4, 122 * k
	for n = 0, 7 do
		local s = 8 - n
		local cx, cy = x + 32 * k + (n % 4) * (cw + 4 * k), y + 146 * k + math.floor(n / 4) * (ch + 6 * k)

		draw.RoundedBox(8, cx, cy, cw, ch, Color(250, 244, 230))
		Simbolo(tema, s, cx + 4 * k, cy + 4 * k, ch - 8 * k)
		for q = 3, 5 do
			local fy = cy + (22 + (5 - q) * 38) * k
			draw.SimpleText(q, "traga_texto", cx + 132 * k, fy, Color(150, 116, 60), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
			draw.SimpleText(C.N(R.PAGA[s][q - 2] * vale), "traga_boton", cx + cw - 12 * k, fy, Color(46, 30, 26), TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
		end
	end

	local ly = y + 414 * k
	draw.SimpleText(T("lineas"), "traga_texto", x + w / 2, ly, ORO, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
	for i, linea in ipairs(R.LINEAS) do
		local cx, cy = x + 32 * k + ((i - 1) % 10) * (w - 64 * k) / 10, ly + (20 + math.floor((i - 1) / 10) * 52) * k
		for q = 1, 5 do
			for j = 1, 3 do
				surface.SetDrawColor(linea[q] == j and Color(255, 206, 96) or Color(74, 60, 60))
				surface.DrawRect(cx + (8 + (q - 1) * 18) * k, cy + (j - 1) * 14 * k, 16 * k, 12 * k)
			end
		end
	end

	Simbolo(tema, 9, x + 30 * k, y + 552 * k, 104 * k)
	Simbolo(tema, 10, x + 30 * k, y + 662 * k, 104 * k)

	local ry = y + 552 * k
	for _, p in ipairs(C.TEXTO[C.Idioma()].pasos) do ry = ry + Parrafo(p, "traga_texto", x + 156 * k, ry, w - 200 * k, CREMA) + 7 * k end

	self:Boton(x + w - 236 * k, y + h - 58 * k, 200 * k, 42 * k, T("cerrar"), GRIS, function() self.capa = nil end, false, "traga_texto")
end

function PANEL:Paint(W, H)
	local v = self:Vista()
	self.zonas = {}
	if (!v) then return end

	local k = H / 1080
	self.tapado = self.capa != nil

	self:Arriba(v, k)
	self:Abajo(v, k)
	self:Botones(v, k)

	local mx, my = self:CursorPos()
	local sobre = !self.tapado and !self.gira and C.Apunta(self.mesa, mx, my)
	for _, z in ipairs(self.zonas) do if (mx >= z[1] and mx < z[1] + z[3] and my >= z[2] and my < z[2] + z[4]) then sobre = nil end end
	self:SetCursor(sobre and "hand" or "arrow")

	if (C.nota and RealTime() - C.nota.t < 5) then
		surface.SetFont("traga_boton")
		local w = surface.GetTextSize(C.nota.texto) + 50 * k
		surface.SetAlphaMultiplier(math.Clamp(5 - (RealTime() - C.nota.t), 0, 1))
		draw.RoundedBox(8, W / 2 - w / 2, H - 180 * k, w, 48 * k, Color(70, 20, 22, 240))
		draw.SimpleText(C.nota.texto, "traga_boton", W / 2, H - 156 * k, CREMA, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
		surface.SetAlphaMultiplier(1)
	end

	if (self.capa) then
		surface.SetDrawColor(0, 0, 0, 120)
		surface.DrawRect(0, 0, W, H)
		self.tapado = false
		CAPAS[self.capa](self, v, k)
		self.tapado = true
	end
end

vgui.Register("TragamonedasCasino", PANEL, "EditablePanel")

function C.CambiaVista()
	LADO:SetBool(!LADO:GetBool())
	if (IsValid(C.panel)) then C.panel.vuelta = Angle() end
end

function C.Cerrar()
	if (IsValid(C.panel)) then C.panel:Remove() end
end

net.Receive("traga_vista", function()
	if (!net.ReadBool()) then C.Cerrar() return end

	timer.Create("traga_abrir", .05, 60, function()
		local mesa = TRAGA.Mesa(LocalPlayer())
		if (!mesa or !C.vistas[mesa:EntIndex()]) then return end

		timer.Remove("traga_abrir")
		C.Cerrar()
		C.nota = nil
		C.panel = vgui.Create("TragamonedasCasino")
		C.panel.mesa = mesa
		surface.PlaySound("tragamonedas_casino/entra.wav")
	end)
end)

net.Receive("traga_aviso", function()
	local que, x = net.ReadString(), net.ReadDouble()
	local texto = x > 0 and T(que, C.Plata(x)) or T(que)

	if (IsValid(C.panel)) then
		C.nota = {texto = texto, t = RealTime()}
		if (que == "noplata") then C.panel.auto = nil end
	else
		chat.AddText(ORO, "[Slot Machine] ", CREMA, texto)
	end
end)

hook.Add("PlayerBindPress", "tragamonedas_casino", function(_, tecla, baja)
	if (!IsValid(C.panel)) then return end

	if (tecla:find("+jump", 1, true)) then
		if (baja and !C.panel.capa) then C.panel:Tira() end
		return true
	end

	if (tecla:find("+use", 1, true)) then
		if (baja) then C.CambiaVista() end
		return true
	end

	if (tecla:find("^inv") or tecla:find("^slot") or tecla:find("+duck", 1, true)) then return true end
end)

hook.Add("CreateMove", "tragamonedas_casino", function(cmd)
	if (IsValid(C.panel)) then
		cmd:ClearMovement()
		cmd:RemoveKey(IN_ATTACK)
		cmd:RemoveKey(IN_ATTACK2)
		cmd:RemoveKey(IN_USE)
	end
end)

