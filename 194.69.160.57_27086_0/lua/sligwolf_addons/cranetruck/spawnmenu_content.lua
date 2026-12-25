-- oink.industries
-- lua source: lua/sligwolf_addons/cranetruck/spawnmenu_content.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local denyToolReload = {
	"weld",
	"ballsocket_adv",
	"ballsocket",
	"remover",
}

local thirdpersonOffset = {
	originOffset = Vector(28.25, -128, 50),
}

SLIGWOLF_ADDON:AddSpawnMenuItemAddonCategory("vehicle", "Trucks", {
	icon = "icon16/car.png",
	order = 1100,
})

SLIGWOLF_ADDON:AddVehicle("sligwolf_cranetruck_truck", "scripts/vehicles/sligwolf/cranetruck/cranetruck.txt", {
	header = "Truck",
	title = "Cranetruck",
	class = "prop_vehicle_jeep",
	model = "models/sligwolf/cranetruck/cu14/truck/cu14_truck_main.mdl",
	themeMapName = "truck",
	thirdperson = thirdpersonOffset,
	customProperties = {
		vehicleType = "truck",
		componentListName = "components_truck",
		denyToolReload = denyToolReload,
	},
})

SLIGWOLF_ADDON:AddVehicle("sligwolf_cranetruck_crane_hook", "scripts/vehicles/prisoner_pod.txt", {
	header = "Crane",
	title = "Crane - Hook",
	class = "prop_vehicle_prisoner_pod",
	model = "models/sligwolf/cranetruck/cu14/crane/cu14_crane_main.mdl",
	themeMapName = "crane",
	keyValues = {
		limitview =	0,
	},
	customProperties = {
		vehicleType = "crane",
		componentListName = "components_crane",
		bodygroups = {
			{
				name = "hook_magnet",
				meshId = 0,
			},
		},
		denyToolReload = denyToolReload,
	},
})

SLIGWOLF_ADDON:AddVehicle("sligwolf_cranetruck_crane_magnet", "scripts/vehicles/prisoner_pod.txt", {
	header = "Crane",
	title = "Crane - Magnet",
	class = "prop_vehicle_prisoner_pod",
	model = "models/sligwolf/cranetruck/cu14/crane/cu14_crane_main.mdl",
	themeMapName = "crane",
	keyValues = {
		limitview =	0,
	},
	customProperties = {
		vehicleType = "crane",
		componentListName = "components_crane",
		bodygroups = {
			{
				name = "hook_magnet",
				meshId = 1,
			},
		},
		denyToolReload = denyToolReload,
	},
})

return true


