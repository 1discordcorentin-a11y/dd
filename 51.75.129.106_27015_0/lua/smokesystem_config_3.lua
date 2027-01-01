-- oink.industries
-- lua source: lua/smokesystem_config.lua
SmokeCFG = {}
SmokeCFG.StrainDurations = {}
-- Main system configs
SmokeCFG.EnableLighterFlame = true				-- ONLY ENABLE IF YOUR SERVER HAS FASTDL! Otherwise, players will see a missing texture flame. It's downloaded to the client if you have fastDL automatically.

SmokeCFG.EnableServersideEffects = true			-- Should smoking give you extra health, buffed health, or more jump height?
SmokeCFG.EnableClientsideEffects = true			-- Should smoking give you effects at all? (Not sure why you'd disable this)
SmokeCFG.EnableDrugInformation = true			-- Should the weed icon with strain / drug information underneath be visible when you have a SWEP equipped?
SmokeCFG.CanPutMethPipeInAshtray = false		-- Should the meth pipe be able to be put on the ashtray? (clips outside the ashtray a little, also why would you put a meth pipe in an ashtray? To each their own.)

SmokeCFG.SkyWalkerJumpIncrement = 60			-- Amount of jump height to add with every toke of the Skywalker strain
SmokeCFG.SkyWalkerMaxJumpHeight = 600			-- Max jump height you can gain from smoking the Skywalker strain
SmokeCFG.MethHealthBuffIncrease = 0.05			-- (Must be a decimal!) The percentage of damage to negate from people smoking meth with every toke
SmokeCFG.MethMaxHealthBuff = 0.80				-- (Must be a decimal!) The maximum percent of damage that can be negated from people smoking meth (Must be a decimal)
SmokeCFG.MauiWowieHealthIncrement = 5			-- How much health the Maui Wowie strain adds to the player
SmokeCFG.MaxJointsOnAshtray = 12					-- The maximum amount of joints that can be put on any singular ashtray. 

SmokeCFG.GlobalEffectTimeEnabled = true			-- Set to true for the GlobalEffectTime to be the only one that matters, false for only individual strain times to matter.
SmokeCFG.GlobalEffectTime = 8					-- The overall time for effects to wear off, for every single strain variety. Set the above value to false to change them individually.
SmokeCFG.StrainDurations[1] = 45				-- Bubba Kush high duration 	(only applies if GlobalEffectTimeEnabled is set to false!)
SmokeCFG.StrainDurations[2] = 45				-- Luke Skywalker high duration (only applies if GlobalEffectTimeEnabled is set to false!)
SmokeCFG.StrainDurations[3] = 45				-- Maui Wowie high duration 	(only applies if GlobalEffectTimeEnabled is set to false!)
SmokeCFG.StrainDurations[4] = 45				-- OG Kush high duration 		(only applies if GlobalEffectTimeEnabled is set to false!)
SmokeCFG.StrainDurations[5] = 45				-- Pineapple express duration	(only applies if GlobalEffectTimeEnabled is set to false!)
SmokeCFG.StrainDurations[6] = 45				-- Cigarettes high duration 	(only applies if GlobalEffectTimeEnabled is set to false!)
SmokeCFG.StrainDurations[7] = 45				-- Meth high duration 			(only applies if GlobalEffectTimeEnabled is set to false!)

SmokeCFG.ResetEffectConCMD = "resetsmokes"		-- The console command to reset smoke effects. Will reset serverside and clientside effects.
SmokeCFG.ResetEffectChatCMD = "/resetsmokes"		-- The chat command to reset smoke effects. Will reset serverside and clientside effects.
-- DarkRP entity configs
SmokeCFG.BluntShipmentFormat = "Blunt - %s"		-- Format of the title of the Blunt shipments, %s will be the strain type.
SmokeCFG.NumOfBluntsPerShip = 10				-- The number of blunts per blunt shipment
SmokeCFG.PriceOfBluntShipment = 1000			-- The price to buy a shipment of blunts
SmokeCFG.AllowedBluntJobs = {}					-- Allowed jobs to buy shipments of blunts. Leave empty to make all jobs be able to buy blunts.

SmokeCFG.JointShipmentFormat = "Joint - %s" 	-- Format of the title of the Joint shipments, %s will be the strain type.
SmokeCFG.NumOfJointsPerShip = 10				-- The number of joints per joint shipment
SmokeCFG.PriceOfJointShipment = 1000			-- The price to buy a shipment of joints
SmokeCFG.AllowedJointJobs = {}					-- Allowed jobs to buy a shipment of joints. Leave empty to make all jobs able to buy joints.

SmokeCFG.CigShipmentName = "Cigarettes"			-- Name of the title of the shipments of cigarettes.
SmokeCFG.NumOfCigsPerShip = 10					-- The number of cigarettes per cigarette shipment
SmokeCFG.PriceOfCigsShipment = 1000				-- The price to buy a shipment of cigarettes
SmokeCFG.AllowedCigJobs = {}					-- Allowed jobs to buy a shipment of cigarettes. Leave empty to make all jobs able to buy cigarettes.

SmokeCFG.MethShipmentName = "Meth Pipes"		-- Name of the title of the shipments of meth pipes.
SmokeCFG.NumOfMethPipesPerShip = 10				-- The number of meth pipes per meth pipe shipment
SmokeCFG.PriceOfMethShipment = 1000				-- The price to buy a shipment of meth pipes
SmokeCFG.AllowedMethJobs = {}					-- Allowed jobs to buy a shipment of meth pipes. Leave empty to make all jobs able to buy meth pipes.

SmokeCFG.DrugsDarkRPCategory = "Smoke System" 	-- The category that all the drugs added to DarkRP will be in, in the F4 menu.
SmokeCFG.CategoryColor = Color(60, 235, 60)		-- The color for the category of the drugs in the F4 menu.
SmokeCFG.WhoCanSeeCategory = {}					-- The table of all jobs that can see the category.
SmokeCFG.CategorySortOrder = 100				-- The sort order of the category in the F4 menu.

SmokeCFG.NotAllowedMsg = "You can't buy this as your current job!" -- Message the player will see if they can't buy the item on the F4 menu, i.e their job isn't in the AllowedBluntJobs list.
