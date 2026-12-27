-- oink.industries
-- lua source: addons/jma/lua/magnate/cl_ventanas.lua
local M = MAGNATE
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
	if (titulo) then draw.SimpleText(titulo, "magnate_titulo", x + w / 2, y + 40 * ScrH() / 1080, ORO, MED, MED) end
	return x, y
end

function CAPAS.idioma(self, v, a, k)
	local w, h = 420 * k, (150 + #C.IDIOMAS * 56) * k
	local x, y = Ventana(self, w, h, T("idioma"))

	for i, id in ipairs(C.IDIOMAS) do
		local by = y + (76 + (i - 1) * 56) * k
		self:Boton(x + 30 * k, by, w - 60 * k, 46 * k, id[2], id[1] == C.Idioma() and VERDE or GRIS, function() C.CambiaIdioma(id[1]) self:Cierra() end, false, "magnate_texto")
		C.Bandera(id[3], x + 48 * k, by + 13 * k, 29 * k)
	end
	self:Boton(x + w / 2 - 80 * k, y + h - 60 * k, 160 * k, 42 * k, T("cerrar"), ROJO, function() self:Cierra() end, false, "magnate_texto")
end

function CAPAS.reglas(self, v, a, k)
	local w, h = 980 * k, 740 * k
	local x, y = Ventana(self, w, h, T("reglas"))
	local ty = y + 84 * k

	for i, texto in ipairs(T("pasos")) do
		texto = texto:gsub("{s}", C.Plata(M.Config.Salary)):gsub("{f}", C.Plata(M.Config.Bail))
		draw.RoundedBox(15 * k, x + 32 * k, ty, 30 * k, 30 * k, ORO)
		draw.SimpleText(i, "magnate_texto", x + 47 * k, ty + 15 * k, K.NEGRO, MED, MED)
		ty = ty + math.max(C.Parrafo(texto, "magnate_texto", x + 80 * k, ty + 2 * k, w - 116 * k, CREMA), 34 * k) + 14 * k
	end

	draw.SimpleText(T("hecho_por"), "magnate_chico", x + 32 * k, y + h - 38 * k, SUAVE, IZQ, MED)
	self:Boton(x + w / 2 - 90 * k, y + h - 64 * k, 180 * k, 46 * k, T("cerrar"), ROJO, function() self:Cierra() end)
end

function CAPAS.salir(self, v, a, k)
	local manda = v.e.manda == LocalPlayer():EntIndex() or LocalPlayer():IsAdmin()
	local w, h = 660 * k, (manda and 376 or 316) * k
	local x, y = Ventana(self, w, h, T("levantarse"))
	local bw = (w - 76 * k) / 2

	C.Parrafo(T("salir_texto"), "magnate_texto", x + 32 * k, y + 78 * k, w - 64 * k, CREMA)
	self:Boton(x + 32 * k, y + 162 * k, bw, 60 * k, T("me_quedo"), VERDE, function() self:Cierra() end)
	self:Boton(x + 44 * k + bw, y + 162 * k, bw, 60 * k, T("me_voy"), AZUL, function() C.Pide("salir") end)
	self:Boton(x + 32 * k, y + 240 * k, w - 64 * k, 48 * k, T("rendirse"), ROJO, function() self:Abre("quebrar") end, v.e.trato != nil, "magnate_texto")
	if (manda) then self:Boton(x + 32 * k, y + 300 * k, w - 64 * k, 48 * k, T("cortar"), ROJO, function() C.Pide("cortar") self:Cierra() end, false, "magnate_texto") end
end

function CAPAS.quebrar(self, v, a, k)
	local w, h = 620 * k, 250 * k
	local debe = v.e.fase == "deuda" and v.e.deuda.de == a
	local x, y = Ventana(self, w, h, T(debe and "quebrar" or "rendirse"))
	local bw = (w - 76 * k) / 2

	C.Parrafo(T(debe and "quebrar_texto" or "rendirse_texto"), "magnate_texto", x + 32 * k, y + 78 * k, w - 64 * k, CREMA)
	self:Boton(x + 32 * k, y + h - 88 * k, bw, 60 * k, T("me_quedo"), VERDE, function() self:Cierra() end)
	self:Boton(x + 44 * k + bw, y + h - 88 * k, bw, 60 * k, T(debe and "quebrar" or "rendirse"), ROJO, function() C.Pide("rendirse") self:Cierra() end)
end

local AJUSTES = {"plata", "turno", "minutos", "remate", "pozo"}

local function Valor(que, x)
	if (que == "plata") then return C.Plata(x) end
	if (que == "turno") then return T("segundos", x) end
	if (que == "minutos") then return x == 0 and T("sin_limite") or T("minutos", x) end
	return T(x and "si" or "no")
end

function CAPAS.sala(self, v, a, k)
	local e = v.e
	local manda = e.manda == LocalPlayer():EntIndex() or LocalPlayer():IsAdmin()
	local w, h = 1000 * k, 452 * k
	local x, y = Ventana(self, w, h, nil, ScrH() - 476 * k)
	local de = {}
	for b = 1, M.LUGARES do if (e.s[b]) then de[e.s[b].ficha] = b end end

	draw.SimpleText(T("elegi_ficha"), "magnate_boton", x + 28 * k, y + 34 * k, ORO, IZQ, MED)
	for i, ficha in ipairs(M.FICHAS) do
		local tam = 104 * k
		local fx, fy = x + 28 * k + (i - 1) % 4 * (tam + 10 * k), y + 62 * k + math.floor((i - 1) / 4) * (tam + 40 * k)
		local b = de[i]
		local tomada = b and b != a and !e.s[b].maquina
		local encima = !tomada and b != a and self:Zona(fx, fy, tam, tam, function() surface.PlaySound("magnate_juego/paso1.wav") C.Pide("ficha", i) end)
		local col = M.COLORES[i]

		draw.RoundedBox(12, fx - 2, fy - 2, tam + 4, tam + 4, b == a and ORO or encima and CREMA or Color(52, 64, 94))
		draw.RoundedBox(11, fx, fy, tam, tam, Color(col.r * .32, col.g * .32, col.b * .32))
		draw.RoundedBox(4, fx + 10 * k, fy + tam - 9 * k, tam - 20 * k, 5 * k, col)
		surface.SetMaterial(C.Cartel("ficha_" .. ficha))
		surface.SetDrawColor(255, 255, 255, tomada and 80 or 255)
		surface.DrawTexturedRect(fx + 4 * k, fy, tam - 8 * k, tam - 8 * k)
		if (b) then draw.SimpleText(e.s[b].nombre:sub(1, 12), "magnate_chico", fx + tam / 2, fy + tam + 13 * k, b == a and ORO or SUAVE, MED, MED) end
	end

	local rx, rw = x + 510 * k, w - 538 * k
	draw.SimpleText(T("ajustes"), "magnate_boton", rx, y + 34 * k, ORO, IZQ, MED)
	for i, que in ipairs(AJUSTES) do
		local ry = y + (62 + (i - 1) * 46) * k
		local lista, x0 = M.OPCIONES[que], e.cfg[que]
		local va = table.KeyFromValue(lista, x0) or 1

		draw.RoundedBox(6, rx, ry, rw, 40 * k, Color(12, 20, 38))
		draw.SimpleText(T("o_" .. que), "magnate_texto", rx + 14 * k, ry + 20 * k, CREMA, IZQ, MED)
		draw.SimpleText(Valor(que, x0), "magnate_texto", rx + rw - (manda and 125 or 14) * k, ry + 20 * k, ORO, manda and MED or DER, MED)
		if (manda) then
			self:Boton(rx + rw - 38 * k, ry + 4 * k, 32 * k, 32 * k, ">", GRIS, function() C.Pide(que, lista[va % #lista + 1]) end, false, "magnate_texto")
			self:Boton(rx + rw - 244 * k, ry + 4 * k, 32 * k, 32 * k, "<", GRIS, function() C.Pide(que, lista[(va - 2) % #lista + 1]) end, false, "magnate_texto")
		end
	end

	if (!manda) then
		C.Parrafo(T("espera_manda", C.Nombre(v, self:Jefe(v))), "magnate_texto", rx, y + 316 * k, rw, SUAVE)
		return
	end

	local n, maquinas = 0, 0
	for b = 1, M.LUGARES do
		if (e.s[b]) then n, maquinas = n + 1, maquinas + (e.s[b].maquina and 1 or 0) end
	end
	local bw = (rw - 12 * k) / 2
	self:Boton(rx, y + 302 * k, bw, 42 * k, T("mas_maquina"), AZUL, function() C.Pide("maquina", 1) end, n >= M.LUGARES, "magnate_texto")
	self:Boton(rx + bw + 12 * k, y + 302 * k, bw, 42 * k, T("menos_maquina"), GRIS, function() C.Pide("maquina", -1) end, maquinas < 1, "magnate_texto")
	self:Boton(rx, y + 358 * k, rw, 66 * k, T("empezar"), VERDE, function() C.Pide("empezar") end, n < 2)
	if (e.dueno == LocalPlayer():EntIndex()) then self:Boton(x + 28 * k, y + h - 62 * k, 446 * k, 38 * k, T("guardar"), GRIS, function() C.Pide("guardar") end, false, "magnate_texto") end
end

function CAPAS.final(self, v, a, k)
	local e = v.e
	local w, h = 720 * k, (190 + #e.puestos * 62) * k
	local x, y = Ventana(self, w, h, T("puestos"))

	for i, b in ipairs(e.puestos) do
		local fy = y + (78 + (i - 1) * 62) * k
		if (e.s[b] and e.j[b]) then
			draw.RoundedBox(8, x + 26 * k, fy, w - 52 * k, 54 * k, i == 1 and Color(74, 58, 26) or Color(12, 20, 38))
			draw.SimpleText(i, "magnate_grande", x + 56 * k, fy + 27 * k, i == 1 and ORO or SUAVE, MED, MED)
			C.Pieza(v, b, x + 86 * k, fy + 5 * k, 44 * k, i > 1 and e.j[b].quebro)
			draw.SimpleText(e.s[b].nombre, "magnate_boton", x + 146 * k, fy + 27 * k, C.Color(v, b), IZQ, MED)
			draw.SimpleText(e.j[b].quebro and T("quebro") or C.Plata(M.Patrimonio(e, b)), "magnate_boton", x + w - 42 * k, fy + 27 * k, e.j[b].quebro and Color(200, 90, 84) or CREMA, DER, MED)
		end
	end

	local manda = e.manda == LocalPlayer():EntIndex() or LocalPlayer():IsAdmin()
	local bw = (w - 64 * k) / 2
	self:Boton(x + 26 * k, y + h - 84 * k, bw, 58 * k, T("levantarse"), GRIS, function() C.Pide("salir") end)
	self:Boton(x + 38 * k + bw, y + h - 84 * k, bw, 58 * k, T("otra"), VERDE, function() C.Pide("otra") end, !manda)
end

local function Mias(e, a)
	local t = {}
	for g = 1, 10 do for _, c in ipairs(M.GRUPOS[g]) do if (M.Tiene(e, a, c)) then t[#t + 1] = c end end end
	return t
end

function CAPAS.mias(self, v, a, k)
	local e = v.e
	local lista = Mias(e, a)
	local columnas, alto = 5, 206 * k
	if (#lista > 15) then columnas, alto = 7, 146 * k end
	local ancho = alto * .727
	local w, h = 1180 * k, 900 * k
	local x, y = Ventana(self, w, h, T("mias"))
	local paso = (w - 60 * k) / columnas
	local casas, hoteles = M.Quedan(e)

	if (!lista[1]) then draw.SimpleText(T("sin_props"), "magnate_boton", x + w / 2, y + h / 2, SUAVE, MED, MED) end

	for i, c in ipairs(lista) do
		local tx = x + 30 * k + (i - 1) % columnas * paso + (paso - ancho) / 2
		local ty = y + 80 * k + math.floor((i - 1) / columnas) * (alto + 42 * k)
		local p, q = e.p[c], M.CASILLAS[c]
		local encima = self:Zona(tx, ty, ancho, alto, function() surface.PlaySound("magnate_juego/carta2.wav") self:Abre("titulo", c) end)

		if (encima) then draw.RoundedBox(8, tx - 3, ty - 3, ancho + 6, alto + 6, ORO) end
		self:Imagen(c, tx, ty, alto, p.hip)

		if (q.t == "calle") then
			local mas, menos = M.PuedeConstruir(e, a, c), M.PuedeVender(e, a, c)
			local by, bh = ty + alto + 6 * k, 27 * k
			self:Boton(tx, by, bh * 1.2, bh, "-", ROJO, function() C.Pide("vender", c) end, !menos, "magnate_texto")
			self:Boton(tx + ancho - bh * 1.2, by, bh * 1.2, bh, "+", VERDE, function() C.Pide("construir", c) end, !mas, "magnate_texto")
			local lado = math.min((ancho - bh * 2.4 - 10 * k) / 4, 15 * k)
			if (p.casas == 5) then
				draw.RoundedBox(3, tx + ancho / 2 - lado * 1.4, by + 6 * k, lado * 2.8, bh - 12 * k, Color(206, 50, 44))
			else
				for n = 1, 4 do draw.RoundedBox(2, tx + ancho / 2 + (n - 3) * lado + 1, by + 7 * k, lado - 2, bh - 14 * k, n <= p.casas and Color(58, 176, 88) or Color(52, 62, 86)) end
			end
		end
	end

	draw.SimpleText(T("patrimonio", C.Plata(M.Patrimonio(e, a))), "magnate_texto", x + 32 * k, y + h - 54 * k, ORO, IZQ, MED)
	draw.SimpleText(T("quedan_casas", casas, hoteles), "magnate_chico", x + 32 * k, y + h - 28 * k, SUAVE, IZQ, MED)
	self:Boton(x + w - 222 * k, y + h - 68 * k, 190 * k, 48 * k, T("cerrar"), ROJO, function() self:Cierra() end)
end

function CAPAS.titulo(self, v, a, k)
	local e, c = v.e, self.dato
	local p, q = e.p[c], M.CASILLAS[c]
	local w, h = 900 * k, 640 * k
	local x, y = Ventana(self, w, h)
	local tx, tw = x + 460 * k, w - 492 * k

	self:Imagen(c, x + 32 * k, y + 40 * k, 560 * k, p and p.hip)
	local ny = y + 56 * k + C.Parrafo(C.Propia(c), "magnate_titulo", tx, y + 36 * k, tw, CREMA)
	draw.SimpleText(p and C.Nombre(v, p.de) or T("libre"), "magnate_boton", tx, ny, p and C.Color(v, p.de) or SUAVE, IZQ, MED)

	local renta = !p and T("cuesta", C.Plata(q.x)) or p.hip and T("hipotecada") or q.t == "servicio" and T("cobra_dados", M.Completo(e, p.de, 10) and 10 or 4) or T("cobra", C.Plata(M.Renta(e, c, 0)))
	draw.SimpleText(renta, "magnate_texto", tx, ny + 34 * k, ORO, IZQ, MED)

	if (p and p.de == a) then
		local by, por = ny + 70 * k, nil

		local function Uno(texto, que, color, puede, motivo)
			self:Boton(tx, by, tw, 56 * k, texto, color, function() C.Pide(que, c) end, !puede, "magnate_texto")
			by = by + 66 * k
			if (!puede and motivo and !por) then por = motivo end
		end

		if (q.t == "calle") then
			Uno(T(p.casas == 4 and "hotel_mas" or "casa_mas", C.Plata(M.Obra(c))), "construir", VERDE, M.PuedeConstruir(e, a, c))
			Uno(T("casa_menos", C.Plata(M.Obra(c) / 2)), "vender", ROJO, M.PuedeVender(e, a, c))
		end
		if (p.hip) then
			Uno(T("rescatar", C.Plata(M.Rescate(c))), "rescatar", VERDE, M.PuedeRescatar(e, a, c))
		else
			Uno(T("hipotecar", C.Plata(M.Hipoteca(c))), "hipotecar", AZUL, M.PuedeHipotecar(e, a, c))
		end
		if (por) then C.Parrafo(T(por), "magnate_chico", tx, by + 6 * k, tw, SUAVE) end
	end

	self:Boton(tx, y + h - 88 * k, tw, 52 * k, T("cerrar"), GRIS, function() self:Cierra() end)
end

local function Renglon(self, v, c, x, y, w, k, marcado, Hace)
	local p, q = v.e.p[c], M.CASILLAS[c]
	local encima = Hace and self:Zona(x, y, w, 30 * k, Hace)

	draw.RoundedBox(5, x, y, w, 30 * k, marcado and Color(40, 92, 66) or encima and Color(44, 58, 92) or Color(12, 20, 38))
	draw.RoundedBox(3, x + 4 * k, y + 4 * k, 12 * k, 22 * k, C.Color10(q.g))
	draw.SimpleText(C.Propia(c), "magnate_chico", x + 24 * k, y + 15 * k, p and p.hip and Color(214, 130, 118) or CREMA, IZQ, MED)
	draw.SimpleText(C.Plata(q.x), "magnate_chico", x + w - 8 * k, y + 15 * k, SUAVE, DER, MED)
end

local function Cambia(lista, c)
	if (!table.RemoveByValue(lista, c)) then lista[#lista + 1] = c end
end

local function Lado(self, v, quien, lista, plata, cartas, x, y, w, k)
	local e, t = v.e, self.arma
	local mias = {}
	for _, c in ipairs(Mias(e, quien)) do if (M.PuedeCambiar(e, quien, c)) then mias[#mias + 1] = c end end

	local cols = #mias > 14 and 2 or 1
	local ancho = (w - (cols - 1) * 8 * k) / cols
	for i, c in ipairs(mias) do
		local cx, cy = x + math.floor((i - 1) / 14) * (ancho + 8 * k), y + (i - 1) % 14 * 33 * k
		Renglon(self, v, c, cx, cy, ancho, k, table.HasValue(t[lista], c), function()
			surface.PlaySound("magnate_juego/carta3.wav")
			Cambia(t[lista], c)
		end)
	end

	local otra = plata == "pone" and "saca" or "pone"
	local py = y + 474 * k
	draw.RoundedBox(6, x, py, w, 52 * k, Color(12, 20, 38))
	draw.SimpleText(C.Plata(t[plata]), "magnate_boton", x + w / 2, py + 26 * k, t[plata] > 0 and Color(140, 222, 150) or SUAVE, MED, MED)
	for i, n in ipairs({-100, -10, -1, 1, 10, 100}) do
		local bw = 50 * k
		local bx = i <= 3 and x + 6 * k + (i - 1) * (bw + 5 * k) or x + w - 6 * k - (7 - i) * bw - (6 - i) * 5 * k
		self:Boton(bx, py + 9 * k, bw, 34 * k, (n > 0 and "+" or "") .. n, n > 0 and VERDE or GRIS, function()
			t[plata], t[otra] = math.Clamp(t[plata] + n, 0, e.j[quien].plata), 0
		end, false, "magnate_chico")
	end

	local tiene = e.j[quien].libre
	if (tiene > 0) then
		self:Boton(x, py + 62 * k, w, 36 * k, T("carta_libre", t[cartas]), t[cartas] > 0 and VERDE or GRIS, function() t[cartas] = (t[cartas] + 1) % (tiene + 1) end, false, "magnate_chico")
	end
end

function CAPAS.trato(self, v, a, k)
	local e = v.e
	local w, h = 1260 * k, 900 * k
	local x, y = Ventana(self, w, h, T("intercambiar"))
	local t = self.arma

	if (!t or !e.j[t.a] or e.j[t.a].quebro or t.a == a) then t = nil end
	self.arma = t

	draw.SimpleText(T("con_quien"), "magnate_texto", x + 32 * k, y + 92 * k, SUAVE, IZQ, MED)
	local fx = x + 180 * k
	for _, b in ipairs(M.Vivos(e)) do
		if (b != a) then
			if (!t) then
				t = {a = b, da = {}, pide = {}, pone = 0, saca = 0, cda = 0, cpide = 0}
				self.arma = t
			end
			local fw = 146 * k
			local encima = self:Zona(fx, y + 66 * k, fw, 52 * k, function()
				if (t.a != b) then t.a, t.pide, t.saca, t.cpide = b, {}, 0, 0 end
				surface.PlaySound("magnate_juego/paso2.wav")
			end)
			draw.RoundedBox(8, fx - 2, y + 64 * k, fw + 4, 52 * k + 4, t.a == b and ORO or encima and CREMA or Color(52, 64, 94))
			draw.RoundedBox(7, fx, y + 66 * k, fw, 52 * k, K.NEGRO)
			C.Pieza(v, b, fx + 5 * k, y + 71 * k, 42 * k)
			draw.SimpleText(e.s[b].nombre:sub(1, 9), "magnate_chico", fx + 54 * k, y + 92 * k, C.Color(v, b), IZQ, MED)
			fx = fx + fw + 8 * k
		end
	end
	if (!t) then self:Cierra() return end

	for _, l in ipairs({{"da", a}, {"pide", t.a}}) do
		for i = #t[l[1]], 1, -1 do if (!M.PuedeCambiar(e, l[2], t[l[1]][i])) then table.remove(t[l[1]], i) end end
	end
	t.pone, t.saca = math.min(t.pone, e.j[a].plata), math.min(t.saca, e.j[t.a].plata)
	t.cda, t.cpide = math.min(t.cda, e.j[a].libre), math.min(t.cpide, e.j[t.a].libre)

	local cw = (w - 92 * k) / 2
	draw.SimpleText(T("vos_das"), "magnate_boton", x + 32 * k, y + 150 * k, ORO, IZQ, MED)
	draw.SimpleText(T("te_dan"), "magnate_boton", x + 60 * k + cw, y + 150 * k, ORO, IZQ, MED)
	draw.SimpleText(C.Plata(e.j[a].plata), "magnate_texto", x + 32 * k + cw, y + 150 * k, SUAVE, DER, MED)
	draw.SimpleText(C.Plata(e.j[t.a].plata), "magnate_texto", x + 60 * k + cw * 2, y + 150 * k, SUAVE, DER, MED)
	Lado(self, v, a, "da", "pone", "cda", x + 32 * k, y + 176 * k, cw, k)
	Lado(self, v, t.a, "pide", "saca", "cpide", x + 60 * k + cw, y + 176 * k, cw, k)

	local vacio = #t.da + #t.pide + t.cda + t.cpide == 0
	local puede = !vacio and !e.trato and (e.fase == "tirar" or e.fase == "compra" or e.fase == "fin" or e.fase == "deuda" and e.deuda.de == a)
	self:Boton(x + 32 * k, y + h - 86 * k, 220 * k, 58 * k, T("cerrar"), GRIS, function() self:Cierra() end)
	self:Boton(x + w - 392 * k, y + h - 86 * k, 360 * k, 58 * k, T("ofrecer"), VERDE, function() C.Pide("ofrecer", t) end, !puede)
end

function CAPAS.oferta(self, v, a, k)
	local e, t = v.e, v.e.trato
	local filas = math.max(#t.da + (t.pone > 0 and 1 or 0) + (t.cda > 0 and 1 or 0), #t.pide + (t.saca > 0 and 1 or 0) + (t.cpide > 0 and 1 or 0), 1)
	local w, h = 940 * k, (236 + math.min(filas, 16) * 34) * k
	local x, y = Ventana(self, w, h, T("trato_en_juego", C.Nombre(v, t.de), C.Nombre(v, t.a)))
	local cw = (w - 92 * k) / 2
	local mio = t.a == a

	for i, l in ipairs({mio and {t.a, t.pide, t.saca, t.cpide} or {t.de, t.da, t.pone, t.cda}, mio and {t.de, t.da, t.pone, t.cda} or {t.a, t.pide, t.saca, t.cpide}}) do
		local lx, ly = x + 32 * k + (i - 1) * (cw + 28 * k), y + 116 * k
		draw.SimpleText(T(i == 1 and "vos_das" or "te_dan"), "magnate_boton", lx, y + 92 * k, i == 1 and Color(244, 150, 130) or Color(140, 222, 150), IZQ, MED)

		if (l[3] > 0) then
			draw.RoundedBox(5, lx, ly, cw, 30 * k, Color(12, 20, 38))
			draw.SimpleText(C.Plata(l[3]), "magnate_texto", lx + cw / 2, ly + 15 * k, Color(140, 222, 150), MED, MED)
			ly = ly + 34 * k
		end
		if (l[4] > 0) then
			draw.RoundedBox(5, lx, ly, cw, 30 * k, Color(12, 20, 38))
			draw.SimpleText(T("carta_libre", l[4]), "magnate_chico", lx + cw / 2, ly + 15 * k, CREMA, MED, MED)
			ly = ly + 34 * k
		end
		for _, c in ipairs(l[2]) do
			Renglon(self, v, c, lx, ly, cw, k)
			ly = ly + 34 * k
		end
		if (#l[2] + l[3] + l[4] == 0) then draw.SimpleText(T("nada"), "magnate_texto", lx, ly + 15 * k, SUAVE, IZQ, MED) end
	end

	local by, bw = y + h - 84 * k, (w - 88 * k) / 3
	if (mio) then
		self:Boton(x + 32 * k, by, bw, 58 * k, T("rechazar"), ROJO, function() C.Pide("responde", false) end)
		self:Boton(x + 44 * k + bw, by, bw, 58 * k, T("contraofertar"), AZUL, function()
			self.contra = {a = t.de, da = table.Copy(t.pide), pide = table.Copy(t.da), pone = t.saca, saca = t.pone, cda = t.cpide, cpide = t.cda}
			C.Pide("responde", false)
		end)
		self:Boton(x + 56 * k + bw * 2, by, bw, 58 * k, T("aceptar"), VERDE, function() C.Pide("responde", true) end)
	else
		self:Boton(x + w / 2 - 180 * k, by, 360 * k, 58 * k, T("cancelar"), ROJO, function() C.Pide("responde", false) end)
	end
end

