-- oink.industries
-- lua source: addons/ch_bitminers/lua/ch_bitminers_2/shared/sh_config.lua
CH_Bitminers = CH_Bitminers or {}
CH_Bitminers.Config = CH_Bitminers.Config or {}
CH_Bitminers.Design = CH_Bitminers.Design or {}

--[[
	Language Config
	Available languages: English: en - Danish: da - German: de - Polish: pl - Russian: ru - Spanish: es - French: fr - Portuguese: pt - Chinese: cn - Turkish: tr
--]]
CH_Bitminers.Config.Language = "fr" -- Set the language of the script.

--[[
	General
--]]
CH_Bitminers.Config.NotificationTime = 6 -- How long should a notification appear for?
CH_Bitminers.Config.DistanceTo3D2D = 122500 -- How far away does 3d2d show? (squared units: 350 u)

CH_Bitminers.Config.DrawTitleOnUpgrades = false -- Should we draw titles above upgrades?
CH_Bitminers.Config.UpgradesTitleColor = Color( 52, 152, 219, 255 ) -- Color of the 3d2d titles.

--[[
	Bitminer Values
--]]
-- Valeur minée moyenne par heure pour chaque nombre de modules, au cours du cycle.
CH_Bitminers.Config.ShelfHourlyValueByModules = {
    [1] = 33333,
    [2] = 65000,
    [3] = 100000,
    [4] = 140000,
    [5] = 185000,
    [6] = 235000,
    [7] = 290000,
    [8] = 350000,
    [9] = 415000,
    [10] = 485000,
    [11] = 560000,
    [12] = 640000,
    [13] = 725000,
    [14] = 815000,
    [15] = 905000,
    [16] = 1000000,
}

CH_Bitminers.Config.BitcoinRate = 6808 -- 1 bitcoin equals how much cash? (1 bitcoin = 6808)
CH_Bitminers.Config.RateRandomizeInterval = 300 -- Seconds between bitcoin rate is changed.
CH_Bitminers.Config.RateUpdateInterval = 20 -- This is the maximum adjust rate per interval. It will randomize the change between -20 to +20. So it can either go down or up, but maximum 20 either way.
CH_Bitminers.Config.MinBitcoinRate = 4000 -- The lowest the bitcoin rate can hit.
CH_Bitminers.Config.MaxBitcoinRate = 20000 -- The maximum the bitcoin rate can go to.

CH_Bitminers.Config.NotifyPlayersChatRateUpdate = true -- Should all players be notified in chat when the bitcoin rate updates?

-- CH_Bitminers.Config.MineMoneyInterval[[AMOUNT OF MINERS] = INTERVAL BETWEEN MINING MONEY
-- Here it illustrates that having 1 miner will take 15 seconds before it mines bitcoins. The more miners, the less interval.
CH_Bitminers.Config.MineMoneyInterval = {
	[1] = 30,
	[2] = 28,
	[3] = 26,
	[4] = 24,
	[5] = 22,
	[6] = 20,
	[7] = 18,
	[8] = 16,
	[9] = 14,
	[10] = 12,
	[11] = 10,
	[12] = 8,
	[13] = 6,
	[14] = 4,
	[15] = 2,
	[16] = 1,
}

--[[
	Removing Entities
--]]
CH_Bitminers.Config.RemoveEntsOnDC = true -- Should bitminer entities be removed once a player disconnects?
CH_Bitminers.Config.RemoveEntsOnTeamChange = true -- Should bitminer entities be removed when a player changes his job?

--[[
	Bitminer Shelf
--]]
CH_Bitminers.Config.DefaultBitcoinsMinedPer = 0.015 -- Amount of bitcoins mined on each interval by default (any rank that is not in the table below will fallback to this.

CH_Bitminers.Config.BitcoinsMinedPer = { -- How many bitcoins are mined on each interval based on their usergroup.
	["owner"] = 0.04,
	["superadmin"] = 0.035,
	["admin"] = 0.03,
	["gold_member"] = 0.025,
	["vip"] = 0.02,
}

CH_Bitminers.Config.MaxBitcoinsMined = 500 -- How many bitcoins can a bitminer maximum contain
CH_Bitminers.Config.WattsRequiredPerMiner = 300 -- Amount of watts required per miner in order to properly mine bitcoins most optimal

CH_Bitminers.Config.ShelfHealth = 150 -- Amount of health before it destroys.
CH_Bitminers.Config.ShelfStartTemperature = 0 -- Temperature the shelf spawns with.

CH_Bitminers.Config.ShelfExplosion = true -- Should the shelf cause an explosion if it takes too much damage or overheats?

CH_Bitminers.Config.EnableShelfMiningSound = true -- Enable the shelf mining sounds?

CH_Bitminers.Config.EnableEjectingBitminers = true -- Should ejecting bitminers be enabled or disabled?

CH_Bitminers.Config.ShelfSoundLevel = 60 -- Determines how far sounds from bitminer shelf can reach?

--[[
	Bitminer Laptop
--]]
CH_Bitminers.Config.EnableLaptopMiningSound = true -- Enable the laptop mining sounds?

CH_Bitminers.Config.LaptopStartTemperature = 0 -- Temperature the laptop spawns with.
CH_Bitminers.Config.LaptopTemperatureInterval = 60 -- Interval between updating temperature on laptop in seconds
CH_Bitminers.Config.LaptopTempAdjust = { 0.5, 2 } -- Random amount temperature is adjusted on the laptop (up or down)
CH_Bitminers.Config.LaptopTempIncreaseChance = 60 -- Whats the chance of increasing the temperature? (remaining chance will go towards decreasing)
CH_Bitminers.Config.LaptopOverheatTemperature = 80 -- Temp at which the laptop starts overheating and takes damage.

CH_Bitminers.Config.LaptopBatteryInterval = 10 -- How often do we drain battery capacity on the laptop when mining?
CH_Bitminers.Config.LaptopBatteryCriticalLevel = 20 -- Below this battery capacity it will start to decrease health
CH_Bitminers.Config.LaptopBatteryBaseDrainRate = { 0.01, 0.03 } -- Base battery capacity drained (even when not on)
CH_Bitminers.Config.LaptopBatteryMiningDrainRate = { 0.03, 0.06 } -- Increased battery capacity drained when mining (added on top of base drain rate)

CH_Bitminers.Config.LaptopMaxBitcoinsMined = 15 -- How many bitcoins can a bitminer laptop maximum contain

CH_Bitminers.Config.DefaultLaptopMineIntervals = 15 -- Interval for mining bitcoins on a laptop by default
CH_Bitminers.Config.LaptopMineIntervals = { -- Intervals based on the players rank
	["superadmin"] = 7,
	["admin"] = 9,
	["gold_member"] = 12,
	["vip"] = 13,
}

CH_Bitminers.Config.LaptopDefaultBitcoinsMinedPer = 0.015 -- Amount of bitcoins mined on each interval by default (any rank that is not in the table below will fallback to this.
CH_Bitminers.Config.LaptopBitcoinsMinedPer = { -- How many bitcoins are mined on each interval based on their usergroup.
	["superadmin"] = 0.035,
	["admin"] = 0.03,
	["gold_member"] = 0.025,
	["vip"] = 0.02,
}

CH_Bitminers.Config.LaptopConsoleUpdateInterval = { 1, 10 } -- How fast does the console on the laptop print new mining log? In seconds.
CH_Bitminers.Config.LaptopSoundLevel = 50 -- Determines how far sounds from bitminer laptop can reach?

--[[
	Shelf Stress System
--]]
CH_Bitminers.Config.EnableStressSystem = true -- Should the stress system be enabled?

CH_Bitminers.Config.TempToStartStress = 70 -- Temperature above this level will start to stress the miners
CH_Bitminers.Config.LoadToStartStress = 0.7 -- Load above this level will start to stress the miners

CH_Bitminers.Config.ChanceToStress = 40 -- What is the chance that a tick cases it to stress and add a "stress point".
CH_Bitminers.Config.BurnoutStressPointMax = 5 -- How many stress points before 1 miner burns out?
CH_Bitminers.Config.StressCheckInterval = { 5, 15 } -- How often do we check if shelf is stressed?

--[[
	Fuel Canisters
--]]
CH_Bitminers.Config.FuelCanAmount = { -- Amount of fuel the small canister contains (max is 100)
	["Small"] = 50,
	["Medium"] = 75,
	["Large"] = 100,
}

--[[
	Power Sources
--]]
CH_Bitminers.Config.PowerSources = {
	["Generator"] = {
		WattsInterval = 3, -- Every x seconds watts are generated
		WattsGenerated = { 50, 90 }, -- Randomized amount of watts generated
		MaxWatts = 2450, -- Maximum amount of watts this power source can generate
		
		Health = 150, -- How much health does it have
		Explosion = true, -- Will destroying it cause an explosion?
		
		FuelConsumptionInterval = 7, -- Every x second the generator will consume a random amount of fuel
		FuelConsumptionAmount = { 2, 4 }, -- Randomized amount of fuel it consumes
		
		GeneratorSmokeEffect = true, -- Will the generator emit a smoke effect?
		FuelGeneratorSoundLevel = 75, -- Sound level of the fuel generator when powered on. (0 = muted)
	},
	["SolarPanel"] = {
		WattsInterval = 4, -- Every x seconds watts are generated
		WattsGenerated = { 80, 120 }, -- Randomized amount of watts generated
		MaxWatts = 4900, -- Maximum amount of watts this power source can generate
		
		Health = 100, -- How much health does it have
		Explosion = true, -- Will destroying it cause an explosion?
		
		EnableSolarDirt = true, -- Should the dirt system be enabled or disabled?
		DirtInterval = 30, -- Amount of seconds between generating more dirt on the solar panel.
		DirtAmount = { 2, 4 }, -- Randomized amount of dirt it generates
	},
	["RTG"] = {
		WattsInterval = 5, -- Every x seconds watts are generated
		WattsGenerated = { 100, 150 }, -- Randomized amount of watts generated
		MaxWatts = 7350, -- Maximum amount of watts this power source can generate
		
		Health = 300, -- How much health does it have
		Explosion = true, -- Will destroying it cause an explosion?
		
		Radiation = true, -- Enable/disable the damage dealt by radiation.
		RadiationDamageOwnerOnly = false, -- If enabled, should the radiation only damage the owner of the RTG? false = damage everyone, true = owner only
		
		RadiationInterval = 5, -- Amount of seconds between giving damage to players nearby.
		RadiationDistance = 50000, -- Distance from players to RGT before doing damage.
		
		EmitRadiationSound = true, -- Should the random radiation sounds be emitted from the RTG?
	},
	["WindTurbine"] = {
		WattsInterval = 5, -- Every x seconds watts are generated
		WattsGenerated = { 50, 75 }, -- Randomized amount of watts generated (remember the wind multiplier variable increases this)
		MaxWatts = 4900, -- Maximum amount of watts this power source can generate
		
		WindWattsMultiplier = 25, -- Add up to 25 percent more to the watts based on the wind level (wind level is 0-100). So at 100 it will add 25% more to the WattsGenerated value
		WindChangeInterval = { 300, 600 }, -- How often does the wind change
		GustChance = 5, -- 5% chance of a gust event that temporarily spike the wind speed.
		GustStrength = { 20, 50 }, -- How much extra wind?
		GustDuration = { 30, 60 }, -- The duration of the gust
		TurbineSpinSpeed = 2, -- This is the maximum spin speed. So at 100% winds the spin speed is 2. Lower to make it slower, increase to make it faster.
		
		WindTurbineSounds = true, -- Enable wind sounds?
		WindGustSounds = true, -- Enable gust effect sounds?
		
		Health = 300, -- How much health does it have
		Explosion = true, -- Will destroying it cause an explosion?
		
		Draw3D2DText = true, -- Should we draw the wind % and watts generated on the side of the wind turbine?
	},
	["PowerCombiner"] = {
		WattsInterval = 5, -- Every x seconds watts are moved through the combiner to connected shelf
		
		Health = 100, -- How much health does it have
		Explosion = true, -- Will destroying it cause an explosion?
		
		AllowWirelessConnectors = false, -- Will the wireless connector connect to the power combiner?
	},
	
}

--[[
	Watts Decrease System
--]]
CH_Bitminers.Config.WattsDecreaseInterval = 5 -- Every 5th second it will decrease the watts if not powered/plugged in with a cable.
CH_Bitminers.Config.DecreaseAmountMin = 20 -- Minimum amount decreased every 5th second.
CH_Bitminers.Config.DecreaseAmountMax = 40 -- Minimum amount decreased every 5th second.

--[[
	Power Cable
--]]
CH_Bitminers.Config.CableRopeLenght = 100 -- Lenght of the rope between the two ends of the power cable.
CH_Bitminers.Config.CableRopeColor = Color( 255, 255, 255, 255 ) -- Sets the color of the rope. Default is just white (no color)

CH_Bitminers.Config.WirelessPluggedColor = Color( 0, 255, 0, 255 ) -- Sets the color of the wireless connector when connected/plugged

CH_Bitminers.Config.WirelessUnpluggedColor = Color( 255, 0, 0, 255 ) -- Sets the color of the wireless connector when connected/plugged

CH_Bitminers.Config.WirelessMaximumRange = 225000 -- The maximum distance between the wireless connectors before they automatically disconnect. 0 = disable it and have no max range

--[[
	Cooling System & Upgrades
--]]
CH_Bitminers.Config.TemperatureInterval = 2 -- Interval between updating temperature on miners in seconds
CH_Bitminers.Config.TempToAddPerMiner = 0.11 -- Temperature added per miner on the shelf.

CH_Bitminers.Config.TempToTakePerCooling = 0.21 -- Temperature removed from shelf per cooling upgrade installed.
CH_Bitminers.Config.TempToTakeWhenOff = 0.5 -- Temperature to remove every interval if the shelf is turned off.

CH_Bitminers.Config.OverheatTemperature = 100 -- When will the shelf start to overheat?

--[[
	Donator Features
--]]
CH_Bitminers.Config.MaxBitminersInstalled = { -- How many miners can the player install in their shelf? If their rank is not here it will default to 16 (full shelf)
	["vip"] = 16,
	["gold_member"] = 16,
	["admin"] = 16,
	["superadmin"] = 16,
	["owner"] = 16,
}

--[[
	Mute Upgrade
--]]
CH_Bitminers.Config.DecibelDecreaseAmount = { -- The decibel decrease per level? You can add/remove as you wish. By default it takes 10 decibels per upgrades (with 5 levels)
	[1] = 10,
	[2] = 10,
	[3] = 10,
	[4] = 10,
	[5] = 10,
}

--[[
	Sell Bitminer
--]]
CH_Bitminers.Config.EnableBitminerSell = true -- Should players be able to sell off their bitminer shelf and laptop?
CH_Bitminers.Config.BitminerSellMinimumWorth = 500 -- Minimum worth in order to sell bitminer

CH_Bitminers.Config.BitminerSellPercentage = 50 -- The percentage they get for selling back the bitminer (percentage of the shelf or laptop itself)
CH_Bitminers.Config.BitminerHealthFactor = 0.5 -- How much does health effect the final sell price? 0 for no effect, 1 to scale fully with health (for example if you set it to 1 (max) then 50% health equals 50% price)

CH_Bitminers.Config.BitminerSellUpgradesWorth = { -- How much the upgrades are worth in sell price
	["Miner"] = 125, -- A single miners worth
	["RGB"] = 350, -- RGB upgrade
	["Alarm"] = 225, -- Alarm upgrade
	["UPS"] = 175, -- Power supply
	["Cooling1"] = 750, -- Level 1 cooling
	["Cooling2"] = 1300, -- Level 2 cooling
	["Cooling3"] = 1750, -- Level 3 cooling
	["Mute"] = 50, -- Per mute level
}
	

--[[
	Health Options (Additional)
--]]
CH_Bitminers.Config.PowerCableHealth  = 50
CH_Bitminers.Config.FuelCanisterHealth = 75
CH_Bitminers.Config.CoolingUpgradesHealth = 100
CH_Bitminers.Config.SingleMinerHealth = 100
CH_Bitminers.Config.RGBUpgradeHealth = 75
CH_Bitminers.Config.UPSUpgradeHealth = 75
CH_Bitminers.Config.DirtCleaning = 50
CH_Bitminers.Config.AlarmUpgradeHealth = 30
CH_Bitminers.Config.LaptopHealth = 30
CH_Bitminers.Config.MuteUpgradeHealth = 50
CH_Bitminers.Config.LaptopBatteryHealth = 50
CH_Bitminers.Config.RepairKitHealth = 50

--[[
	3RD PARTY SUPPORT
--]]
CH_Bitminers.Config.EnableStormFox2Support = false -- Should we enable support for StormFox2 (for the wind turbine) https://github.com/Nak2/StormFox2
CH_Bitminers.Config.CreateFireOnExplode = false -- ONLY WORKS WITH MY FIRE SYSTEM https://www.gmodstore.com/market/view/302

CH_Bitminers.Config.WithdrawXPAmount = 400 -- Amount of XP to receive when exchanging bitcoins.
CH_Bitminers.Config.InstallRGBXPAmount = 200 -- Amount of XP to receive when installing RGB upgrade on bitminer shelf.

CH_Bitminers.Config.EnableMinersLevelRestriction = false -- Should the below table be enabled?
CH_Bitminers.Config.RestrictMinersToLevels = { -- 1-4 miners require level 1. 5-8 miners requires level 5. 9-12 miners requires level 15.
	[1] = 1,
	[2] = 1,
	[3] = 1,
	[4] = 1,
	[5] = 5,
	[6] = 5,
	[7] = 5,
	[8] = 5,
	[9] = 10,
	[10] = 10,
	[11] = 10,
	[12] = 10,
	[13] = 15,
	[14] = 15,
	[15] = 15,
	[16] = 15,
}

--[[
	Bitminer Entities
	NOT NECESSARY TO EDIT THIS
--]]
CH_Bitminers.ListOfEntities = {
	["ch_bitminer_power_cable"] = true,
	["ch_bitminer_power_cable_end"] = true,
	["ch_bitminer_power_wireless_cable"] = true,
	["ch_bitminer_power_wireless_cable_end"] = true,
	["ch_bitminer_power_combiner"] = true,
	["ch_bitminer_power_generator"] = true,
	["ch_bitminer_power_generator_fuel_small"] = true,
	["ch_bitminer_power_generator_fuel_medium"] = true,
	["ch_bitminer_power_generator_fuel_large"] = true,
	["ch_bitminer_power_rtg"] = true,
	["ch_bitminer_power_solar"] = true,
	["ch_bitminer_power_windturbine"] = true,
	["ch_bitminer_shelf"] = true,
	["ch_bitminer_laptop"] = true,
	["ch_bitminer_upgrade_clean_dirt"] = true,
	["ch_bitminer_upgrade_cooling1"] = true,
	["ch_bitminer_upgrade_cooling2"] = true,
	["ch_bitminer_upgrade_cooling3"] = true,
	["ch_bitminer_upgrade_miner"] = true,
	["ch_bitminer_upgrade_rgb"] = true,
	["ch_bitminer_upgrade_ups"] = true,
	["ch_bitminer_upgrade_alarm"] = true,
	["ch_bitminer_upgrade_upgrade"] = true,
	["ch_bitminer_upgrade_mute"] = true,
	["ch_bitminer_upgrade_repair"] = true,
	["ch_bitminer_antivirus_usb"] = true, -- from dlc
	["ch_bitminer_hacking_usb"] = true, -- from dlc
}

CH_Bitminers.PowerSourceEntities = {
	["ch_bitminer_power_generator"] = true,
	["ch_bitminer_power_rtg"] = true,
	["ch_bitminer_power_solar"] = true,
	["ch_bitminer_power_windturbine"] = true,
}
