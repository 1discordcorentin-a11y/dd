-- oink.industries
-- lua source: addons/jma/lua/pool/sh_mesa.lua
local M = POOLBAR
local F = M.F

M.ALTO, M.LEJOS = 30, 1200
M.TELAS, M.NIVELES = 4, 5
M.TACO = 57

local relojes = table.Copy(M.Config.ShotClocks)
if (!table.HasValue(relojes, M.Config.ShotClock)) then relojes[#relojes + 1] = M.Config.ShotClock end

M.OPCIONES = {
	juego = {"8", "9"},
	tela = {1, 2, 3, 4},
	reloj = relojes,
	guia = {"long", "short", "none"},
	tiza = {"off", "on"},
	nivel = {1, 2, 3, 4, 5}
}

M.BOT = CreateConVar("pool_bot_model", "", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Bot model for every pool table: a player model name or a path ending in .mdl. Empty for the default ones.")

local BX, BY = 56, 37

function M.Borde(x, y)
	local px, py = math.Clamp(x, -BX, BX), math.Clamp(y, -BY, BY)
	if (px == x and py == y) then
		if (BX - math.abs(x) < BY - math.abs(y)) then px = x < 0 and -BX or BX else py = y < 0 and -BY or BY end
	end
	local t
	if (py == -BY) then t = px + BX
	elseif (px == BX) then t = 2 * BX + py + BY
	elseif (py == BY) then t = 2 * BX + 2 * BY + BX - px
	else t = 4 * BX + 2 * BY + BY - py end
	return t, math.sqrt((x - px) ^ 2 + (y - py) ^ 2)
end

M.VUELTA = 4 * BX + 4 * BY

function M.EnBorde(t, fuera)
	t = t % M.VUELTA
	if (t < 2 * BX) then return Vector(t - BX, -BY - fuera, 0) end
	t = t - 2 * BX
	if (t < 2 * BY) then return Vector(BX + fuera, t - BY, 0) end
	t = t - 2 * BY
	if (t < 2 * BX) then return Vector(BX - t, BY + fuera, 0) end
	return Vector(-BX - fuera, BY - (t - 2 * BX), 0)
end

function M.Afuera(x, y, mas)
	local t, fuera = M.Borde(x, y)
	return M.EnBorde(t, math.max(fuera, 14) + mas)
end

function M.Espera(a) return Vector(-26, a == 1 and -52 or 52, 0) end

function M.Pies(x, y, dx, dy)
	local tx = dx > .001 and (x + BX) / dx or dx < -.001 and (x - BX) / dx or math.huge
	local ty = dy > .001 and (y + BY) / dy or dy < -.001 and (y - BY) / dy or math.huge
	local s = math.max(math.min(tx, ty), 47)
	return Vector(x - dx * s - dy * 5, y - dy * s + dx * 5, 0), s
end

function M.Escribe(bolas)
	local t = {}
	for i = 0, 15 do
		local b = bolas[i]
		if (b) then t[#t + 1] = string.format("%d,%d,%d", i, b[1] * F.FINO, b[2] * F.FINO) end
	end
	return table.concat(t, ";")
end

function M.Lee(texto)
	local bolas = {}
	for i, x, y in texto:gmatch("(%d+),(%-?%d+),(%-?%d+)") do bolas[tonumber(i)] = {tonumber(x) / F.FINO, tonumber(y) / F.FINO} end
	return bolas
end

function M.Mesa(ply)
	local mesa = ply:GetNWEntity("pool_mesa")
	if (IsValid(mesa)) then return mesa, ply:GetNWInt("pool_asiento") end
end

