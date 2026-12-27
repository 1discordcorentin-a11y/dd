-- oink.industries
-- lua source: addons/jma/lua/blackjack/sh_mesa.lua
BLACKJACK.ALTO = 30
BLACKJACK.SILLA = 52.2
BLACKJACK.LEJOS = 1100
BLACKJACK.CAJA = Vector(0, -7.6, 31)
BLACKJACK.ZAPATO = Vector(-21.3, -3.2, 31.4)
BLACKJACK.DESCARTE = Vector(26.8, -4.6, 30.5)
BLACKJACK.PAGO = 5.5

BLACKJACK.VALORES = {1, 5, 25, 100, 500, 1000, 5000, 25000, 100000, 1000000}

local function Opciones(lista, x)
	local t = table.Copy(lista)
	if (!table.HasValue(t, x)) then t[#t + 1] = x end
	table.sort(t)
	return t
end

BLACKJACK.TOPES = Opciones(BLACKJACK.Config.MaxBetOptions, BLACKJACK.Config.MaxBet)
BLACKJACK.TIEMPOS = Opciones(BLACKJACK.Config.BettingTimeOptions, BLACKJACK.Config.BettingTime)

BLACKJACK.TURNOS = Opciones(BLACKJACK.Config.TurnTimeOptions, BLACKJACK.Config.TurnTime)

local LUGARES = {[0] = {c = Vector(0, 0, 0), n = Vector(0, -1, 0)}}

for k = 1, 7 do
	local punta = math.pi / 2 * 52.2
	local x = punta + 12 + (k - 4) * 25

	if (x <= punta) then
		local g = x / 52.2
		LUGARES[k] = {c = Vector(-12, 0, 0), n = Vector(-math.cos(g), math.sin(g), 0)}
	elseif (x <= punta + 24) then
		LUGARES[k] = {c = Vector(x - punta - 12, 0, 0), n = Vector(0, 1, 0)}
	else
		local g = (x - punta - 24) / 52.2
		LUGARES[k] = {c = Vector(12, 0, 0), n = Vector(math.sin(g), math.cos(g), 0)}
	end
end

function BLACKJACK.Lugar(k, r, lado, z)
	local l = LUGARES[k]
	return l.c + l.n * r + Vector(-l.n.y, l.n.x, 0) * (lado or 0) + Vector(0, 0, z or BLACKJACK.ALTO)
end

function BLACKJACK.Frente(k)
	return (-LUGARES[k].n):Angle().y
end

function BLACKJACK.Cambio(x)
	local cuenta = {}

	for i = #BLACKJACK.VALORES, 1, -1 do
		cuenta[i] = math.floor(x / BLACKJACK.VALORES[i])
		x = x - cuenta[i] * BLACKJACK.VALORES[i]
	end

	return cuenta
end

function BLACKJACK.Mesa(ply)
	local mesa = ply:GetNWEntity("blackjack_mesa")
	if (IsValid(mesa)) then return mesa, ply:GetNWInt("blackjack_asiento") end
end

hook.Add("CalcMainActivity", "blackjack_casino", function(ply)
	if (!ply:GetNWBool("blackjack_sentado")) then return end

	local sec = ply:LookupSequence("sit")
	if (sec > 0) then return -1, sec end
end)

hook.Add("UpdateAnimation", "blackjack_casino", function(ply)
	if (!CLIENT or !ply:GetNWBool("blackjack_sentado")) then return end

	local mesa, a = BLACKJACK.Mesa(ply)
	if (mesa and a > 0) then ply:SetRenderAngles(Angle(0, mesa:GetAngles().y + BLACKJACK.Frente(a), 0)) end
end)

BLACKJACK.CRUPIER = CreateConVar("blackjack_dealer_model", "", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Dealer model for every blackjack table: a player model name or a path ending in .mdl. Empty for the default one.")

