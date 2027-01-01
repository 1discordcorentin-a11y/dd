-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/ch_fire_system/shared/config/ch_fire_truck_config.lua
CH_FireSystem.Trucks = CH_FireSystem.Trucks or {}

-- Default Firetrucks
CH_FireSystem.Trucks[ "FIRETRUCK_EOneLadder" ] = { 
	Name = "E-One Cyclone II Ladder",
	Description = "Realistic E-One Ladder firetruck for the fire fighter team.",
	Class = "prop_vehicle_jeep", -- Set to simfphys class OR prop_vehicle_jeep if it's a regular vehicle
	Model = "models/perrynsvehicles/pierce_arrow_xt/pierce_arrow_xt.mdl",
	Script = "scripts/vehicles/perryn/pierce_arrow_xt.txt",
	Health = 200,
	VehicleSkin = 0,
	AllowedTeamNames = {
		["Fire Fighter"] = true,
	},
	ULXRanksAllowed = {
		["user"] = true,
		["admin"] = true,
		["superadmin"] = true,
	},
}

CH_FireSystem.Trucks[ "FIRETRUCK_HeavyRescue" ] = { 
	Name = "Heavy Rescue Firetruck",
	Description = "Heavy rescue firetruck specifically for large tasks and only for the chief.",
	Class = "prop_vehicle_jeep", -- Set to simfphys class OR prop_vehicle_jeep if it's a regular vehicle
	Model = "models/perrynsvehicles/rescue_truck/rescue_truck.mdl",
	Script = "scripts/vehicles/perryn/rescue_truck.txt",
	Health = 200,
	VehicleSkin = 0,
	AllowedTeamNames = {
		["Fire Fighter Chief"] = true,
		["Fire Fighter"] = true,
		["Fire Fighter Guy"] = true,
	},
	ULXRanksAllowed = {
		["user"] = true,
		["admin"] = true,
		["superadmin"] = true,
	},
}

-- Looking for more fire trucks? I have pre-configured more fire trucks.
-- You can find the codes here: https://www.gmodstore.com/help/addon/firesystem/adding-firetrucks
