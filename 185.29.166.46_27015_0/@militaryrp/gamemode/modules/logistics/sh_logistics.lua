-- oink.industries
-- lua source: @militaryrp/gamemode/modules/logistics/sh_logistics.lua
ParadoxMRP.Logistics = ParadoxMRP.Logistics or {}

local Logistics = ParadoxMRP.Logistics

Logistics.SettingsDefaults = {
terminalDistance = 180,
loanSeconds = 604800,
repairPercent = 5,
stolenPercent = 50,
}

Logistics.Config = Logistics.Config or {
defaultRegimentFunds = 25000,
maxLoanAmount = 1000000000,
maxBudgetRequest = 1000000000,
}

for key, value in pairs(Logistics.SettingsDefaults) do
if Logistics.Config[key] == nil then Logistics.Config[key] = value end
end


Logistics.Config.maxSalary = Logistics.Config.maxSalary or 500000
Logistics.Config.maxBonus = Logistics.Config.maxBonus or 500000

Logistics.Accounts = Logistics.Accounts or {}
Logistics.BudgetRequests = Logistics.BudgetRequests or {}
Logistics.Ledger = Logistics.Ledger or {}

