-- oink.industries
-- lua source: addons/kvn_casino/lua/kvn_casino/sh_jeux.lua















local J = {}
KvnCasino.Jeux = J

local A = "anything"


local function combo(a, b, c, retour, jackpot)
	return { c = { a, b, c }, p = retour - 1, j = jackpot == true }
end


local function dollars(n)
	local s = tostring(math.floor(n)):reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (s:gsub("^ ", "")) .. " $"
end

local function lot(montant)
	return { n = dollars(montant), f = "money", i = montant, p = "dolla" }
end
local RIEN = { n = "Rien", f = "nothing", i = 0, p = "melon" }
local JACKPOT = { n = "Jackpot", f = "jackpot", i = 0, p = "diamond" }





function J.Machine(mise)
	return {
		general = { limitUse = true },
		bet = { default = mise },
		chance = { bell = 12, cherry = 10, melon = 10, clover = 8, berry = 7, seven = 5, diamond = 4, dollar = 4 },
		combo = {
			combo("cherry", A, A, 2.1), combo("cherry", "cherry", A, 5),
			combo("bell", "bell", A, 2), combo("melon", "melon", A, 2), combo("clover", "clover", A, 3),
			combo("diamond", "diamond", A, 6), combo(A, "diamond", "diamond", 6),
			combo("bell", "bell", "bell", 8), combo("melon", "melon", "melon", 10), combo("cherry", "cherry", "cherry", 12),
			combo("clover", "clover", "clover", 15), combo("berry", "berry", "berry", 20),
			combo("seven", "seven", "seven", 60), combo("diamond", "diamond", "diamond", 100),
			combo("dollar", "dollar", "dollar", 1, true),
		},
		jackpot = { toggle = true, startValue = 10 * mise, betAdd = 0.03, max = 100 * mise },
	}
end




function J.MachineRoue(mise)
	local function x(n) return lot(n * mise) end
	return {
		general = { limitUse = true },
		bet = { default = mise },
		chance = { gold = 16, coins = 14, emerald = 12, bag = 10, bar = 8, coin = 8, vault = 6, chest = 1 },
		combo = {
			combo("gold", A, A, 1.5), combo("gold", "gold", A, 2), combo("coins", "coins", A, 2),
			combo("emerald", "emerald", A, 2), combo("coin", "coin", A, 3), combo(A, "coin", "coin", 3),
			combo("gold", "gold", "gold", 5), combo("coins", "coins", "coins", 6), combo("emerald", "emerald", "emerald", 8),
			combo("bag", "bag", "bag", 10), combo("bar", "bar", "bar", 20), combo("coin", "coin", "coin", 20),
			combo("vault", "vault", "vault", 50),
			combo("chest", A, A, 1, true), combo(A, "chest", A, 1, true), combo(A, A, "chest", 1, true),
		},
		wheel = { JACKPOT, x(2), x(3), x(5), x(2), x(10), x(3), x(20), x(2), x(5), x(4), RIEN },
		jackpot = { toggle = true, startValue = 10 * mise, betAdd = 0.05, max = 100 * mise },
	}
end



function J.GrandeRoue(prix)
	local function x(n) return lot(n * prix) end
	return {
		general = { useFreeSpins = false },
		buySpin = { buy = true, cost = prix },
		wheel = {
			RIEN, x(0.2), x(1), x(0.5), RIEN, x(1.5), x(0.2), x(1), x(5), RIEN,
			x(0.5), x(1), x(0.2), x(2), RIEN, x(0.5), x(1.5), x(1), x(2.5), RIEN,
		},
	}
end






J.RoulettePetite = {
	bet = { betLimit = 250000, default = 1000, max = 250000, min = 1000, iteration = 1000 },
	general = { betPeriod = 25 },
}
J.Roulette = {
	bet = { betLimit = 500000, default = 5000, max = 500000, min = 5000, iteration = 5000 },
	general = { betPeriod = 25 },
}




J.Blackjack = {
	bet = { default = 5000, max = 500000, min = 1000, iteration = 1000 },
	turn = { timeout = 20 },
	payout = { win = 2, blackjack = 2 },
	general = { betPeriod = 20 },
}











KvnCasino.Rangees = {
	{ centre = Vector(-10556, 1220, 16), ouest = 2000, est = 5000 },
	{ centre = Vector(-9796, 1220, 16), ouest = 10000, est = 20000 },
}
KvnCasino.RangeeLargeur = 99
KvnCasino.RangeeProfondeur = 60


function KvnCasino.MiseDeRangee(pos)
	if not pos then return nil end
	for _, r in ipairs(KvnCasino.Rangees) do
		local dx = pos.x - r.centre.x
		if math.abs(pos.y - r.centre.y) <= KvnCasino.RangeeLargeur and math.abs(dx) <= KvnCasino.RangeeProfondeur and dx ~= 0 then
			return dx < 0 and r.ouest or r.est
		end
	end
	return nil
end





local function enDefauts(classe, reglages)
	local E = PerfectCasino and PerfectCasino.Core and PerfectCasino.Core.Entites and PerfectCasino.Core.Entites[classe]
	if not (E and E.config) then return end
	for section, valeurs in pairs(reglages) do
		if section == "combo" or section == "wheel" then
			E.config[section] = table.Copy(valeurs)
		elseif istable(valeurs) and istable(E.config[section]) then
			for cle, v in pairs(valeurs) do
				local avant = E.config[section][cle]
				E.config[section][cle] = { d = v, t = istable(avant) and avant.t or nil }
			end
		end
	end
end

function KvnCasino.DefautsOutil()
	enDefauts("pcasino_slot_machine", J.Machine(1000))
	enDefauts("pcasino_wheel_slot_machine", J.MachineRoue(1000))
	enDefauts("pcasino_mystery_wheel", J.GrandeRoue(10000))
	enDefauts("pcasino_roulette_table", J.RoulettePetite)
	enDefauts("pcasino_blackjack_table", J.Blackjack)
end

hook.Add("Initialize", "KvnCasino_Jeux", function() KvnCasino.DefautsOutil() end)
hook.Add("InitPostEntity", "KvnCasino_Jeux", function() KvnCasino.DefautsOutil() end)

