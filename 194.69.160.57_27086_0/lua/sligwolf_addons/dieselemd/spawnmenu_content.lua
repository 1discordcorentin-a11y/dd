-- oink.industries
-- lua source: lua/sligwolf_addons/dieselemd/spawnmenu_content.lua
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

	SLIGWOLF_ADDON:AddVehicle("sligwolf_dieselemd_sd402_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "SD-40-2 EMD - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/dieselemd/sd402/class_regular/sd402_main.mdl",
		themeMapName = "train",
		keyValues = {
			limitview =	0,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "train",
			componentListName = "components_train",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_dieselemd",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_dieselemd_sd402_bogie_01_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "SD-40-2 EMD Bogie - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/dieselemd/sd402/gauge_phx/sd402_bogie_phx_main.mdl",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "bogie",
			componentListName = "components_bogie",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_dieselemd_bogie_01",
			trainSizeMin = -100,
			trainSizeMax = 150,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_dieselemd_sd402_bogie_02_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "SD-40-2 EMD Bogie - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/dieselemd/sd402/gauge_phx/sd402_bogie_no_coupler_phx_main.mdl",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "bogie",
			componentListName = "components_bogie",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_dieselemd_bogie_02",
			trainSizeMin = -100,
			trainSizeMax = 100,
		},
	})
end

return true


