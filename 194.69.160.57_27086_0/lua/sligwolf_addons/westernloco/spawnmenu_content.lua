-- oink.industries
-- lua source: lua/sligwolf_addons/westernloco/spawnmenu_content.lua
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

local thirdpersonLoco = {
	originOffset = Vector(-30.5, 100, 0),
}

local thirdpersonBraker = {
	originOffset = Vector(14, 57, 0),
}

local spawnOffsets = {
	main = {
		pos = Vector(0, 0, 4),
	},
}

local function NormalPosture(vehicle, ply)
	return ply:SelectWeightedSequence(ACT_HL2MP_IDLE)
end

SLIGWOLF_ADDON:AddSpawnMenuItemAddonCategory("vehicle", "Trains", {
	icon = "icon16/car.png",
	order = 1000,
})

local gauges = {
	LIBRail.TRAIN_GAUGE_PHX,
	-- LIBRail.TRAIN_GAUGE_RSG,
}

for _, gaugeName in ipairs(gauges) do
	local gauge = LIBRail.GetGaugeByName(gaugeName)
	local header = gauge.title
	local titleShort = gauge.titleShort

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl26_loco_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-26 Loco - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl26/train/gauge_phx/wl26_train_phx_main.mdl",
		--model = string.format("models/sligwolf/westernloco/wl26/train/%s/wl26_train_%s_main.mdl", gaugeName, gaugeName),
		themeMapName = "train26",
		members = {
			HandleAnimation = NormalPosture,
		},
		keyValues = {
			limitview = 0,
		},
		spawnOffsets = spawnOffsets,
		thirdperson = thirdpersonLoco,
		customProperties = {
			vehicleType = "train",
			componentListName = "components_wl26_train",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl26_loco",
			trainSizeMin = -410,
			trainSizeMax = 260,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl26_loco_wfc_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-26 Loco (Front coupler) - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl26/train/gauge_phx/wl26_train_wfc_phx_main.mdl",
		themeMapName = "train26",
		members = {
			HandleAnimation = NormalPosture,
		},
		keyValues = {
			limitview = 0,
		},
		spawnOffsets = spawnOffsets,
		thirdperson = thirdpersonLoco,
		customProperties = {
			vehicleType = "train",
			componentListName = "components_wl26_train",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl26_loco_wc",
			trainSizeMin = -410,
			trainSizeMax = 260,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl13_loco_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-13 Loco - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl13/train/gauge_phx/wl13_train_phx_main.mdl",
		themeMapName = "train13",
		keyValues = {
			limitview = 0,
		},
		spawnOffsets = spawnOffsets,
		thirdperson = thirdpersonLoco,
		customProperties = {
			vehicleType = "train",
			componentListName = "components_wl13_train",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl13_loco",
			trainSizeMin = -210,
			trainSizeMax = 210,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl13_loco_wfc_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-13 Loco (Front coupler) - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl13/train/gauge_phx/wl13_train_wfc_phx_main.mdl",
		themeMapName = "train13",
		keyValues = {
			limitview = 0,
		},
		spawnOffsets = spawnOffsets,
		thirdperson = thirdpersonLoco,
		customProperties = {
			vehicleType = "train",
			componentListName = "components_wl13_train",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl13_loco_wc",
			trainSizeMin = -210,
			trainSizeMax = 210,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl13_tender_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-13 Tender - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl13/wagon/tender/gauge_phx/wl13_wagon_tender_phx_main.mdl",
		themeMapName = "train13",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffsets,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_wl13_tender",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl13_tender",
			trainSizeMin = -140,
			trainSizeMax = 140,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl26_passenger_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-26 Passenger - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl26/wagon/passenger/class_regular/wl26_wagon_passenger_regular_main.mdl",
		themeMapName = "wagon",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffsets,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_wl26_passenger",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl26_passenger",
			trainSizeMin = -310,
			trainSizeMax = 310,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl26_combined_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-26 Combined - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl26/wagon/combined/class_regular/wl26_wagon_combined_regular_main.mdl",
		themeMapName = "wagon",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffsets,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_wl26_combined",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl26_combined",
			trainSizeMin = -310,
			trainSizeMax = 310,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl26_luggage_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-26 Luggage - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl26/wagon/luggage/class_regular/wl26_wagon_luggage_regular_main.mdl",
		themeMapName = "wagon",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffsets,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_wl26_luggage",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl26_luggage",
			trainSizeMin = -310,
			trainSizeMax = 310,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl26_caboose_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-26 Caboose - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl26/wagon/caboose/class_regular/wl26_wagon_caboose_regular_main.mdl",
		themeMapName = "wagon",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffsets,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_wl26_caboose",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl26_caboose",
			trainSizeMin = -220,
			trainSizeMax = 220,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl13_passenger_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-13 Passenger - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl13/wagon/passenger/gauge_phx/wl13_wagon_passenger_phx_main.mdl",
		themeMapName = "wagon",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffsets,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_wl13_passenger",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl13_passenger",
			trainSizeMin = -190,
			trainSizeMax = 190,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl13_brake_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-13 Caboose - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl13/wagon/braker/gauge_phx/wl13_wagon_braker_phx_main.mdl",
		themeMapName = "wagon",
		keyValues = {
			limitview = 0,
		},
		spawnOffsets = spawnOffsets,
		thirdperson = thirdpersonBraker,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_wl13_escort",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl13_brake",
			trainSizeMin = -190,
			trainSizeMax = 190,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl13_gondola_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-13 Gondola - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl13/wagon/gondola/gauge_phx/wl13_wagon_gondola_phx_main.mdl",
		themeMapName = "wagon",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffsets,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_wl13_wagon",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl13_gondola",
			trainSizeMin = -190,
			trainSizeMax = 190,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl13_flat_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-13 Flatbed - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl13/wagon/flatbed/gauge_phx/wl13_wagon_flatbed_phx_main.mdl",
		themeMapName = "wagon",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffsets,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_wl13_wagon",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl13_flat",
			trainSizeMin = -190,
			trainSizeMax = 190,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl26_bogie_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-26 Bogie - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl26/train/gauge_phx/wl26_train_bogie_phx_main.mdl",
		themeMapName = "bogie",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffsets,
		customProperties = {
			vehicleType = "bogie",
			componentListName = "components_wl26_train_bogie",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl26_bogie",
			trainSizeMin = -70,
			trainSizeMax = 70,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl26_bogie_wfc_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-26 Bogie (Front coupler) - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl26/train/gauge_phx/wl26_train_bogie_wfc_phx_main.mdl",
		themeMapName = "bogie",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffsets,
		customProperties = {
			vehicleType = "bogie",
			componentListName = "components_wl26_train_bogie_wc",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl26_bogie_wc",
			trainSizeMin = -70,
			trainSizeMax = 140,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_westernloco_wl26_wagon_bogie_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "WL-26 Wagon Bogie - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/westernloco/wl26/wagon/shared/gauge_phx/wl26_wagon_bogie_phx_main.mdl",
		themeMapName = "bogie",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffsets,
		customProperties = {
			vehicleType = "bogie",
			componentListName = "components_wl26_wagon_bogie",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_westernloco_wl26_wagon_bogie",
			trainSizeMin = -70,
			trainSizeMax = 130,
		},
	})
end

return true


