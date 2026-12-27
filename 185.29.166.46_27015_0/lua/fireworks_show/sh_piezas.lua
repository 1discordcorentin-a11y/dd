-- oink.industries
-- lua source: lua/fireworks_show/sh_piezas.lua
local F = FUEGOS

F.RUTA = "models/fireworks_show/"

F.FX = {"peony", "chrysanthemum", "willow", "palm", "ring", "rainbow", "heart", "star", "smile", "crossette", "crackle", "strobe", "bees", "salute", "year"}
F.AZAR = {1, 1, 2, 2, 3, 4, 5, 6, 8, 10, 11, 11, 12, 13}

F.COLORES = {
	{"gold", {255, 176, 60}, {255, 236, 170}},
	{"red", {255, 42, 34}, {255, 200, 90}},
	{"green", {50, 255, 84}, {230, 255, 190}},
	{"blue", {58, 112, 255}, {150, 240, 255}},
	{"purple", {178, 64, 255}, {255, 150, 235}},
	{"white", {225, 235, 255}, {255, 226, 170}},
	{"pink", {255, 72, 170}, {255, 226, 240}},
	{"orange", {255, 104, 22}, {255, 220, 110}},
	{"turquoise", {30, 240, 215}, {205, 255, 245}},
	{"party", {255, 60, 60}, {70, 140, 255}}
}

F.PIEZAS = {
	{id = "bottle", nombre = "Bottle Rockets", modelo = "botella", carga = "canita", mecha = {Vector(-1.64, 0, 15.3), Vector(-1.44, 0, 16), Vector(-.74, 0, 17.4)}, espera = 1.3, dura = 2.6, alto = 40},
	{id = "rocket", nombre = "Big Rocket", modelo = "soporte", carga = "cohete", mecha = {Vector(-1.6, 0, 24), Vector(-1.2, 0, 26), Vector(0, 0, 28)}, espera = 2.2, dura = .6, fx = true, alto = 66},
	{id = "mortar", nombre = "Mortar", modelo = "mortero", mecha = {Vector(5.4, .2, 28.4), Vector(5.6, .3, 30.6), Vector(5.2, 0, 32.6), Vector(4.1, 0, 33.4)}, espera = 2.6, dura = .6, fx = true, alto = 42},
	{id = "cake", nombre = "Cake, 25 Shots", modelo = "torta", mecha = {Vector(13.4, 1.5, 10), Vector(13.6, .6, 11.6), Vector(13, 0, 12.6), Vector(12, 0, 12)}, espera = 2.4, dura = 23, fx = true, alto = 26},
	{id = "candle", nombre = "Roman Candle", modelo = "candela", mecha = {Vector(1.9, .1, 30), Vector(1.3, .1, 30.6), Vector(.3, 0, 29.8), Vector(0, 0, 28)}, espera = 1.8, dura = 12, alto = 38},
	{id = "fountain", nombre = "Fountain", modelo = "volcan", mecha = {Vector(1.7, .1, 17.9), Vector(.9, .2, 17.6), Vector(.2, 0, 16.6), Vector(0, 0, 15.6)}, espera = 1.6, dura = 16, alto = 26},
	{id = "crackers", nombre = "Firecrackers", modelo = "poste", mecha = {Vector(10.5, 0, 12.6), Vector(10.5, 0, 14.5)}, espera = 1.4, dura = 7, alto = 70, sincolor = true},
	{id = "wheel", nombre = "Catherine Wheel", modelo = "poste_rueda", mecha = {Vector(5, 3, 70), Vector(5, 0, 71)}, espera = 1.6, dura = 14, alto = 82},
	{id = "ultimate", nombre = "Ultimate Rocket", modelo = "plataforma", carga = "coheton", mecha = {Vector(9, 8, 6), Vector(6, 6, 6.6), Vector(3, 3.4, 9), Vector(1, 1, 12), Vector(0, 0, 14)}, espera = 4.2, dura = 1, alto = 108, sincolor = true, unica = true},
	{id = "sparklers", nombre = "Box of Sparklers", modelo = "estuche", alto = 22, sincolor = true},
	{id = "show", nombre = "Show Control", modelo = "consola", alto = 52, fija = true}
}

F.PIEZA = {}
for i, d in ipairs(F.PIEZAS) do
	d.n, d.clase, d.ruta = i, "fireworks_" .. d.id, F.RUTA .. d.modelo .. ".mdl"
	F.PIEZA[d.id] = d
end

F.PROGRAMAS = {{"short", 32}, {"newyear", 82}, {"finale", 42}}
F.ESPERAS = {0, 10, 30, 60}
F.CERCA = 3500
F.PEDIDOS = {"prende", "fx", "color", "programa", "espera", "cerca", "larga", "para", "medianoche", "guarda"}

F.APAGADA, F.MECHA, F.ARDE, F.GASTADA = 0, 1, 2, 3

function F.Reusable()
	local x = F.Config.Reusable
	if (isbool(x)) then return x end
	return !DarkRP and !ix
end

function F.Anio()
	local mes, anio = tonumber(os.date("%m")), tonumber(os.date("%Y"))
	return mes >= 7 and anio + 1 or anio
end

function F.Manda(ply, ent)
	if (ply:IsAdmin()) then return true end
	local de = ent:GetDe()
	return !IsValid(de) or de == ply
end

