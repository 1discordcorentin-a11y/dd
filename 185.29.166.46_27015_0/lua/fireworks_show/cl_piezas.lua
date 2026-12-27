-- oink.industries
-- lua source: lua/fireworks_show/cl_piezas.lua
local F = FUEGOS
local C = F.C
local T = C.T

local rand, floor, min, max, sin, cos, pi = math.Rand, math.floor, math.min, math.max, math.sin, math.cos, math.pi
local HALO = Material("fireworks_show/halo")
local VOLUMEN = GetConVar("fireworks_volume")
local ORO = Color(255, 206, 96)

surface.CreateFont("fireworks_cuenta", {font = "Roboto Bk", size = 220, weight = 800, extended = true, antialias = true})
surface.CreateFont("fireworks_pantalla", {font = "Roboto Bk", size = 96, weight = 800, extended = true, antialias = true})
surface.CreateFont("fireworks_pantalla2", {font = "Roboto", size = 44, weight = 500, extended = true, antialias = true})

local MODELOS = {}
function C.Modelo(que)
	local m = MODELOS[que]
	if (!IsValid(m)) then
		m = ClientsideModel(F.RUTA .. que .. ".mdl", RENDERGROUP_OPAQUE)
		if (!IsValid(m)) then return end
		m:SetNoDraw(true)
		MODELOS[que] = m
	end
	return m
end

function C.Pone(que, pos, ang, piel)
	local m = C.Modelo(que)
	if (!m) then return end
	m:SetRenderOrigin(pos)
	m:SetRenderAngles(ang)
	m:SetSkin(piel or 0)
	m:SetupBones()
	m:DrawModel()
	return m
end

function C.Paleta(n, semilla)
	if (n == 0) then n = floor(semilla or CurTime()) % #F.COLORES + 1 end
	return F.COLORES[n] or F.COLORES[1]
end

local function Camino(puntos, u)
	local n = #puntos - 1
	local i = min(floor(u * n) + 1, n)
	return LerpVector(u * n - i + 1, puntos[i], puntos[i + 1])
end

local ARDE = {}

local function Tono(a, b)
	local x = math.random() < .7 and a or b
	return x[1], x[2], x[3]
end

function ARDE.fountain(self, a, dt)
	local d = self.pieza.dura
	local e = min(a / 1.2, 1) * min((d - a) / 1.6, 1)
	if (e <= 0) then return end
	local p, pos = C.Paleta(self:GetTinte(), self:EntIndex() + a / 4), self:LocalToWorld(Vector(0, 0, 16))
	local up = self:GetUp()

	self.debe = (self.debe or 0) + 420 * e * dt
	while (self.debe >= 1) do
		self.debe = self.debe - 1
		local v = (up + VectorRand() * .17) * rand(230, 430) * (.5 + .5 * e)
		local r, g, b = Tono(p[2], p[3])
		C.Chispa(pos.x, pos.y, pos.z, v.x, v.y, v.z, rand(.7, 1.5), rand(.9, 1.7), r, g, b, .75, 330, .085)
	end

	if (CurTime() > (self.crep or 0)) then
		self.crep = CurTime() + rand(.05, .16)
		local q = pos + up * rand(70, 150) + VectorRand() * 34
		for i = 1, 5 do local v = VectorRand() * 130 C.Chispa(q.x, q.y, q.z, v.x, v.y, v.z, .16, 1, 255, 246, 220, 3, 60, .04) end
	end
	if (CurTime() > (self.humo or 0)) then self.humo = CurTime() + .22 C.Humo(pos + up * 30, 34, 4, p[2][1], p[2][2], p[2][3], 26, 30) end
	self.brillo, self.lugar, self.tinta = 170 * e * rand(.85, 1.1), pos + up * 8, p[2]
end

function ARDE.wheel(self, a, dt)
	local d = self.pieza.dura
	local e = min(a / 1.6, 1) * min((d - a) / 1.8, 1)
	self.vel = 1150 * max(e, 0)
	if (e <= 0) then return end
	local p = C.Paleta(self:GetTinte(), self:EntIndex() + a / 3)
	local eje = self:LocalToWorld(Vector(4.6, 0, 58))
	local d1, d2, frente = self:GetRight(), self:GetUp(), self:GetForward()

	self.debe = (self.debe or 0) + 640 * e * dt
	while (self.debe >= 1) do
		self.debe = self.debe - 1
		local g = math.rad((self.giro or 0) - rand(0, self.vel * dt)) + math.random(3) * 2 * pi / 3
		local radio = -d1 * sin(g) + d2 * cos(g)
		local tang = -d1 * cos(g) - d2 * sin(g)
		local q = eje + radio * 13.6 - tang * 3.6
		local v = tang * -rand(130, 330) * e + radio * rand(10, 70) + frente * rand(-16, 26)
		local r, gg, b = Tono(p[2], p[3])
		C.Chispa(q.x, q.y, q.z, v.x, v.y, v.z, rand(.35, .95), rand(.8, 1.4), r, gg, b, 1.5, 230, .09)
	end
	if (CurTime() > (self.humo or 0)) then self.humo = CurTime() + .3 C.Humo(eje + VectorRand() * 14, 36, 3.5, p[2][1], p[2][2], p[2][3], 22, 16) end
	self.brillo, self.lugar, self.tinta = 210 * e * rand(.85, 1.1), eje, p[2]
end

function ARDE.crackers(self, a)
	self.van = self.van or 0
	local tocan = floor(min(a / 6.4, 1) * 88)
	while (self.van < tocan) do
		self.van = self.van + 1
		local pos = self:LocalToWorld(Vector(10.5, 0, 14 + self.van / 2)) + VectorRand() * 3.4
		C.Halo(pos, rand(46, 86), .07, 255, 226, 170)
		for i = 1, 6 do local v = VectorRand() * rand(90, 260) C.Chispa(pos.x, pos.y, pos.z, v.x, v.y, v.z, rand(.12, .35), .9, 255, 205, 120, 3, 260, .035) end
		if (self.van % 2 == 0) then C.Suena("pum" .. math.random(4), pos, rand(.5, .95), math.random(98, 138), 5200) end
		if (self.van % 5 == 0) then
			C.Humo(pos, 30, 3, 255, 230, 200, 34, 12)
			C.Luz(pos, 255, 214, 150, 2.4, 240, .09)
		end
	end
end

local LAZO = {fountain = "volcan", wheel = "girandula"}

local MIRADAS = {}

local function Dice(ent)
	local id, e = ent.pieza.id, ent:GetEstado()
	local usa, corre = (input.LookupBinding("+use") or "e"):upper(), (input.LookupBinding("+speed") or "shift"):upper()
	local L = {}
	if (id == "sparklers") then
		L[1] = {usa, T("agarra")}
	elseif (id == "show") then
		if (F.Manda(LocalPlayer(), ent)) then L[1] = {usa, T("controles")} end
	elseif (e == F.APAGADA) then
		if (F.Config.AnyoneCanLight or F.Manda(LocalPlayer(), ent)) then L[1] = {usa, T("prende")} end
		if (F.Manda(LocalPlayer(), ent) and (ent.pieza.fx or !ent.pieza.sincolor or ix)) then L[#L + 1] = {corre .. " + " .. usa, T("opciones")} end
	else
		return
	end
	return T(id), L
end

hook.Add("HUDPaint", "fireworks_show", function()
	local ply = LocalPlayer()
	if (!ply:Alive() or IsValid(C.menu)) then return end
	local ent = ply:GetEyeTrace().Entity
	local ve = IsValid(ent) and ent.pieza and ent:GetPos():DistToSqr(ply:GetPos()) < 130 * 130
	C.asoma = math.Approach(C.asoma or 0, ve and 1 or 0, FrameTime() * 7)
	if (ve) then MIRADAS[1], MIRADAS[2] = Dice(ent) end
	if (C.asoma <= 0 or !MIRADAS[1] or !MIRADAS[2]) then return end

	local k = ScrH() / 1080
	local x, y = ScrW() / 2, ScrH() * .62
	surface.SetAlphaMultiplier(C.asoma)
	draw.SimpleTextOutlined(MIRADAS[1], "fireworks_hud", x, y, ORO, 1, 1, 1, color_black)
	for i, l in ipairs(MIRADAS[2]) do
		surface.SetFont("fireworks_hud2")
		local a, h = surface.GetTextSize(l[1])
		local b = surface.GetTextSize(l[2])
		local w = a + b + 34 * k
		local yy = y + 38 * k * i
		draw.RoundedBox(5 * k, x - w / 2, yy - 15 * k, a + 18 * k, 30 * k, ORO)
		draw.SimpleText(l[1], "fireworks_hud2", x - w / 2 + 9 * k, yy, color_black, 0, 1)
		draw.SimpleTextOutlined(l[2], "fireworks_hud2", x - w / 2 + a + 28 * k, yy, color_white, 0, 1, 1, color_black)
	end
	surface.SetAlphaMultiplier(1)
end)

function C.Fuentes()
	local k = ScrH() / 1080
	surface.CreateFont("fireworks_hud", {font = "Roboto Bk", size = 30 * k, weight = 700, extended = true})
	surface.CreateFont("fireworks_hud2", {font = "Roboto", size = 22 * k, weight = 600, extended = true})
	surface.CreateFont("fireworks_titulo", {font = "Roboto Bk", size = 40 * k, weight = 800, extended = true})
	surface.CreateFont("fireworks_boton", {font = "Roboto Bk", size = 28 * k, weight = 700, extended = true})
	surface.CreateFont("fireworks_texto", {font = "Roboto", size = 22 * k, weight = 800, extended = true})
	surface.CreateFont("fireworks_chico", {font = "Roboto", size = 17 * k, weight = 800, extended = true})
end
C.Fuentes()
hook.Add("OnScreenSizeChanged", "fireworks_show", C.Fuentes)

function C.Vestir(ENT)
	function ENT:Lazo(que, vol, nivel)
		if (self.lazo_de != que) then
			if (self.lazo) then self.lazo:Stop() self.lazo = nil end
			self.lazo_de = que
			if (que) then
				self.lazo = CreateSound(self, "fireworks_show/" .. que .. ".wav")
				self.lazo:SetSoundLevel(nivel or 72)
				self.lazo:PlayEx(vol * VOLUMEN:GetFloat(), 100)
				self.lazo_v = vol
			end
		elseif (self.lazo and math.abs(self.lazo_v - vol) > .04) then
			self.lazo_v = vol
			self.lazo:ChangeVolume(vol * VOLUMEN:GetFloat(), .1)
		end
	end

	function ENT:OnRemove()
		local lazo = self.lazo
		if (lazo) then timer.Simple(0, function() if (!IsValid(self)) then lazo:Stop() end end) end
	end

	function ENT:Think()
		local e, ahora, id = self:GetEstado(), CurTime(), self.pieza.id
		local dt = min(FrameTime(), .05)
		self.brillo = nil

		if (id == "show") then
			self:Cuenta()
			self:SetNextClientThink(ahora)
			return true
		end

		if (e == F.APAGADA or e == F.GASTADA) then
			self.debe, self.van, self.vel, self.sono = nil, nil, nil, nil
			self:Lazo()
			self:SetNextClientThink(ahora + .1)
			return true
		end

		local a = max(ahora - self:GetDesde(), 0)
		local cerca = EyePos():DistToSqr(self:GetPos()) < 5000 * 5000

		if (e == F.MECHA) then
			if (!self.sono) then self.sono = true self:EmitSound("fireworks_show/prende.wav", 68, math.random(95, 106), VOLUMEN:GetFloat()) end
			self:Lazo("fusible", .8, 66)
			local pos = self:LocalToWorld(Camino(self.pieza.mecha, min(a / self.pieza.espera, 1)))
			if (cerca) then
				self.debe = (self.debe or 0) + 200 * dt
				while (self.debe >= 1) do
					self.debe = self.debe - 1
					local v = VectorRand() * rand(20, 85) + Vector(0, 0, 30)
					C.Chispa(pos.x, pos.y, pos.z, v.x, v.y, v.z, rand(.12, .45), rand(.3, .6), 255, rand(170, 235), 110, 2, 240, .03)
				end
				if (ahora > (self.humo or 0)) then self.humo = ahora + .16 C.Humo(pos, 7, 1.8, 255, 220, 180, 40, 14) end
			end
			self.brillo, self.lugar, self.tinta = rand(20, 34), pos, {255, 190, 96}
		elseif (e == F.ARDE) then
			local hace = ARDE[id]
			if (hace and cerca) then hace(self, a, dt) end
			if (LAZO[id]) then self:Lazo(LAZO[id], max(min(a * 2, (self.pieza.dura - a) / 1.6, 1), 0), 80) else self:Lazo() end
		end

		if (self.vel) then self.giro = ((self.giro or 0) + self.vel * dt) % 360 end

		if (self.brillo and GetConVar("fireworks_lights"):GetBool()) then
			local l = DynamicLight(self:EntIndex())
			if (l) then
				l.pos, l.r, l.g, l.b = self.lugar + self:GetForward() * 6, self.tinta[1], self.tinta[2], self.tinta[3]
				l.brightness, l.size, l.decay, l.dietime = e == F.MECHA and 1 or 2.6, e == F.MECHA and 90 or 420 * rand(.9, 1.1), 900, ahora + .12
			end
		end

		self:SetNextClientThink(ahora)
		return true
	end

	function ENT:Cuenta()
		local cero, ahora = self:GetCero(), CurTime()
		local falta = math.ceil(cero - ahora)
		if (cero <= 0) then self.dijo = nil return end
		if (self.dijo == falta) then return end
		local antes = self.dijo
		self.dijo = falta
		local pos = self:LocalToWorld(Vector(0, 0, 60))
		if (falta > 0 and falta <= 10) then C.Suena("cuenta", pos, falta <= 3 and .9 or .7, falta <= 3 and 112 or 100, 9000)
		elseif (falta == 0 and antes) then C.Suena("cero", pos, 1, 100, 12000) end
	end

	local CARGADA = {ultimate = {"coheton", Vector(0, 0, 16)}, rocket = {"cohete", Vector(0, 0, 28)}, bottle = {"canita", Vector(-.74, 0, 17.5)}}

	function ENT:Draw()
		self:DrawModel()
		local id, e = self.pieza.id, self:GetEstado()
		local c = CARGADA[id]
		if (c) then
			if (self:GetQuedan() > 0) then C.Pone(c[1], self:LocalToWorld(c[2]), self:GetAngles(), self:GetSkin()) end
		elseif (id == "wheel") then
			local ang = self:GetAngles()
			ang:RotateAroundAxis(ang:Forward(), self.giro or 0)
			C.Pone("rueda", self:LocalToWorld(Vector(4.6, 0, 58)), ang)
		elseif (id == "crackers" and e != F.GASTADA) then
			local n = e == F.ARDE and floor(min((CurTime() - self:GetDesde()) / 6.4, 1) * 11) or 0
			for i = n, 10 do C.Pone("ristra", self:LocalToWorld(Vector(10.5, 0, 14.6 + i * 4)), self:GetAngles()) end
		elseif (id == "show" and EyePos():DistToSqr(self:GetPos()) < 1200 * 1200) then
			self:Pantalla()
		end
	end

	local PANTALLA_P = Vector(8.55, -8.25, 21.85)

	function ENT:Pantalla()
		local ang = self:GetAngles()
		ang:RotateAroundAxis(ang:Up(), 90)
		ang:RotateAroundAxis(ang:Forward(), 38.66)
		local cero, ahora, e = self:GetCero(), CurTime(), self:GetEstado()
		local arriba, abajo, color = T("listo"), T(F.PROGRAMAS[max(self:GetPrograma(), 1)][1]), Color(96, 255, 140)

		if (e == F.MECHA) then
			local s = max(math.ceil(cero - ahora), 0)
			arriba = s >= 3600 and ("%d:%02d:%02d"):format(s / 3600, s / 60 % 60, s % 60) or ("%d:%02d"):format(s / 60, s % 60)
			color = Color(255, 196, 70)
		elseif (e == F.ARDE) then
			arriba, color = T("en_vivo"), Color(255, 84, 70, 175 + 80 * sin(ahora * 6))
		end

		cam.Start3D2D(self:LocalToWorld(PANTALLA_P), ang, .034)
			draw.SimpleText(arriba, "fireworks_pantalla", 0, -26, color, 1, 1)
			draw.SimpleText(abajo, "fireworks_pantalla2", 0, 52, Color(190, 200, 224), 1, 1)
		cam.End3D2D()
	end

	function ENT:DrawTranslucent()
		if (self.brillo and self.lugar) then
			local c = self.tinta
			render.SetMaterial(HALO)
			render.DrawSprite(self.lugar, self.brillo, self.brillo, Color(c[1], c[2], c[3]))
			render.DrawSprite(self.lugar, self.brillo * .35, self.brillo * .35, Color(255, 240, 210))
		end
	end
end

hook.Add("PostDrawOpaqueRenderables", "fireworks_show", function(profundo, cielo, lejano)
	if (profundo or cielo or lejano) then return end
	for _, s in ipairs(C.subidas) do
		if (s.e.modelo and s.p) then
			local q = C.LugarSube(s, CurTime() + .03)
			local dir = q - s.p
			local ang = (dir:LengthSqr() > .001 and dir or s.dir):Angle()
			ang:RotateAroundAxis(ang:Right(), -90)
			C.Pone(s.e.modelo, s.p, ang, s.color > 0 and (s.color - 1) % 4 or 0)
		end
	end
end)

local function Cartel(ent, texto, alto, esc, r, g, b, a)
	local pos = ent:GetPos() + Vector(0, 0, alto)
	local ojo = EyePos()
	local d = ojo:Distance(pos)
	if (d > 9000) then return end
	local ang = EyeAngles()
	ang:RotateAroundAxis(ang:Forward(), 90)
	ang:RotateAroundAxis(ang:Right(), 90)
	esc = esc * max(d / 700, 1) ^ .8
	surface.SetFont("fireworks_cuenta")
	esc = min(esc, d * math.tan(math.rad(LocalPlayer():GetFOV() / 2)) * 1.25 / surface.GetTextSize(texto))
	cam.Start3D2D(pos, ang, esc)
		for i = 1, 3 do draw.SimpleText(texto, "fireworks_cuenta", i * 2, i * 2, Color(20, 10, 0, a * .5), 1, 1) end
		draw.SimpleText(texto, "fireworks_cuenta", 0, 0, Color(r, g, b, a), 1, 1)
	cam.End3D2D()
end

hook.Add("PostDrawTranslucentRenderables", "fireworks_cuenta", function(profundo, cielo, lejano)
	if (profundo or cielo or lejano) then return end
	for _, ent in ipairs(ents.FindByClass("fireworks_show")) do
		local cero = ent.GetCero and ent:GetCero() or 0
		if (cero > 0 and !ent:IsDormant()) then
			local falta = cero - CurTime()
			if (falta > 0 and falta <= 10) then
				local u = falta % 1
				Cartel(ent, math.ceil(falta), 120, .3 * (1 + .55 * u ^ 6), 255, falta <= 3 and 110 or 206, falta <= 3 and 70 or 96, 255 * min(u * 5, 1))
			elseif (falta <= 0 and falta > -7 and ent:GetPrograma() == 2) then
				Cartel(ent, T("feliz", F.Anio()), 120, .22 * (1 + .06 * sin(falta * 4)), 255, 214, 104, 255 * min(falta + 7, 1))
			end
		end
	end
end)

hook.Add("PopulateToolMenu", "fireworks_show", function()
	spawnmenu.AddToolMenuOption("Utilities", "User", "fireworks_show", T("ajustes"), "", "", function(p)
		p:NumSlider(T("volumen"), "fireworks_volume", 0, 1, 2)
		p:NumSlider(T("detalle"), "fireworks_quality", 1, 3, 0)
		p:CheckBox(T("humo"), "fireworks_smoke")
		p:CheckBox(T("luces"), "fireworks_lights")
		local caja = p:ComboBox(T("idioma"), "fireworks_language")
		for _, id in ipairs(C.IDIOMAS) do caja:AddChoice(id[2], id[1]) end
		p:Help(T("hecho_por"))
	end)
end)

