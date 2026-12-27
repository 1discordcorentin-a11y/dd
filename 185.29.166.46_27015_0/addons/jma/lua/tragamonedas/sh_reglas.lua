-- oink.industries
-- lua source: addons/jma/lua/tragamonedas/sh_reglas.lua
TRAGA.R = TRAGA.R or {}
local R = TRAGA.R

R.COMODIN, R.BONUS, R.TIROS = 9, 10, 10

R.LINEAS = {
	{2, 2, 2, 2, 2},
	{1, 1, 1, 1, 1},
	{3, 3, 3, 3, 3},
	{1, 2, 3, 2, 1},
	{3, 2, 1, 2, 3},
	{1, 1, 2, 3, 3},
	{3, 3, 2, 1, 1},
	{2, 1, 1, 1, 2},
	{2, 3, 3, 3, 2},
	{2, 1, 2, 3, 2},
	{2, 3, 2, 1, 2},
	{1, 2, 2, 2, 1},
	{3, 2, 2, 2, 3},
	{1, 2, 1, 2, 1},
	{3, 2, 3, 2, 3},
	{2, 2, 1, 2, 2},
	{2, 2, 3, 2, 2},
	{1, 1, 3, 1, 1},
	{3, 3, 1, 3, 3},
	{1, 3, 3, 3, 1}
}

R.PAGA = {{5, 20, 100}, {5, 20, 100}, {5, 25, 125}, {5, 25, 125}, {15, 60, 250}, {20, 100, 400}, {50, 200, 1000}, {100, 500, 5000}}

R.TIRA = {
	{8, 2, 6, 1, 3, 1, 5, 6, 3, 10, 5, 2, 4, 5, 6, 7, 1, 4, 1, 5, 2, 4, 2, 7, 3, 1, 2, 3, 3, 4, 1},
	{1, 4, 5, 1, 2, 9, 1, 2, 8, 5, 3, 4, 6, 2, 2, 7, 5, 4, 7, 4, 10, 2, 3, 3, 4, 6, 1, 8, 6, 1, 3},
	{2, 9, 2, 1, 3, 2, 5, 1, 8, 7, 1, 4, 2, 3, 4, 5, 4, 9, 3, 3, 6, 10, 7, 6, 1, 6, 5, 4, 3, 1, 5},
	{7, 6, 5, 2, 1, 9, 4, 1, 7, 10, 3, 6, 1, 3, 5, 3, 4, 2, 6, 4, 2, 5, 8, 4, 5, 7, 1, 3, 4, 2, 2},
	{6, 2, 5, 7, 4, 3, 6, 4, 3, 4, 5, 1, 4, 6, 2, 3, 1, 5, 10, 1, 2, 8, 3, 2, 7, 1, 1, 9, 2, 3}
}

R.GRATIS = {
	{5, 4, 7, 1, 4, 6, 3, 2, 4, 5, 1, 1, 4, 1, 1, 3, 2, 6, 5, 2, 2, 3, 4, 3, 3, 5, 2, 2, 7, 1, 6, 8},
	{8, 5, 1, 6, 5, 2, 3, 4, 2, 4, 5, 7, 2, 3, 4, 9, 6, 1, 4, 1, 2, 3, 6, 1, 7, 3, 5, 4, 1, 2, 3},
	{5, 3, 6, 4, 1, 9, 5, 6, 1, 3, 2, 7, 4, 5, 3, 2, 4, 1, 6, 4, 5, 2, 8, 7, 3, 1, 2, 1, 2, 4, 3},
	{5, 1, 1, 6, 4, 2, 5, 2, 3, 3, 9, 7, 2, 3, 4, 1, 3, 8, 6, 4, 4, 7, 4, 6, 5, 1, 1, 5, 2, 2, 3},
	{1, 2, 3, 8, 1, 6, 1, 3, 5, 4, 7, 3, 6, 5, 4, 1, 5, 6, 3, 2, 1, 5, 1, 4, 2, 2, 7, 3, 4, 4, 2}
}

function R.Ventana(tiras, paradas)
	local g = {}

	for k = 1, 5 do
		local tira = tiras[k]
		g[k] = {}
		for j = 1, 3 do g[k][j] = tira[(paradas[k] + j - 2) % #tira + 1] end
	end

	return g
end

function R.Linea(g, linea)
	local solos, n = 0, 0
	while (solos < 5 and g[solos + 1][linea[solos + 1]] == R.COMODIN) do solos = solos + 1 end

	local paga, simbolo, cuantos = 0, 8, solos
	if (solos >= 3) then paga = R.PAGA[8][solos - 2] end

	local s = solos < 5 and g[solos + 1][linea[solos + 1]]
	if (s and s != R.BONUS) then
		n = solos + 1
		while (n < 5 and (g[n + 1][linea[n + 1]] == s or g[n + 1][linea[n + 1]] == R.COMODIN)) do n = n + 1 end
		if (n >= 3 and R.PAGA[s][n - 2] > paga) then paga, simbolo, cuantos = R.PAGA[s][n - 2], s, n end
	end

	return paga, simbolo, cuantos
end

function R.Evalua(g)
	local suma, lista = 0, {}

	for i, linea in ipairs(R.LINEAS) do
		local paga, s, n = R.Linea(g, linea)
		if (paga > 0) then
			suma = suma + paga
			lista[#lista + 1] = {l = i, s = s, n = n, x = paga}
		end
	end

	return suma, lista
end

function R.Cuenta(g, s, k)
	local n = 0
	for i = k or 1, k or 5 do for j = 1, 3 do if (g[i][j] == s) then n = n + 1 end end end
	return n
end

local function Paradas(tiras)
	local p = {}
	for k = 1, 5 do p[k] = math.random(#tiras[k]) end
	return p
end

local function ConBonus()
	local p, va = Paradas(R.TIRA), {}

	for k = 1, 5 do va[k] = k end
	for k = 5, 2, -1 do
		local q = math.random(k)
		va[k], va[q] = va[q], va[k]
	end

	for n, k in ipairs(va) do
		local quiere = n <= 3
		while ((R.Cuenta(R.Ventana(R.TIRA, p), R.BONUS, k) > 0) != quiere) do p[k] = math.random(#R.TIRA[k]) end
	end

	return p
end

local function SinBonus(quiere)
	while (true) do
		local p = Paradas(R.TIRA)
		local g = R.Ventana(R.TIRA, p)

		if (R.Cuenta(g, R.BONUS) < 3) then
			local paga = R.Evalua(g)
			if ((paga >= 20 and "premio" or paga > 0 and "chico" or "nada") == quiere) then return p end
		end
	end
end

function R.Sortea(compra)
	local c, u = TRAGA.Config, math.random()

	if (compra or u < c.BonusChance) then
		local m = {ConBonus()}
		for i = 1, R.TIROS do m[i + 1] = Paradas(R.GRATIS) end
		return m
	end

	u = u - c.BonusChance
	return {SinBonus(u < c.WinChance and "premio" or u < c.WinChance + c.SmallWinChance and "chico" or "nada")}
end

R.NIVELES = {{100, "epico", 6.2}, {40, "mega", 5}, {15, "grande", 3.8}}

function R.Nivel(x, apuesta)
	for _, n in ipairs(R.NIVELES) do if (x >= n[1] * apuesta) then return n[2], n[3] end end
end

local function Muestra(x, apuesta, gratis)
	if (x <= 0) then return gratis and .2 or .15 end

	local _, dura = R.Nivel(x, apuesta)
	if (dura) then return gratis and 2.8 or dura end
	return x >= apuesta * 5 and (gratis and 1.4 or 2) or x >= apuesta and (gratis and 1.1 or 1.5) or .9
end

function R.Arma(r)
	local c, pasos, t, suma = TRAGA.Config, {}, 0, 0
	local tope, fijos = c.MaxWin * r.ap, {}

	for k = 1, 5 do fijos[k] = {} end

	for i, paradas in ipairs(r.m) do
		local gratis = i > 1
		local g = R.Ventana(gratis and R.GRATIS or R.TIRA, paradas)
		local paso = {g = g, s = paradas, t = t, gratis = gratis, fijos = {}, nuevos = {}, para = {}, espera = {}}

		if (gratis) then
			for k = 1, 5 do
				paso.fijos[k], paso.nuevos[k] = table.Copy(fijos[k]), {}
				for j = 1, 3 do
					if (g[k][j] == R.COMODIN and !fijos[k][j]) then paso.nuevos[k][j], fijos[k][j] = true, true end
					if (fijos[k][j]) then g[k][j] = R.COMODIN end
				end
			end
		end

		local x, lineas = R.Evalua(g)
		x = math.floor(x * (gratis and 2 or 1) * r.ap / 20 * c.PayoutScale)
		paso.lineas, paso.x = lineas, math.min(x, tope - suma)
		suma = suma + paso.x

		local va, cada, hay = gratis and .95 or r.rapido and .6 or 1.35, gratis and .2 or r.rapido and .1 or .3, 0
		for k = 1, 5 do
			if (!gratis and hay >= 2) then
				paso.espera[k] = !r.corta
				va = va + (r.rapido and .8 or 1.5)
			end
			paso.para[k] = !gratis and r.corta and math.min(va, r.corta + .07 * k) or va
			va = va + cada
			hay = hay + (gratis and 0 or R.Cuenta(g, R.BONUS, k))
		end

		paso.paro = paso.para[5]
		paso.fin = paso.paro + .3 + Muestra(paso.x, r.ap, gratis)
		t = t + paso.fin

		if (i == 1 and r.m[2]) then
			paso.bonus = t
			t = t + 3.4
		end

		pasos[i] = paso
	end

	local info = {total = suma, fin = t, libre = t, paro = pasos[1].paro}

	if (r.m[2]) then
		info.cierre = t
		t = t + math.max(select(2, R.Nivel(suma, r.ap)) or 0, 3.6)
	end

	if ((r.pozo or 0) > 0) then
		info.pozo = t
		t = t + 6.5
	end

	info.fin = t
	if (r.m[2] or info.pozo) then
		info.libre = t
	else
		info.libre = pasos[1].paro + (R.Nivel(suma, r.ap) and 1.8 or .3)
	end

	return pasos, info
end

