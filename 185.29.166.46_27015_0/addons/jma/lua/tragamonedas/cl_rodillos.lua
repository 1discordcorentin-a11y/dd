-- oink.industries
-- lua source: addons/jma/lua/tragamonedas/cl_rodillos.lua
local C = TRAGA.C
local R = TRAGA.R

local CY, CZ, RR = 3.2, 44.1, 12
local SALTO = math.rad(28)
local VEL, OCHO = 17, 2.6

local FONDO = CreateMaterial("traga_fondo", "UnlitGeneric", {["$basetexture"] = "vgui/white", ["$vertexcolor"] = 1, ["$vertexalpha"] = 1, ["$nocull"] = 1})
local BRILLO = Material("sprites/light_glow02_add")
local PAPEL = {navidad = {250, 247, 240}, clasica = {252, 246, 228}, egipto = {244, 226, 182}, piratas = {238, 220, 178}, zombies = {206, 214, 196}}
local LINEA = {}
for i = 1, #R.LINEAS do LINEA[i] = HSVToColor((i * 67) % 360, .8, 1) end

local function Sombra(a) return .26 + .74 * math.cos(a) ^ 2.6 end

local function Punto(x, a, r, u, v, cr, cg, cb)
	local s = Sombra(a)
	mesh.Position(Vector(x, CY - r * math.cos(a), CZ + r * math.sin(a)))
	mesh.TexCoord(0, u, v)
	mesh.Color(cr * s, cg * s, cb * s, 255)
	mesh.AdvanceVertex()
end

local function Tramo(x0, x1, a0, a1, r, u0, u1, v0, v1, cr, cg, cb)
	Punto(x0, a1, r, u0, v0, cr, cg, cb)
	Punto(x1, a1, r, u1, v0, cr, cg, cb)
	Punto(x1, a0, r, u1, v1, cr, cg, cb)
	Punto(x0, a0, r, u0, v1, cr, cg, cb)
end

local TOPE = math.rad(51)

local function Simbolos(lista, material, medio, alto, mu, mv)
	if (!lista[1]) then return end

	render.SetMaterial(material)
	mesh.Begin(MATERIAL_QUADS, #lista * 4)
	for _, c in ipairs(lista) do
		local s, l = c.s - 1, c.luz
		local u, v = (s % 5 + .5) / 5, (math.floor(s / 5) + .5) / 2
		local h, m = alto * c.esc, medio * c.esc

		for q = 0, 3 do
			local a0, a1 = c.a - h + h * q / 2, c.a - h + h * (q + 1) / 2
			local b0, b1 = math.Clamp(a0, -TOPE, TOPE), math.Clamp(a1, -TOPE, TOPE)
			local function V(a) return v + mv * (c.a - a) / h end
			Tramo(c.x - m, c.x + m, b0, b1, c.r, u - mu, u + mu, V(b1), V(b0), l, l, l)
		end
	end
	mesh.End()
end

local function Corre(paso, k, w)
	local frena, ini, ta = paso.para[k], .24 + .03 * k, .22
	local largo = math.max(math.floor(VEL * (frena - ini - ta / 2) + .5), 4)
	local vel = largo / (frena - ini - ta / 2)

	w = w - ini
	frena = frena - ini
	if (w <= 0) then return 0, 0, largo end
	if (w < ta) then return vel * w * w / (2 * ta), vel * w / ta, largo end
	if (w < frena) then return vel * (w - ta / 2), vel, largo end

	local q = (w - frena) / .3
	return q < 1 and largo + .3 * math.sin(q * math.pi) * (1 - q) or largo, 0, largo
end

function C.LineaActual(paso, w)
	local n = #paso.lineas
	return paso.lineas[math.floor(math.max(w - paso.paro - 1.3, 0) / 1.1) % n + 1]
end

local function Ganadores(v, paso, w)
	local marca = {}
	if (w < paso.paro + .15) then return marca, false end

	local function Pinta(l) for k = 1, l.n do marca[k * 10 + R.LINEAS[l.l][k]] = true end end

	if (paso.bonus and C.Reloj(v) >= paso.bonus - .1) then
		for k = 1, 5 do for j = 1, 3 do if (paso.g[k][j] == R.BONUS) then marca[k * 10 + j] = true end end end
	elseif (paso.lineas[1]) then
		if (w < paso.paro + 1.3) then
			for _, l in ipairs(paso.lineas) do Pinta(l) end
		else
			Pinta(C.LineaActual(paso, w))
		end
	end

	return marca, next(marca) != nil
end

function C.DibujarRodillos(mesa, v)
	local paso, w, i = C.Paso(v)
	local papel = PAPEL[mesa.Tema]
	local marca, hay = {}, false
	if (paso) then marca, hay = Ganadores(v, paso, w) end

	local nitidos, movidos, cartas, sobre = {}, {}, {}, {}
	local late = 1.04 + .09 * math.sin(CurTime() * 9)

	for k = 1, 5 do
		local x = (k - 3) * 5.3

		if (!paso) then
			for j = 1, 3 do nitidos[#nitidos + 1] = {x = x, a = (2 - j) * SALTO, s = v.e.g[k][j], esc = 1, luz = 255, r = RR + .05} end
		else
			local tira = (paso.gratis and R.GRATIS or R.TIRA)[k]
			local previa = i > 1 and v.pasos[i - 1].g or v.r.a
			local va, vel, largo = Corre(paso, k, w)
			local p = paso.s[k] + largo - va
			local rapido = vel > 6

			for q = math.floor(p) - 1, math.floor(p) + 3 do
				local a = (1 - (q - p)) * SALTO

				if (math.abs(a) < TOPE + SALTO * .5) then
					local d = q - paso.s[k] - largo
					local s = d >= 0 and d <= 2 and largo > 0 and previa[k][d + 1] or tira[(q - 1) % #tira + 1]
					local j = q - paso.s[k] + 1
					local gana = w >= paso.para[k] + .3 and marca[k * 10 + j]
					local fijo = paso.fijos[k] and w >= paso.para[k] and j >= 1 and j <= 3 and (paso.fijos[k][j] or paso.nuevos[k][j])

					if (!fijo) then
						local lista = rapido and movidos or gana and sobre or nitidos
						lista[#lista + 1] = {x = x, a = a, s = s, esc = gana and late or 1, luz = hay and !gana and 92 or 255, r = gana and RR + .2 or RR + .05}
					end
				end
			end

			for j = 1, 3 do
				local viejo = paso.fijos[k] and paso.fijos[k][j]
				if (viejo or paso.nuevos[k] and paso.nuevos[k][j] and w >= paso.para[k]) then
					local gana = marca[k * 10 + j]
					local salta = viejo and 1 or 1 + .35 * math.max(1 - (w - paso.para[k]) / .35, 0)
					local luz = hay and !gana and 120 or 255
					cartas[#cartas + 1] = {x = x, a = (2 - j) * SALTO, luz = luz}
					sobre[#sobre + 1] = {x = x, a = (2 - j) * SALTO, s = R.COMODIN, esc = (gana and late or 1) * salta, luz = luz, r = RR + .25}
				end
			end
		end
	end

	cam.PushModelMatrix(mesa:GetWorldTransformMatrix())
		render.SetMaterial(FONDO)
		mesh.Begin(MATERIAL_QUADS, 60 + #cartas * 12)
		for k = 1, 5 do
			local x = (k - 3) * 5.3
			for q = 0, 11 do Tramo(x - OCHO, x + OCHO, -TOPE + TOPE * q / 6, -TOPE + TOPE * (q + 1) / 6, RR, 0, 1, 0, 1, papel[1], papel[2], papel[3]) end
		end
		for _, c in ipairs(cartas) do
			local h, l = SALTO * .47, c.luz / 255
			for q = 0, 5 do
				Tramo(c.x - 2.5, c.x + 2.5, c.a - h + h * q / 3, c.a - h + h * (q + 1) / 3, RR + .1, 0, 1, 0, 1, 236 * l, 170 * l, 54 * l)
				Tramo(c.x - 2.32, c.x + 2.32, c.a - h * .93 + h * .93 * q / 3, c.a - h * .93 + h * .93 * (q + 1) / 3, RR + .16, 0, 1, 0, 1, 255 * l, 240 * l, 178 * l)
			end
		end
		mesh.End()

		Simbolos(nitidos, C.Cartel("simb_" .. mesa.Tema), 2.68, 2.68 / RR, .0972, .1943)
		Simbolos(movidos, C.Cartel("borro_" .. mesa.Tema), 2.68, SALTO / 2, .0972, .25)
		Simbolos(sobre, C.Cartel("simb_" .. mesa.Tema), 2.68, 2.68 / RR, .0972, .1943)
	cam.PopModelMatrix()
end

local U = 50

local function Lugar(k, j) return (k - 3) * 5.3 * U, -math.sin((2 - j) * SALTO) * RR * U end

local function Trazo(x0, y0, x1, y1, ancho, color)
	local dx, dy = x1 - x0, y1 - y0
	surface.SetDrawColor(color)
	surface.DrawTexturedRectRotated((x0 + x1) / 2, (y0 + y1) / 2, math.sqrt(dx * dx + dy * dy) + ancho * .6, ancho, -math.deg(math.atan2(dy, dx)))
end

local function Camino(linea, color, hasta, ancho)
	local x0, y0 = Lugar(1, linea[1])
	x0 = x0 - 125
	hasta = hasta * 6

	for k = 1, 6 do
		local x1, y1
		if (k == 1) then x1, y1 = Lugar(1, linea[1]) elseif (k == 6) then x1, y1 = Lugar(5, linea[5]) x1 = x1 + 125 else x1, y1 = Lugar(k, linea[k]) end

		local f = math.Clamp(hasta - k + 1, 0, 1)
		if (f > 0) then Trazo(x0, y0, Lerp(f, x0, x1), Lerp(f, y0, y1), ancho, color) end
		x0, y0 = x1, y1
	end
end

function C.DibujarConexiones(mesa, v)
	local paso, w = C.Paso(v)
	if (!paso) then return end

	cam.Start3D2D(mesa:LocalToWorld(Vector(0, -9.85, CZ)), mesa:LocalToWorldAngles(Angle(0, 0, 90)), 1 / U)
		draw.NoTexture()

		for k = 1, 5 do
			if (paso.espera[k] and w > paso.para[k - 1] and w < paso.para[k]) then
				local x = Lugar(k, 2)
				for q = 0, 5 do
					surface.SetDrawColor(255, 200, 80, (150 + 100 * math.sin(CurTime() * 18)) * (1 - q / 6))
					surface.DrawOutlinedRect(x - 130 + q * 4, -395 + q * 4, 260 - q * 8, 790 - q * 8, 4)
				end
			end
		end

		local marca, hay = Ganadores(v, paso, w)
		local espera = paso.bonus and C.Reloj(v) >= paso.bonus - .1

		if (hay and !espera) then
			local va = w - paso.paro - .15
			local todas = w < paso.paro + 1.3
			local lista = todas and paso.lineas or {C.LineaActual(paso, w)}
			local crece = todas and math.min(va / .4, 1) or 1

			for _, l in ipairs(lista) do Camino(R.LINEAS[l.l], ColorAlpha(color_black, 160), crece, 25) end
			for _, l in ipairs(lista) do Camino(R.LINEAS[l.l], LINEA[l.l], crece, 16) end
			for _, l in ipairs(lista) do Camino(R.LINEAS[l.l], Color(255, 255, 255, 170), crece, 5) end
		end

		if (hay) then
			local color = espera and Color(255, 214, 90) or w < paso.paro + 1.3 and Color(255, 224, 120) or LINEA[C.LineaActual(paso, w).l]
			for k = 1, 5 do
				for j = 1, 3 do
					if (marca[k * 10 + j]) then
						local x, y = Lugar(k, j)
						local m = 122 + 5 * math.sin(CurTime() * 9)
						surface.SetDrawColor(0, 0, 0, 150)
						surface.DrawOutlinedRect(x - m - 3, y - m - 3, m * 2 + 6, m * 2 + 6, 13)
						surface.SetDrawColor(color)
						surface.DrawOutlinedRect(x - m, y - m, m * 2, m * 2, 7)
					end
				end
			end
		end
	cam.End3D2D()

	if (hay) then
		render.SetMaterial(BRILLO)
		for k = 1, 5 do
			for j = 1, 3 do
				if (marca[k * 10 + j]) then
					local x, y = Lugar(k, j)
					local g = CurTime() * 3 + k * 1.7 + j
					render.DrawSprite(mesa:LocalToWorld(Vector(x / U + math.cos(g) * 2, -10.2, CZ - y / U + math.sin(g) * 2)), 2.6, 2.6, Color(255, 236, 170, 200))
				end
			end
		end
	end
end

