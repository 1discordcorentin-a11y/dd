-- oink.industries
-- lua source: lua/sligwolf_addons/cranetrain/spawnmenu_content.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local LIBRail = SligWolf_Addons.Rail

local denyToolReload = {
	"weld",
	"ballsocket_adv",
	"ballsocket",
	"remover",
}

local thirdpersonOffset = {
	originOffset = Vector(23, 0, 12),
}

local spawnOffset = {
	main = {
		pos = Vector(0, 0, 4),
	},
}

local gauges = {
	LIBRail.TRAIN_GAUGE_PHX,
	-- LIBRail.TRAIN_GAUGE_RSG,
}

SLIGWOLF_ADDON:AddSpawnMenuItemAddonCategory("vehicle", "Trains", {
	icon = "icon16/car.png",
	order = 1000,
})
for _, gaugeName in ipairs(gauges) do
	local gauge = LIBRail.GetGaugeByName(gaugeName)
	local header = gauge.title
	local titleShort = gauge.titleShort

	SLIGWOLF_ADDON:AddVehicle("sligwolf_cranetrain_ca14_train_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "CA-14 Train - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/cranetrain/ca14/train/gauge_phx/ca14_train_phx_main.mdl",
		themeMapName = "train",
		thirdperson = thirdpersonOffset,
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "train",
			componentListName = "components_train",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_cranetrain_ca14_train",
			trainSizeMin = -190,
			trainSizeMax = 190,
		},
	})
end

SLIGWOLF_ADDON:AddVehicle("sligwolf_cranetrain_crane_hook", "scripts/vehicles/prisoner_pod.txt", {
	header = "Crane",
	title = "Crane - Hook",
	class = "prop_vehicle_prisoner_pod",
	model = "models/sligwolf/cranetrain/ca14/crane/ca14_crane_main.mdl",
	themeMapName = "crane",
	keyValues = {
		limitview =	0,
	},
	spawnOffsets = spawnOffset,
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

SLIGWOLF_ADDON:AddVehicle("sligwolf_cranetrain_crane_magnet", "scripts/vehicles/prisoner_pod.txt", {
	header = "Crane",
	title = "Crane - Magnet",
	class = "prop_vehicle_prisoner_pod",
	model = "models/sligwolf/cranetrain/ca14/crane/ca14_crane_main.mdl",
	themeMapName = "crane",
	keyValues = {
		limitview =	0,
	},
	spawnOffsets = spawnOffset,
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


