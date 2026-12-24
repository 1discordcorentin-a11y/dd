-- oink.industries
-- lua source: addons/heracles_metal_detector/lua/heracles_addons/shared/sh_config_metal_detector.lua
--[[
	This file has been copyrighted by Heracles421.
	Do not distribute or copy any files.
]]--

HeraclesMetalDetector = HeraclesMetalDetector or {}
HeraclesMetalDetector.Config = HeraclesMetalDetector.Config or {}

--[[ General Config ]]--
HeraclesMetalDetector.Config.SoundTimer = 2 -- How much time should the sound stay on after the detected item/player has left the detector?

--[[ DarkRP Config ]]--
HeraclesMetalDetector.Config.IgnoreLicence = true -- If true, players with a weapons licence will not trigger sound, but instead trigger an orange flash from the metal detector

--[[ Equipped Weapons Config ]]--
HeraclesMetalDetector.Config.EquippedListIsBlacklist = false -- If true, only weapons from the list will be detected. If false, everything will be detected BUT the weapons on the list

--[[ Equipped Weapons List Config ]]--
-- Class names should be used here. You can also use partial class names like "weapon_"
HeraclesMetalDetector.Config.EquippedList = {
	["weapon_awesome_hands"] = true,
	["keys"] = true,
	["weapon_physcannon"] = true,
	["gmod_camera"] = true,
	["gmod_tool"] = true,
	["pocket"] = true,
	["weapon_physgun"] = true,
	["weapon_keypadchecker"] = true,
	["door_ram"] = true,
	["arrest_stick"] = true,
	["unarrest_stick"] = true,
	["stunstick"] = true,
	["weaponchecker"] = true,
	["itemstore_pickup"] = true,
	["poings"] = true,
	["surrender_animation_swep"] = true,
	["middlefinger_animation_swep"] = true,
	["provocation"] = true,
	["itemstore_pickup"] = true,
	["badge_dsi"] = true,
	--["example_item"] = true,
}

--[[ Pocket Config ]]--
HeraclesMetalDetector.Config.CheckPocket = false -- Should we check the player's pocket? (DarkRP only)
HeraclesMetalDetector.Config.PocketListIsBlacklist = true -- If true, only entities from the list will be detected. If false, everything will be detected BUT the entities on the list

--[[ Pocket List Config ]]--
-- Class names should be used here. You can also use partial class names like "weapon_"
HeraclesMetalDetector.Config.PocketList = {
	["spawned_shipment"] = true,
	["weapon_"] = true,
	["_weapon"] = true,
	["fas2_"] = true,
	--["example_item"] = true,
}

--[[ ItemStore Config ]]--
HeraclesMetalDetector.Config.CheckInventory = false -- Should we check the player's ItemStore inventory?
HeraclesMetalDetector.Config.InventoryListIsBlacklist = true -- If true, only entities from the list will be detected. If false, everything will be detected BUT the entities on the list

--[[ ItemStore List Config ]]--
-- Class names should be used here. You can also use partial class names like "weapon_"
HeraclesMetalDetector.Config.InventoryList = {
	["spawned_shipment"] = true,
	["weapon_"] = true,
	["_weapon"] = true,
	["fas2_"] = true,
	--["example_item"] = true,
}

--[[ Entity Detection Config ]]--
HeraclesMetalDetector.Config.DetectEnts = false -- Should we check if any entity (Not only players) that goes through the detector is whitelisted/blacklisted?
HeraclesMetalDetector.Config.DetectEntsListIsBlacklist = true -- If true, only entities from the list will be detected. If false, everything will be detected BUT the entities on the list

--[[ Entity Detection List Config ]]--
-- Class names should be used here. You can also use partial class names like "weapon_"
HeraclesMetalDetector.Config.DetectEntsList = {
	["spawned_shipment"] = true,
	["weapon_"] = true,
	["_weapon"] = true,
	["fas2_"] = true,
	--["example_item"] = true,
}

--[[ Team Config ]]--
HeraclesMetalDetector.Config.TeamChecks = true -- Should we enable team whitelist/blacklist (i.e Police, Mayor, etc)?
HeraclesMetalDetector.Config.TeamChecksListIsBlacklist = false -- If true, only teams from the list will be checked. If false, every team will be checked BUT the ones on the list

--[[ Team List Config ]]--
HeraclesMetalDetector.Config.TeamChecksList = {
	["Civil Protection"] = true,
	["Mayor"] = true,
	--["Example"] = true,
}

