-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/casino/shared/sh_rules.lua
local Casino = Aeris.Casino
local SLOTS = Casino.Config.Slots
local ROULETTE = Casino.Config.Roulette
local BLACKJACK = Casino.Config.Blackjack

local RANKS = 13
local CARDS = 52
local ACE_BONUS = 10
local BLACKJACK_TOTAL = 21
local REDS = {
	[1] = true, [3] = true, [5] = true, [7] = true, [9] = true, [12] = true, [14] = true, [16] = true, [18] = true,
	[19] = true, [21] = true, [23] = true, [25] = true, [27] = true, [30] = true, [32] = true, [34] = true, [36] = true
}

local Slots = {}
Casino.Slots = Slots

function Slots.Draw()
	local stops = {}
	for reel = 1, #SLOTS.StopTimes do
		stops[reel] = math.random(#SLOTS.Strip)
	end

	return stops
end

function Slots.GetMultiplier(stops)
	local counts = {}
	for _, stop in ipairs(stops) do
		local symbol = SLOTS.Strip[stop]
		counts[symbol] = (counts[symbol] or 0) + 1
	end
	for symbol, count in pairs(counts) do
		local reward = SLOTS.Symbols[symbol]
		if count == 3 then return reward.three end
		if count == 2 and reward.two then return reward.two end
	end

	return 0
end

local Roulette = {}
Casino.Roulette = Roulette

function Roulette.IsRed(number)
	return REDS[number] == true
end

Roulette.LAST_NUMBER = 36
Roulette.OUTSIDE = {
	{name = "1 à 12", pays = 3, wins = function(number) return number >= 1 and number <= 12 end},
	{name = "13 à 24", pays = 3, wins = function(number) return number >= 13 and number <= 24 end},
	{name = "25 à 36", pays = 3, wins = function(number) return number >= 25 end},
	{name = "1 à 18", pays = 2, wins = function(number) return number >= 1 and number <= 18 end},
	{name = "Pair", pays = 2, wins = function(number) return number > 0 and number % 2 == 0 end},
	{name = "Rouge", pays = 2, wins = Roulette.IsRed},
	{name = "Noir", pays = 2, wins = function(number) return number > 0 and not REDS[number] end},
	{name = "Impair", pays = 2, wins = function(number) return number % 2 == 1 end},
	{name = "19 à 36", pays = 2, wins = function(number) return number >= 19 end}
}
Roulette.LAST_CELL = Roulette.LAST_NUMBER + #Roulette.OUTSIDE

function Roulette.IsNumber(cell)
	return cell <= Roulette.LAST_NUMBER
end

function Roulette.Draw()
	return math.random(0, Roulette.LAST_NUMBER)
end

function Roulette.GetPayout(bets, number)
	local payout = 0
	for cell, amount in pairs(bets) do
		if cell == number then
			payout = payout + amount * (Roulette.LAST_NUMBER)
		elseif not Roulette.IsNumber(cell) then
			local outside = Roulette.OUTSIDE[cell - Roulette.LAST_NUMBER]
			if outside.wins(number) then payout = payout + amount * outside.pays end
		end
	end

	return payout
end

function Roulette.IsValid(bets)
	local total, count = 0, 0
	for cell, amount in pairs(bets) do
		if cell > Roulette.LAST_CELL or amount < 1 or amount % Casino.Config.ChipStep ~= 0 then return false end
		if Roulette.IsNumber(cell) and amount > ROULETTE.MaxNumber then return false end

		total, count = total + amount, count + 1
	end

	return total > 0 and total <= ROULETTE.MaxTotal and count <= ROULETTE.MaxCells, total
end

local Blackjack = {}
Casino.Blackjack = Blackjack

function Blackjack.GetRank(card)
	return (card - 1) % RANKS + 1
end

function Blackjack.GetSuit(card)
	return math.floor((card - 1) / RANKS) + 1
end

function Blackjack.Draw(hand)
	local card
	repeat
		card = math.random(CARDS)
	until (hand.used[card] or 0) < BLACKJACK.Decks
	hand.used[card] = (hand.used[card] or 0) + 1

	return card
end

function Blackjack.GetTotal(cards)
	local total, hasAce = 0, false
	for _, card in ipairs(cards) do
		local rank = card > 0 and Blackjack.GetRank(card) or 0
		total = total + math.min(rank, 10)
		hasAce = hasAce or rank == 1
	end
	local isSoft = hasAce and total + ACE_BONUS <= BLACKJACK_TOTAL

	return isSoft and total + ACE_BONUS or total, isSoft
end

function Blackjack.IsNatural(cards)
	return #cards == 2 and Blackjack.GetTotal(cards) == BLACKJACK_TOTAL
end

function Blackjack.Deal()
	local hand = {used = {}, player = {}, dealer = {}}
	for _ = 1, 2 do
		hand.player[#hand.player + 1] = Blackjack.Draw(hand)
		hand.dealer[#hand.dealer + 1] = Blackjack.Draw(hand)
	end

	return hand
end

function Blackjack.PlayDealer(hand)
	if Blackjack.GetTotal(hand.player) > BLACKJACK_TOTAL or Blackjack.IsNatural(hand.player) then return end

	while Blackjack.GetTotal(hand.dealer) < BLACKJACK.DealerStands do
		hand.dealer[#hand.dealer + 1] = Blackjack.Draw(hand)
	end
end

function Blackjack.GetPayout(hand, bet)
	local player, dealer = Blackjack.GetTotal(hand.player), Blackjack.GetTotal(hand.dealer)
	local isNatural, isDealerNatural = Blackjack.IsNatural(hand.player), Blackjack.IsNatural(hand.dealer)
	if player > BLACKJACK_TOTAL then return 0 end
	if isNatural and isDealerNatural then return bet end
	if isNatural then return math.floor(bet * 2.5) end
	if isDealerNatural then return 0 end
	if dealer > BLACKJACK_TOTAL or player > dealer then return bet * 2 end

	return player == dealer and bet or 0
end

