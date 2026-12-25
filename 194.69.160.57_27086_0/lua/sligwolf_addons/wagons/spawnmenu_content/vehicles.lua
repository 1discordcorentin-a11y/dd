-- oink.industries
-- lua source: lua/sligwolf_addons/wagons/spawnmenu_content/vehicles.lua
AddCSLuaFile()
local SligWolf_Addons = SligWolf_Addons

if not SLIGWOLF_ADDON then
	SligWolf_Addons.AutoLoadAddon()
	return
end

local LIBRail = SligWolf_Addons.Rail

local denyToolReload = {
	"weld",
	"axis",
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

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_pass_small_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Passenger S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/passenger/class_regular/w25_passenger_small_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_passenger_short",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_pass_small",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_pass_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Passenger M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/passenger/class_regular/w25_passenger_medium_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_passenger_medium",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_pass_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_pass_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Passenger L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/passenger/class_regular/w25_passenger_long_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_passenger_long",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_pass_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_pass_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Passenger M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/passenger/class_regular/w15_passenger_short_regular_main.mdl",
		themeMapName = "wagon_gen1",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc15_passenger_meduim",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_pass_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_pass_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Passenger L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/passenger/class_regular/w15_passenger_long_regular_main.mdl",
		themeMapName = "wagon_gen1",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc15_passenger_long",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_pass_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_box_small_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Box S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/boxcar/class_regular/w25_boxcar_small_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_boxcar_short",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_box_small",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_box_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Box M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/boxcar/class_regular/w25_boxcar_medium_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_boxcar",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_box_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_box_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Box L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/boxcar/class_regular/w25_boxcar_long_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_boxcar",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_box_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_box_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Box M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/boxcar/class_regular/w15_boxcar_short_regular_main.mdl",
		themeMapName = "wagon_gen1",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc15_boxcar",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_box_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_box_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Box L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/boxcar/class_regular/w15_boxcar_long_regular_main.mdl",
		themeMapName = "wagon_gen1",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc15_boxcar",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_box_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_gondola_small_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Gondola S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/gondola/class_regular/w25_gondola_small_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_normal_short",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_gondola_small",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_gondola_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Gondola M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/gondola/class_regular/w25_gondola_medium_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_normal",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_gondola_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_gondola_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Gondola L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/gondola/class_regular/w25_gondola_long_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_normal",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_gondola_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_gondola_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Gondola M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/gondola/class_regular/w15_gondola_short_regular_main.mdl",
		themeMapName = "wagon_gen1",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc15_normal",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_gondola_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_gondola_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Gondola L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/gondola/class_regular/w15_gondola_long_regular_main.mdl",
		themeMapName = "wagon_gen1",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc15_normal",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_gondola_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_flat_small_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Flat Bed S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/flatbed/class_regular/w25_flatbed_small_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_normal_short",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_flat_small",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_flat_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Flat Bed M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/flatbed/class_regular/w25_flatbed_medium_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_normal",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_flat_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_flat_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Flat Bed L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/flatbed/class_regular/w25_flatbed_long_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_normal",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_flat_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_flat_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Flat M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/flatbed/class_regular/w15_flatbed_short_regular_main.mdl",
		themeMapName = "wagon_gen1",
			keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc15_normal",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_flat_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_flat_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Flat L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/flatbed/class_regular/w15_flatbed_long_regular_main.mdl",
		themeMapName = "wagon_gen1",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc15_normal",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_flat_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_flat_small_spike_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Flat Spike S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/flatbed/class_regular/w25_flatbed_small_a_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_normal_short",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_flat_small_spike",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_flat_medium_spike_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Flat Spike M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/flatbed/class_regular/w25_flatbed_medium_a_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_normal",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_flat_medium_spike",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_flat_long_spike_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Flat Spike L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/flatbed/class_regular/w25_flatbed_long_a_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_normal",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_flat_long_spike",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_flat_small_tub_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Flat Tub S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/flatbed/class_regular/w25_flatbed_small_b_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_normal_short",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_flat_small_tub",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_flat_medium_tub_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Flat Tub M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/flatbed/class_regular/w25_flatbed_medium_b_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_normal",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_flat_medium_tub",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_flat_long_tub_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Flat Tub L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/flatbed/class_regular/w25_flatbed_long_b_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_normal",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_flat_long_tub",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_tank_small_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Tanker S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/tanker/class_regular/w25_tanker_small_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_tanker_short",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_tank_small",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_tank_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Tanker M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/tanker/class_regular/w25_tanker_medium_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_tanker",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_tank_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_tank_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Tanker L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/tanker/class_regular/w25_tanker_long_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_tanker",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_tank_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_tank_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Tank M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/tanker/class_regular/w15_tanker_short_regular_main.mdl",
		themeMapName = "wagon_gen1",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc15_tanker",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_tank_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_tank_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Tank L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/tanker/class_regular/w15_tanker_long_regular_main.mdl",
		themeMapName = "wagon_gen1",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc15_tanker",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_tank_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_car_small_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Car S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/cartransporter/class_regular/w25_cartransporter_small_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_cartransporter_short",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_car_small",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_car_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Car M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/cartransporter/class_regular/w25_cartransporter_medium_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_cartransporter",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_car_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_car_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Car L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/cartransporter/class_regular/w25_cartransporter_long_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_cartransporter",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_car_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_car_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Car M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/cartransporter/class_regular/w15_cartransporter_short_regular_main.mdl",
		themeMapName = "wagon_gen1",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc15_cartransporter",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_car_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_car_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Car L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/cartransporter/class_regular/w15_cartransporter_long_regular_main.mdl",
		themeMapName = "wagon_gen1",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc15_cartransporter",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_car_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_hopper_small_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Hopper S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/hopper/class_regular/w25_hopper_small_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_hopper_short",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_hopper_small",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_hopper_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Hopper M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/hopper/class_regular/w25_hopper_medium_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_hopper",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_hopper_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_hopper_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Hopper L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/hopper/class_regular/w25_hopper_long_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_hopper",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_hopper_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_tipper_small_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Tipper S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/tipper/class_regular/w25_tipper_small_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_tipper_short",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_tipper_small",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_tipper_medium_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Tipper M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/tipper/class_regular/w25_tipper_medium_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_tipper_medium",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_tipper_medium",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_tipper_long_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Tipper L - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/tipper/class_regular/w25_tipper_long_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_tipper_long",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_tipper_long",
			trainSizeMin = -340,
			trainSizeMax = 340,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_caboose_small_a_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Caboose S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/w25_caboose_small_a_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_caboose_small_a",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_caboose_small_a",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_caboose_small_b_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Caboose S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/w25_caboose_small_b_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_caboose_small_b",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_caboose_small_b",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_caboose_small_c_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Caboose S - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/w25_caboose_small_c_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_caboose_small_c",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_caboose_small_c",
			trainSizeMin = -200,
			trainSizeMax = 200,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_caboose_medium_a_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Caboose M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/w25_caboose_medium_a_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_caboose_medium_a",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_caboose_medium_a",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_caboose_medium_b_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Caboose M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/w25_caboose_medium_b_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_caboose_medium_b",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_caboose_medium_b",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_caboose_medium_c_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Caboose M - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/caboose/class_regular/w25_caboose_medium_c_regular_main.mdl",
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "wagon",
			componentListName = "components_tc25_caboose_medium_c",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_caboose_medium_c",
			trainSizeMin = -260,
			trainSizeMax = 260,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_bogie_double_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Bogie - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/shared/gauge_phx/w25_bogie_phx_main.mdl" ,
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "bogie",
			componentListName = "components_tc25_bogie_double",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_bogie_double",
			trainSizeMin = -70,
			trainSizeMax = 70,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_bogie_double_with_coupler_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Bogie - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/shared/gauge_phx/w25_bogie_with_coupler_phx_main.mdl" ,
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "bogie",
			componentListName = "components_tc25_bogie_double",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_bogie_double_with_coupler",
			trainSizeMin = -70,
			trainSizeMax = 100,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_bogie_single_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Bogie - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/shared/gauge_phx/w25_bogie_v2a_phx_main.mdl" ,
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "bogie",
			componentListName = "components_tc25_bogie_single",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_bogie_single",
			trainSizeMin = -70,
			trainSizeMax = 70,
		},
	})
	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc25_bogie_single_with_coupler_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-25 Bogie - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w25/shared/gauge_phx/w25_bogie_with_coupler_v2a_phx_main.mdl" ,
		themeMapName = "wagon_gen2",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "bogie",
			componentListName = "components_tc25_bogie_single",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc25_bogie_single_with_coupler",
			trainSizeMin = -70,
			trainSizeMax = 100,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_wagons_tc15_bogie_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "TC-15 Bogie - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/wagons/w15/shared/gauge_phx/w15_bogie_phx_main.mdl" ,
		themeMapName = "wagon_gen1",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "bogie",
			componentListName = "components_tc15_bogie_double",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_wagons_tc15_bogie",
			trainSizeMin = -70,
			trainSizeMax = 100,
		},
	})
end

return true


