-- oink.industries
-- lua source: addons/jma/lua/ruleta/sh_mesa.lua
RULETA.ALTO = 30
RULETA.SILLA = 44
RULETA.LEJOS = 1100
RULETA.RUEDA = Vector(42, 0, 0)
RULETA.CAJA = Vector(4, -16.6, 31)
RULETA.PAGO = 6.2

RULETA.VALORES = {1, 5, 25, 100, 500, 1000, 5000, 25000, 100000, 1000000}

local function Opciones(lista, x)
	local t = table.Copy(lista)
	if (!table.HasValue(t, x)) then t[#t + 1] = x end
	table.sort(t)
	return t
end

RULETA.TOPES = Opciones(RULETA.Config.MaxBetOptions, RULETA.Config.MaxBet)
RULETA.TIEMPOS = Opciones(RULETA.Config.BettingTimeOptions, RULETA.Config.BettingTime)

local LUGARES = {[0] = {c = Vector(4, 3.8, 0), n = Vector(0, -1, 0)}}

for k = 1, 5 do LUGARES[k] = {c = Vector(64 - 22 * k, -3.8, 0), n = Vector(0, 1, 0)} end
LUGARES[6] = {c = Vector(-33.2, 9, 0), n = Vector(-1, 0, 0)}
LUGARES[7] = {c = Vector(-33.2, -9, 0), n = Vector(-1, 0, 0)}
LUGARES[8] = {c = Vector(-40, 3.8, 0), n = Vector(0, -1, 0)}

function RULETA.Lugar(k, r, lado, z)
	local l = LUGARES[k]
	return l.c + l.n * r + Vector(-l.n.y, l.n.x, 0) * (lado or 0) + Vector(0, 0, z or RULETA.ALTO)
end

function RULETA.Frente(k)
	return (-LUGARES[k].n):Angle().y
end

function RULETA.Cambio(x)
	local cuenta = {}

	for i = #RULETA.VALORES, 1, -1 do
		cuenta[i] = math.floor(x / RULETA.VALORES[i])
		x = x - cuenta[i] * RULETA.VALORES[i]
	end

	return cuenta
end

function RULETA.Mesa(ply)
	local mesa = ply:GetNWEntity("ruleta_mesa")
	if (IsValid(mesa)) then return mesa, ply:GetNWInt("ruleta_asiento") end
end

hook.Add("CalcMainActivity", "ruleta_casino", function(ply)
	if (!ply:GetNWBool("ruleta_sentado")) then return end

	local sec = ply:LookupSequence("sit")
	if (sec > 0) then return -1, sec end
end)

hook.Add("UpdateAnimation", "ruleta_casino", function(ply)
	if (!CLIENT or !ply:GetNWBool("ruleta_sentado")) then return end

	local mesa, a = RULETA.Mesa(ply)
	if (mesa and a > 0) then ply:SetRenderAngles(Angle(0, mesa:GetAngles().y + RULETA.Frente(a), 0)) end
end)

RULETA.CRUPIER = CreateConVar("roulette_dealer_model", "", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Dealer model for every roulette table: a player model name or a path ending in .mdl. Empty for the default one.")

