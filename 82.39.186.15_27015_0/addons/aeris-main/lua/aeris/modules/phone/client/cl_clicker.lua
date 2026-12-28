-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/phone/client/cl_clicker.lua
local Phone = Aeris.Phone
local Clicker = Phone.Clicker
local CFG = Phone.Config.Clicker

local SEND_DELAY = 0.25
local REPLY_TIMEOUT = 3
local MAX_CLICKS = 2 ^ Clicker.CLICK_BITS - 1
local MAX_BUYS = 2 ^ Clicker.BUY_BITS - 1

local iClicks, tBuys = 0, {}
local flSentAt, bWaiting = 0, false

function Clicker:Sync()
	local iSentClicks, iSentBuys = math.min(iClicks, MAX_CLICKS), math.min(#tBuys, MAX_BUYS)
	net.Start("Aeris:Phone:Clicker")
	net.WriteUInt(iSentClicks, self.CLICK_BITS)
	net.WriteUInt(iSentBuys, self.BUY_BITS)
	for _ = 1, iSentBuys do
		net.WriteUInt(table.remove(tBuys, 1), self.UPGRADE_BITS)
	end
	net.SendToServer()

	iClicks = iClicks - iSentClicks
	flSentAt, bWaiting = RealTime(), true
end

function Clicker:Click()
	self:AddClicks(self.tGame, 1)
	iClicks = iClicks + 1
end

function Clicker:Buy(iUpgrade)
	if not self:Purchase(self.tGame, iUpgrade) then return false end

	tBuys[#tBuys + 1] = iUpgrade

	return true
end

net.Receive("Aeris:Phone:Clicker", function()
	local tGame = Clicker:NewGame()
	tGame.candies = net.ReadDouble()
	for i in ipairs(CFG.Upgrades) do
		tGame.levels[i] = net.ReadUInt(Clicker.LEVEL_BITS)
	end

	local flGain = net.ReadDouble()
	if flGain >= 1 then Clicker.tGain = {amount = flGain, at = RealTime()} end

	Clicker:AddClicks(tGame, iClicks)
	for _, iUpgrade in ipairs(tBuys) do
		Clicker:Purchase(tGame, iUpgrade)
	end

	Clicker.tGame = tGame
	bWaiting = false
end)

hook.Add("Think", "aeris/phone/send-clicker", function()
	if iClicks == 0 and #tBuys == 0 then return end

	local flElapsed = RealTime() - flSentAt
	if flElapsed < (bWaiting and REPLY_TIMEOUT or SEND_DELAY) then return end

	Clicker:Sync()
end)

hook.Add("Aeris:Phone:Loaded", "aeris/phone/reset-clicker", function()
	Clicker.tGame, Clicker.tGain = nil, nil
	iClicks, tBuys, bWaiting = 0, {}, false
end)

