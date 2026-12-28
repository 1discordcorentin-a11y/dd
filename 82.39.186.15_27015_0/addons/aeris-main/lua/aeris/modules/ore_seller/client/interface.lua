-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/ore_seller/client/interface.lua
local CFG = Aeris.OreSeller.Config

local function GetInventoryOres()
	local tEntries = {}

	for sClass, iCount in pairs(Aeris.Inventory.Client.items or {}) do
		if not CFG.OrePrices[sClass] or iCount < 1 then continue end

		tEntries[#tEntries + 1] = {classname = sClass, price = CFG.OrePrices[sClass]}
	end

	return tEntries
end

local function GetRarity(sClassname)
	local tItem = Aeris.Items[sClassname]

	return CFG.Rarities[CFG.RarityKeys[tItem and tItem.rarity] or "common"]
end

function Aeris.OreSeller:OpenInterface(eNPC)
	Aeris.NPC.UI.OpenBuyback(self, eNPC, {
		empty = "Vous n'avez aucun minerai à vendre.",
		GetEntries = GetInventoryOres,
		GetRarity = GetRarity,
		Run = function(tEntry)
			net.Start("Aeris:OreSeller:SellOre")
			net.WriteEntity(eNPC)
			net.WriteString(tEntry.classname)
			net.WriteUInt(Aeris.Inventory.Client.items[tEntry.classname], 32)
			net.SendToServer()
		end,
		RunAll = function()
			net.Start("Aeris:OreSeller:SellAll")
			net.WriteEntity(eNPC)
			net.SendToServer()
		end
	})
end

