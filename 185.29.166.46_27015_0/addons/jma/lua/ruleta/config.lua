-- oink.industries
-- lua source: addons/jma/lua/ruleta/config.lua
RULETA.Config = {
	MaxBet = 500000,
	MaxBetOptions = {100, 500, 1000, 5000, 10000, 25000, 50000, 100000, 500000, 1000000, 10000000},

	BettingTime = 20,
	BettingTimeOptions = {10, 15, 20, 30, 45, 60},

	SpotLimits = {
		Straight = false,
		Split = false,
		Street = false,
		Corner = false,
		SixLine = false,
		Dozen = false,
		Column = false,
		EvenMoney = false
	},

	Payouts = {
		Straight = 35,
		Split = 17,
		Street = 11,
		Corner = 8,
		SixLine = 5,
		Dozen = 2,
		Column = 2,
		EvenMoney = 1
	},

	DarkRPPrice = 5000,
	DarkRPMaxTables = 1,
	HelixPrice = 5000
}

