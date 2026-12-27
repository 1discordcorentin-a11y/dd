-- oink.industries
-- lua source: addons/jma/lua/pool/cl_ventanas.lua
local M = POOLBAR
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
	if (titulo) then draw.SimpleText(titulo, "pool_titulo", x + w / 2, y + 40 * ScrH() / 1080, ORO, MED, MED) end
	return x, y
end

function CAPAS.idioma(self, v, a, k)
	local w, h = 420 * k, (150 + #C.IDIOMAS * 56) * k
	local x, y = Ventana(self, w, h, T("idioma"))

	for i, id in ipairs(C.IDIOMAS) do
		local by = y + (76 + (i - 1) * 56) * k
		self:Boton(x + 30 * k, by, w - 60 * k, 46 * k, id[2], id[1] == C.Idioma() and VERDE or GRIS, function() C.CambiaIdioma(id[1]) self:Cierra() end, false, "pool_texto")
		C.Bandera(id[3], x + 48 * k, by + 13 * k, 29 * k)
	end
	self:Boton(x + w / 2 - 80 * k, y + h - 60 * k, 160 * k, 42 * k, T("cerrar"), ROJO, function() self:Cierra() end, false, "pool_texto")
end

function CAPAS.reglas(self, v, a, k)
	local w, h = 980 * k, 740 * k
	local x, y = Ventana(self, w, h, T("reglas"))
	local ty = y + 84 * k

	for i, texto in ipairs(T("pasos")) do
		texto = texto:gsub("{s}", M.Config.LeaveGrace)
		draw.RoundedBox(15 * k, x + 32 * k, ty, 30 * k, 30 * k, ORO)
		draw.SimpleText(i, "pool_texto", x + 47 * k, ty + 15 * k, K.NEGRO, MED, MED)
		ty = ty + math.max(C.Parrafo(texto, "pool_texto", x + 80 * k, ty + 2 * k, w - 116 * k, CREMA), 34 * k) + 14 * k
	end

	draw.SimpleText(T("hecho_por"), "pool_chico", x + 32 * k, y + h - 38 * k, SUAVE, IZQ, MED)
	self:Boton(x + w / 2 - 90 * k, y + h - 64 * k, 180 * k, 46 * k, T("cerrar"), ROJO, function() self:Cierra() end)
end

function CAPAS.salir(self, v, a, k)
	local manda = v.e.manda == LocalPlayer():EntIndex() or LocalPlayer():IsAdmin()
	local w, h = 660 * k, (manda and 316 or 250) * k
	local x, y = Ventana(self, w, h, T("levantarse"))
	local bw = (w - 76 * k) / 2

	C.Parrafo(T("salir_texto"), "pool_texto", x + 32 * k, y + 78 * k, w - 64 * k, CREMA)
	self:Boton(x + 32 * k, y + 158 * k, bw, 60 * k, T("me_quedo"), VERDE, function() self:Cierra() end)
	self:Boton(x + 44 * k + bw, y + 158 * k, bw, 60 * k, T("me_voy"), ROJO, function() C.Pide("salir", true) end)
	if (manda) then self:Boton(x + 32 * k, y + 236 * k, w - 64 * k, 48 * k, T("cortar"), GRIS, function() C.Pide("cortar") self:Cierra() end, false, "pool_texto") end
end

function CAPAS.rendirse(self, v, a, k)
	local w, h = 620 * k, 230 * k
	local x, y = Ventana(self, w, h, T("rendirse"))
	local bw = (w - 76 * k) / 2

	C.Parrafo(T("rendirse_texto"), "pool_texto", x + 32 * k, y + 78 * k, w - 64 * k, CREMA)
	self:Boton(x + 32 * k, y + h - 88 * k, bw, 60 * k, T("me_quedo"), VERDE, function() self:Cierra() end)
	self:Boton(x + 44 * k + bw, y + h - 88 * k, bw, 60 * k, T("rendirse"), ROJO, function() C.Pide("rendirse") self:Cierra() end)
end

local function Valor(que, x)
	if (que == "reloj") then return x == "none" and T("sin_reloj") or T("segundos", x) end
	if (que == "guia") then return T("guia_" .. x) end
	if (que == "tiza") then return T("tiza_" .. x) end
	return T(que .. x)
end

function CAPAS.sala(self, v, a, k)
	local e = v.e
	local yo = LocalPlayer():EntIndex()
	local manda = e.manda == yo or LocalPlayer():IsAdmin()
	local otro = e.s[3 - a]
	local w, h = 660 * k, (otro and 452 or 500) * k
	local x, y = Ventana(self, w, h, nil, ScrH() - h - 24 * k)
	local rx, rw = x + 28 * k, w - 56 * k
	local filas = otro and {"juego", "tela", "reloj", "guia", "tiza"} or {"juego", "tela", "reloj", "guia", "tiza", "nivel"}

	C.Parrafo(!manda and T("espera_manda", C.Nombre(v, 3 - a)) or otro and C.Nombre(v, a) .. "   ·   " .. C.Nombre(v, 3 - a) or T("espera_rival"), "pool_texto", rx, y + 24 * k, rw, manda and otro and ORO or SUAVE)

	for i, que in ipairs(filas) do
		local ry = y + (84 + (i - 1) * 48) * k
		local lista, x0 = M.OPCIONES[que], e.cfg[que]
		local va = table.KeyFromValue(lista, x0) or 1
		local texto = T("o_" .. que)

		draw.RoundedBox(6, rx, ry, rw, 42 * k, K.HUECO)
		draw.SimpleText(texto, "pool_texto", rx + 14 * k, ry + 21 * k, CREMA, IZQ, MED)
		draw.SimpleText(Valor(que, x0), "pool_texto", rx + rw - (manda and 145 or 14) * k, ry + 21 * k, ORO, manda and MED or DER, MED)
		if (manda) then
			self:Boton(rx + rw - 39 * k, ry + 5 * k, 32 * k, 32 * k, ">", GRIS, function() C.Pide(que, lista[va % #lista + 1]) end, false, "pool_texto")
			self:Boton(rx + rw - 283 * k, ry + 5 * k, 32 * k, 32 * k, "<", GRIS, function() C.Pide(que, lista[(va - 2) % #lista + 1]) end, false, "pool_texto")
		end
	end

	if (!manda) then return end

	local guarda = e.dueno == yo
	local bw = guarda and rw - 206 * k or rw
	self:Boton(rx, y + h - 92 * k, bw, 66 * k, T(otro and "empezar" or "contra_maquina"), VERDE, function() C.Pide("empezar") end)
	if (guarda) then self:Boton(rx + bw + 12 * k, y + h - 92 * k, 194 * k, 66 * k, T("guardar"), GRIS, function() C.Pide("guardar") end, false, "pool_texto") end
end

function CAPAS.final(self, v, a, k)
	local e = v.e
	local w, h = 640 * k, 384 * k
	local x, y = Ventana(self, w, h, nil, ScrH() - 408 * k)
	local otro = e.s[3 - a]
	local titulo = e.gana == a and T("ganaste") or T("gana", C.Nombre(v, e.gana))
	local por = T("f_" .. e.por)
	if (e.gana == 3 - a and (e.por == "rinde" or e.por == "abandona")) then por = "" end

	draw.SimpleText(titulo, "pool_grande", x + w / 2, y + 44 * k, e.gana == a and ORO or CREMA, MED, MED)
	draw.SimpleText(por, "pool_texto", x + w / 2, y + 82 * k, SUAVE, MED, MED)

	draw.RoundedBox(8, x + 28 * k, y + 108 * k, w - 56 * k, 78 * k, K.HUECO)
	draw.SimpleText(e.puntos[a] .. "  -  " .. e.puntos[3 - a], "pool_reloj", x + w / 2, y + 147 * k, CREMA, MED, MED)
	for i, b in ipairs({a, 3 - a}) do
		local px = i == 1 and x + 42 * k or x + w - 94 * k
		C.Bola(e.juego == "9" and 9 or 8, px, y + 121 * k, 52 * k, e.gana == b and 255 or 90)
		draw.SimpleText(C.Nombre(v, b):sub(1, 12), "pool_texto", px + (i == 1 and 58 or -6) * k, y + 147 * k, e.gana == b and ORO or CREMA, i == 1 and IZQ or DER, MED)
	end

	local listo, el = e.quiere[a], e.quiere[3 - a]
	if (el and !listo) then draw.SimpleText(T("quiere_revancha", C.Nombre(v, 3 - a)), "pool_texto", x + w / 2, y + 206 * k, ORO, MED, MED) end

	self:Boton(x + 28 * k, y + 226 * k, w - 56 * k, 62 * k, listo and T("esperando", C.Nombre(v, 3 - a)) or T("revancha"), VERDE, function() C.Pide("revancha") end, listo or !otro)

	local manda = e.manda == LocalPlayer():EntIndex() or LocalPlayer():IsAdmin()
	local bw = (w - 68 * k) / 2
	self:Boton(x + 28 * k, y + 304 * k, bw, 52 * k, T("levantarse"), GRIS, function() C.Pide("salir") end, false, "pool_texto")
	self:Boton(x + 40 * k + bw, y + 304 * k, bw, 52 * k, T("otra"), GRIS, function() C.Pide("otra") end, !manda, "pool_texto")
end

