-- oink.industries
-- lua source: addons/jma/lua/pool/sh_reglas.lua
local M = POOLBAR
local F = M.F
local R = {}
M.R = R

R.PIE = 19.5

function R.Grupo(i) return i > 0 and i < 8 and 1 or i > 8 and 2 or nil end

function R.Arma(juego)
	local bolas = {[0] = {-R.PIE, 0}}
	local sep, ruido = 2.29, .03
	local filas = juego == "9" and {1, 2, 3, 2, 1} or {1, 2, 3, 4, 5}
	local puestos, orden = {}, {}

	for f, cuantas in ipairs(filas) do
		for k = 1, cuantas do
			puestos[#puestos + 1] = {
				F.Redondo(R.PIE + (f - 1) * sep * .86605 + math.Rand(-ruido, ruido) / 2),
				F.Redondo((k - (cuantas + 1) / 2) * sep + math.Rand(-ruido, ruido) / 2)
			}
		end
	end

	local function Mezcla(t)
		for i = #t, 2, -1 do
			local j = math.random(i)
			t[i], t[j] = t[j], t[i]
		end
		return t
	end

	if (juego == "9") then
		local resto = Mezcla({2, 3, 4, 5, 6, 7, 8})
		orden = {1, resto[1], resto[2], resto[3], 9, resto[4], resto[5], resto[6], resto[7]}
	else
		local lisas, rayadas = Mezcla({1, 2, 3, 4, 5, 6, 7}), Mezcla({9, 10, 11, 12, 13, 14, 15})
		local uno, otro = table.remove(lisas), table.remove(rayadas)
		if (math.random(2) == 1) then uno, otro = otro, uno end
		local resto = {}
		for _, i in ipairs(lisas) do resto[#resto + 1] = i end
		for _, i in ipairs(rayadas) do resto[#resto + 1] = i end
		Mezcla(resto)

		for k = 1, 15 do orden[k] = k == 5 and 8 or k == 11 and uno or k == 15 and otro or table.remove(resto) end
	end

	for k, i in ipairs(orden) do bolas[i] = puestos[k] end
	return bolas
end

function R.Quedan(bolas, grupo)
	local n = 0
	for i in pairs(bolas) do if (R.Grupo(i) == grupo) then n = n + 1 end end
	return n
end

function R.Baja(bolas)
	for i = 1, 9 do if (bolas[i]) then return i end end
end

function R.EnOcho(g, a) return g.juego == "8" and g.grupo[a] != nil and R.Quedan(g.bolas, g.grupo[a]) == 0 end

function R.Vale(g, a, i)
	if (!i or i == 0) then return false end
	if (g.juego == "9") then return i == R.Baja(g.bolas) end
	if (g.saque) then return true end
	if (!g.grupo[a]) then return i != 8 end
	if (R.EnOcho(g, a)) then return i == 8 end
	return R.Grupo(i) == g.grupo[a]
end

function R.Zona(mano, x) return mano != "cabecera" or x <= -R.PIE end

function R.Repone(bolas, i)
	for k = 0, 160 do
		for _, lado in ipairs({1, -1}) do
			local x = R.PIE + k * .25 * lado
			if (F.Libre(bolas, x, 0, i)) then bolas[i] = {F.Redondo(x), 0} return end
		end
	end
end

function R.PoneBlanca(bolas)
	for k = 0, 60 do
		for _, lado in ipairs({1, -1}) do
			local y = k * .25 * lado
			if (F.Libre(bolas, -R.PIE, y, 0)) then bolas[0] = {-R.PIE, F.Redondo(y)} return end
		end
	end
	bolas[0] = {-30, 0}
end

function R.Juzga(g, a, s, tronera)
	local r = {cae = {}, bolas = F.Bolas(s)}
	local primera, banda, blanca, ocho

	for _, e in ipairs(s.ev) do
		if (e.que == "bola") then
			if (!primera and (e.i == 0 or e.j == 0)) then primera = e.i == 0 and e.j or e.i end
		elseif (e.que == "banda") then
			if (primera) then banda = true end
		elseif (e.i == 0) then
			blanca = true
		else
			if (primera) then banda = true end
			r.cae[#r.cae + 1] = e.i
			if (e.i == 8) then ocho = e.j end
		end
	end

	if (blanca) then r.falta = "blanca"
	elseif (!primera) then r.falta = "nada"
	elseif (!R.Vale(g, a, primera)) then r.falta = "otra"
	elseif (!banda) then r.falta = "banda" end

	local cayo = {}
	for _, i in ipairs(r.cae) do cayo[i] = true end

	if (g.juego == "8") then
		if (cayo[8]) then
			if (g.saque) then
				R.Repone(r.bolas, 8)
			elseif (R.EnOcho(g, a) and !r.falta and ocho == tronera) then
				r.gana, r.por = a, "ocho"
			else
				r.gana, r.por = 3 - a, !R.EnOcho(g, a) and "ocho_antes" or r.falta and "ocho_falta" or "ocho_tronera"
			end
		end

		if (!r.falta and !r.gana) then
			for _, i in ipairs(r.cae) do
				local grupo = R.Grupo(i)
				if (grupo) then
					if (g.saque) then
						r.sigue = true
					elseif (!g.grupo[a]) then
						r.grupo, r.sigue = r.grupo or grupo, true
					elseif (grupo == g.grupo[a]) then
						r.sigue = true
					end
				end
			end
			if (g.saque and cayo[8]) then r.sigue = true end
		end
	else
		if (cayo[9]) then
			if (r.falta) then R.Repone(r.bolas, 9) else r.gana, r.por = a, "nueve" end
		end
		r.sigue = !r.falta and !r.gana and #r.cae > 0
	end

	if (!r.bolas[0]) then R.PoneBlanca(r.bolas) end
	if (r.falta and !r.gana) then r.mano = g.saque and g.juego == "8" and "cabecera" or "libre" end
	return r
end

function R.Tronera(x, y, dx, dy)
	local mejor, cual = -2, 1
	for k, h in ipairs(F.HOYOS) do
		local hx, hy = h[1] - x, h[2] - y
		local d = math.sqrt(hx * hx + hy * hy)
		local c = (hx * dx + hy * dy) / d
		if (c > mejor) then mejor, cual = c, k end
	end
	return cual, mejor
end

