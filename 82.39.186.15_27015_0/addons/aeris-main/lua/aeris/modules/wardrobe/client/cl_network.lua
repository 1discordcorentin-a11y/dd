-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/wardrobe/client/cl_network.lua
Aeris.Wardrobe.Owned = Aeris.Wardrobe.Owned or {}

net.Receive("Aeris:Wardrobe:SyncOwned", function()
	local tOwned = {}

	for _ = 1, net.ReadUInt(12) do
		local sSlot = net.ReadString()
		local iIndex = net.ReadUInt(8)
		tOwned[Aeris.Wardrobe:GetKey(sSlot, iIndex)] = true
	end

	Aeris.Wardrobe.Owned = tOwned

	if Aeris.Wardrobe.RefreshInterface then
		Aeris.Wardrobe.RefreshInterface()
	end
end)

function Aeris.Wardrobe:RequestOwned()
	net.Start("Aeris:Wardrobe:RequestOwned")
	net.SendToServer()
end

function Aeris.Wardrobe:Buy(eNPC, sSlot, iIndex)
	net.Start("Aeris:Wardrobe:Buy")
	net.WriteEntity(eNPC)
	net.WriteString(sSlot)
	net.WriteUInt(iIndex, 8)
	net.SendToServer()
end

function Aeris.Wardrobe:EquipItem(sSlot, iIndex, tColor)
	net.Start("Aeris:Wardrobe:Equip")
	net.WriteString(sSlot)
	net.WriteUInt(iIndex, 8)
	net.WriteBool(tColor ~= nil)
	for i = 1, tColor and 3 or 0 do net.WriteUInt(tColor[i], 8) end
	net.SendToServer()
end

function Aeris.Wardrobe:GetLocalDraft()
	local ply = LocalPlayer()
	if not IsValid(ply) then return end

	return ply:GetTrainerDraft()
end

function Aeris.Wardrobe:GetLocalGender()
	local tDraft = self:GetLocalDraft()

	return self:NormalizeGender(tDraft and tDraft.gender)
end

function Aeris.Wardrobe:IsOwned(sSlot, iIndex)
	return self.Owned[self:GetKey(sSlot, iIndex)] == true
end

function Aeris.Wardrobe:IsEquipped(sSlot, iIndex)
	local tDraft = self:GetLocalDraft()
	local tItem = self:GetItem(sSlot, iIndex)

	return tDraft ~= nil and tItem ~= nil and Aeris.CharacterCreator:GetSheet(tDraft).objets[sSlot] == tItem.id
end

function Aeris.Wardrobe:GetLootDisplay(sClass)
	local sSlot, iIndex = self:ParseRewardClass(sClass)
	if not sSlot then return end

	local tSlot = self:GetSlot(sSlot)

	return {
		name = self:GetItemName(sSlot, iIndex),
		model = self:GetItemModel(self:GetLocalGender(), sSlot, iIndex),
		slot = sSlot,
		index = iIndex,
		slotLabel = tSlot and tSlot.label or sSlot
	}
end

