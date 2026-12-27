-- oink.industries
-- lua source: addons/jma/lua/magnate/sh_datos.lua
MAGNATE.LUGARES = 8
MAGNATE.BANCO = 0
MAGNATE.POZO = 9

MAGNATE.CIUDADES = {
	{n = "La Habana", color = Color(190, 104, 40), casa = 50},
	{n = "Buenos Aires", color = Color(104, 178, 222), casa = 50},
	{n = "Rio de Janeiro", color = Color(38, 150, 92), casa = 100},
	{n = "Roma", color = Color(196, 48, 48), casa = 100},
	{n = "Berlin", color = Color(82, 90, 110), casa = 150},
	{n = "Tokyo", color = Color(232, 128, 170), casa = 150},
	{n = "Paris", color = Color(120, 72, 164), casa = 200},
	{n = "New York", color = Color(230, 172, 34), casa = 200}
}

local function Calle(g, n, x, ...) return {t = "calle", g = g, n = n, x = x, r = {...}} end
local function Vuelo(n) return {t = "vuelo", n = n, x = 200} end

MAGNATE.CASILLAS = {
	[0] = {t = "salida"},
	Calle(1, "Malecón", 60, 2, 10, 30, 90, 160, 250),
	{t = "correo"},
	Calle(1, "Calle Obispo", 60, 4, 20, 60, 180, 320, 450),
	{t = "impuesto", x = 200},
	Vuelo("Ezeiza"),
	Calle(2, "Caminito", 100, 6, 30, 90, 270, 400, 550),
	{t = "noticias"},
	Calle(2, "Avenida Corrientes", 100, 6, 30, 90, 270, 400, 550),
	Calle(2, "Avenida 9 de Julio", 120, 8, 40, 100, 300, 450, 600),
	{t = "carcel"},
	Calle(3, "Lapa", 140, 10, 50, 150, 450, 625, 750),
	{t = "servicio", n = "luz", x = 150},
	Calle(3, "Ipanema", 140, 10, 50, 150, 450, 625, 750),
	Calle(3, "Copacabana", 160, 12, 60, 180, 500, 700, 900),
	Vuelo("Barajas"),
	Calle(4, "Via Appia", 180, 14, 70, 200, 550, 750, 950),
	{t = "correo"},
	Calle(4, "Via Veneto", 180, 14, 70, 200, 550, 750, 950),
	Calle(4, "Via Condotti", 200, 16, 80, 220, 600, 800, 1000),
	{t = "descanso"},
	Calle(5, "Oranien|straße", 220, 18, 90, 250, 700, 875, 1050),
	{t = "noticias"},
	Calle(5, "Friedrich|straße", 220, 18, 90, 250, 700, 875, 1050),
	Calle(5, "Unter den Linden", 240, 20, 100, 300, 750, 925, 1100),
	Vuelo("Heathrow"),
	Calle(6, "Akihabara", 260, 22, 110, 330, 800, 975, 1150),
	Calle(6, "Shibuya", 260, 22, 110, 330, 800, 975, 1150),
	{t = "servicio", n = "red", x = 150},
	Calle(6, "Ginza", 280, 24, 120, 360, 850, 1025, 1200),
	{t = "preso"},
	Calle(7, "Montmartre", 300, 26, 130, 390, 900, 1100, 1275),
	Calle(7, "Rue de Rivoli", 300, 26, 130, 390, 900, 1100, 1275),
	{t = "correo"},
	Calle(7, "Saint-|Germain", 320, 28, 150, 450, 1000, 1200, 1400),
	Vuelo("Narita"),
	{t = "noticias"},
	Calle(8, "Wall Street", 350, 35, 175, 500, 1100, 1300, 1500),
	{t = "lujo", x = 100},
	Calle(8, "Fifth Avenue", 400, 50, 200, 600, 1400, 1700, 2000)
}

MAGNATE.MAZOS = {
	noticias = {
		{"va", 0}, {"va", 39}, {"va", 24}, {"va", 11}, {"vuelo"}, {"vuelo"}, {"servicio"}, {"cobra", 50},
		{"libre"}, {"atras", 3}, {"preso"}, {"obras", 25, 100}, {"paga", 15}, {"va", 5}, {"reparte", 50}, {"cobra", 150}
	},
	correo = {
		{"va", 0}, {"cobra", 200}, {"paga", 50}, {"cobra", 50}, {"libre"}, {"preso"}, {"cobra", 100}, {"cobra", 20},
		{"junta", 10}, {"cobra", 100}, {"paga", 100}, {"paga", 50}, {"cobra", 25}, {"obras", 40, 115}, {"cobra", 10}, {"cobra", 100}
	}
}

MAGNATE.BILLETES = {500, 100, 50, 20, 10, 5, 1}

MAGNATE.FICHAS = {"mate", "cohete", "corona", "guitarra", "robot", "globo", "cactus", "submarino"}

MAGNATE.COLORES = {
	Color(222, 62, 56), Color(58, 124, 220), Color(52, 168, 90), Color(240, 186, 40),
	Color(150, 84, 200), Color(240, 128, 44), Color(48, 184, 190), Color(236, 116, 172)
}

MAGNATE.GRUPOS = {}
MAGNATE.PROPIEDADES = {}

for c = 0, 39 do
	local q = MAGNATE.CASILLAS[c]
	local g = q.g or q.t == "vuelo" and 9 or q.t == "servicio" and 10

	if (q.n) then q.corte, q.n = q.n, q.n:gsub("|", "") end

	if (g) then
		q.g = g
		MAGNATE.GRUPOS[g] = MAGNATE.GRUPOS[g] or {}
		table.insert(MAGNATE.GRUPOS[g], c)
		table.insert(MAGNATE.PROPIEDADES, c)
	end
end

