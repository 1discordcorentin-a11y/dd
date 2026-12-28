-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/rollers/shared/sh_main.lua
local tConfig = Aeris.Rollers.Config

local NW_EQUIPPED = "Aeris.Rollers.Equipped"
local NW_ACTIVE = "Aeris.Rollers.Active"

Aeris.Rollers.NW_EQUIPPED = NW_EQUIPPED
Aeris.Rollers.NW_ACTIVE = NW_ACTIVE

function Aeris.Rollers:IsEquipped(ply)
	return ply:GetNWBool(NW_EQUIPPED, false)
end

function Aeris.Rollers:IsActive(ply)
	return ply:GetNWBool(NW_ACTIVE, false)
end

Aeris.Items = Aeris.Items or {}

Aeris.Items[tConfig.ItemClass] = {
	name = "Rollers",
	icon = "aeris/accessory/settings.png",
	model = tConfig.Models.left,
	rarity = 2,
	description = "Une paire de rollers. Une fois équipés, une touche permet de rouler plus vite.",
	category = "equipables",
	useType = "rollers"
}

Aeris.Inventory.Config.UseTypeAllowedCharacter["rollers"] = "trainer"

Aeris.Inventory.Config.UseTypes["rollers"] = function(ply)
	Aeris.Rollers:SetEquipped(ply, Aeris.Rollers:IsEquipped(ply) == false)

	return false
end

