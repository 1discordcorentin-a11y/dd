-- oink.industries
-- lua source: addons/jma/lua/magnate/sh_mesa.lua
local M = MAGNATE
local MITAD, ESQUINA = 27, 7.4
local ANCHO = (MITAD * 2 - ESQUINA * 2) / 9

M.ALTO, M.TABLA, M.SILLA, M.LEJOS = 30, 30.46, 51.4, 1100
M.MITAD, M.ESQUINA, M.ANCHO = MITAD, ESQUINA, ANCHO

M.CAJA = Vector(-32.4, -32.4, 31)
M.POTE = Vector(13.4, 13.4, 30.48)
M.CUBILETE = Vector(32.6, -32.8, 34)

local function Opciones(lista, x)
	local t = table.Copy(lista)
	if (!table.HasValue(t, x)) then t[#t + 1] = x end
	table.sort(t)
	return t
end

M.OPCIONES = {
	plata = Opciones(M.Config.StartingMoneyOptions, M.Config.StartingMoney),
	turno = Opciones(M.Config.TurnTimeOptions, M.Config.TurnTime),
	minutos = Opciones(M.Config.GameMinutesOptions, M.Config.GameMinutes),
	remate = {true, false},
	pozo = {true, false}
}

function M.Punto(s, largo, fuera, z)
	local x, y = -largo, -fuera
	for _ = 1, s do x, y = y, -x end
	return Vector(x, y, z or M.TABLA)
end

function M.Giro(s) return -90 * s end

function M.Casilla(c)
	local i = c % 10
	return math.floor(c / 10), (i == 0 and ESQUINA / 2 or ESQUINA + (i - .5) * ANCHO) - MITAD
end

function M.Lado(a) return math.floor((a - 1) / 2) end

function M.Lugar(a, fuera, lado, z)
	return M.Punto(M.Lado(a), (a % 2 == 1 and -15.5 or 15.5) - (lado or 0), fuera, z or M.ALTO)
end

function M.Frente(a) return 90 - 90 * M.Lado(a) end

function M.Mesa(ply)
	local mesa = ply:GetNWEntity("magnate_mesa")
	if (IsValid(mesa)) then return mesa, ply:GetNWInt("magnate_asiento") end
end

hook.Add("CalcMainActivity", "magnate_juego", function(ply)
	if (!ply:GetNWBool("magnate_sentado")) then return end

	local sec = ply:LookupSequence("sit")
	if (sec > 0) then return -1, sec end
end)

hook.Add("UpdateAnimation", "magnate_juego", function(ply)
	if (!CLIENT or !ply:GetNWBool("magnate_sentado")) then return end

	local mesa, a = M.Mesa(ply)
	if (mesa and a > 0) then ply:SetRenderAngles(Angle(0, mesa:GetAngles().y + M.Frente(a), 0)) end
end)

