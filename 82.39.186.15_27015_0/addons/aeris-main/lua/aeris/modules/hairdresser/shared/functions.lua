-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hairdresser/shared/functions.lua
local CFG = Aeris.Hairdresser.Config

local function isSame(tA, tB)
	return tA[1] == tB[1] and tA[2] == tB[2] and tA[3] == tB[3]
end

function Aeris.Hairdresser:GetStyles()
	return Aeris.ZA.SLOTS.coiffure.items
end

function Aeris.Hairdresser:GetHair(tSheet)
	return {
		style = Aeris.ZA.ITEM_BY_ID[tSheet.objets.coiffure].index,
		bangs = tSheet.frange,
		color = tSheet.cheveux,
		strands = tSheet.meches
	}
end

function Aeris.Hairdresser:SetHair(tSheet, tHair)
	tSheet.objets.coiffure = self:GetStyles()[tHair.style].id
	tSheet.frange = tHair.bangs
	tSheet.cheveux = tHair.color
	tSheet.meches = tHair.strands
end

function Aeris.Hairdresser:GetPrice(tCurrent, tHair)
	local iPrice = 0
	if tHair.style ~= tCurrent.style or tHair.bangs ~= tCurrent.bangs then iPrice = iPrice + CFG.Prices.style end
	if not isSame(tHair.color, tCurrent.color) or not isSame(tHair.strands, tCurrent.strands) then
		iPrice = iPrice + CFG.Prices.color
	end

	return iPrice
end

function Aeris.Hairdresser:WriteHair(tHair)
	net.WriteUInt(tHair.style, 8)
	net.WriteUInt(tHair.bangs, 8)
	for i = 1, 3 do net.WriteUInt(tHair.color[i], 8) end
	for i = 1, 3 do net.WriteUInt(tHair.strands[i], 8) end
end

function Aeris.Hairdresser:ReadHair()
	return {
		style = net.ReadUInt(8),
		bangs = net.ReadUInt(8),
		color = {net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8)},
		strands = {net.ReadUInt(8), net.ReadUInt(8), net.ReadUInt(8)}
	}
end

