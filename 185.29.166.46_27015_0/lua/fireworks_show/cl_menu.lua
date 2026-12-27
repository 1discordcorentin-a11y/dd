-- oink.industries
-- lua source: lua/fireworks_show/cl_menu.lua
local F = FUEGOS
local C = F.C
local T = C.T

local FONDO, CAJA, CLARO, ORO, TEXTO, SUAVE, ROJO, NEGRO = Color(13, 16, 34, 250), Color(24, 29, 56), Color(38, 45, 82), Color(255, 200, 84), Color(240, 240, 248), Color(158, 166, 196), Color(214, 58, 52), Color(16, 14, 24)
local CIELO = Color(7, 9, 22)

local function Pide(ent, que, x)
	if (!IsValid(ent)) then return end
	net.Start("fireworks_pide")
		net.WriteEntity(ent)
		net.WriteUInt(table.KeyFromValue(F.PEDIDOS, que), 4)
		net.WriteUInt(x or 0, 5)
	net.SendToServer()
end

local function Boton(padre, x, y, w, h, texto, color, hace, fuente)
	local b = vgui.Create("DButton", padre)
	b:SetPos(x, y) b:SetSize(w, h) b:SetText("")
	b.texto, b.color = texto, color
	b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") hace() end
	function b:Paint(w, h)
		local c = self.color
		self.u = Lerp(FrameTime() * 12, self.u or 0, self:IsHovered() and 1 or 0)
		draw.RoundedBox(8, 0, 0, w, h, Color(math.min(c.r + 22 * self.u, 255), c.g + 22 * self.u, c.b + 22 * self.u))
		draw.SimpleText(self.texto, fuente or "fireworks_boton", w / 2, h / 2, c == ORO and NEGRO or TEXTO, 1, 1)
	end
	return b
end

local MUESTRAS = {}

local function Celda(padre, x, y, w, h, i, ent)
	local b = vgui.Create("DButton", padre)
	b:SetPos(x, y) b:SetSize(w, h) b:SetText("")
	b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") ent.fx_l = i Pide(ent, "fx", i) end
	local k = ScrH() / 1080
	local nombre = T(i == 0 and "fx_0" or "fx_" .. F.FX[i])

	function b:Paint(w, h)
		if (!IsValid(ent)) then return end
		local elegido = (ent.fx_l or ent:GetFx()) == i
		draw.RoundedBox(8, 0, 0, w, h, elegido and ORO or self:IsHovered() and CLARO or CAJA)
		draw.RoundedBox(6, 3, 3, w - 6, h - 32 * k, CIELO)
		draw.SimpleText(nombre, "fireworks_chico", w / 2, h - 15 * k, elegido and NEGRO or TEXTO, 1, 1)

		local color = ent.color_l or ent:GetTinte()
		local t = CurTime() * .8 + i * .37
		local vuelta = math.floor(t / 3.1)
		local clave = i .. "_" .. color
		local m = MUESTRAS[clave]
		if (!m or m.vuelta != vuelta) then
			local fx, cc = i, color
			if (fx == 0) then fx = F.AZAR[(vuelta * 5 + 3) % #F.AZAR + 1] end
			if (cc == 0) then cc = (vuelta * 3 + i) % #F.COLORES + 1 end
			m = {vuelta = vuelta, L = C.Arma(fx, cc, 100, vuelta * 17 + i, .42)}
			for _, c in ipairs(m.L) do c.g = c.g * .22 end
			MUESTRAS[clave] = m
		end

		local px, py = self:LocalToScreen(3, 3)
		render.SetScissorRect(px, py, px + w - 6, py + h - 32 * k, true)
		local ay, tt = (h - 32 * k) / 2, t % 3.1
		if (tt < .35) then
			surface.SetDrawColor(255, 214, 140, 255)
			surface.DrawRect(w / 2 - 1, Lerp(tt / .35, h, ay), 2, 5)
		else
			C.Muestra(m.L, w / 2, ay, (h - 32 * k) / 215, (tt - .35) * 1.1, w, h)
		end
		render.SetScissorRect(0, 0, 0, 0, false)
	end
	return b
end

local function Colores(padre, x, y, w, ent)
	local k = ScrH() / 1080
	local lado = w / 11
	for i = 0, #F.COLORES do
		local b = vgui.Create("DButton", padre)
		b:SetPos(x + i * lado, y) b:SetSize(lado, 74 * k) b:SetText("")
		b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") ent.color_l = i Pide(ent, "color", i) end
		local nombre = T(i == 0 and "c_0" or "c_" .. F.COLORES[i][1])

		function b:Paint(w, h)
			if (!IsValid(ent)) then return end
			local elegido = (ent.color_l or ent:GetTinte()) == i
			local r = (elegido and 21 or self:IsHovered() and 20 or 17) * k
			local cx, cy = w / 2, 24 * k
			if (elegido) then draw.RoundedBox(r + 4 * k, cx - r - 4 * k, cy - r - 4 * k, (r + 4 * k) * 2, (r + 4 * k) * 2, ORO) end
			if (i == 0 or F.COLORES[i][1] == "party") then
				local h1 = HSVToColor((CurTime() * (i == 0 and 60 or 160)) % 360, .8, 1)
				draw.RoundedBox(r, cx - r, cy - r, r * 2, r * 2, Color(h1.r, h1.g, h1.b))
				if (i == 0) then draw.SimpleText("?", "fireworks_boton", cx, cy, NEGRO, 1, 1) end
			else
				local c = F.COLORES[i][2]
				draw.RoundedBox(r, cx - r, cy - r, r * 2, r * 2, Color(c[1], c[2], c[3]))
			end
			draw.SimpleText(nombre, "fireworks_chico", cx, 60 * k, elegido and ORO or SUAVE, 1, 1)
		end
	end
end

local Abre

local function Marco(w, h, ent)
	if (IsValid(C.menu)) then C.menu:Remove() end
	local k = ScrH() / 1080
	local m = vgui.Create("EditablePanel")
	m:SetSize(w, h) m:Center() m:MakePopup() m:SetKeyboardInputEnabled(false)
	m.nace = SysTime()
	C.menu = m

	function m:Paint(w, h)
		draw.RoundedBox(12, 0, 0, w, h, FONDO)
		draw.SimpleText(T(ent.pieza.id), "fireworks_titulo", 30 * k, 40 * k, ORO, 0, 1)
	end

	function m:Think()
		if (!IsValid(ent) or !LocalPlayer():Alive() or LocalPlayer():GetPos():DistToSqr(ent:GetPos()) > 280 * 280 or input.IsKeyDown(KEY_ESCAPE)) then
			if (gui.IsGameUIVisible()) then gui.HideGameUI() end
			self:Remove()
		end
	end

	Boton(m, w - 64 * k, 20 * k, 40 * k, 40 * k, "×", ROJO, function() m:Remove() end)

	local actual = "English"
	for _, id in ipairs(C.IDIOMAS) do if (id[1] == C.Idioma()) then actual = id[2] end end
	Boton(m, w - 234 * k, 20 * k, 156 * k, 40 * k, actual, CLARO, function()
		local lista = DermaMenu()
		for _, id in ipairs(C.IDIOMAS) do
			lista:AddOption(id[2], function()
				RunConsoleCommand("fireworks_language", id[1])
				timer.Simple(.1, function() if (IsValid(m) and IsValid(ent)) then Abre(ent) end end)
			end):SetIcon("flags16/" .. (id[3] or "us") .. ".png")
		end
		lista:Open()
	end, "fireworks_texto")
	return m, k
end

local function Pieza(ent)
	local k = ScrH() / 1080
	local conf, concolor = ent.pieza.fx, !ent.pieza.sincolor
	local w, y = 900 * k, 84 * k
	local alto = 84 + (conf and 40 + 4 * 142 or 0) + (concolor and 100 or 0) + 92
	local m = Marco(w, alto * k, ent)
	ent.fx_l, ent.color_l = nil, nil

	if (conf) then
		local cw, ch = (w - 60 * k - 30 * k) / 4, 132 * k
		for i = 0, #F.FX do Celda(m, 30 * k + (i % 4) * (cw + 10 * k), y + math.floor(i / 4) * (ch + 10 * k), cw, ch, i, ent) end
		y = y + 4 * 142 * k + 16 * k
	end

	if (concolor) then
		Colores(m, 24 * k, y + 8 * k, w - 48 * k, ent)
		y = y + 112 * k
	end

	local by = m:GetTall() - 84 * k
	local guarda = ix and 200 * k or 0
	Boton(m, 30 * k, by, w - 60 * k - (guarda > 0 and guarda + 12 * k or 0), 58 * k, T("prende"), ORO, function() Pide(ent, "prende") m:Remove() end)
	if (guarda > 0) then Boton(m, w - 30 * k - guarda, by, guarda, 58 * k, T("guardar"), CLARO, function() Pide(ent, "guarda") m:Remove() end) end
end

local function Show(ent)
	local k = ScrH() / 1080
	local w = 900 * k
	local m = Marco(w, 640 * k, ent)
	ent.color_l = nil
	local corre = ent:GetEstado() != F.APAGADA
	local function Rehace() timer.Simple(.15, function() if (IsValid(m) and IsValid(ent)) then Show(ent) end end) end

	local pw = (w - 60 * k - 24 * k) / 3
	for i, p in ipairs(F.PROGRAMAS) do
		local b = vgui.Create("DButton", m)
		b:SetPos(30 * k + (i - 1) * (pw + 12 * k), 84 * k) b:SetSize(pw, 150 * k) b:SetText("")
		b:SetEnabled(!corre)
		b.DoClick = function() surface.PlaySound("ui/buttonclick.wav") ent.prog_l = i Pide(ent, "programa", i) end
		local fx = ({1, 15, 3})[i]
		local L = C.Arma(fx, i == 3 and 1 or i == 1 and 5 or 1, 100, 5 + i, .5)
		for _, c in ipairs(L) do c.g = c.g * .22 end

		function b:Paint(w, h)
			if (!IsValid(ent)) then return end
			local elegido = (ent.prog_l or ent:GetPrograma()) == i
			draw.RoundedBox(8, 0, 0, w, h, elegido and ORO or self:IsHovered() and CLARO or CAJA)
			draw.RoundedBox(6, 3, 3, w - 6, h - 46 * k, CIELO)
			local px, py = self:LocalToScreen(3, 3)
			render.SetScissorRect(px, py, px + w - 6, py + h - 46 * k, true)
			C.Muestra(L, w / 2, (h - 46 * k) / 2, .4 * k, (CurTime() + i * .8) % 3.6, w, h)
			render.SetScissorRect(0, 0, 0, 0, false)
			draw.SimpleText(T(p[1]), "fireworks_texto", 14 * k, h - 22 * k, elegido and NEGRO or TEXTO, 0, 1)
			draw.SimpleText(("%d:%02d"):format(p[2] / 60, p[2] % 60), "fireworks_texto", w - 14 * k, h - 22 * k, elegido and NEGRO or SUAVE, 2, 1)
		end
	end

	Colores(m, 24 * k, 256 * k, w - 48 * k, ent)

	local l = vgui.Create("DLabel", m)
	l:SetPos(30 * k, 350 * k) l:SetSize(180 * k, 46 * k) l:SetFont("fireworks_texto") l:SetTextColor(TEXTO) l:SetText(T("empieza"))
	local bw = (w - 60 * k - 190 * k - 36 * k) / 4
	for i, s in ipairs(F.ESPERAS) do
		local b = Boton(m, 220 * k + (i - 1) * (bw + 12 * k), 350 * k, bw, 46 * k, s == 0 and T("ya") or T("en_s", s), CLARO, function() ent.espera_l = i Pide(ent, "espera", i) end, "fireworks_texto")
		b.Think = function(self) if (IsValid(ent)) then self.color = (ent.espera_l or ent:GetEspera()) == i and ORO or CLARO end end
		b:SetEnabled(!corre)
	end

	local c = vgui.Create("DButton", m)
	c:SetPos(30 * k, 420 * k) c:SetSize(w - 60 * k, 46 * k) c:SetText("")
	c.si = ent:GetCerca()
	c.DoClick = function(self) surface.PlaySound("ui/buttonclick.wav") self.si = !self.si Pide(ent, "cerca", self.si and 1 or 0) end
	function c:Paint(w, h)
		draw.RoundedBox(8, 0, 0, w, h, self:IsHovered() and CLARO or CAJA)
		draw.RoundedBox(5, 12 * k, h / 2 - 12 * k, 24 * k, 24 * k, self.si and ORO or NEGRO)
		if (self.si) then draw.SimpleText("✓", "fireworks_texto", 24 * k, h / 2, NEGRO, 1, 1) end
		draw.SimpleText(T("cerca"), "fireworks_texto", 50 * k, h / 2, TEXTO, 0, 1)
	end

	local y = 500 * k
	if (corre) then
		Boton(m, 30 * k, y, w - 60 * k, 66 * k, T("parar"), ROJO, function() Pide(ent, "para") Rehace() end)
	else
		local ww = (w - 72 * k) / 2
		Boton(m, 30 * k, y, ww, 66 * k, T("largar"), ORO, function() Pide(ent, "larga") m:Remove() end)
		Boton(m, 42 * k + ww, y, ww, 66 * k, T("medianoche"), CLARO, function() Pide(ent, "medianoche") m:Remove() end)
	end

	if (ix and !corre) then Boton(m, 30 * k, 582 * k, 160 * k, 38 * k, T("guardar"), CLARO, function() Pide(ent, "guarda") m:Remove() end, "fireworks_texto") end
	local h = vgui.Create("DLabel", m)
	h:SetPos(w - 330 * k, 588 * k) h:SetSize(300 * k, 30 * k) h:SetContentAlignment(6) h:SetFont("fireworks_chico") h:SetTextColor(SUAVE) h:SetText(T("hecho_por"))
end

function Abre(ent)
	if (ent.pieza.id == "show") then Show(ent) else Pieza(ent) end
end

net.Receive("fireworks_abre", function()
	local ent = net.ReadEntity()
	if (!IsValid(ent) or !ent.pieza) then return end
	ent.prog_l, ent.espera_l = nil, nil
	Abre(ent)
end)

