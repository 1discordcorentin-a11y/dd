-- oink.industries
-- lua source: addons/jma/lua/tragamonedas/config.lua
TRAGA.Config = {
	Bets = {10, 20, 50, 100, 200, 500, 1000, 2000, 5000, 10000, 20000, 50000, 100000, 200000, 500000, 1000000},
	MaxBet = 100000,

	WinChance = .15,
	SmallWinChance = .1,
	BonusChance = .0083,
	PayoutScale = 1,
	MaxWin = 2000,

	BuyBonus = true,
	BuyBonusPrice = 50,

	Jackpot = {
		Enabled = true,
		Start = 10000,
		Share = .01,
		AverageBetsToHit = 2000000
	},

	DarkRPPrice = 5000,
	DarkRPMaxMachines = 2,
	HelixPrice = 5000
}

