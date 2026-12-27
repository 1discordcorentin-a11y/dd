-- oink.industries
-- lua source: addons/jma/lua/isla/sh_mesa.lua
local M = ISLA

M.ALTO, M.TABLA, M.SILLA, M.LEJOS = 30, 31.3, 46.4, 1100

local function Opciones(lista, x)
	local t = table.Copy(lista)
	if (!table.HasValue(t, x)) then t[#t + 1] = x end
	table.sort(t)
	return t
end

M.OPCIONES = {
	puntos = Opciones(M.Config.PointsOptions, M.Config.Points),
	turno = Opciones(M.Config.TurnTimeOptions, M.Config.TurnTime)
}

function M.Lugar(a, fuera, lado, z)
	local x, y = lado or 0, -fuera
	for _ = 2, a do x, y = y, -x end
	return Vector(x, y, z or M.ALTO)
end

function M.Frente(a) return 180 - 90 * a end

function M.Hex(h, z) return Vector(M.HEX[h].x, M.HEX[h].y, z or M.TABLA) end
function M.Esq(v, z) return Vector(M.ESQ[v].x, M.ESQ[v].y, z or M.TABLA) end
function M.Lado(l, z) return Vector(M.LADO[l].x, M.LADO[l].y, z or M.TABLA) end

function M.Mesa(ply)
	local mesa = ply:GetNWEntity("isla_mesa")
	if (IsValid(mesa)) then return mesa, ply:GetNWInt("isla_asiento") end
end

hook.Add("CalcMainActivity", "isla_brava", function(ply)
	if (!ply:GetNWBool("isla_sentado")) then return end

	local sec = ply:LookupSequence("sit")
	if (sec > 0) then return -1, sec end
end)

hook.Add("UpdateAnimation", "isla_brava", function(ply)
	if (!CLIENT or !ply:GetNWBool("isla_sentado")) then return end

	local mesa, a = M.Mesa(ply)
	if (mesa and a > 0) then ply:SetRenderAngles(Angle(0, mesa:GetAngles().y + M.Frente(a), 0)) end
end)

