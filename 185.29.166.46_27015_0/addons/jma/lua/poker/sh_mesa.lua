-- oink.industries
-- lua source: addons/jma/lua/poker/sh_mesa.lua
local R = POKER.R

POKER.ALTO = 30
POKER.LARGO = 30
POKER.SILLA = 44
POKER.LEJOS = 1100
POKER.TURNO = 30

POKER.VALORES = {1, 5, 25, 100, 500, 1000, 5000, 25000, 100000, 1000000}
POKER.NIVELES = {1, 5, 10, 25, 50, 100, 250, 500, 1000, 2500, 5000, 10000, 50000}
POKER.COMPRA = {50, 100, 200}
POKER.COMISION = {0, 2, 5, 10}

POKER.DURA = {ciega = .3, novoy = .5, paso = .55, pago = .55, apuesto = .7, subo = .7, allin = 1.1, devuelve = .5, junta = .8, muestra = .7, guarda = .4, cinco = .5, gana = 1.5}

function POKER.Dura(x)
	if (x.t == "reparte") then return 1.9 + #x.x * 2 * .13 end
	if (x.t == "mesa") then return .9 + x.a * .28 end
	return POKER.DURA[x.t]
end

local LUGARES, RADIO = {}, 48

for k = 0, 8 do
	local H, arco = POKER.LARGO, math.pi * RADIO
	local s = k * (4 * H + 2 * arco) / 9
	local x, giro = 0, 0

	if (s <= H) then
		x, giro = -s, -math.pi / 2
	elseif (s <= H + arco) then
		x, giro = -H, -math.pi / 2 - (s - H) / RADIO
	elseif (s <= 3 * H + arco) then
		x, giro = s - 2 * H - arco, math.pi / 2
	elseif (s <= 3 * H + 2 * arco) then
		x, giro = H, math.pi / 2 - (s - 3 * H - arco) / RADIO
	else
		x, giro = 5 * H + 2 * arco - H - s, -math.pi / 2
	end

	LUGARES[k] = {c = Vector(x, 0, 0), n = Vector(math.cos(giro), math.sin(giro), 0)}
end

function POKER.Lugar(k, r, lado, z)
	local l = LUGARES[k]
	return l.c + l.n * r + Vector(-l.n.y, l.n.x, 0) * (lado or 0) + Vector(0, 0, z or POKER.ALTO)
end

function POKER.Frente(k)
	return (-LUGARES[k].n):Angle().y
end

function POKER.Cambio(x, desde, tope)
	local cuenta, total = {}, 0

	for i = #POKER.VALORES, 1, -1 do
		cuenta[i] = math.floor(x / POKER.VALORES[i])
		x = x - cuenta[i] * POKER.VALORES[i]
		total = total + cuenta[i]
	end

	local seguir = true

	while (seguir) do
		seguir = false

		for i = #POKER.VALORES, 2, -1 do
			local por = POKER.VALORES[i] / POKER.VALORES[i - 1]

			if (cuenta[i] > 0 and POKER.VALORES[i - 1] >= desde and total + por - 1 <= tope) then
				cuenta[i], cuenta[i - 1], total = cuenta[i] - 1, cuenta[i - 1] + por, total + por - 1
				seguir = true
				break
			end
		end
	end

	return cuenta, total
end

function POKER.Mesa(ply)
	local mesa = ply:GetNWEntity("poker_mesa")
	if (IsValid(mesa)) then return mesa, ply:GetNWInt("poker_asiento") end
end

hook.Add("CalcMainActivity", "poker_texas", function(ply)
	if (!ply:GetNWBool("poker_sentado")) then return end

	local sec = ply:LookupSequence("sit")
	if (sec > 0) then return -1, sec end
end)

hook.Add("UpdateAnimation", "poker_texas", function(ply)
	if (!CLIENT or !ply:GetNWBool("poker_sentado")) then return end

	local mesa, a = POKER.Mesa(ply)
	if (mesa and a > 0) then ply:SetRenderAngles(Angle(0, mesa:GetAngles().y + POKER.Frente(a), 0)) end
end)

POKER.CRUPIER = CreateConVar("poker_dealer_model", "", {FCVAR_ARCHIVE, FCVAR_REPLICATED}, "Dealer model for every poker table: a player model name or a path ending in .mdl. Empty for the default one.")

