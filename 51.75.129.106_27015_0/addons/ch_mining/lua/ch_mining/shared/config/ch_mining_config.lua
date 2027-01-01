-- oink.industries
-- lua source: addons/ch_mining/lua/ch_mining/shared/config/ch_mining_config.lua
CH_Mining = CH_Mining or {}
CH_Mining.Config = CH_Mining.Config or {}
CH_Mining.Currencies = CH_Mining.Currencies or {}

-- SET LANGUAGE
-- Available languages: English: en - French: fr
CH_Mining.Config.Language = "en" -- Set the language of the script.

--[[
	GENERAL CONFIG
--]]
CH_Mining.Config.Currency = "darkrp" -- What gamemode/currency do you want to use with the addon? Supported are basewars, bricks_credit_store, darkrp, helix, mtokens, pointshop2, pointshop2_premium, santosrp, sh_pointshop, sh_pointshop_premium, underdone

CH_Mining.Config.NotificationTime = 8 -- Amount of seconds the notification display for DarkRP
CH_Mining.Config.DistanceToRockMining = 10000 -- How far away from a rock can the player mine it?

CH_Mining.Config.UseMiningTeams = true -- If the teams below should be the only teams that can mine? Set to false to allow everyone.
CH_Mining.Config.MiningTeams = { -- Teams that are considered green-lighted to mine.
	["Citizen"] = true,
	["Mine Worker"] = true,
}

CH_Mining.Config.WeaponSoundLevel = 50 -- Set the volume for the weapon sounds (draw, hit/swing pickaxe and jackhammer sound) - https://wiki.facepunch.com/gmod/Enums/SNDLVL

--[[
	PICKAXE CONFIG
--]]
CH_Mining.Config.PickaxeSkinLevels = {
	["Gold"] = 20, -- At level 20 the player gets the gold pickaxe
	["Diamond"] = 50, -- At level 50 the player gets the diamond pickaxe
}

CH_Mining.Config.PickaxeExtractionMultiplier = {
	["Gold"] = 1.2, -- With the gold pickaxe the players total mineral extraction is multiplied by 1.2
	["Diamond"] = 1.5, -- With the diamond pickaxe the players total mineral extraction is multiplied by 1.5
}

CH_Mining.Config.TakeDurabilityPerHitPickaxe = 1.75 -- How much durability do we remove from the rock per hit with the pickaxe?

--[[
	AFK PICKAXE CONFIG
--]]
CH_Mining.Config.GodModeAFKMiners = true -- Should players that are AFK mining be godmoded?
CH_Mining.Config.StopArrestingAFKMiners = true -- If true then cops cannot arrest AFK miners.

--[[
	JACKHAMMER CONFIG
--]]
CH_Mining.Config.GiveJackhammerAtLevel = 10 -- If we should give the jackhammer to people of a certain mining level? Set to 0 to disable
CH_Mining.Config.F4MenuJackhammer = true -- Should the jackhammer be purchaseable through the F4 menu?

CH_Mining.Config.GiveJackhammerRanks = true
CH_Mining.Config.JackhammerRanks = { -- List the ranks that should receive the jackhammer and set them to true
	["owner"] = true,
	["superadmin"] = true,
	["admin"] = true,
	["goldmember"] = true,
	["vip"] = true,
	["user"] = false,
}

CH_Mining.Config.TakeDurabilityPerHitJackhammer = 0.75 -- How much durability do we remove from the rock per hit with the jackhammer?

CH_Mining.Config.IncreaseTemperaturePerHit = 2.5 -- How much temperature to add every time the jackhammer hits? Can be a float value as well.
CH_Mining.Config.RegainAfterOverheatingTemperature = 75 -- After having overheated, at what temperature is the jackhammer cooled off again?

CH_Mining.Config.DecreaseTemperaturePerTick = { -- How much temperature is added when cooling off? This is fast, so I recommend a small float value. Increase to make it cool of faster, decrease to cool of slower.
	[1] = 0.03, -- So at level 3 it's 0.03
	[10] = 0.035, -- When they reach level 10 it cools off faster
	[20] = 0.04, -- At level 20 it's evne faster and so on
	[30] = 0.05,
	[40] = 0.055,
	[50] = 0.06,
}

--[[
	3D2D CONFIG
--]]
CH_Mining.Config.DistanceTo3D2D = 100000 -- Distance to draw 3d2d above rocks
CH_Mining.Config.DrawDetailed3D2D = true -- If using the NPC then draw detailed 3d2d above head?
CH_Mining.Config.DrawSimplistc3D2D = false -- If using the NPC then draw a simplistic 3d2d above head?

--[[
	ROCKS CONFIG
--]]
CH_Mining.Config.MinimumMinerals = 100 -- Minimum amount of minerals a rock can have (actual amount is set when using toolgun to setup)
CH_Mining.Config.MaximumMinerals = 1000 -- Maximum amount of minerals a rock can have (actual amount is set when using toolgun to setup)

CH_Mining.Config.MinimumDurability = 100
CH_Mining.Config.MaximumDurability = 1000

CH_Mining.Config.RockDisappearSpeed = 2.75 -- How fast does rocks fade out? Increase this to make it faster, lower to make it slower. It supports float values.

CH_Mining.Config.RockRespawnTime = 300 -- After how long time should a rock respawn if it dies?

CH_Mining.Config.RestockInterval = 10 -- After how many seconds do we try to restock minerals in the rock?
CH_Mining.Config.RestockUpToPercentage = 50 -- This will restock minerals up until 50% of the total minerals that the rock can have.
CH_Mining.Config.RestockValue = 5 -- How many percentage of the total minerals do we add back per RestockInterval. Default will add 5% of the original minerals every minute once we're under 50%

--[[
	PRICES CONFIG
--]]
CH_Mining.Config.UpdatePricesTimer = 300 -- Adjust all prices for minerals every x seconds
CH_Mining.Config.NotifyOnUpdate = true -- Notify everyone when prices are updated

CH_Mining.Config.EnableSellBonusPerLevel = false -- Should there be a multiplier bonus when selling minerals per mining level?
CH_Mining.Config.SellLevelMultiplier = { -- The multipliers based on the players level. This will be multiplied by the total sell value.
	[1] = 0.03, -- So at level 1 and until the next value it will be multiplied by 0.03 (or in other words 3%)
	[10] = 0.05, -- So this is 5% extra when they reach level 10 and until the next which is 20 by default.
	[20] = 0.075,
	[30] = 0.1,
	[40] = 0.15,
	[50] = 0.2, -- 20% bonus at level 50
}

CH_Mining.Config.MinMineralPrice = 2 -- The minimum price a mineral can drop to (it cant drop lower) Price adjustments are made in ch_mining_config_rocks MaxPriceAdjust
CH_Mining.Config.MaxMineralPrice = 500 -- The maximum price a mineral can go to (it wont get higher)

CH_Mining.Config.ResetMineralPriceTarget = 2 -- If set then price will reset to BasePrice for the mineral if it hits this target (0 to disable this)

--[[
	NPC/CHAT COMMAND CONFIG
--]]
CH_Mining.Config.UseMiningNPC = true -- Should the mining NPC spawn? It allows for opening the mining menu.
CH_Mining.Config.NPCModel = "models/breen.mdl" -- If using NPC which model should it have?

CH_Mining.Config.UseMiningChatCommand = true -- Should the chat command be enabled to open the mining menu?
CH_Mining.Config.MiningMenuChatCommand = "!mining" -- If enabled then this is the chat command to open the mining menu.

--[[
	XP CONFIG
--]]
CH_Mining.Config.RankXPMultiplier = { -- How much XP is multiplied when receiving it based on their rank. Any other rank just returns 1 (normal amounts)
	["owner"] = 3,
	["superadmin"] = 3,
	["admin"] = 2,
	["goldmember"] = 2,
	["vip"] = 1.5,
}

CH_Mining.Config.XPRequiredForLevelDefault = 1000 -- The default amount of XP required to level up
CH_Mining.Config.PercentIncreasePerLevel = 20 -- For every level the required XP is increased by this percentage and multiplied by the level. So for level 10 it would be 1000 + ( 200 * 10 ) = 3000XP to level up to level 10

--[[
	SKILL CONFIG
--]]
CH_Mining.Config.DefaultSkillPoints = 5 -- How many skill points does a player start with?

CH_Mining.Config.AbilityToDecreaseSkills = true -- Should players be able to go down a skill level (the minus button) after having upgraded a skill? This avoids possible abuse of switching skills when needed.

CH_Mining.Config.EnableSkillResetButton = true -- Should the button to reset skills be shown?
CH_Mining.Config.RefundAllSkillPointsOnReset = true -- If true then it will calculate how many points they've spent and refund all. If false then it will give CH_Mining.Config.DefaultSkillPoints
CH_Mining.Config.SkillResetPrice = 10000 -- The price to reset skills

CH_Mining.Config.ShouldCostToUpgradeSkills = false -- Should it cost money to upgrade skills?
CH_Mining.Config.CostToUpgradeSkillPerLevel = 2500 -- How much does it cost per level? 1 = 2500, 2 = 5000, etc

--[[
	HUD CONFIG
--]]
CH_Mining.Config.BGColor = Color( 25, 25, 25, 150 ) -- The background color for the mining inventory on the HUD
CH_Mining.Config.InventoryXPos = 0.01 -- The vertical position for the inventory HUD (default - player can edit in-game)
CH_Mining.Config.InventoryYPos = 0.27 -- The horizontal position for the inventory HUD (default - player can edit in-game)

CH_Mining.Config.LevelXPos = 0.50 -- The vertical position for the level/xp HUD (default - player can edit in-game)
CH_Mining.Config.LevelYPos = 0.03 -- The horizontal position for the level/xp HUD (default - player can edit in-game)

CH_Mining.Config.OnlyShowHUDOnXPEarn = true -- Should the HUD only appear when you hear XP and stay for a certain amount of time?
CH_Mining.Config.HUDShowTime = 30 -- For how many seconds will it stay on screen (if enabled above)?

--[[
	TRANSACTIONS CONFIG
--]]
CH_Mining.Config.TransactionsLimit = 30 -- Maximum amount of transactions to query and network for the client

--[[
	BONUSES CONFIG
--]]
CH_Mining.Config.BonusChance = 2 -- What is the chance that a bonus will trigger? In percentage
CH_Mining.Config.BonusEffect = true -- Play a bonus effect from the rock when triggered

--[[
	CRAFTING MENU
--]]
CH_Mining.Config.SortCraftingBy = "RequiredLevel" -- How should we sort the crafting menu? You can sort by any value from the ch_mining_config_crafting.lua file!
CH_Mining.Config.SortCraftingDescending = false -- Whether the crafting menu should sort in descending order or not.
