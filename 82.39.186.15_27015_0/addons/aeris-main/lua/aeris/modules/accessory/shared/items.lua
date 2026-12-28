-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/accessory/shared/items.lua
Aeris.Items = Aeris.Items or {}

local DEFAULT_ICON = "aeris/accessory/settings.png"
local DEFAULT_DESCRIPTION = "Accessoire cosmétique."

for sAccessoryID, tAcc in pairs(Aeris.ACC.Config.Accessories or {}) do
	if Aeris.Items[sAccessoryID] then continue end

	Aeris.Items[sAccessoryID] = {
		name = tAcc.name or sAccessoryID,
		icon = tAcc.icon or DEFAULT_ICON,
		model = tAcc.model,
		rarity = tAcc.rarity or 2,
		description = tAcc.description or DEFAULT_DESCRIPTION,
		category = "accessories",
		useType = "accessory",
		preventDrop = true
	}
end

