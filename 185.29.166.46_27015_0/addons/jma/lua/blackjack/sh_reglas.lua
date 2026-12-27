-- oink.industries
-- lua source: addons/jma/lua/blackjack/sh_reglas.lua
local R = {LUGARES = 7, SEGURO = 10, REPARTE = .32}
BLACKJACK.R = R

local CFG = BLACKJACK.Config
CFG.Decks = math.Clamp(math.floor(CFG.Decks), 1, 8)
CFG.MaxHands = math.Clamp(math.floor(CFG.MaxHands), 1, 4)
CFG.BlackjackPays = math.max(CFG.BlackjackPays, 0)

function R.Punto(c)
	local n = (c % 100 - 1) % 13 + 1
	return n == 13 and 11 or math.min(n + 1, 10)
end

function R.Suma(cartas)
	local total, ases = 0, 0

	for _, c in ipairs(cartas) do
		if (c % 100 > 0) then
			local x = R.Punto(c)
			total = total + x
			if (x == 11) then ases = ases + 1 end
		end
	end

	while (total > 21 and ases > 0) do total, ases = total - 10, ases - 1 end
	return total, ases > 0
end

function R.Natural(cartas) return #cartas == 2 and R.Suma(cartas) == 21 end

function R.CasaPide(cartas)
	local total, blanda = R.Suma(cartas)
	return total < 17 or total == 17 and blanda and CFG.DealerHitsSoft17
end

function R.Puede(s, h, que)
	local m = s.m[h]
	if (!m or m.l) then return false end
	if (que == "pide" or que == "planta") then return true end
	if (#m.c != 2) then return false end
	if (que == "dobla") then return #s.m == 1 or CFG.DoubleAfterSplit end

	return que == "divide" and #s.m < CFG.MaxHands and R.Punto(m.c[1]) == R.Punto(m.c[2])
end

function R.Resultado(m, sola, casa)
	local total, suya = R.Suma(m.c), R.Suma(casa)

	if (total > 21) then return "pasa", 0 end

	if (sola and R.Natural(m.c)) then
		if (R.Natural(casa)) then return "empata", m.x end
		return "natural", m.x + math.floor(m.x * CFG.BlackjackPays)
	end

	if (R.Natural(casa) or suya <= 21 and suya > total) then return "pierde", 0 end
	if (suya == total) then return "empata", m.x end
	return "gana", m.x * 2
end

