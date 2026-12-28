-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/fish_seller/client/interface.lua
local CFG = Aeris.FishSeller.Config

local function GetInventoryFish()
	local tEntries = {}

	for sClass, iCount in pairs(Aeris.Inventory.Client.items or {}) do
		if not CFG.FishPrices[sClass] or iCount < 1 then continue end

		tEntries[#tEntries + 1] = {classname = sClass, price = CFG.FishPrices[sClass]}
	end

	return tEntries
end

local function GetRarity(sClassname)
	for sRarity, tRarity in pairs(Aeris.Fishing.Config.Fishs) do
		if tRarity.fishs and tRarity.fishs[sClassname] then
			return CFG.Rarities[sRarity] or CFG.Rarities.common
		end
	end

	return CFG.Rarities.common
end

function Aeris.FishSeller:OpenInterface(eNPC)
	Aeris.NPC.UI.OpenBuyback(self, eNPC, {
		empty = "Vous n'avez aucun Pokémon pêché à vendre.",
		GetEntries = GetInventoryFish,
		GetRarity = GetRarity,
		Run = function(tEntry)
			net.Start("Aeris:FishSeller:SellFish")
			net.WriteEntity(eNPC)
			net.WriteString(tEntry.classname)
			net.WriteUInt(Aeris.Inventory.Client.items[tEntry.classname], 32)
			net.SendToServer()
		end,
		RunAll = function()
			net.Start("Aeris:FishSeller:SellAll")
			net.WriteEntity(eNPC)
			net.SendToServer()
		end
	})
end

