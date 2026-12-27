-- oink.industries
-- lua source: addons/jma/lua/last_card/cl_ventanas.lua
local L = LASTCARD
local C = L.C
local T, K = C.T, C.PALETA
local CREMA, TINTA, SUAVE, ROJO, AMBAR, VERDE, AZUL, GRIS, RENGLON = K.CREMA, K.TINTA, K.SUAVE, K.ROJO, K.AMBAR, K.VERDE, K.AZUL, K.GRIS, K.RENGLON
local IZQ, MED, DER = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT

local CAPAS = {}
C.CAPAS = CAPAS

local function Ventana(self, w, h, titulo, y)
	local x = ScrW() / 2 - w / 2
	y = y or ScrH() / 2 - h / 2
	self:Zona(x, y, w, h, function() end)
	C.Tabla(x, y, w, h)
	if (titulo) then draw.SimpleText(titulo, "lastcard_grande", x + w / 2, y + 44 * ScrH() / 1080, C.CLAROS[2], MED, MED) end
	return x, y
end

local function Manda(e) return e.manda == LocalPlayer():EntIndex() or LocalPlayer():IsAdmin() end

function CAPAS.idioma(self, v, k)
	local w, h = 420 * k, (160 + #C.IDIOMAS * 58) * k
	local x, y = Ventana(self, w, h, T("idioma"))

	for i, id in ipairs(C.IDIOMAS) do
		local by = y + (82 + (i - 1) * 58) * k
		self:Boton(x + 30 * k, by, w - 60 * k, 46 * k, id[2], id[1] == C.Idioma() and VERDE or GRIS, function() C.CambiaIdioma(id[1]) self:Cierra() end, false, "lastcard_texto")
		C.Bandera(id[3], x + 48 * k, by + 12 * k, 29 * k)
	end
	self:Boton(x + w / 2 - 80 * k, y + h - 62 * k, 160 * k, 42 * k, T("cerrar"), ROJO, function() self:Cierra() end, false, "lastcard_texto")
end

local MUESTRA = {8, 11, 12, 13, 53, 54}

function CAPAS.reglas(self, v, k)
	local w, h = 1020 * k, self.alto or 800 * k
	local x, y = Ventana(self, w, h, T("reglas"))
	local ty = y + 86 * k

	for i, texto in ipairs(T("pasos")) do
		texto = texto:gsub("{c}", tostring(L.Config.CatchPenalty))
		draw.RoundedBox(15 * k, x + 34 * k, ty, 30 * k, 30 * k, C.COLORES[(i - 1) % 4 + 1])
		draw.SimpleText(i, "lastcard_texto", x + 49 * k, ty + 15 * k, CREMA, MED, MED)
		ty = ty + math.max(C.Parrafo(texto, "lastcard_texto", x + 82 * k, ty + 2 * k, w - 120 * k, CREMA), 34 * k) + 13 * k
	end

	local paso = (w - 60 * k) / #MUESTRA
	for i, figura in ipairs(MUESTRA) do
		local cx = x + 30 * k + (i - .5) * paso
		C.Naipe(figura, cx, ty + 84 * k, 148 * k, 0, 255)
		draw.SimpleText(C.Corta(T("carta" .. i), "lastcard_chico", paso - 6 * k), "lastcard_chico", cx, ty + 176 * k, SUAVE, MED, MED)
	end

	self.alto = ty + 270 * k - y
	draw.SimpleText(T("hecho_por"), "lastcard_chico", x + 34 * k, y + h - 40 * k, SUAVE, IZQ, MED)
	self:Boton(x + w / 2 - 90 * k, y + h - 66 * k, 180 * k, 46 * k, T("cerrar"), ROJO, function() self:Cierra() end)
end

function CAPAS.salir(self, v, k)
	local manda = Manda(v.e)
	local w, h = 660 * k, (manda and 330 or 262) * k
	local x, y = Ventana(self, w, h, T("levantarse"))
	local bw = (w - 76 * k) / 2

	C.Parrafo(T("salir_texto"), "lastcard_texto", x + 32 * k, y + 84 * k, w - 64 * k, CREMA)
	self:Boton(x + 32 * k, y + 172 * k, bw, 60 * k, T("me_quedo"), VERDE, function() self:Cierra() end)
	self:Boton(x + 44 * k + bw, y + 172 * k, bw, 60 * k, T("me_voy"), AZUL, function() C.Pide("salir") end)
	if (manda) then self:Boton(x + 32 * k, y + 252 * k, w - 64 * k, 48 * k, T("cortar"), ROJO, function() C.Pide("cortar") self:Cierra() end, false, "lastcard_texto") end
end

local AJUSTES = {"cartas", "turno", "meta", "encima", "hasta"}

local function Valor(que, x)
	if (que == "turno") then return x == 0 and T("sin_reloj") or T("segundos", x) end
	if (que == "meta") then return x == 0 and T("una_ronda") or T("puntos", x) end
	if (que == "hasta") then return T(x and "hasta_si" or "hasta_no") end
	if (isbool(x)) then return T(x and "si" or "no") end
	return tostring(x)
end

function CAPAS.sala(self, v, k)
	local e = v.e
	local manda = Manda(e)
	local w, h = 760 * k, 516 * k
	local x, y = Ventana(self, w, h, nil, ScrH() - 544 * k)
	local rx, rw = x + 32 * k, w - 64 * k

	draw.SimpleText(T("ajustes"), "lastcard_boton", x + w / 2, y + 40 * k, C.CLAROS[2], MED, MED)
	for i, que in ipairs(AJUSTES) do
		local ry = y + (72 + (i - 1) * 54) * k
		local lista, x0 = L.OPCIONES[que], e.cfg[que]
		local va = table.KeyFromValue(lista, x0) or 1

		draw.RoundedBox(10, rx, ry, rw, 46 * k, RENGLON)
		draw.SimpleText(T("o_" .. que), "lastcard_texto", rx + 16 * k, ry + 23 * k, CREMA, IZQ, MED)
		draw.SimpleText(Valor(que, x0), "lastcard_texto", rx + rw - (manda and 156 or 18) * k, ry + 23 * k, C.CLAROS[2], manda and MED or DER, MED)
		if (manda) then
			self:Boton(rx + rw - 44 * k, ry + 5 * k, 36 * k, 36 * k, ">", GRIS, function() C.Pide(que, lista[va % #lista + 1]) end, false, "lastcard_texto")
			self:Boton(rx + rw - 304 * k, ry + 5 * k, 36 * k, 36 * k, "<", GRIS, function() C.Pide(que, lista[(va - 2) % #lista + 1]) end, false, "lastcard_texto")
		end
	end

	if (!manda) then
		local jefe = 0
		for a = 1, L.LUGARES do if (e.s[a] and e.s[a].ent == e.manda) then jefe = a end end
		C.Parrafo(T("espera_manda", C.Nombre(v, jefe)), "lastcard_texto", rx, y + 366 * k, rw, SUAVE)
		return
	end

	local n, maquinas = 0, 0
	for a = 1, L.LUGARES do
		if (e.s[a]) then n, maquinas = n + 1, maquinas + (e.s[a].maquina and 1 or 0) end
	end

	local bw = (rw - 14 * k) / 2
	self:Boton(rx, y + 350 * k, bw, 46 * k, T("mas_maquina"), AZUL, function() C.Pide("maquina", 1) end, n >= L.LUGARES, "lastcard_texto")
	self:Boton(rx + bw + 14 * k, y + 350 * k, bw, 46 * k, T("menos_maquina"), GRIS, function() C.Pide("maquina", -1) end, maquinas < 1, "lastcard_texto")

	local mia = e.dueno == LocalPlayer():EntIndex()
	local ancho = mia and rw * .62 or rw
	self:Boton(rx, y + 416 * k, ancho, 68 * k, T("empezar"), VERDE, function() C.Pide("empezar") end, n < 2)
	if (mia) then self:Boton(rx + ancho + 14 * k, y + 416 * k, rw - ancho - 14 * k, 68 * k, T("guardar"), GRIS, function() C.Pide("guardar") end, false, "lastcard_texto") end
end

function CAPAS.puestos(self, v, k)
	local e = v.e
	local final = e.fase == "final"
	local w, h = 700 * k, ((final and 196 or 156) + #e.puestos * 56) * k
	local x, y = Ventana(self, w, h, final and T("puestos") or T("fin_ronda", e.ronda))

	for i, a in ipairs(e.puestos) do
		local j = e.j[a]
		local fy = y + (84 + (i - 1) * 56) * k
		if (e.s[a] and j) then
			draw.RoundedBox(10, x + 28 * k, fy, w - 56 * k, 48 * k, a == e.gana and C.COLORES[2] or RENGLON)
			local col = a == e.gana and TINTA or CREMA
			draw.SimpleText(i, "lastcard_boton", x + 58 * k, fy + 24 * k, col, MED, MED)
			draw.SimpleText(C.Corta(C.Nombre(v, a), "lastcard_boton", 300 * k), "lastcard_boton", x + 92 * k, fy + 24 * k, col, IZQ, MED)
			draw.SimpleText(T("puntos", j.puntos), "lastcard_boton", x + w - 48 * k, fy + 24 * k, col, DER, MED)
			if (j.n > 0) then draw.SimpleText(T("le_quedan", j.n), "lastcard_chico", x + w - 210 * k, fy + 24 * k, a == e.gana and TINTA or SUAVE, DER, MED) end
		end
	end

	if (!final) then
		draw.SimpleText(T("proxima", math.max(math.ceil(e.fin - CurTime()), 0)), "lastcard_texto", x + w / 2, y + h - 36 * k, SUAVE, MED, MED)
		return
	end

	local manda = Manda(e)
	local bw = (w - 84 * k) / 3
	self:Boton(x + 28 * k, y + h - 88 * k, bw, 58 * k, T("levantarse"), GRIS, function() C.Pide("salir") end, false, "lastcard_texto")
	self:Boton(x + 42 * k + bw, y + h - 88 * k, bw, 58 * k, T("ajustes_corto"), AZUL, function() C.Pide("sala") end, !manda, "lastcard_texto")
	self:Boton(x + 56 * k + bw * 2, y + h - 88 * k, bw, 58 * k, T("otra"), VERDE, function() C.Pide("otra") end, !manda, "lastcard_texto")
end

