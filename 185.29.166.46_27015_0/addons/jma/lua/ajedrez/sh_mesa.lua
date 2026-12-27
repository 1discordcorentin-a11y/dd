-- oink.industries
-- lua source: addons/jma/lua/ajedrez/sh_mesa.lua
local M = AJEDREZ

M.ALTO, M.TABLA, M.SILLA, M.LEJOS = 30, 30.92, 26.6, 1100
M.LADO = 3
M.RELOJ = Vector(-20.6, -3.6, 30)
M.BOTON = {Vector(-20.6, -5.9, 34.1), Vector(-20.6, -1.3, 34.1)}

M.ESTILOS, M.NIVELES = 3, 5

local tiempos = table.Copy(M.Config.TimeControls)
if (!table.HasValue(tiempos, M.Config.TimeControl)) then tiempos[#tiempos + 1] = M.Config.TimeControl end

M.OPCIONES = {
	tiempo = tiempos,
	color = {"azar", "blancas", "negras"},
	nivel = {1, 2, 3, 4, 5},
	estilo = {1, 2, 3}
}

M.BOT = CreateConVar("chess_bot_model", "", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Bot model for every chess table: a player model name or a path ending in .mdl. Empty for the default ones.")

function M.Tiempo(texto)
	local minutos, suma = tostring(texto):match("^(%d+%.?%d*)%+(%d+)$")
	if (!minutos or tonumber(minutos) <= 0) then return end
	return tonumber(minutos) * 60, tonumber(suma)
end

function M.Lugar(a, fuera, lado, z)
	if (a == 1) then return Vector(lado or 0, -fuera, z or M.ALTO) end
	return Vector(-(lado or 0), fuera, z or M.ALTO)
end

function M.Frente(a) return a == 1 and 90 or -90 end

function M.Punto(s, blancas, z)
	local x, y = (s % 16 - 3.5) * M.LADO, (math.floor(s / 16) - 3.5) * M.LADO
	if (blancas == 2) then x, y = -x, -y end
	return Vector(x, y, z or M.TABLA)
end

function M.Donde(x, y, blancas)
	if (blancas == 2) then x, y = -x, -y end
	local c, f = math.floor(x / M.LADO + 4), math.floor(y / M.LADO + 4)
	if (c < 0 or c > 7 or f < 0 or f > 7) then return end
	return f * 16 + c
end

function M.Bandeja(a, i)
	return M.Lugar(a, 12.9 - (i - 1) % 5 * 2.1, 17.1 + math.floor((i - 1) / 5) * 2.5, M.ALTO + .22)
end

function M.Mesa(ply)
	local mesa = ply:GetNWEntity("ajedrez_mesa")
	if (IsValid(mesa)) then return mesa, ply:GetNWInt("ajedrez_asiento") end
end

hook.Add("CalcMainActivity", "ajedrez_clasico", function(ply)
	if (!ply:GetNWBool("ajedrez_sentado")) then return end

	local sec = ply:LookupSequence("sit")
	if (sec > 0) then return -1, sec end
end)

hook.Add("UpdateAnimation", "ajedrez_clasico", function(ply)
	if (!CLIENT or !ply:GetNWBool("ajedrez_sentado")) then return end

	local mesa, a = M.Mesa(ply)
	if (mesa and a > 0) then ply:SetRenderAngles(Angle(0, mesa:GetAngles().y + M.Frente(a), 0)) end
end)

