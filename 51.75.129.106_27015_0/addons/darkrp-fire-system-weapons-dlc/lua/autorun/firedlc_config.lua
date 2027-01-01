-- oink.industries
-- lua source: addons/darkrp-fire-system-weapons-dlc/lua/autorun/firedlc_config.lua
CH_FIRE_WeaponsDLC = CH_FIRE_WeaponsDLC or {}
CH_FIRE_WeaponsDLC.Config = CH_FIRE_WeaponsDLC.Config or {}

CH_FIRE_WeaponsDLC.Config.FireTruckAllowedModels = { -- This is not neccesary to configure, but if you use another car dealer to spawn firetrucks then it is! Always use lowercase!
	["models/perrynsvehicles/pierce_arrow_xt/pierce_arrow_xt.mdl"] = true,
	["models/perrynsvehicles/rescue_truck/rescue_truck.mdl"] = true,
	["models/sickness/truckfire.mdl"] = true,
}

CH_FIRE_WeaponsDLC.Config.FireHoseDistance = 600000

CH_FIRE_WeaponsDLC.Config.GasTankHealth = 150

-- How many fires should the gas tank create when blown up? This is randomized.
CH_FIRE_WeaponsDLC.Config.GasTankFiresMin = 4
CH_FIRE_WeaponsDLC.Config.GasTankFiresMax = 8

-- How many fires should the incendiary grenade spawn when blown up/hits the ground? This is randomized.
CH_FIRE_WeaponsDLC.Config.IndendiaryFiresMin = 2
CH_FIRE_WeaponsDLC.Config.IndendiaryFiresMax = 6
