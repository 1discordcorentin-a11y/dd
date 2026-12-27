-- oink.industries
-- lua source: addons/jma/lua/last_card/sh_mesa.lua
local L = LASTCARD

L.ALTO, L.TABLA, L.SILLA, L.LEJOS = 30, 30.2, 50, 1100
L.MAZO, L.PILA, L.GRANDE = Vector(-4.4, 0, L.TABLA), Vector(4.4, 0, L.TABLA), 1.42

local function Opciones(lista, x)
	local t = table.Copy(lista)
	if (!table.HasValue(t, x)) then t[#t + 1] = x end
	table.sort(t)
	return t
end

L.OPCIONES = {
	cartas = Opciones(L.Config.CardsPerPlayerOptions, math.Clamp(L.Config.CardsPerPlayer, 1, 12)),
	turno = Opciones(L.Config.TurnTimeOptions, L.Config.TurnTime),
	meta = Opciones(L.Config.TargetScoreOptions, L.Config.TargetScore),
	encima = {true, false},
	hasta = {true, false}
}

for i = #L.OPCIONES.cartas, 1, -1 do
	if (L.OPCIONES.cartas[i] < 1 or L.OPCIONES.cartas[i] > 12) then table.remove(L.OPCIONES.cartas, i) end
end

function L.Lugar(a, fuera, lado, z)
	local r = math.rad(-45 * (a + 1))
	local x, y = math.cos(r), math.sin(r)
	return Vector(x * fuera - y * (lado or 0), y * fuera + x * (lado or 0), z or L.ALTO)
end

function L.Frente(a) return 90 - 45 * (a - 1) end

function L.Mesa(ply)
	local mesa = ply:GetNWEntity("lastcard_mesa")
	if (IsValid(mesa)) then return mesa, ply:GetNWInt("lastcard_asiento") end
end

hook.Add("CalcMainActivity", "last_card", function(ply)
	if (!ply:GetNWBool("lastcard_sentado")) then return end

	local sec = ply:LookupSequence("sit")
	if (sec > 0) then return -1, sec end
end)

hook.Add("UpdateAnimation", "last_card", function(ply)
	if (!CLIENT or !ply:GetNWBool("lastcard_sentado")) then return end

	local mesa, a = L.Mesa(ply)
	if (mesa and a > 0) then ply:SetRenderAngles(Angle(0, mesa:GetAngles().y + L.Frente(a), 0)) end
end)

