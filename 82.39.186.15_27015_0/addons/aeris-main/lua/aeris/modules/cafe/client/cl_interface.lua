-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/cafe/client/cl_interface.lua
local CFG = Aeris.Cafe.Config

function Aeris.Cafe:OpenInterface(eNPC)
	local tQuantities = {}
	local vFrame

	local function Order(tEntries)
		if not IsValid(eNPC) then return end

		net.Start("Aeris:Cafe:Buy")
		net.WriteEntity(eNPC)
		net.WriteUInt(#tEntries, 4)
		for _, tEntry in ipairs(tEntries) do
			net.WriteString(tEntry.classname)
			net.WriteUInt(tQuantities[tEntry.classname], 4)
		end
		net.SendToServer()
		vFrame:Close()
	end

	local function OrderAll()
		local tSelected = {}
		for _, tDrink in ipairs(CFG.Drinks) do
			if (tQuantities[tDrink.classname] or 0) > 0 then tSelected[#tSelected + 1] = tDrink end
		end
		Order(tSelected)
	end

	vFrame = Aeris.NPC.UI.OpenShop(self, eNPC, {
		GetTotalColor = Aeris.NPC.UI.GetPriceColor,
		action = "Acheter",
		actionAll = "Tout acheter",
		GetEntries = function() return table.Copy(CFG.Drinks) end,
		GetRarity = function(sClassname) return CFG.DrinksByClass[sClassname].edge end,
		GetCount = function(tEntry) return tQuantities[tEntry.classname] or 0 end,
		AddCount = function(tEntry, iAmount)
			local iQuantity = (tQuantities[tEntry.classname] or 0) + iAmount
			tQuantities[tEntry.classname] = math.Clamp(iQuantity, 0, CFG.MaxQuantity)
		end,
		Run = function(tEntry) Order({tEntry}) end,
		RunAll = OrderAll
	})
end

