-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/sellables_seller/client/interface.lua
local CFG = Aeris.SellablesSeller.Config

local function GetAllSellables()
	local tSellables = {}

	for sClass, tItem in pairs(Aeris.Items) do
		if tItem.category == "sellables" and tItem.price then
			tSellables[#tSellables + 1] = {classname = sClass, price = tItem.price}
		end
	end

	return tSellables
end

local function GetRarity(sClassname)
	return CFG.Rarities[Aeris.Items[sClassname].rarity or 1] or CFG.Rarities[1]
end

function Aeris.SellablesSeller:OpenInterface(eNPC)
	Aeris.NPC.UI.OpenBuyback(self, eNPC, {
		GetEntries = GetAllSellables,
		GetRarity = GetRarity,
		Run = function(tEntry)
			net.Start("Aeris:SellablesSeller:SellItem")
			net.WriteEntity(eNPC)
			net.WriteString(tEntry.classname)
			net.WriteUInt(Aeris.Inventory.Client.items[tEntry.classname], 32)
			net.SendToServer()
		end,
		RunAll = function()
			net.Start("Aeris:SellablesSeller:SellAll")
			net.WriteEntity(eNPC)
			net.SendToServer()
		end
	})
end

