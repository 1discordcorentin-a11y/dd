-- oink.industries
-- lua source: addons/jma/lua/isla/cl_ventanas.lua
local M = ISLA
local C = M.C
local T, K = C.T, C.COLOR
local CREMA, ORO, SUAVE, VERDE, AZUL, ROJO, GRIS = K.CREMA, K.ORO, K.SUAVE, K.VERDE, K.AZUL, K.ROJO, K.GRIS
local IZQ, MED, DER = TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER, TEXT_ALIGN_RIGHT
local HONDO = Color(12, 20, 38)

local CAPAS = {}
C.CAPAS = CAPAS

local function Ventana(self, w, h, titulo, y)
	local x = ScrW() / 2 - w / 2
	y = y or ScrH() / 2 - h / 2
	self:Zona(x, y, w, h, function() end)
	C.Tabla(x, y, w, h)
	if (titulo) then draw.SimpleText(titulo, "isla_titulo", x + w / 2, y + 40 * ScrH() / 1080, ORO, MED, MED) end
	return x, y
end

function CAPAS.idioma(self, v, a, k)
	local w, h = 420 * k, (150 + #C.IDIOMAS * 56) * k
	local x, y = Ventana(self, w, h, T("idioma"))

	for i, id in ipairs(C.IDIOMAS) do
		local by = y + (76 + (i - 1) * 56) * k
		self:Boton(x + 30 * k, by, w - 60 * k, 46 * k, id[2], id[1] == C.Idioma() and VERDE or GRIS, function() C.CambiaIdioma(id[1]) self:Cierra() end, false, "isla_texto")
		C.Bandera(id[3], x + 48 * k, by + 13 * k, 29 * k)
	end
	self:Boton(x + w / 2 - 80 * k, y + h - 60 * k, 160 * k, 42 * k, T("cerrar"), ROJO, function() self:Cierra() end, false, "isla_texto")
end

local MANUAL = {
	{"m_objetivo", {{"pueblo"}, {"ciudad"}, {"camino", "e_1"}, {"e_2"}}},
	{"m_isla", {{"bosque", "r_1"}, {"cantera", "r_2"}, {"pradera", "r_3"}, {"trigal", "r_4"}, {"sierra", "r_5"}, {"volcan"}, {"n_6", "n_2"}}},
	{"m_arranque", {{"pueblo", "camino"}, {"n_8"}, {"pueblo"}, {"r_1", "r_2"}}},
	{"m_turno", {{"dados"}, {"r_4"}, {"pueblo"}, {"reloj"}}},
	{"m_construir", {{"camino"}, {"pueblo"}, {"ciudad"}, {"e_1"}}, true},
	{"m_comercio", {{"r_1", "r_3"}, {"banco"}, {"puerto"}, {"puerto", "r_2"}}},
	{"m_ladron", {{"siete"}, {"ladron"}, {"ladron", "n_8"}, {"r_5"}}},
	{"m_cartas", {{"e_1"}, {"e_2"}, {"e_3"}, {"e_4"}, {"e_5"}, {"v"}}},
	{"m_insignias", {{"camino"}, {"e_1"}, {"i"}}},
	{"m_consejos", {{"n_6", "n_8"}, {"r_1", "r_2"}, {"r_4", "r_5"}, {"puerto"}, {"ladron"}}}
}
C.MANUAL = MANUAL

local function Dibujito(id, x, y, tam)
	if (id == "dados" or id == "siete") then
		for i, n in ipairs(id == "siete" and {3, 4} or {5, 3}) do
			local l = tam * .5
			local dx, dy = x + (i - 1) * tam * .5, y + (i - 1) * tam * .4
			draw.RoundedBox(l * .2, dx, dy, l, l, Color(186, 44, 40))
			local P = {{.5, .5}, {.27, .27}, {.73, .73}, {.73, .27}, {.27, .73}}
			for q, p in ipairs(P) do
				if (q == 1 and n % 2 == 1 or q > 1 and q <= (n > 3 and 5 or 3)) then draw.RoundedBox(l * .09, dx + l * p[1] - l * .09, dy + l * p[2] - l * .09, l * .18, l * .18, CREMA) end
			end
		end
	elseif (id == "reloj") then
		draw.RoundedBox(tam * .4, x + tam * .1, y + tam * .1, tam * .8, tam * .8, ORO)
		draw.RoundedBox(tam * .34, x + tam * .16, y + tam * .16, tam * .68, tam * .68, K.NEGRO)
		surface.SetDrawColor(CREMA)
		surface.DrawRect(x + tam * .48, y + tam * .26, math.max(tam * .05, 2), tam * .26)
		surface.DrawRect(x + tam * .48, y + tam * .48, tam * .2, math.max(tam * .05, 2))
	elseif (id == "v" or id == "banco" or id == "i") then
		surface.SetMaterial(C.Carta(id == "v" and "d_2" or id == "i" and "i_1" or "d_1"))
		surface.SetDrawColor(255, 255, 255)
		surface.DrawTexturedRect(x + tam * .18, y + tam * .04, tam * .64, tam * .92)
	else
		C.Icono(id, x, y, tam)
	end
end

function CAPAS.manual(self, v, a, k)
	local w, h = 1240 * k, 880 * k
	local x, y = Ventana(self, w, h)
	local i = math.Clamp(self.dato or 1, 1, #MANUAL)
	local cap, texto = MANUAL[i], T("manual")[i]
	local mw = 300 * k

	draw.RoundedBox(10, x + 14 * k, y + 14 * k, mw, h - 28 * k, HONDO)
	draw.SimpleText(T("manual_boton"), "isla_boton", x + 14 * k + mw / 2, y + 42 * k, ORO, MED, MED)
	for n, c in ipairs(MANUAL) do
		local by = y + (70 + (n - 1) * 66) * k
		local bx, bw, bh = x + 24 * k, mw - 20 * k, 58 * k
		local encima = self:Zona(bx, by, bw, bh, function() surface.PlaySound("isla_brava/carta1.wav") self.dato = n end)
		draw.RoundedBox(8, bx, by, bw, bh, n == i and ORO or encima and Color(58, 74, 112) or Color(28, 40, 68))
		Dibujito(c[2][1][1], bx + 6 * k, by + 6 * k, 46 * k)
		draw.SimpleText(n .. ". " .. T("manual")[n][1], "isla_texto", bx + 60 * k, by + bh / 2, n == i and K.NEGRO or CREMA, IZQ, MED)
	end

	local tx, tw = x + mw + 40 * k, w - mw - 66 * k
	draw.SimpleText(texto[1], "isla_titulo", tx, y + 42 * k, ORO, IZQ, MED)

	local ih = tw * .36
	draw.RoundedBox(10, tx - 3, y + 72 * k - 3, tw + 6, ih + 6, ORO)
	surface.SetMaterial(C.Cartel(cap[1]))
	surface.SetDrawColor(255, 255, 255)
	surface.DrawTexturedRect(tx, y + 72 * k, tw, ih)

	local ty = y + 72 * k + ih + 18 * k
	local queda = y + h - 84 * k - ty
	local filas = #texto - 1
	local alto = queda / filas
	local fuente = "isla_texto"
	local ancho = 0
	for _, d in ipairs(cap[2]) do ancho = math.max(ancho, #d) end
	local tam = math.min(alto - 6 * k, 58 * k)
	local cx = tx + ancho * tam * 1.02 + 16 * k

	for n = 1, filas do
		local fy = ty + (n - 1) * alto
		local lista = cap[2][n] or {}
		for q, id in ipairs(lista) do Dibujito(id, tx + (q - 1 + (ancho - #lista) / 2) * tam * 1.02, fy + (alto - tam) / 2, tam) end

		local costo = cap[3] and M.CUESTA[({"camino", "pueblo", "ciudad", "carta"})[n]]
		local tope = tx + tw - cx - (costo and 200 * k or 0)
		C.altos = C.altos or {}
		local id = C.Idioma() .. i .. "." .. n .. math.Round(tope)
		C.altos[id] = C.Parrafo(texto[n + 1], fuente, cx, fy + (alto - (C.altos[id] or 24 * k)) / 2, tope, CREMA)
		if (costo) then C.Fila(costo, tx + tw - 190 * k, fy + alto / 2 - 20 * k, 40 * k) end
	end

	local by = y + h - 66 * k
	draw.SimpleText(T("hecho_por"), "isla_chico", tx, by + 24 * k, SUAVE, IZQ, MED)
	self:Boton(x + w - 600 * k, by, 180 * k, 48 * k, T("anterior"), GRIS, function() self.dato = i - 1 end, i == 1, "isla_texto")
	self:Boton(x + w - 408 * k, by, 180 * k, 48 * k, T("siguiente"), VERDE, function() self.dato = i + 1 end, i == #MANUAL, "isla_texto")
	self:Boton(x + w - 216 * k, by, 190 * k, 48 * k, T("cerrar"), ROJO, function() self:Cierra() end, false, "isla_texto")
end

function CAPAS.salir(self, v, a, k)
	local manda = v.e.manda == LocalPlayer():EntIndex() or LocalPlayer():IsAdmin()
	local w, h = 660 * k, (manda and 316 or 256) * k
	local x, y = Ventana(self, w, h, T("levantarse"))
	local bw = (w - 76 * k) / 2

	C.Parrafo(T("salir_texto"), "isla_texto", x + 32 * k, y + 78 * k, w - 64 * k, CREMA)
	self:Boton(x + 32 * k, y + 162 * k, bw, 60 * k, T("me_quedo"), VERDE, function() self:Cierra() end)
	self:Boton(x + 44 * k + bw, y + 162 * k, bw, 60 * k, T("me_voy"), AZUL, function() C.Pide("salir") end)
	if (manda) then self:Boton(x + 32 * k, y + 240 * k, w - 64 * k, 48 * k, T("cortar"), ROJO, function() C.Pide("cortar") self:Cierra() end, false, "isla_texto") end
end

function CAPAS.sala(self, v, a, k)
	local e = v.e
	local manda = e.manda == LocalPlayer():EntIndex() or LocalPlayer():IsAdmin()
	local w, h = 1000 * k, 300 * k
	local x, y = Ventana(self, w, h, nil, ScrH() - 322 * k)
	local lw = 440 * k

	draw.SimpleText(T("jugadores"), "isla_boton", x + 28 * k, y + 34 * k, ORO, IZQ, MED)
	local n, maquinas = 0, 0
	for b = 1, M.LUGARES do
		local s = e.s[b]
		local fy = y + (60 + (b - 1) * 42) * k
		draw.RoundedBox(6, x + 28 * k, fy, lw - 28 * k, 36 * k, HONDO)
		draw.RoundedBox(5, x + 34 * k, fy + 7 * k, 22 * k, 22 * k, s and C.Color(b) or Color(52, 60, 82))
		draw.SimpleText(s and s.nombre or T("lugar_libre"), "isla_texto", x + 68 * k, fy + 18 * k, b == a and ORO or s and CREMA or SUAVE, IZQ, MED)
		if (s) then
			n, maquinas = n + 1, maquinas + (s.maquina and 1 or 0)
			if (s.maquina) then draw.SimpleText(T("maquina"), "isla_chico", x + lw - 12 * k, fy + 18 * k, SUAVE, DER, MED) end
		end
	end
	self:Boton(x + 28 * k, y + h - 64 * k, lw - 28 * k, 46 * k, T("primera_vez"), VERDE, function() self:Abre("manual") end, false, "isla_texto")

	local rx, rw = x + lw + 36 * k, w - lw - 64 * k
	draw.SimpleText(T("ajustes"), "isla_boton", rx, y + 34 * k, ORO, IZQ, MED)
	for i, que in ipairs({"puntos", "turno"}) do
		local ry = y + (60 + (i - 1) * 46) * k
		local lista, x0 = M.OPCIONES[que], e.cfg[que]
		local va = table.KeyFromValue(lista, x0) or 1

		draw.RoundedBox(6, rx, ry, rw, 40 * k, HONDO)
		draw.SimpleText(T("o_" .. que), "isla_texto", rx + 14 * k, ry + 20 * k, CREMA, IZQ, MED)
		draw.SimpleText(que == "turno" and T("segundos", x0) or x0, "isla_texto", rx + rw - (manda and 105 or 14) * k, ry + 20 * k, ORO, manda and MED or DER, MED)
		if (manda) then
			self:Boton(rx + rw - 38 * k, ry + 4 * k, 32 * k, 32 * k, ">", GRIS, function() C.Pide(que, lista[va % #lista + 1]) end, false, "isla_texto")
			self:Boton(rx + rw - 204 * k, ry + 4 * k, 32 * k, 32 * k, "<", GRIS, function() C.Pide(que, lista[(va - 2) % #lista + 1]) end, false, "isla_texto")
		end
	end

	if (!manda) then
		C.Parrafo(T("espera_manda", C.Nombre(v, self:Jefe(v))), "isla_texto", rx, y + 168 * k, rw, SUAVE)
		return
	end

	local mio = e.dueno == LocalPlayer():EntIndex()
	local bw = (rw - 24 * k) / 3
	self:Boton(rx, y + 158 * k, bw, 42 * k, T("mas_maquina"), AZUL, function() C.Pide("maquina", 1) end, n >= M.LUGARES, "isla_texto")
	self:Boton(rx + bw + 12 * k, y + 158 * k, bw, 42 * k, T("menos_maquina"), GRIS, function() C.Pide("maquina", -1) end, maquinas < 1, "isla_texto")
	self:Boton(rx + bw * 2 + 24 * k, y + 158 * k, bw, 42 * k, T("otra_isla"), GRIS, function() C.Pide("isla") end, false, "isla_texto")
	self:Boton(rx, y + 216 * k, mio and rw - bw - 12 * k or rw, 66 * k, T("empezar"), VERDE, function() C.Pide("empezar") end, n < 2)
	if (mio) then self:Boton(rx + rw - bw, y + 216 * k, bw, 66 * k, T("guardar"), GRIS, function() C.Pide("guardar") end, false, "isla_texto") end
end

function CAPAS.final(self, v, a, k)
	local e = v.e
	local w, h = 760 * k, (190 + #e.puestos * 66) * k
	local x, y = Ventana(self, w, h, T("puestos"))

	for i, p in ipairs(e.puestos) do
		local fy = y + (78 + (i - 1) * 66) * k
		if (e.s[p.a] and e.j[p.a]) then
			draw.RoundedBox(8, x + 26 * k, fy, w - 52 * k, 58 * k, i == 1 and Color(74, 58, 26) or HONDO)
			draw.SimpleText(i, "isla_grande", x + 56 * k, fy + 29 * k, i == 1 and ORO or SUAVE, MED, MED)
			draw.RoundedBox(6, x + 84 * k, fy + 10 * k, 10 * k, 38 * k, C.Color(p.a))
			draw.SimpleText(e.s[p.a].nombre, "isla_boton", x + 108 * k, fy + 29 * k, C.Tinta(p.a), IZQ, MED)

			local px = x + w - 196 * k
			for _, d in ipairs({{"e_1", e.tropa == p.a}, {"camino", e.ruta == p.a}, {"e_2", p.m > 0, p.m}}) do
				if (d[2]) then
					px = px - 50 * k
					C.Icono(d[1], px, fy + 8 * k, 42 * k)
					if (d[3] and d[3] > 1) then draw.SimpleText("x" .. d[3], "isla_chico", px + 40 * k, fy + 46 * k, ORO, DER, MED) end
				end
			end
			draw.SimpleText(T("puntos", p.x), "isla_boton", x + w - 42 * k, fy + 29 * k, CREMA, DER, MED)
		end
	end

	local manda = e.manda == LocalPlayer():EntIndex() or LocalPlayer():IsAdmin()
	local bw = (w - 64 * k) / 2
	self:Boton(x + 26 * k, y + h - 84 * k, bw, 58 * k, T("levantarse"), GRIS, function() C.Pide("salir") end)
	self:Boton(x + 38 * k + bw, y + h - 84 * k, bw, 58 * k, T("otra"), VERDE, function() C.Pide("otra") end, !manda)
end

local function Nada() return {0, 0, 0, 0, 0} end

function CAPAS.trato(self, v, a, k)
	local e = v.e
	local t = self.arma or {da = Nada(), pide = Nada()}
	self.arma = t
	local mano = v.mio.r or Nada()
	for r = 1, 5 do t.da[r] = math.min(t.da[r], mano[r]) end

	local w, h = 860 * k, 760 * k
	local x, y = Ventana(self, w, h, T(t.contra and "contraofertar" or "comerciar"))
	local banco = !t.contra and t.con == "banco"
	local ty = y + 78 * k

	if (!t.contra) then
		local lista = {{T("a_todos")}}
		for _, b in ipairs(e.orden) do if (b != a) then lista[#lista + 1] = {C.Nombre(v, b):sub(1, 11), b, C.Color(b)} end end
		lista[#lista + 1] = {T("banco"), "banco"}

		local bw = (w - 56 * k - (#lista - 1) * 8 * k) / #lista
		for i, l in ipairs(lista) do
			local bx = x + 28 * k + (i - 1) * (bw + 8 * k)
			self:Boton(bx, ty, bw, 44 * k, l[1], t.con == l[2] and VERDE or GRIS, function()
				if ((l[2] == "banco") != banco) then t.da, t.pide = Nada(), Nada() end
				t.con = l[2]
			end, false, "isla_texto")
			if (l[3]) then draw.RoundedBox(3, bx + 8 * k, ty + 36 * k, bw - 16 * k, 4 * k, l[3]) end
		end
	end
	C.Parrafo(T(banco and "ayuda_banco" or t.contra and "ayuda_contra" or "ayuda_trato"), "isla_chico", x + 32 * k, ty + 54 * k, w - 64 * k, SUAVE)

	ty = ty + 118 * k
	draw.SimpleText(T("das"), "isla_boton", x + 32 * k, ty, Color(244, 150, 130), IZQ, MED)
	if (banco) then
		local paso, cw = (w - 64 * k) / 5, 84 * k
		for r = 1, 5 do
			local tasa = M.Tasa(e, a, r)
			local cx = x + 32 * k + (r - 1) * paso + (paso - cw) / 2
			local puede = mano[r] >= tasa
			local encima = puede and self:Zona(cx, ty + 24 * k, cw, cw * 1.43, function() surface.PlaySound("isla_brava/carta3.wav") t.da = Nada() t.da[r] = tasa if (t.pide[r] > 0) then t.pide = Nada() end end)
			if (t.da[r] > 0) then draw.RoundedBox(8, cx - 3, ty + 21 * k, cw + 6, cw * 1.43 + 6, ORO) end
			self:Naipe("c_" .. r, cx, ty + 24 * k - (encima and 3 * k or 0), cw, !puede, t.da[r] > 0 and tasa or nil)
			draw.SimpleText(T("tasa", tasa) .. "  (" .. mano[r] .. ")", "isla_chico", cx + cw / 2, ty + 42 * k + cw * 1.43, puede and ORO or SUAVE, MED, MED)

			local py = ty + 224 * k
			local pide = t.da[r] < 1 and e.b[r] > 0
			encima = pide and self:Zona(cx, py + 24 * k, cw, cw * 1.43, function() surface.PlaySound("isla_brava/carta3.wav") t.pide = Nada() t.pide[r] = 1 end)
			if (t.pide[r] > 0) then draw.RoundedBox(8, cx - 3, py + 21 * k, cw + 6, cw * 1.43 + 6, ORO) end
			self:Naipe("c_" .. r, cx, py + 24 * k - (encima and 3 * k or 0), cw, !pide, t.pide[r] > 0 and 1 or nil)
		end
	else
		self:Elegir(t.da, x + 32 * k, ty + 24 * k, w - 64 * k, k, function(r) return t.pide[r] > 0 and 0 or mano[r] end)
		self:Elegir(t.pide, x + 32 * k, ty + 248 * k, w - 64 * k, k, function(r) return t.da[r] > 0 and 0 or 9 end)
	end
	draw.SimpleText(T("recibis"), "isla_boton", x + 32 * k, ty + 224 * k, Color(140, 222, 150), IZQ, MED)

	local vacio = M.Suma(t.da) < 1 or M.Suma(t.pide) < 1
	self:Boton(x + 32 * k, y + h - 78 * k, 220 * k, 54 * k, T("cerrar"), GRIS, function() self:Cierra() self.arma = nil end)
	self:Boton(x + w - 372 * k, y + h - 78 * k, 340 * k, 54 * k, T(banco and "cambiar" or "ofrecer"), VERDE, function()
		if (banco) then
			C.Pide("banco", {da = table.KeyFromValue(t.da, math.max(unpack(t.da))), pide = table.KeyFromValue(t.pide, 1)})
			t.da, t.pide = Nada(), Nada()
			return
		elseif (t.contra) then
			C.Pide("contestar", {q = "contra", da = t.pide, pide = t.da})
		else
			C.Pide("ofrecer", {da = t.da, pide = t.pide, con = t.con})
		end
		self:Cierra()
		self.arma = nil
	end, vacio or !t.contra and CurTime() < e.espera)
end

function CAPAS.descarta(self, v, a, k)
	local n = v.e.faltan[a]
	local mano = v.mio.r or Nada()
	local w, h = 860 * k, 420 * k
	local x, y = Ventana(self, w, h, T("descartar_titulo", n), ScrH() - 450 * k)
	if (!self.tira or self.tiraDe != v.e.vuelta) then self.tira, self.tiraDe = Nada(), v.e.vuelta end

	local t = self.tira
	local van = M.Suma(t)
	C.Parrafo(T("descartar_texto"), "isla_chico", x + 32 * k, y + 72 * k, w - 64 * k, SUAVE)
	self:Elegir(t, x + 32 * k, y + 124 * k, w - 64 * k, k, function(r) return van < n and mano[r] or t[r] end)
	for r = 1, 5 do draw.SimpleText(mano[r] - t[r], "isla_chico", x + 32 * k + (r - .5) * (w - 64 * k) / 5, y + 304 * k, SUAVE, MED, MED) end
	self:Boton(x + w / 2 - 180 * k, y + h - 76 * k, 360 * k, 54 * k, T("descartar", van, n), VERDE, function() C.Pide("descartar", t) self.tira = nil end, van != n)
end

function CAPAS.roba(self, v, a, k)
	local lista = v.e.victimas or {}
	local w, h = 620 * k, (140 + #lista * 66) * k
	local x, y = Ventana(self, w, h, T("a_quien_robas"), ScrH() * .3)

	C.Parrafo(T("robar_texto"), "isla_chico", x + 32 * k, y + 70 * k, w - 64 * k, SUAVE)
	for i, b in ipairs(lista) do
		self:Boton(x + 32 * k, y + (110 + (i - 1) * 66) * k, w - 64 * k, 56 * k, C.Nombre(v, b) .. "  ·  " .. T("tiene_cartas", v.e.j[b].n), Color(C.Color(b).r * .55, C.Color(b).g * .55, C.Color(b).b * .55), function() C.Pide("robar", b) end, CurTime() < v.e.espera)
	end
end

function CAPAS.carta(self, v, a, k)
	local q, e = self.dato, v.e
	local w, h = 760 * k, 400 * k
	local x, y = Ventana(self, w, h)
	local tx, tw = x + 280 * k, w - 312 * k

	self:Naipe("v_" .. q, x + 32 * k, y + 40 * k, 220 * k)
	draw.SimpleText(T(M.CARTAS[q]), "isla_titulo", tx, y + 58 * k, ORO, IZQ, MED)
	local fin = y + 92 * k + C.Parrafo(T("c_" .. M.CARTAS[q]), "isla_texto", tx, y + 92 * k, tw, CREMA)

	local vieja, motivo = false, nil
	for _, d in ipairs(v.mio.d or {}) do if (d.q == q and d.v < e.vuelta) then vieja = true end end
	if (q != M.MONUMENTO) then
		if (e.turno != a) then motivo = "carta_no_turno"
		elseif (!vieja) then motivo = "carta_nueva"
		elseif (e.usada) then motivo = "carta_otra"
		elseif (e.fase != "juega" and !(e.fase == "tirar" and q == M.GUARDIA)) then motivo = "carta_despues" end
		if (motivo) then C.Parrafo(T(motivo), "isla_chico", tx, fin + 10 * k, tw, Color(255, 150, 130)) end

		self:Boton(tx + 172 * k, y + h - 84 * k, tw - 172 * k, 56 * k, T("usar"), VERDE, function()
			if (q == M.COSECHA) then self.arma = Nada() self:Abre("cosecha") elseif (q == M.ACAPARAR) then self:Abre("acaparar") else C.Pide("usar", {q = q}) self:Cierra() end
		end, motivo != nil or CurTime() < e.espera)
	end
	self:Boton(tx, y + h - 84 * k, 160 * k, 56 * k, T("cerrar"), GRIS, function() self:Cierra() end)
end

function CAPAS.cosecha(self, v, a, k)
	local w, h = 860 * k, 400 * k
	local x, y = Ventana(self, w, h, T("cosecha"))
	local t = self.arma and !self.arma.da and self.arma or Nada()
	self.arma = t

	local van = M.Suma(t)
	draw.SimpleText(T("elegi_dos"), "isla_texto", x + w / 2, y + 82 * k, SUAVE, MED, MED)
	self:Elegir(t, x + 32 * k, y + 112 * k, w - 64 * k, k, function(r) return van < 2 and v.e.b[r] or t[r] end)
	self:Boton(x + 32 * k, y + h - 78 * k, 220 * k, 54 * k, T("cerrar"), GRIS, function() self:Cierra() self.arma = nil end)
	self:Boton(x + w - 372 * k, y + h - 78 * k, 340 * k, 54 * k, T("usar"), VERDE, function() C.Pide("usar", {q = M.COSECHA, x = t}) self:Cierra() self.arma = nil end, van != 2)
end

function CAPAS.acaparar(self, v, a, k)
	local w, h = 860 * k, 340 * k
	local x, y = Ventana(self, w, h, T("acaparar"))
	local paso, cw = (w - 64 * k) / 5, 96 * k

	draw.SimpleText(T("elegi_uno"), "isla_texto", x + w / 2, y + 82 * k, SUAVE, MED, MED)
	for r = 1, 5 do
		local cx = x + 32 * k + (r - 1) * paso + (paso - cw) / 2
		local encima = self:Zona(cx, y + 108 * k, cw, cw * 1.43, function() C.Pide("usar", {q = M.ACAPARAR, x = r}) self:Cierra() end)
		if (encima) then draw.RoundedBox(8, cx - 3, y + 105 * k, cw + 6, cw * 1.43 + 6, ORO) end
		self:Naipe("c_" .. r, cx, y + 108 * k, cw)
	end
	self:Boton(x + w / 2 - 110 * k, y + h - 72 * k, 220 * k, 50 * k, T("cerrar"), GRIS, function() self:Cierra() end)
end

