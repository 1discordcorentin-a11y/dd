-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/wardrobe/shared/functions.lua
local CFG = Aeris.Wardrobe.Config

local SLOTS = {}
for _, sSlot in ipairs(Aeris.ZA.SLOT_ORDER) do
	local tData = Aeris.ZA.SLOTS[sSlot]
	if not tData.hair then SLOTS[#SLOTS + 1] = {id = sSlot, label = tData.name, data = tData} end
end

function Aeris.Wardrobe:NormalizeGender(sGender)
	return sGender == "female" and "female" or "male"
end

function Aeris.Wardrobe:GetSlots()
	return SLOTS
end

function Aeris.Wardrobe:GetSlot(sSlot)
	for _, tSlot in ipairs(SLOTS) do
		if tSlot.id == sSlot then return tSlot end
	end
end

function Aeris.Wardrobe:IsWearSlot(sSlot)
	return isstring(sSlot) and self:GetSlot(sSlot) ~= nil
end

function Aeris.Wardrobe:IsOptionalSlot(sSlot)
	return self:GetSlot(sSlot).data.optional == true
end

function Aeris.Wardrobe:GetKey(sSlot, iIndex)
	return sSlot .. ":" .. iIndex
end

function Aeris.Wardrobe:ParseKey(sKey)
	local sSlot, sIndex = string.match(sKey or "", "^([%w_]+):(%d+)$")
	if not sSlot then return end

	return sSlot, tonumber(sIndex)
end

function Aeris.Wardrobe:GetRewardClass(sSlot, iIndex)
	return CFG.LootClass .. ":" .. self:GetKey(sSlot, iIndex)
end

function Aeris.Wardrobe:ParseRewardClass(sClass)
	local sPrefix = CFG.LootClass .. ":"
	if not isstring(sClass) or string.sub(sClass, 1, #sPrefix) ~= sPrefix then return end

	return self:ParseKey(string.sub(sClass, #sPrefix + 1))
end

function Aeris.Wardrobe:IsLootClass(sClass)
	return self:ParseRewardClass(sClass) ~= nil
end

function Aeris.Wardrobe:GetItem(sSlot, iIndex)
	local tSlot = self:GetSlot(sSlot)

	return tSlot and tSlot.data.items[iIndex]
end

function Aeris.Wardrobe:GetSource(sSlot, iIndex)
	local tItem = self:GetItem(sSlot, iIndex)

	return tItem and tItem.source
end

function Aeris.Wardrobe:GetPrice(sSlot)
	return CFG.Prices[sSlot]
end

function Aeris.Wardrobe:CanWear(sSlot, iIndex, tOwned)
	if iIndex == 0 then return self:IsOptionalSlot(sSlot) end

	local tItem = self:GetItem(sSlot, iIndex)
	if not tItem then return false end

	return tItem.source == nil or tOwned[self:GetKey(sSlot, iIndex)] == true
end

function Aeris.Wardrobe:GetItems(fnAccept)
	local tItems = {}
	for _, tSlot in ipairs(SLOTS) do
		for iIndex, tItem in ipairs(tSlot.data.items) do
			local tEntry = {slot = tSlot.id, index = iIndex, id = tItem.id, source = tItem.source}
			if fnAccept(tEntry) then tItems[#tItems + 1] = tEntry end
		end
	end

	return tItems
end

function Aeris.Wardrobe:Wear(tSheet, sSlot, iIndex, tColor)
	local tItem = self:GetItem(sSlot, iIndex)
	tSheet.objets[sSlot] = tItem and tItem.id
	tSheet.teintes[sSlot] = tColor
	if sSlot == "haut" or sSlot == "bas" then tSheet.objets.tenue = nil end
end

function Aeris.Wardrobe:GetItemName(sSlot, iIndex)
	local tItem = self:GetItem(sSlot, iIndex)

	return tItem and tItem.name or sSlot
end

function Aeris.Wardrobe:GetItemModel(sGender, sSlot, iIndex)
	local tItem = self:GetItem(sSlot, iIndex)
	if not tItem then return end

	local sBody = Aeris.ZA.SLOTS[sSlot].body and (sGender == "female" and "p2_" or "p1_") or ""

	return Aeris.ZA.MODELS .. sBody .. tItem.id .. ".mdl"
end

