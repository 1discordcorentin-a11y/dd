-- oink.industries
-- lua source: lua/fireworks_show/cl_efectos.lua
local F = FUEGOS
local C = F.C

local MAT, HALO = Material("fireworks_show/estrella"), Material("fireworks_show/halo")
local HUMO = {Material("fireworks_show/humo1"), Material("fireworks_show/humo2")}
local exp, sin, cos, sqrt, max, min, floor, abs, pi = math.exp, math.sin, math.cos, math.sqrt, math.max, math.min, math.floor, math.abs, math.pi
local Position, TexCoord, Color4, Advance = mesh.Position, mesh.TexCoord, mesh.Color, mesh.AdvanceVertex

local VOLUMEN = CreateClientConVar("fireworks_volume", "1", true, false, "Fireworks volume, 0 to 1", 0, 1)
local CALIDAD = CreateClientConVar("fireworks_quality", "3", true, false, "Fireworks detail, 1 to 3", 1, 3)
local LUCES = CreateClientConVar("fireworks_lights", "1", true, false, "Fireworks light up the ground", 0, 1)
local HUMEA = CreateClientConVar("fireworks_smoke", "1", true, false, "Fireworks smoke", 0, 1)

C.racimos, C.subidas, C.humos, C.halos = {}, {}, {}, {}

local RAC, SUB, HUM, HAL = C.racimos, C.subidas, C.humos, C.halos

local function Azar(s)
	s = s % 2147483646 + 1
	return function(a, b)
		s = s * 16807 % 2147483647
		local u = s / 2147483647
		if (!a) then return u end
		return a + (b - a) * u
	end
end
C.Azar = Azar

local ALCANCE = 16000

function C.Suena(nombre, pos, fuerza, tono, cerca)
	local d = EyePos():Distance(pos)
	local lejos = cerca or ALCANCE
	if (d > lejos) then return end

	timer.Simple(d / 15000, function()
		local ojo = EyePos()
		local dir = pos - ojo
		local dd = dir:Length()
		local vol = (fuerza or 1) * max(1 - dd / lejos, 0) ^ 1.35 * VOLUMEN:GetFloat()
		if (vol < .012) then return end
		if (dd > 1) then dir:Div(dd) end
		sound.Play("fireworks_show/" .. nombre .. ".wav", ojo + dir * min(dd, 260), 100, tono or 100, min(vol, 1))
	end)
end

local CH = 4096
local c_t, c_v, c_x, c_y, c_z, c_vx, c_vy, c_vz, c_a, c_r, c_g, c_b, c_k, c_gr, c_co = {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}, {}
for i = 1, CH do c_t[i], c_v[i] = -1, 0 end
local c_i, c_hasta = 0, 0

function C.Chispa(x, y, z, vx, vy, vz, vida, ancho, r, g, b, k, gr, cola)
	c_i = c_i % CH + 1
	local i, t = c_i, CurTime()
	c_t[i], c_v[i], c_x[i], c_y[i], c_z[i], c_vx[i], c_vy[i], c_vz[i] = t, vida, x, y, z, vx, vy, vz
	c_a[i], c_r[i], c_g[i], c_b[i], c_k[i], c_gr[i], c_co[i] = ancho, r, g, b, k or 1.5, gr or 200, cola or .05
	c_hasta = max(c_hasta, t + vida)
end

function C.Humo(pos, tam, vida, r, g, b, fuerza, sube)
	if (!HUMEA:GetBool() or #HUM > 160) then return end
	HUM[#HUM + 1] = {t = CurTime(), x = pos.x, y = pos.y, z = pos.z, tam = tam, vida = vida, r = r, g = g, b = b, a = fuerza or 60, giro = math.Rand(0, 6.28), sube = sube or 8, m = math.random(2)}
end

function C.Halo(pos, tam, vida, r, g, b)
	HAL[#HAL + 1] = {t = CurTime(), p = Vector(pos), tam = tam, vida = vida, r = r, g = g, b = b}
end

local luz = 0
function C.Luz(pos, r, g, b, fuerza, tam, vida)
	if (!LUCES:GetBool()) then return end
	luz = luz % 6 + 1
	local l = DynamicLight(9100 + luz)
	if (!l) then return end
	l.pos, l.r, l.g, l.b = pos, r, g, b
	l.brightness, l.size, l.decay, l.dietime = fuerza, tam, tam / vida, CurTime() + vida
end

local function Racimo(L, n, k, g, vida, cola, seg, ancho, cab)
	local c = {t = 0, n = n, k = k, g = g, vida = vida, cola = cola, seg = seg, ancho = ancho * 1.9, cab = cab * 1.7, apaga = .55, vx = {}, vy = {}, vz = {}, r = {}, gg = {}, b = {}, s = {}}
	L[#L + 1] = c
	return c
end

local function Esfera(c, R, az, junto)
	local n, fase = c.n, az(0, 6.28)
	for i = 1, n do
		local z = 1 - 2 * (i - .5) / n + az(-.6, .6) / n
		local q, a = sqrt(max(1 - z * z, 0)), i * 2.39996 + fase + az(-.12, .12)
		local v = R * c.k * az(junto or .93, 1.05)
		c.vx[i], c.vy[i], c.vz[i] = cos(a) * q * v, sin(a) * q * v, z * v
	end
end

local function Pinta(c, a, az, varia)
	for i = 1, c.n do
		local m = 1 - (varia or .18) * az()
		c.r[i], c.gg[i], c.b[i], c.s[i] = a[1] * m, a[2] * m, a[3] * m, az(0, 100)
	end
end

local function Plano(c, puntos, R, az)
	for i, p in ipairs(puntos) do c.vx[i], c.vy[i], c.vz[i] = az(-.03, .03) * R * c.k, p[1] * R * c.k, p[2] * R * c.k end
end

local LETRAS = {
	["0"] = {" ### ", "#   #", "#   #", "#   #", "#   #", "#   #", " ### "}, ["1"] = {"  #  ", " ##  ", "  #  ", "  #  ", "  #  ", "  #  ", " ### "},
	["2"] = {" ### ", "#   #", "    #", "   # ", "  #  ", " #   ", "#####"}, ["3"] = {" ### ", "#   #", "    #", "  ## ", "    #", "#   #", " ### "},
	["4"] = {"   # ", "  ## ", " # # ", "#  # ", "#####", "   # ", "   # "}, ["5"] = {"#####", "#    ", "#### ", "    #", "    #", "#   #", " ### "},
	["6"] = {" ### ", "#    ", "#    ", "#### ", "#   #", "#   #", " ### "}, ["7"] = {"#####", "    #", "   # ", "   # ", "  #  ", "  #  ", "  #  "},
	["8"] = {" ### ", "#   #", "#   #", " ### ", "#   #", "#   #", " ### "}, ["9"] = {" ### ", "#   #", "#   #", " ####", "    #", "    #", " ### "}
}

local FORMAS = {}

function FORMAS.heart()
	local p = {}
	for i = 1, 60 do
		local a = i / 60 * 2 * pi
		p[i] = {16 * sin(a) ^ 3 / 16, (13 * cos(a) - 5 * cos(2 * a) - 2 * cos(3 * a) - cos(4 * a) + 2.5) / 16}
	end
	return p
end

function FORMAS.star()
	local p, v = {}, {}
	for i = 0, 10 do
		local a, r = pi / 2 + i * pi / 5, i % 2 == 0 and 1.05 or .42
		v[i] = {cos(a) * r, sin(a) * r}
	end
	for i = 0, 9 do for j = 0, 5 do p[#p + 1] = {v[i][1] + (v[i + 1][1] - v[i][1]) * j / 6, v[i][2] + (v[i + 1][2] - v[i][2]) * j / 6} end end
	return p
end

function FORMAS.smile()
	local p = {}
	for i = 1, 46 do local a = i / 46 * 2 * pi p[#p + 1] = {cos(a), sin(a)} end
	for _, x in ipairs({-.36, .36}) do for i = 1, 6 do local a = i / 6 * 2 * pi p[#p + 1] = {x + cos(a) * .08, .3 + sin(a) * .13} end end
	for i = 0, 14 do local a = pi * (1.14 + .72 * i / 14) p[#p + 1] = {cos(a) * .58, sin(a) * .58 + .04} end
	return p
end

function FORMAS.year()
	local p, texto = {}, tostring(F.Anio())
	for i = 1, #texto do
		local filas = LETRAS[texto[i]]
		local function Hay(f, c) return filas[f] and filas[f][c] == "#" end
		local function Pon(f, c) p[#p + 1] = {((i - 1) * 6.4 + c - (#texto * 6.4 + .6) / 2) * .115, (4 - f) * .125} end
		for f = 1, 7 do
			for c = 1, 5 do
				if (Hay(f, c)) then
					Pon(f, c)
					if (Hay(f, c + 1)) then Pon(f, c + .5) end
					if (Hay(f + 1, c)) then Pon(f + .5, c) end
					if (Hay(f + 1, c + 1) and !Hay(f, c + 1) and !Hay(f + 1, c)) then Pon(f + .5, c + .5) end
					if (Hay(f + 1, c - 1) and !Hay(f, c - 1) and !Hay(f + 1, c)) then Pon(f + .5, c - .5) end
				end
			end
		end
	end
	return p
end

local HECHAS = {}
local function Forma(que)
	HECHAS[que] = HECHAS[que] or FORMAS[que]()
	return HECHAS[que]
end

local BLANCO, ORO = {255, 244, 224}, {255, 170, 58}
local FX = {}

function FX.peony(L, R, a, b, az, q)
	local c = Racimo(L, floor(170 * q), 1.9, 95, 2.4, .30, 1, 3.4, 20)
	Esfera(c, R, az) Pinta(c, a, az)
	local d = Racimo(L, floor(56 * q), 2, 90, 1.9, .16, 1, 3.2, 17)
	Esfera(d, R * .45, az) Pinta(d, b, az)
end

function FX.chrysanthemum(L, R, a, b, az, q)
	local c = Racimo(L, floor(140 * q), 1.65, 115, 2.9, .72, 4, 3.6, 15)
	Esfera(c, R * 1.05, az) Pinta(c, a, az)
	c.punta = b
end

function FX.willow(L, R, a, b, az, q)
	local c = Racimo(L, floor(105 * q), 1.3, 205, 4.9, 1.55, 7, 3.8, 9)
	Esfera(c, R * 1.05, az, .75) Pinta(c, a, az, .3)
	c.titila, c.apaga = .65, .6
end

function FX.palm(L, R, a, b, az, q)
	local c = Racimo(L, 14, 1.15, 235, 3.3, 1.05, 7, 10, 34)
	for i = 1, c.n do
		local an, z, v = i / c.n * 2 * pi + az(-.12, .12), az(.15, .75), R * c.k * az(.95, 1.12)
		local h = sqrt(1 - z * z)
		c.vx[i], c.vy[i], c.vz[i] = cos(an) * h * v, sin(an) * h * v, z * v
	end
	Pinta(c, a, az) c.titila, c.punta = .4, b
	local d = Racimo(L, floor(34 * q), 2, 100, 1.6, .15, 1, 3, 14)
	Esfera(d, R * .34, az) Pinta(d, b, az)
end

function FX.ring(L, R, a, b, az, q)
	local c = Racimo(L, floor(54 * q), 1.9, 85, 2.4, .26, 1, 3.8, 22)
	local ang, giro = az(.25, .75), az(0, 6.28)
	for i = 1, c.n do
		local t, v = i / c.n * 2 * pi, R * 1.12 * c.k
		local x, y = cos(t) * v, sin(t) * v
		local z = y * sin(ang) y = y * cos(ang)
		c.vx[i], c.vy[i], c.vz[i] = x * cos(giro) - y * sin(giro), x * sin(giro) + y * cos(giro), z
	end
	Pinta(c, b, az)
	local d = Racimo(L, floor(66 * q), 1.95, 90, 2.1, .18, 1, 3.4, 19)
	Esfera(d, R * .6, az) Pinta(d, a, az)
end

function FX.rainbow(L, R, a, b, az, q)
	local c = Racimo(L, floor(170 * q), 1.8, 95, 2.7, .42, 2, 3.6, 19)
	Esfera(c, R * 1.05, az)
	for i = 1, c.n do
		local h = HSVToColor((math.deg(math.atan2(c.vz[i], c.vy[i])) + 360) % 360, .82, 1)
		c.r[i], c.gg[i], c.b[i], c.s[i] = h.r, h.g, h.b, az(0, 100)
	end
end

local function Dibujo(que, k)
	return function(L, R, a, b, az, q)
		local p = Forma(que)
		local c = Racimo(L, #p, 2.7, 34, 3.1, .10, 1, 4, 30)
		Plano(c, p, R * k, az) Pinta(c, a, az, .1)
		c.plano = true
		if (que == "year") then
			c.vida, c.apaga, c.cab = 4.4, .72, 58
			local d = Racimo(L, floor(70 * q), 1.5, 150, 3.4, .8, 4, 3, 9)
			Esfera(d, R * 1.9, az, .97) Pinta(d, b, az) d.titila = .6
		end
	end
end
FX.heart, FX.star, FX.smile, FX.year = Dibujo("heart", .95), Dibujo("star", 1), Dibujo("smile", .95), Dibujo("year", 1.05)

local function Avanza(c, i, t)
	local f = (1 - exp(-c.k * t)) / c.k
	return c.vx[i] * f, c.vy[i] * f, c.vz[i] * f - c.g / c.k * (t - f)
end

function FX.crossette(L, R, a, b, az, q)
	local c = Racimo(L, 18, 1.5, 110, .85, .5, 3, 6, 26)
	Esfera(c, R * .95, az) Pinta(c, a, az) c.apaga = .95
	local d = Racimo(L, c.n * 5, 2.4, 100, 1.5, .28, 2, 3.6, 20)
	d.t, d.ox, d.oy, d.oz = .82, {}, {}, {}
	for i = 1, c.n do
		local x, y, z = Avanza(c, i, .82)
		for j = 1, 5 do
			local m, an, u = (i - 1) * 5 + j, az(0, 6.28), az(-1, 1)
			local h, v = sqrt(1 - u * u), R * .34 * d.k
			d.ox[m], d.oy[m], d.oz[m], d.vx[m], d.vy[m], d.vz[m] = x, y, z, cos(an) * h * v, sin(an) * h * v, u * v
		end
	end
	Pinta(d, b, az)
	L.suena = {{.82, "crepita", .55}}
end

function FX.crackle(L, R, a, b, az, q)
	local c = Racimo(L, floor(88 * q), 1.7, 120, 2.0, .5, 3, 3.2, 13)
	Esfera(c, R, az) Pinta(c, a, az) c.titila = .4
	local d = Racimo(L, floor(380 * q), 1, 0, 1.9, 0, 0, 0, 42)
	d.t, d.ox, d.oy, d.oz, d.nace = 1.1, {}, {}, {}, {}
	for m = 1, d.n do
		local i, u = floor(az(1, c.n + .99)), (az() + az()) * .5
		local x, y, z = Avanza(c, i, 1.1 + u * 1.7)
		local e = R * .09
		d.ox[m], d.oy[m], d.oz[m], d.vx[m], d.vy[m], d.vz[m] = x + az(-e, e), y + az(-e, e), z + az(-e, e), 0, 0, 0
		d.nace[m] = u * 1.8
	end
	Pinta(d, BLANCO, az)
	L.suena = {{1.05, "crepita", 1}}
end

function FX.strobe(L, R, a, b, az, q)
	local c = Racimo(L, floor(92 * q), 2.1, 52, 4.4, .03, 0, 0, 30)
	Esfera(c, R, az, .55) Pinta(c, b, az) c.estrobo, c.apaga = true, .7
	local d = Racimo(L, floor(60 * q), 2, 90, 1.5, .2, 1, 3.2, 17)
	Esfera(d, R * .8, az) Pinta(d, a, az)
	L.suena = {{.9, "crepita", .35}}
end

function FX.bees(L, R, a, b, az, q)
	local c = Racimo(L, floor(46 * q), 2.0, 36, 2.8, .42, 5, 3.6, 20)
	Esfera(c, R * .8, az, .6) Pinta(c, a, az) c.onda = R * .085
	local d = Racimo(L, floor(22 * q), 2.0, 36, 2.6, .42, 5, 3.6, 18)
	Esfera(d, R * .5, az, .6) Pinta(d, b, az) d.onda = R * .085
end

function FX.salute(L, R, a, b, az, q)
	local c = Racimo(L, floor(70 * q), 3.4, 60, .7, .12, 1, 4.5, 24)
	Esfera(c, R * .62, az, .4) Pinta(c, BLANCO, az)
	c.apaga = .2
end

FX.mini = function(L, R, a, b, az, q)
	local c = Racimo(L, floor(34 * q), 2.6, 90, 1.15, .16, 1, 2.6, 13)
	Esfera(c, R, az, .7) Pinta(c, a, az)
end

FX.bola = function(L, R, a, b, az, q)
	local c = Racimo(L, floor(26 * q), 2.6, 120, 1.2, .3, 2, 2.6, 15)
	Esfera(c, R, az) Pinta(c, a, az) c.punta = b
end

function C.Arma(fx, color, R, semilla, q)
	local az = Azar(semilla * 131 + fx * 7)
	local p = F.COLORES[color] or F.COLORES[1]
	local nombre = fx == 0 and "mini" or fx == 100 and "bola" or fx == 101 and "ultimate" or F.FX[fx] or "peony"
	local a, b = p[2], p[3]
	local L = {nombre = nombre, a = a, b = b}
	FX[nombre](L, R, a, b, az, q)

	if (p[1] == "party") then
		for _, c in ipairs(L) do
			if (!c.nace) then
				for i = 1, c.n do
					local h = F.COLORES[floor(az(2, 9.99))][2]
					c.r[i], c.gg[i], c.b[i] = h[1], h[2], h[3]
				end
			end
		end
	end
	return L
end

local function Arco(c, az, giros, s)
	for i = 1, c.n do
		local h = HSVToColor((i / c.n * 360 * (giros or 1) + az(-14, 14)) % 360, s or .85, 1)
		c.r[i], c.gg[i], c.b[i], c.s[i] = h.r, h.g, h.b, az(0, 100)
	end
end

local function Aro(c, R, inclina, giro)
	for i = 1, c.n do
		local t, v = i / c.n * 2 * pi, R * c.k
		local x, y = cos(t) * v, sin(t) * v
		local z = y * sin(inclina) y = y * cos(inclina)
		c.vx[i], c.vy[i], c.vz[i] = x * cos(giro) - y * sin(giro), x * sin(giro) + y * cos(giro), z
	end
end

FX.ultimate = function(L, R, a, b, az, q)
	local c = Racimo(L, floor(260 * q), 1.5, 90, 3.6, .75, 3, 6, 34)
	Esfera(c, R, az)
	for i = 1, c.n do
		local h = HSVToColor((math.deg(math.atan2(c.vz[i], c.vy[i])) + 360) % 360, .88, 1)
		c.r[i], c.gg[i], c.b[i], c.s[i] = h.r, h.g, h.b, az(0, 100)
	end

	c = Racimo(L, floor(110 * q), 1.7, 90, 2.6, .5, 2, 6, 34)
	Esfera(c, R * .45, az) Pinta(c, BLANCO, az, .05)

	for i = 0, 2 do
		c = Racimo(L, floor(76 * q), 1.6, 40, 3.4, .3, 1, 6, 42)
		c.t = .25 + i * .18
		Aro(c, R * 1.18, pi / 3 * i + .3, az(0, 6.28)) Pinta(c, F.COLORES[({9, 7, 3})[i + 1]][2], az, .08)
	end

	local bases, por = 16, max(floor(24 * q), 8)
	for tanda = 0, 1 do
		c = Racimo(L, bases * por, 2.2, 90, 2, .3, 1, 5, 36)
		c.t, c.ox, c.oy, c.oz = 1.25 + tanda * .75, {}, {}, {}
		for i = 1, bases do
			local z, an = 1 - 2 * (i - .5) / bases, i * 2.39996 + tanda
			local h, lejos = sqrt(1 - z * z), R * (.86 - tanda * .34)
			local tinta = HSVToColor(i / bases * 360 * (tanda + 1) % 360, .86, 1)
			for j = 1, por do
				local m, u, g = (i - 1) * por + j, 1 - 2 * (j - .5) / por, j * 2.39996
				local w, v = sqrt(1 - u * u), R * .3 * c.k * az(.9, 1.05)
				c.ox[m], c.oy[m], c.oz[m] = cos(an) * h * lejos, sin(an) * h * lejos, z * lejos
				c.vx[m], c.vy[m], c.vz[m] = cos(g) * w * v, sin(g) * w * v, u * v
				c.r[m], c.gg[m], c.b[m], c.s[m] = tinta.r, tinta.g, tinta.b, az(0, 100)
			end
		end
	end

	c = Racimo(L, floor(620 * q), 1, 0, 3.2, 0, 0, 0, 46)
	c.t, c.ox, c.oy, c.oz, c.nace = 2.3, {}, {}, {}, {}
	for i = 1, c.n do
		local z, an, l = az(-1, 1), az(0, 6.28), R * az(.25, 1.1)
		local h = sqrt(1 - z * z)
		c.ox[i], c.oy[i], c.oz[i], c.vx[i], c.vy[i], c.vz[i] = cos(an) * h * l, sin(an) * h * l, z * l, 0, 0, 0
		c.nace[i] = (az() + az()) * 1.5
	end
	Pinta(c, BLANCO, az)

	c = Racimo(L, floor(150 * q), 1.15, 190, 6.8, 2.1, 7, 6, 18)
	c.t = 2.9
	Esfera(c, R * 1.15, az, .7) Pinta(c, ORO, az, .25)
	c.titila, c.apaga = .65, .6

	c = Racimo(L, floor(130 * q), 1.7, 46, 4, .03, 0, 0, 50)
	c.t = 4.6
	Esfera(c, R * .95, az, .4) Arco(c, az, 5, .45) c.estrobo, c.apaga = true, .7

	c = Racimo(L, floor(230 * q), 1.55, 100, 3.8, .9, 3, 6, 36)
	c.t = 6.6
	Esfera(c, R * 1.25, az) Arco(c, az, 7)

	for _, x in ipairs(L) do x.ancho, x.cab = x.ancho * 1.7, x.cab * 1.6 end
	L.suena = {{1.2, "bomba", 1, 4}, {1.95, "bomba", 1, 4}, {2.3, "crepita", 1}, {2.9, "colosal", .8, 1}, {3, "cascada", 1, 1}, {3.6, "crepita", 1}, {6.55, "colosal", 1, 1}}
	L.luces = {{1.25, {120, 200, 255}}, {2, {255, 90, 200}}, {2.9, {255, 190, 90}}, {4.6, {225, 235, 255}}, {6.6, {255, 246, 230}, true}}
end

local GOLPES = {ultimate = "colosal", salute = "salva", mini = "pop", bola = "pop"}

function C.Estalla(fx, color, pos, R, semilla)
	local ahora = CurTime()
	local L = C.Arma(fx, color, R, semilla, ({.45, .72, 1})[CALIDAD:GetInt()] or 1)
	local ojo = EyePos()
	local yaw = math.rad((ojo - pos):Angle().y)
	local cy, sy = cos(yaw), sin(yaw)

	for i, c in ipairs(L) do
		c.t, c.x, c.y, c.z = ahora + c.t, pos.x, pos.y, pos.z
		if (c.plano) then
			for j = 1, c.n do
				local x, y = c.vx[j], c.vy[j]
				c.vx[j], c.vy[j] = x * cy - y * sy, x * sy + y * cy
			end
		end
		RAC[#RAC + 1] = c
	end

	local salva, chico = L.nombre == "salute", R < 260
	local a = L.a
	local k = salva and 1.6 or chico and .55 or 1
	C.Halo(pos, R * (salva and 5.5 or 3.6), salva and .5 or .42, salva and 255 or a[1], salva and 246 or a[2], salva and 230 or a[3])
	C.Halo(pos, R * 1.1 * k, .16, 255, 250, 235)

	local d = ojo:Distance(pos)
	if (d < 9000) then
		local suelo = util.TraceLine({start = pos, endpos = pos - Vector(0, 0, 9000), mask = MASK_SOLID_BRUSHONLY})
		local z = suelo.HitPos.z + min(pos.z - suelo.HitPos.z, 520)
		local cerca = Vector(pos.x, pos.y, z)
		local plano = Vector(pos.x - ojo.x, pos.y - ojo.y, 0)
		if (plano:Length() > 700) then cerca = Vector(ojo.x, ojo.y, min(ojo.z + 300, pos.z)) + plano:GetNormalized() * 420 end
		if (!chico) then C.Luz(cerca, salva and 255 or a[1], salva and 240 or a[2], salva and 215 or a[3], salva and 4.4 or 3.2, 1900, salva and .5 or 1.5)
		else C.Luz(pos, a[1], a[2], a[3], 2, 700, .8) end
	end

	for i = 1, chico and 1 or 5 do C.Humo(pos + VectorRand() * R * .28, R * math.Rand(.55, .9), math.Rand(5, 8), a[1], a[2], a[3], chico and 18 or 26) end

	local golpe = GOLPES[L.nombre]
	local tono = math.random(92, 108)
	if (golpe == "pop") then
		C.Suena("pop" .. math.random(5), pos, .85, tono)
	elseif (golpe == "colosal") then
		C.Suena("colosal1", pos, 1, 100)
		if (d < 9000) then util.ScreenShake(ojo, 9 * (1 - d / 9000), 22, 1.6, 200) end
	elseif (golpe) then
		C.Suena("salva" .. math.random(2), pos, 1, tono)
		if (d < 5000) then util.ScreenShake(ojo, 2.2 * (1 - d / 5000), 18, .5, 200) end
	elseif (chico) then
		C.Suena("pum" .. math.random(4), pos, .85, tono)
	else
		C.Suena(d > 6500 and "lejos" .. math.random(3) or "bomba" .. math.random(4), pos, 1, tono)
	end

	for _, s in ipairs(L.suena or {}) do timer.Simple(s[1], function() C.Suena(s[2] .. math.random(s[4] or 3), pos, s[3], math.random(94, 108)) end) end

	for _, l in ipairs(L.luces or {}) do
		timer.Simple(l[1], function()
			local x = l[2]
			C.Halo(pos, R * (l[3] and 5 or 3), l[3] and .7 or .5, x[1], x[2], x[3])
			C.Luz(EyePos() + Vector(0, 0, 320), x[1], x[2], x[3], l[3] and 4.6 or 3.4, 2100, 1.8)
			for i = 1, 3 do C.Humo(pos + VectorRand() * R * .6, R * .5, 7, x[1], x[2], x[3], 22) end
			if (l[3] and EyePos():Distance(pos) < 9000) then util.ScreenShake(EyePos(), 6, 20, 1.2, 200) end
		end)
	end
end

local ESTILO = {
	[0] = {son = "mortero", n = 3, cola = .11, chispa = 150, cab = 20, ancho = 1.5, r = 255, g = 176, b = 84},
	[1] = {son = "cohete", n = 3, cola = .07, chispa = 420, cab = 60, ancho = 2.1, r = 255, g = 158, b = 60, modelo = "cohete"},
	[2] = {son = "silbido", n = 4, cola = .06, chispa = 190, cab = 26, ancho = 1.1, r = 255, g = 205, b = 120, modelo = "canita"},
	[4] = {son = "despega", n = 1, cola = .11, chispa = 900, cab = 190, ancho = 3.6, r = 255, g = 172, b = 74, modelo = "coheton"},
	[3] = {son = "candela", n = 2, cola = .05, chispa = 80, cab = 44, ancho = 1.2}
}

function C.Sube(s)
	s.t = CurTime()
	s.e = ESTILO[s.estilo]
	s.va = s.hasta - s.desde
	s.largo = s.va:Length()
	s.dir = s.va / max(s.largo, 1)
	s.lado = s.dir:Angle():Right()
	s.debe = 0
	SUB[#SUB + 1] = s

	local e = s.e
	C.Suena(e.son .. math.random(e.n), s.desde + s.va * .15, s.estilo == 2 and .8 or s.estilo == 3 and .7 or 1, math.random(94, 107), s.estilo == 3 and 5000 or nil)

	if (s.estilo == 0) then
		C.Halo(s.desde, 240, .22, 255, 190, 110)
		C.Luz(s.desde + Vector(0, 0, 40), 255, 180, 100, 4, 600, .3)
		for i = 1, 26 do local v = (s.dir + VectorRand() * .22) * math.Rand(250, 950) C.Chispa(s.desde.x, s.desde.y, s.desde.z, v.x, v.y, v.z, math.Rand(.2, .7), 1.2, 255, 190, 100, 3, 300, .05) end
		for i = 1, 3 do C.Humo(s.desde + s.dir * i * 16, 60 + i * 14, math.Rand(3, 5), 255, 210, 170, 40, 26) end
	elseif (s.estilo == 4) then
		C.Halo(s.desde, 1300, .8, 255, 180, 90)
		C.Luz(s.desde + Vector(0, 0, 60), 255, 176, 90, 5, 1500, 1.4)
		for i = 1, 160 do local a, v = math.Rand(0, 6.28), math.Rand(180, 900) C.Chispa(s.desde.x, s.desde.y, s.desde.z, cos(a) * v, sin(a) * v, math.Rand(20, 330), math.Rand(.5, 1.5), 2, 255, 190, 90, 1.8, 320, .07) end
		for i = 1, 22 do local a = i / 22 * 6.28 C.Humo(s.desde + Vector(cos(a), sin(a), .1) * math.Rand(20, 190), math.Rand(70, 130), math.Rand(4, 7), 255, 200, 140, 58, 14) end
	elseif (s.estilo == 1 or s.estilo == 2) then
		for i = 1, s.estilo == 1 and 4 or 1 do C.Humo(s.desde + VectorRand() * 10, s.estilo == 1 and 62 or 24, math.Rand(2.5, 4), 255, 215, 175, 36, 20) end
	end
end

function C.LugarSube(s, t)
	local u = min(max(t - s.t, 0) / s.dura, 1)
	local k = s.estilo == 4 and u ^ 1.9 * (1.3 - .3 * u) or s.estilo == 1 and u ^ 1.25 * (1.45 - .45 * u) or 1 - (1 - u) ^ 1.9
	local p = s.desde + s.va * k
	if (s.estilo == 2 or s.estilo == 1) then
		local g = (s.estilo == 2 and 13 or 7) * min(u * 4, 1) * (1 - k)
		p = p + s.lado * sin(u * 21 + s.semilla) * g + s.lado:Cross(s.dir) * cos(u * 21 + s.semilla) * g
	end
	return p, u
end

hook.Add("Think", "fireworks_show", function()
	local ahora = CurTime()

	for i = #SUB, 1, -1 do
		local s = SUB[i]
		local e = s.e
		local p, u = C.LugarSube(s, ahora)
		local antes = s.p or p
		s.p = p
		s.debe = s.debe + e.chispa * FrameTime()
		local n = floor(s.debe)
		s.debe = s.debe - n

		local r, g, b = e.r, e.g, e.b
		if (!r) then local c = F.COLORES[s.color][2] r, g, b = c[1], c[2], c[3] end
		for j = 1, min(n, 40) do
			local q = LerpVector(math.random(), antes, p)
			local v = VectorRand() * (s.estilo == 4 and 80 or s.estilo == 1 and 34 or 16) - s.dir * (s.estilo == 4 and 420 or s.estilo == 1 and 160 or 46)
			C.Chispa(q.x, q.y, q.z, v.x, v.y, v.z, math.Rand(.25, s.estilo == 1 and .8 or .7), e.ancho * math.Rand(.7, 1.3), r, g * math.Rand(.8, 1), b, 1.2, 110, e.cola)
		end
		if (s.estilo == 4) then
			s.hilo = (s.hilo or 0) + 260 * FrameTime()
			local total = floor(s.hilo)
			s.hilo = s.hilo - total
			for j = 1, min(total, 24) do
				local h = math.random(3)
				local g = ahora * 9 + h * 2.094 + math.Rand(-.12, .12)
				local d = s.lado * cos(g) + s.lado:Cross(s.dir) * sin(g)
				local o, w, x = LerpVector(math.random(), antes, p) + d * 26, d * math.Rand(60, 120) - s.dir * 40, F.COLORES[({2, 9, 5})[h]][2]
				C.Chispa(o.x, o.y, o.z, w.x, w.y, w.z, math.Rand(.9, 1.8), 3, x[1], x[2], x[3], 1.1, 60, .1)
			end
			if (ahora > (s.humo or 0)) then s.humo = ahora + .06 C.Humo(p, 85, 4, 255, 200, 140, 34, 4) end
		end
		if (s.estilo == 1 and ahora > (s.humo or 0)) then s.humo = ahora + .07 C.Humo(p, 30, 2.4, 230, 200, 170, 20, 4) end

		if (u >= 1) then
			table.remove(SUB, i)
			C.Estalla(s.fx, s.color, s.hasta, s.R, s.semilla)
		end
	end

	for i = #RAC, 1, -1 do if (ahora > RAC[i].t + RAC[i].vida) then table.remove(RAC, i) end end
	for i = #HUM, 1, -1 do if (ahora > HUM[i].t + HUM[i].vida) then table.remove(HUM, i) end end
	for i = #HAL, 1, -1 do if (ahora > HAL[i].t + HAL[i].vida) then table.remove(HAL, i) end end
end)

local TOPE = 4000
local puestos = 0

local function Lugar()
	if (puestos >= TOPE) then
		mesh.End()
		mesh.Begin(MATERIAL_QUADS, TOPE)
		puestos = 0
	end
	puestos = puestos + 1
end

local ex, ey, ez = 0, 0, 0
local dx, dy, dz, ux, uy, uz = 0, 0, 0, 0, 0, 0

local function Punto(x, y, z, t, r, g, b)
	Lugar()
	local ax, ay, az, bx, by, bz = dx * t, dy * t, dz * t, ux * t, uy * t, uz * t
	Position(x - ax + bx, y - ay + by, z - az + bz) TexCoord(0, .52, .02) Color4(r, g, b, 255) Advance()
	Position(x + ax + bx, y + ay + by, z + az + bz) TexCoord(0, .98, .02) Color4(r, g, b, 255) Advance()
	Position(x + ax - bx, y + ay - by, z + az - bz) TexCoord(0, .98, .98) Color4(r, g, b, 255) Advance()
	Position(x - ax - bx, y - ay - by, z - az - bz) TexCoord(0, .52, .98) Color4(r, g, b, 255) Advance()
end

local function Raya(x, y, z, a, qx, qy, qz, c, sx, sy, sz, r, g, b, r2, g2, b2)
	Lugar()
	local ax, ay, az, cx, cy, cz = sx * a, sy * a, sz * a, sx * c, sy * c, sz * c
	Position(x - ax, y - ay, z - az) TexCoord(0, .2, 0) Color4(r, g, b, 255) Advance()
	Position(qx - cx, qy - cy, qz - cz) TexCoord(0, .3, 0) Color4(r2, g2, b2, 255) Advance()
	Position(qx + cx, qy + cy, qz + cz) TexCoord(0, .3, 1) Color4(r2, g2, b2, 255) Advance()
	Position(x + ax, y + ay, z + az) TexCoord(0, .2, 1) Color4(r, g, b, 255) Advance()
end

local function DibujaRacimo(c, ahora)
	local a = ahora - c.t
	if (a < 0) then return end

	local u, k = a / c.vida, c.k
	local n, seg, nace, onda, ox = c.n, c.seg, c.nace, c.onda, c.ox
	local lejos = sqrt((c.x - ex) ^ 2 + (c.y - ey) ^ 2 + (c.z - ez) ^ 2)
	if (lejos > 5200) then seg = min(seg, 4) end
	local fino = lejos * .0018

	local brillo = u > c.apaga and 1 - ((u - c.apaga) / (1 - c.apaga)) ^ 1.4 or 1
	local blanco = max(1 - a / .38, 0)
	local F_, G_ = {}, {}
	for j = 0, seg do
		local t = max(a - c.cola * j / max(seg, 1), 0)
		local f = (1 - exp(-k * t)) / k
		F_[j], G_[j] = f, c.g / k * (t - f)
	end

	local vx, vy, vz, cr, cg, cb, cs = c.vx, c.vy, c.vz, c.r, c.gg, c.b, c.s
	local cx, cy, cz = c.x, c.y, c.z
	local cab, ancho = max(c.cab, fino * 5), max(c.ancho, fino)
	local titila, punta = c.titila, c.punta

	for i = 1, n do
		local e, s = brillo, cs[i]
		if (nace) then
			local q = a - nace[i]
			e = q > 0 and q < .085 and 1 or 0
		elseif (c.estrobo) then
			e = (sin(a * (17 + s % 5) + s) > .55 and 1 or .05) * brillo
		elseif (u > .4) then
			e = brillo * (.78 + .22 * sin(a * 31 + s))
		end

		if (e > .02) then
			local x0, y0, z0 = cx, cy, cz
			if (ox) then x0, y0, z0 = cx + ox[i], cy + c.oy[i], cz + c.oz[i] end
			local vX, vY, vZ = vx[i], vy[i], vz[i]
			local x, y, z = x0 + vX * F_[0], y0 + vY * F_[0], z0 + vZ * F_[0] - G_[0]
			local r, g, b = cr[i], cg[i], cb[i]
			local w1, w2, w3, wf = 0, 0, 0, 0

			if (onda) then
				wf = 5.5 + s % 3
				w1, w2, w3 = sin(s * 3.1) * onda, cos(s * 1.7) * onda, sin(s * 5.3) * onda
				local o, p = sin(a * wf + s) * min(a * 3, 1), cos(a * wf * 1.3 + s) * min(a * 3, 1)
				x, y, z = x + w1 * o + w2 * p, y + w2 * o - w1 * p, z + w3 * o
			end

			if (seg > 0) then
				local px, py, pz, pe = x, y, z, e
				for j = 1, seg do
					local qx, qy, qz = x0 + vX * F_[j], y0 + vY * F_[j], z0 + vZ * F_[j] - G_[j]
					if (onda) then
						local t = max(a - c.cola * j / seg, 0)
						local o, p = sin(t * wf + s) * min(t * 3, 1), cos(t * wf * 1.3 + s) * min(t * 3, 1)
						qx, qy, qz = qx + w1 * o + w2 * p, qy + w2 * o - w1 * p, qz + w3 * o
					end

					local hx, hy, hz = px - qx, py - qy, pz - qz
					local mx, my, mz = px - ex, py - ey, pz - ez
					local sx, sy, sz = hy * mz - hz * my, hz * mx - hx * mz, hx * my - hy * mx
					local l = sx * sx + sy * sy + sz * sz
					if (l < .001) then break end
					l = 1 / sqrt(l)

					local fa, fb = 1 - (j - 1) / seg, 1 - j / seg
					local qe = e * fb * fb
					if (titila) then qe = qe * (1 - titila + titila * abs(sin(s * 7 + (a - c.cola * j / seg) * 23))) * 1.35 end
					Raya(px, py, pz, ancho * (.45 + .55 * fa), qx, qy, qz, ancho * (.45 + .55 * fb), sx * l, sy * l, sz * l, min(r * pe, 255), min(g * pe, 255), min(b * pe, 255), min(r * qe, 255), min(g * qe, 255), min(b * qe, 255))
					px, py, pz, pe = qx, qy, qz, qe
				end
			end

			if (punta) then r, g, b = punta[1], punta[2], punta[3] end
			Punto(x, y, z, cab * (.75 + .5 * blanco), (r + (255 - r) * blanco) * e, (g + (255 - g) * blanco) * e, (b + (255 - b) * blanco) * e)
			if (lejos < 7000) then Punto(x, y, z, cab * 2.7, r * e * .24, g * e * .24, b * e * .24) end
			local w = e * (.55 + .45 * blanco)
			Punto(x, y, z, cab * .36, (r * .35 + 166) * w, (g * .35 + 166) * w, (b * .35 + 166) * w)
		end
	end
end

local function DibujaChispas(ahora)
	if (ahora > c_hasta) then return end

	for i = 1, CH do
		local a, v = ahora - c_t[i], c_v[i]
		if (a >= 0 and a < v) then
			local k, gr = c_k[i], c_gr[i]
			local f = (1 - exp(-k * a)) / k
			local x, y, z = c_x[i] + c_vx[i] * f, c_y[i] + c_vy[i] * f, c_z[i] + c_vz[i] * f - gr / k * (a - f)
			local t = max(a - c_co[i], 0)
			f = (1 - exp(-k * t)) / k
			local qx, qy, qz = c_x[i] + c_vx[i] * f, c_y[i] + c_vy[i] * f, c_z[i] + c_vz[i] * f - gr / k * (t - f)
			local e = 1 - (a / v) ^ 1.6
			local hx, hy, hz, mx, my, mz = x - qx, y - qy, z - qz, x - ex, y - ey, z - ez
			local sx, sy, sz = hy * mz - hz * my, hz * mx - hx * mz, hx * my - hy * mx
			local l = sx * sx + sy * sy + sz * sz
			local r, g, b = c_r[i] * e, c_g[i] * e, c_b[i] * e
			local d = sqrt(mx * mx + my * my + mz * mz)
			local w = max(c_a[i], d * .0007)
			if (l > .0001) then
				l = 1 / sqrt(l)
				Raya(x, y, z, w, qx, qy, qz, w * .3, sx * l, sy * l, sz * l, r, g, b, r * .1, g * .1, b * .1)
			end
			Punto(x, y, z, w * 2.1, r, g, b)
		end
	end
end

local color = Color(255, 255, 255)

function C.Dibuja()
	local ahora = CurTime()
	local ojo, ang = EyePos(), EyeAngles()
	local der, arr = ang:Right(), ang:Up()
	ex, ey, ez, dx, dy, dz, ux, uy, uz = ojo.x, ojo.y, ojo.z, der.x, der.y, der.z, arr.x, arr.y, arr.z

	for i = 1, #HUM do
		local h = HUM[i]
		local a = ahora - h.t
		local u = a / h.vida
		local luce = max(1 - a / 1.1, 0)
		local t = h.tam * (.55 + .75 * u ^ .5)
		color.r, color.g, color.b = 42 + h.r * .62 * luce, 43 + h.g * .62 * luce, 48 + h.b * .62 * luce
		color.a = h.a * min(a * 5, 1) * (1 - u) ^ 1.3
		render.SetMaterial(HUMO[h.m])
		local p = Vector(h.x + a * 14, h.y + a * 6, h.z + a * h.sube)
		render.DrawQuadEasy(p, ojo - p, t * 2, t * 2, color, math.deg(h.giro) + a * 3)
	end

	render.SetMaterial(HALO)
	for i = 1, #HAL do
		local h = HAL[i]
		local e = (1 - (ahora - h.t) / h.vida) ^ 1.6
		color.r, color.g, color.b, color.a = h.r * e, h.g * e, h.b * e, 255
		render.DrawSprite(h.p, h.tam, h.tam, color)
	end

	if (!RAC[1] and !SUB[1] and ahora > c_hasta and !ents.FindByClass("fireworks_sparkler")[1]) then return end

	render.SetMaterial(MAT)
	mesh.Begin(MATERIAL_QUADS, TOPE)
	puestos = 0

	local bien, falla = pcall(function()
		for i = 1, #RAC do DibujaRacimo(RAC[i], ahora) end
		DibujaChispas(ahora)
		C.Trazos(Raya, Punto, ex, ey, ez)
		for i = 1, #SUB do
			local s = SUB[i]
			local p, e = s.p, s.e
			if (p) then
				local r, g, b = e.r, e.g, e.b
				if (!r) then local c = F.COLORES[s.color][2] r, g, b = c[1], c[2], c[3] end
				local t = e.cab * math.Rand(.8, 1.15)
				local m = (p - ojo):Length() * .0016
				Punto(p.x, p.y, p.z, max(t, m * 2), r, g, b)
				Punto(p.x, p.y, p.z, max(t * .38, m), 255, 246, 226)
			end
		end
	end)

	mesh.End()
	if (!bien) then ErrorNoHaltWithStack(falla) end
end

hook.Add("PostDrawTranslucentRenderables", "fireworks_show", function(profundo, cielo, lejano)
	if (profundo or cielo or lejano) then return end
	C.Dibuja()
end)

function C.Muestra(L, x, y, esc, t, w, h)
	for _, c in ipairs(L) do
		local a = t - c.t
		if (a > 0 and a < c.vida) then
			local u, k = a / c.vida, c.k
			local e = u > c.apaga and 1 - ((u - c.apaga) / (1 - c.apaga)) ^ 1.4 or 1
			local at = max(a - max(c.cola, .06), 0)
			local f0, f1 = (1 - exp(-k * a)) / k, (1 - exp(-k * at)) / k
			local g0, g1 = c.g / k * (a - f0), c.g / k * (at - f1)

			for i = 1, c.n do
				local q = e
				if (c.nace) then local z = a - c.nace[i] q = z > 0 and z < .09 and 1 or 0 end
				if (c.estrobo) then q = sin(a * (17 + c.s[i] % 5) + c.s[i]) > .4 and e or 0 end
				if (q > .02) then
					local oy, oz = c.oy and c.oy[i] or 0, c.oz and c.oz[i] or 0
					local x0, y0 = x + (oy + c.vy[i] * f0) * esc, y - (oz + c.vz[i] * f0 - g0) * esc
					local x1, y1 = x + (oy + c.vy[i] * f1) * esc, y - (oz + c.vz[i] * f1 - g1) * esc
					surface.SetDrawColor(c.r[i], c.gg[i], c.b[i], 150 * q)
					if (c.seg > 0) then surface.DrawLine(x0, y0, x1, y1) end
					surface.SetDrawColor(c.r[i] * .6 + 100, c.gg[i] * .6 + 100, c.b[i] * .6 + 100, 255 * q)
					surface.DrawRect(x0 - 1, y0 - 1, 2, 2)
				end
			end
		end
	end
end

net.Receive("fireworks_sube", function()
	local s = {estilo = net.ReadUInt(3), desde = net.ReadVector(), hasta = net.ReadVector(), dura = net.ReadFloat(), fx = net.ReadUInt(7), color = net.ReadUInt(4), R = net.ReadUInt(12), semilla = net.ReadUInt(12)}
	if (EyePos():DistToSqr(s.desde) > 20000 * 20000) then return end
	C.Sube(s)
end)

