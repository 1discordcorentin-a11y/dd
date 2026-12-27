-- oink.industries
-- lua source: addons/jma/lua/ajedrez/cl_ventanas.lua
local M = AJEDREZ
local C = M.C
local T, K = C.T, C.COLOR
local CREMA, ORO, SUAVE, VERDE, AZUL, ROJO, GRIS = K.CREMA, K.ORO, K.SUAVE, K.VERDE, K.AZUL, K.ROJO, K.GRIS
local IZQ, MED, DER = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT

local CAPAS = {}
C.CAPAS = CAPAS

local function Ventana(self, w, h, titulo, y)
	local x = ScrW() / 2 - w / 2
	y = y or ScrH() / 2 - h / 2
	self:Zona(x, y, w, h, function() end)
	C.Tabla(x, y, w, h)
	if (titulo) then draw.SimpleText(titulo, "ajedrez_titulo", x + w / 2, y + 40 * ScrH() / 1080, ORO, MED, MED) end
	return x, y
end

function CAPAS.idioma(self, v, a, k)
	local w, h = 420 * k, (150 + #C.IDIOMAS * 56) * k
	local x, y = Ventana(self, w, h, T("idioma"))

	for i, id in ipairs(C.IDIOMAS) do
		local by = y + (76 + (i - 1) * 56) * k
		self:Boton(x + 30 * k, by, w - 60 * k, 46 * k, id[2], id[1] == C.Idioma() and VERDE or GRIS, function() C.CambiaIdioma(id[1]) self:Cierra() end, false, "ajedrez_texto")
		C.Bandera(id[3], x + 48 * k, by + 13 * k, 29 * k)
	end
	self:Boton(x + w / 2 - 80 * k, y + h - 60 * k, 160 * k, 42 * k, T("cerrar"), ROJO, function() self:Cierra() end, false, "ajedrez_texto")
end

function CAPAS.reglas(self, v, a, k)
	local w, h = 980 * k, 740 * k
	local x, y = Ventana(self, w, h, T("reglas"))
	local ty = y + 84 * k

	for i, texto in ipairs(T("pasos")) do
		texto = texto:gsub("{s}", M.Config.LeaveGrace)
		draw.RoundedBox(15 * k, x + 32 * k, ty, 30 * k, 30 * k, ORO)
		draw.SimpleText(i, "ajedrez_texto", x + 47 * k, ty + 15 * k, K.NEGRO, MED, MED)
		ty = ty + math.max(C.Parrafo(texto, "ajedrez_texto", x + 80 * k, ty + 2 * k, w - 116 * k, CREMA), 34 * k) + 14 * k
	end

	draw.SimpleText(T("hecho_por"), "ajedrez_chico", x + 32 * k, y + h - 38 * k, SUAVE, IZQ, MED)
	self:Boton(x + w / 2 - 90 * k, y + h - 64 * k, 180 * k, 46 * k, T("cerrar"), ROJO, function() self:Cierra() end)
end

function CAPAS.salir(self, v, a, k)
	local manda = v.e.manda == LocalPlayer():EntIndex() or LocalPlayer():IsAdmin()
	local w, h = 660 * k, (manda and 316 or 250) * k
	local x, y = Ventana(self, w, h, T("levantarse"))
	local bw = (w - 76 * k) / 2

	C.Parrafo(T("salir_texto"), "ajedrez_texto", x + 32 * k, y + 78 * k, w - 64 * k, CREMA)
	self:Boton(x + 32 * k, y + 158 * k, bw, 60 * k, T("me_quedo"), VERDE, function() self:Cierra() end)
	self:Boton(x + 44 * k + bw, y + 158 * k, bw, 60 * k, T("me_voy"), ROJO, function() C.Pide("salir", true) end)
	if (manda) then self:Boton(x + 32 * k, y + 236 * k, w - 64 * k, 48 * k, T("cortar"), GRIS, function() C.Pide("cortar") self:Cierra() end, false, "ajedrez_texto") end
end

function CAPAS.rendirse(self, v, a, k)
	local w, h = 620 * k, 230 * k
	local x, y = Ventana(self, w, h, T("rendirse"))
	local bw = (w - 76 * k) / 2

	C.Parrafo(T("rendirse_texto"), "ajedrez_texto", x + 32 * k, y + 78 * k, w - 64 * k, CREMA)
	self:Boton(x + 32 * k, y + h - 88 * k, bw, 60 * k, T("me_quedo"), VERDE, function() self:Cierra() end)
	self:Boton(x + 44 * k + bw, y + h - 88 * k, bw, 60 * k, T("rendirse"), ROJO, function() C.Pide("rendirse") self:Cierra() end)
end

local function Valor(que, x)
	if (que == "tiempo") then
		local minutos, suma = M.Tiempo(x)
		if (!minutos) then return T("sin_reloj") end
		minutos = math.Round(minutos / 60, 1)
		return suma > 0 and T("minutos", minutos, suma) or T("solo_minutos", minutos)
	end
	if (que == "color") then return T(x) end
	return T(que .. x)
end

function CAPAS.sala(self, v, a, k)
	local e = v.e
	local yo = LocalPlayer():EntIndex()
	local manda = e.manda == yo or LocalPlayer():IsAdmin()
	local otro = e.s[3 - a]
	local w, h = 640 * k, 392 * k
	local x, y = Ventana(self, w, h, nil, ScrH() - 416 * k)
	local rx, rw = x + 28 * k, w - 56 * k
	local filas = otro and {"tiempo", "color", "estilo"} or {"tiempo", "color", "nivel", "estilo"}

	C.Parrafo(!manda and T("espera_manda", C.Nombre(v, 3 - a)) or otro and C.Nombre(v, a) .. "   ·   " .. C.Nombre(v, 3 - a) or T("espera_rival"), "ajedrez_texto", rx, y + 24 * k, rw, manda and otro and ORO or SUAVE)

	for i, que in ipairs(filas) do
		local ry = y + (84 + (i - 1) * 48) * k
		local lista, x0 = M.OPCIONES[que], e.cfg[que]
		local va = table.KeyFromValue(lista, x0) or 1
		local texto = T("o_" .. que)
		if (que == "color" and e.manda != yo) then texto = T("o_color2", C.Nombre(v, 3 - a)) end

		draw.RoundedBox(6, rx, ry, rw, 42 * k, Color(12, 20, 38))
		draw.SimpleText(texto, "ajedrez_texto", rx + 14 * k, ry + 21 * k, CREMA, IZQ, MED)
		draw.SimpleText(Valor(que, x0), "ajedrez_texto", rx + rw - (manda and 145 or 14) * k, ry + 21 * k, ORO, manda and MED or DER, MED)
		if (manda) then
			self:Boton(rx + rw - 39 * k, ry + 5 * k, 32 * k, 32 * k, ">", GRIS, function() C.Pide(que, lista[va % #lista + 1]) end, false, "ajedrez_texto")
			self:Boton(rx + rw - 283 * k, ry + 5 * k, 32 * k, 32 * k, "<", GRIS, function() C.Pide(que, lista[(va - 2) % #lista + 1]) end, false, "ajedrez_texto")
		end
	end

	if (!manda) then return end

	local guarda = e.dueno == yo
	local bw = guarda and rw - 206 * k or rw
	self:Boton(rx, y + h - 92 * k, bw, 66 * k, T(otro and "empezar" or "contra_maquina"), VERDE, function() C.Pide("empezar") end)
	if (guarda) then self:Boton(rx + bw + 12 * k, y + h - 92 * k, 194 * k, 66 * k, T("guardar"), GRIS, function() C.Pide("guardar") end, false, "ajedrez_texto") end
end

function CAPAS.final(self, v, a, k)
	local e = v.e
	local w, h = 640 * k, 384 * k
	local x, y = Ventana(self, w, h, nil, ScrH() - 408 * k)
	local otro = e.s[3 - a]
	local titulo = e.gana == 0 and T("empate") or e.gana == a and T("ganaste") or T("gana", C.Nombre(v, e.gana))
	local por = T("f_" .. e.por)
	if (e.gana == 3 - a and (e.por == "rinde" or e.por == "abandona")) then por = "" end

	draw.SimpleText(titulo, "ajedrez_grande", x + w / 2, y + 44 * k, e.gana == a and ORO or CREMA, MED, MED)
	draw.SimpleText(por, "ajedrez_texto", x + w / 2, y + 82 * k, SUAVE, MED, MED)

	draw.RoundedBox(8, x + 28 * k, y + 108 * k, w - 56 * k, 78 * k, Color(12, 20, 38))
	local function Puntos(n) return (n % 1 > 0 and (n >= 1 and math.floor(n) or "") .. "½" or tostring(n)) end
	draw.SimpleText(Puntos(e.puntos[a]) .. "  -  " .. Puntos(e.puntos[3 - a]), "ajedrez_reloj", x + w / 2, y + 147 * k, CREMA, MED, MED)
	for i, b in ipairs({a, 3 - a}) do
		local px = i == 1 and x + 42 * k or x + w - 94 * k
		C.Icono(6, e.blancas == b and 0 or 1, px, y + 120 * k, 52 * k)
		draw.SimpleText(C.Nombre(v, b):sub(1, 12), "ajedrez_texto", px + (i == 1 and 58 or -6) * k, y + 147 * k, e.gana == b and ORO or CREMA, i == 1 and IZQ or DER, MED)
	end

	local listo, el = e.quiere[a], e.quiere[3 - a]
	if (el and !listo) then draw.SimpleText(T("quiere_revancha", C.Nombre(v, 3 - a)), "ajedrez_texto", x + w / 2, y + 206 * k, ORO, MED, MED) end

	self:Boton(x + 28 * k, y + 226 * k, w - 56 * k, 62 * k, listo and T("esperando", C.Nombre(v, 3 - a)) or T("revancha"), VERDE, function() C.Pide("revancha") end, listo or !otro)

	local manda = e.manda == LocalPlayer():EntIndex() or LocalPlayer():IsAdmin()
	local bw = (w - 68 * k) / 2
	self:Boton(x + 28 * k, y + 304 * k, bw, 52 * k, T("levantarse"), GRIS, function() C.Pide("salir") end, false, "ajedrez_texto")
	self:Boton(x + 40 * k + bw, y + 304 * k, bw, 52 * k, T("otra"), GRIS, function() C.Pide("otra") end, !manda, "ajedrez_texto")
end

