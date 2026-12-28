-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/vendor/client/interface.lua
local CFG = Aeris.Vendor.Config

local function GetCatalog()
	local tCatalog = {}

	for _, tEntry in ipairs(CFG.Items) do
		local iPrice = math.floor(tonumber(tEntry.price) or 0)
		if not Aeris.Items[tEntry.classname] or iPrice <= 0 then continue end

		tCatalog[#tCatalog + 1] = {classname = tEntry.classname, price = iPrice}
	end

	return tCatalog
end

local function GetRarity(sClassname)
	return CFG.Rarities[Aeris.Items[sClassname].rarity or 1] or CFG.Rarities[1]
end

function Aeris.Vendor:OpenInterface(eNPC)
	local tQuantities = {}
	local tCatalog = GetCatalog()

	local function Buy(tEntry)
		local iQuantity = tQuantities[tEntry.classname] or 0
		if not IsValid(eNPC) or iQuantity < 1 then return end

		net.Start("Aeris:Vendor:Buy")
		net.WriteEntity(eNPC)
		net.WriteString(tEntry.classname)
		net.WriteUInt(math.min(iQuantity, CFG.MaxBuyQuantity), 10)
		net.SendToServer()
	end

	local function BuyAll()
		if not IsValid(eNPC) then return end

		local tSelected = {}
		for _, tEntry in ipairs(tCatalog) do
			if (tQuantities[tEntry.classname] or 0) > 0 then tSelected[#tSelected + 1] = tEntry.classname end
		end

		net.Start("Aeris:Vendor:BuyAll")
		net.WriteEntity(eNPC)
		net.WriteUInt(#tSelected, 8)
		for _, sClassname in ipairs(tSelected) do
			net.WriteString(sClassname)
			net.WriteUInt(tQuantities[sClassname], 10)
		end
		net.SendToServer()
	end

	Aeris.NPC.UI.OpenShop(self, eNPC, {
		GetTotalColor = Aeris.NPC.UI.GetPriceColor,
		action = "Acheter",
		actionAll = "Tout acheter",
		GetEntries = function() return tCatalog end,
		GetRarity = GetRarity,
		GetCount = function(tEntry) return tQuantities[tEntry.classname] or 0 end,
		AddCount = function(tEntry, iAmount)
			local iQuantity = (tQuantities[tEntry.classname] or 0) + iAmount
			tQuantities[tEntry.classname] = math.Clamp(iQuantity, 0, CFG.MaxBuyQuantity)
		end,
		Run = Buy,
		RunAll = BuyAll
	})
end

