-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/velo_seller/shared/sh_main.lua
local CFG = Aeris.VeloSeller.Config

Aeris.VeloSeller.NW_SKIN = "Aeris.VeloSeller.Skin."
Aeris.VeloSeller.NW_OUTFIT = "Aeris.VeloSeller.Outfit"

local SKINS_BY_ID = {}
for _, tSkin in ipairs(CFG.Skins) do
	SKINS_BY_ID[tSkin.id] = tSkin
end

local ITEMS_BY_CLASS = {}
for _, tItem in ipairs(CFG.Items) do
	ITEMS_BY_CLASS[tItem.class] = tItem
end

function Aeris.VeloSeller:GetSkin(sId)
	return SKINS_BY_ID[sId]
end

function Aeris.VeloSeller:GetShopItem(sClass)
	return ITEMS_BY_CLASS[sClass]
end

function Aeris.VeloSeller:GetEquippedSkin(ply, sVehicle)
	return self:GetSkin(ply:GetNWString(self.NW_SKIN .. sVehicle, ""))
end

function Aeris.VeloSeller:GetOutfit(ply, sGender)
	if not ply:GetNWBool(self.NW_OUTFIT) then return end

	return CFG.Outfits[sGender]
end

Aeris.Items = Aeris.Items or {}

local BIKE_ITEMS = {
	bike = {
		name = "Vélo Motismart",
		rarity = 2,
		description = "Un vélo pliable qui flotte sur l'eau. Utilisez-le pour le sortir ou le ranger. Maj : turbo."
	},
	bike_city = {
		name = "Vélo de ville",
		rarity = 1,
		description = "Un vélo simple et solide, mais il coule dans l'eau. Utilisez-le pour le sortir ou le ranger."
	}
}

local BIKE_BY_ITEM = {}

for sVehicle, tItem in pairs(BIKE_ITEMS) do
	local tVehicle = CFG.Vehicles[sVehicle]
	BIKE_BY_ITEM[tVehicle.item] = sVehicle

	Aeris.Items[tVehicle.item] = {
		name = tItem.name,
		icon = "aeris/accessory/settings.png",
		model = tVehicle.model,
		rarity = tItem.rarity,
		description = tItem.description,
		category = "equipables",
		useType = "bike"
	}
end

Aeris.Inventory.Config.UseTypeAllowedCharacter["bike"] = "trainer"

Aeris.Inventory.Config.UseTypes["bike"] = function(ply, tItem)
	Aeris.VeloSeller:ToggleBike(ply, BIKE_BY_ITEM[tItem.classname])

	return false
end

