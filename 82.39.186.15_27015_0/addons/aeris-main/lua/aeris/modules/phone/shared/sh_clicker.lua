-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/shared/sh_clicker.lua
Aeris.Phone.Clicker = Aeris.Phone.Clicker or {}

local Clicker = Aeris.Phone.Clicker
local CFG = Aeris.Phone.Config.Clicker
local BALL = 1

Clicker.CLICK_BITS = 8
Clicker.BUY_BITS = 4
Clicker.UPGRADE_BITS = 5
Clicker.LEVEL_BITS = 10

function Clicker:NewGame()
	local tGame = {candies = 0, levels = {}, at = SysTime()}
	for i in ipairs(CFG.Upgrades) do
		tGame.levels[i] = 0
	end

	return tGame
end

function Clicker:GetBall(tGame)
	return CFG.Balls[tGame.levels[BALL] + 1]
end

function Clicker:GetPrice(tGame, iUpgrade)
	local tUpgrade, iLevel = CFG.Upgrades[iUpgrade], tGame.levels[iUpgrade]
	if tUpgrade.prices then return tUpgrade.prices[iLevel + 1] end
	if iLevel >= CFG.MaxLevel then return end

	return math.ceil(tUpgrade.price * CFG.Growth ^ iLevel)
end

function Clicker:GetClickPower(tGame)
	local flPower = 1
	for i, tUpgrade in ipairs(CFG.Upgrades) do
		flPower = flPower + (tUpgrade.click or 0) * tGame.levels[i]
	end

	return flPower * self:GetBall(tGame).multiplier
end

function Clicker:GetRate(tGame)
	local flRate = 0
	for i, tUpgrade in ipairs(CFG.Upgrades) do
		flRate = flRate + (tUpgrade.rate or 0) * tGame.levels[i]
	end

	return flRate
end

function Clicker:Advance(tGame)
	local flNow = SysTime()
	tGame.candies = tGame.candies + self:GetRate(tGame) * (flNow - tGame.at)
	tGame.at = flNow
end

function Clicker:AddClicks(tGame, iClicks)
	tGame.candies = tGame.candies + self:GetClickPower(tGame) * iClicks
end

function Clicker:Purchase(tGame, iUpgrade)
	local iPrice = CFG.Upgrades[iUpgrade] and self:GetPrice(tGame, iUpgrade)
	if not iPrice or tGame.candies < iPrice then return false end

	tGame.candies = tGame.candies - iPrice
	tGame.levels[iUpgrade] = tGame.levels[iUpgrade] + 1

	return true
end

