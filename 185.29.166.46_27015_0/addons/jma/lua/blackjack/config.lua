-- oink.industries
-- lua source: addons/jma/lua/blackjack/config.lua
BLACKJACK.Config = {
	MaxBet = 500000,
	MaxBetOptions = {100, 500, 1000, 5000, 10000, 25000, 50000, 100000, 500000, 1000000, 10000000},

	BettingTime = 20,
	BettingTimeOptions = {10, 15, 20, 30, 45, 60},

	TurnTime = 20,
	TurnTimeOptions = {10, 15, 20, 30, 45},

	Decks = 6,
	DealerHitsSoft17 = false,

	BlackjackPays = 1.5,
	Insurance = true,

	MaxHands = 4,
	DoubleAfterSplit = true,
	SplitAcesOneCard = true,

	DarkRPPrice = 5000,
	DarkRPMaxTables = 1,
	HelixPrice = 5000
}

