-- oink.industries
-- lua source: lua/sligwolf_addons/metrotrain/spawnmenu_content.lua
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
	dupe = {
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

	SLIGWOLF_ADDON:AddVehicle("sligwolf_metrotrain_br483_front_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "BR 483 Front - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/metrotrain/br483/class_regular/br483_front_regular_main.mdl",
		themeMapName = "train",
		keyValues = {
			limitview =	0,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "train",
			vehicleAffiliation = "front",
			componentListName = "components_front",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_metrotrain_br483_front",
			trainSizeMin = -70,
			trainSizeMax = 690,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_metrotrain_br483_middle_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "BR 483 Middle - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/metrotrain/br483/class_regular/br483_middle_regular_main.mdl",
		themeMapName = "train",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "train",
			vehicleAffiliation = "middle",
			componentListName = "components_middle",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_metrotrain_br483_middle",
			trainSizeMin = -70,
			trainSizeMax = 690,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_metrotrain_br483_back_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "BR 483 Rear - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/metrotrain/br483/class_regular/br483_back_regular_main.mdl",
		themeMapName = "train",
		keyValues = {
			limitview =	0,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "train",
			vehicleAffiliation = "back",
			componentListName = "components_back",
			denyToolReload = denyToolReload,
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_metrotrain_br483_back",
			trainSizeMin = -70,
			trainSizeMax = 690,
		},
	})

	SLIGWOLF_ADDON:AddVehicle("sligwolf_metrotrain_br483_bogie_" .. gaugeName, "scripts/vehicles/prisoner_pod.txt", {
		header = header,
		title = "BR 483 Bogie - " .. titleShort,
		class = "prop_vehicle_prisoner_pod",
		model = "models/sligwolf/metrotrain/br483/gauge_phx/br483_bogie_phx_main.mdl",
		keyValues = {
			vehiclelocked =	1,
		},
		spawnOffsets = spawnOffset,
		customProperties = {
			vehicleType = "bogie",
			componentListName = "components_bogie",
		},
		trainOptions = {
			gauge = gaugeName,
			spawnnameNoGauge = "sligwolf_metrotrain_br483_bogie",
			trainSizeMin = -65,
			trainSizeMax = 65,
		},
	})
end

return true


