-- oink.industries
-- lua source: addons/darkrp-fire-system-fire-fighters/lua/ch_fire_system/shared/config/ch_fire_config.lua
CH_FireSystem = CH_FireSystem or {}
CH_FireSystem.Config = CH_FireSystem.Config or {}
CH_FireSystem.Config.FiretruckModels = CH_FireSystem.Config.FiretruckModels or {}

-- Set Language
-- Available languages: English: en - French: fr - Danish: da - German: de - Russian: ru - Spanish: es - Chinese: cn
CH_FireSystem.Config.Language = "en" -- Set the language of the script.

--[[
	General Config
--]]
CH_FireSystem.Config.MaterialTypes = { -- Full list of material types (ground types), that fire can spread on. For example: wood, grass, carpet.
	[MAT_DIRT] = true,
	[MAT_WOOD] = true,
	[MAT_COMPUTER] = true,
	[MAT_FOLIAGE] = true,
	[MAT_PLASTIC] = true,
	[MAT_SAND] = true,
	[MAT_SLOSH] = true,
	[MAT_TILE] = true,
	[MAT_GRASS] = true,
	[MAT_VENT] = true,
}
-- List of potential MAT enums: https://wiki.garrysmod.com/page/Enums/MAT

CH_FireSystem.Config.AllowedTeams = { -- This is a list of fire fighter teams. You can add fire chief and stuff like that, and they can do the things fire fighters can.
	["Fire Fighter"] = true,
	["Fire Fighter Chief"] = true,
}

CH_FireSystem.Config.MaxFires = 250 -- Maximum amount of fires that can spawn/spread.
CH_FireSystem.Config.RandomizeFireSpawnChance = 50 -- The randomized percentage chance each fire spawn location has to spawn when CH_FireSystem.Config.RandomFireInterval hits 0.
CH_FireSystem.Config.RandomFireInterval = 300 -- Interval between random fires are generated around the map.

CH_FireSystem.Config.RemoveAllOnLastDC = false -- Remove all fires when there are no more players on the server (to prevent lag?).

CH_FireSystem.Config.SpreadInterval = 120 -- Time between fire spreads (in seconds).

CH_FireSystem.Config.ExtinguishPay = 10 -- Payment for turning off a fire.
CH_FireSystem.Config.NotifyOnExtinguish = true -- Send the player a notification that they've received money for extinguishing fire.

CH_FireSystem.Config.AutoTurnOff = 600 -- Fire will automatically turn off after x seconds. 0 and it will burn until put out with extinguisher.

CH_FireSystem.Config.FireFightersRequired = 1 -- How many fire fighters are required before fires will start?

CH_FireSystem.Config.EnableSmokeEffect = false -- Disable/Enable the smoke effect that emits from fire (true/false)

CH_FireSystem.Config.ExtinguishAllFiresOnFFLeave = true -- Should all fires turn off when the last fire fighter leave their job.

CH_FireSystem.Config.DrawActiveFires = true -- Draw active fires location on fire fighters screen if not in sight.

--[[
	Fire Damage Config
--]]
CH_FireSystem.Config.FireFighterDamage = 2 -- The amount of damage fire fighters should take from standing in fire.
CH_FireSystem.Config.FireDamage = 4 -- The amount of damage everyone else should take from standing in fire.
CH_FireSystem.Config.VehicleDamage = 6 -- The amount of damage vehicles should take from being in fire.
CH_FireSystem.Config.DamageInterval = 0.5 -- The amount of time between taking damage when standing in fire (in seconds).
CH_FireSystem.Config.RemovePropTimer = 10 -- Time amount of seconds before a prop is removed after it ignites (if it is not extinguished). SET 0 TO DISABLE

CH_FireSystem.Config.BurntPropColor = Color( 120, 120, 120, 255 ) -- If a prop hits the fire, it will set on fire and turn into this color (burnt color).
CH_FireSystem.Config.IgniteProps = true -- Should props ignite when touched by fire?
CH_FireSystem.Config.SetPlayersOnFire = true -- Should players actually ignite when touched by fire?
CH_FireSystem.Config.PlayerOnFireDuration = 10 -- Amount of seconds the player should be on fire?

CH_FireSystem.Config.EnableSmokeDamage = true -- Basically changes the distance between fire and player before damage is taken. For realistic, say it's the smoke "killing" the player.

CH_FireSystem.Config.EntitiesToIgnite = { -- What entities do we ignite if CH_FireSystem.Config.IgniteProps is enabled.
	["prop_physics"] = true,
	["sent_ball"] = true,
	[""] = true,
	[""] = true,
}

--[[
	Firetruck NPC Config
--]]
CH_FireSystem.Config.NPCModel = "models/odessa.mdl" -- This is the model of the NPC to get a firetruck from.
CH_FireSystem.Config.MaxTrucks = 3 -- The maximum amount of firetrucks allowed in total on the server.
CH_FireSystem.Config.UseRequiredULXRanks = true -- Should the firetrucks be restricted by ulx ranks?

CH_FireSystem.Config.NPCDisplayName = "Fireman Sam" -- NAME (text for overhead display)
CH_FireSystem.Config.NPCDisplayDescription = "Retrieve a firetruck here" -- Text for overhead display
CH_FireSystem.Config.OverheadTextDisplay = false -- Should the new overhead text display show?
CH_FireSystem.Config.OverheadSpinningBubble = true -- Should the chat bubble model spin on top of the firetruck NPC?
CH_FireSystem.Config.OverheadSpinningBubbleSpeed = 0.4 -- The speed at which the bubble turns. Increase to make it faster, decrease to make it slower.

CH_FireSystem.Config.DistanceTo3D2D = 400000 -- Distance between player and supply crate/money bag before text appears.

--[[
	Fire Axe Config
--]]
CH_FireSystem.Config.AxeFireRange = 450 -- If there is fire within this range of the door, firefighters can open it.
CH_FireSystem.Config.AxePlayerDamage = 5 -- How much damage should the fire axe do to players. Set to 0 to disable.

--[[
	Fire Pyro Job
--]]
CH_FireSystem.Config.EnablePyroJob = true -- If you want to enable the pyro job and the cheap molotov cocktail, set this to true. If not, set it to false.

--[[
	Fire Extinguisher Citizen
--]]
CH_FireSystem.Config.FireExtRemoveTimer = 20 -- The amount of seconds before the fire fighter is removed from the citizen after he start using it.
CH_FireSystem.Config.ExtinguishCitizenPay = 4 -- Payment for turning off a fire as a non-firefighter.

--[[
	Fire Extinguish Config
--]]
CH_FireSystem.Config.ExtinguisherRandomSpeed = math.random( 2, 4 ) -- Modify the amount of "damage" the extinguisher will do to fire. Default means between 1 and 3. To make it faster put for example math.random( 3, 5 )
CH_FireSystem.Config.HoseRandomSpeed = math.random( 4, 6 ) -- Modify the amount of "damage" the fire hose will do to fires. Keep in mind the "Weapons DLC" is required to get the fire hose.

--[[
	Fire Extinguisher Cabinet
--]]
CH_FireSystem.Config.CabinetCooldown = 600 -- Cooldown between taking a fire extinguisher from the cabinet. IN SECONDS

--[[
	Fire Admin Chat Commands
--]]
CH_FireSystem.Config.ChatCommandFireOff = "!fireoff"
CH_FireSystem.Config.ChatCommandSpawnFire = "!spawnfire"
CH_FireSystem.Config.ChatCommandValidFires = "!validfires"
CH_FireSystem.Config.ChatCommandStartAllFires = "!startall"
CH_FireSystem.Config.ChatCommandFireAmount = "!fireamount"

--[[
	XP SUPPORT
	https://github.com/uen/Leveling-System and https://www.gmodstore.com/market/view/6431 and https://www.gmodstore.com/market/view/5352 and https://www.gmodstore.com/market/view/7244
	https://www.gmodstore.com/market/view/4316 and https://www.gmodstore.com/market/view/7254
	
	Your XP system will automatically be detected if you use one of the above!
--]]
CH_FireSystem.Config.EnableXPSupport = false -- If you wish to use any of the above methods of giving XP then set this to true. Or disable it with false.

CH_FireSystem.Config.ExtinguishFireMinXP = 50 -- Amount of XP given when extinguishing fire (minimum amount)
CH_FireSystem.Config.ExtinguishFireMaxXP = 50 -- Amount of XP given when extinguishing fire (maximum amount). The amount is randomized between these two values.
