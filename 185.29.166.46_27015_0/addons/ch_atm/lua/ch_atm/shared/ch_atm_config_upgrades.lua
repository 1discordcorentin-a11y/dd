-- oink.industries
-- lua source: addons/ch_atm/lua/ch_atm/shared/ch_atm_config_upgrades.lua
--[[
	Bank Account Levels Config
	Military RP (phase 2) : valeurs d'affichage uniquement. Les règles appliquées sont celles du
	gamemode (modules/logistics) :
	  - MaxMoney      = Logistics._sv.bankLimits (plafond par niveau, sv_payroll.lua)
	  - UpgradePrice  = Logistics.BankUpgradePrices (sv_personal_bank.lua)
	  - MaxInterestToEarn = niveau x 100 000 par échéance d'une heure (sv_interest.lua)
	  - InterestRate  = taux affiché ; le taux réel est envoyé par le serveur (Logistics.InterestPercent)
	Toute modification doit être faite dans le gamemode puis reportée ici.

	NOTE: The first one [ 1 ] is the default level.
--]]
local limits = { 1000000000, 10000000000, 25000000000, 25000000000, 50000000000,
	75000000000, 100000000000, 150000000000, 250000000000, 1000000000000 }
local prices = { 0, 1000000, 2000000, 3000000, 4000000, 5000000, 6000000, 7000000, 8000000, 10000000 }

CH_ATM.Config.AccountLevels = {}
for level = 1, 10 do
	CH_ATM.Config.AccountLevels[ level ] = {
		InterestRate = level == 10 and 0.25 or level * 0.02,
		MaxInterestToEarn = level * 100000,
		MaxMoney = limits[ level ],
		UpgradePrice = prices[ level ],
	}
end

