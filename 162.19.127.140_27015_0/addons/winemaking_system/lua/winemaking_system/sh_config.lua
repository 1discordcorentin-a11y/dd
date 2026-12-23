-- oink.industries
-- lua source: addons/winemaking_system/lua/winemaking_system/sh_config.lua
/*
    Addon id: fd11c15c-2ca2-464b-b95c-a4c55f8f8e8f
    Version: 1.1.0 (stable)
*/

--[[
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 5cc8eb0026dc3dc81cbedcbff0730e2c156c13b4e4322538fb7f29fef8ad3b5d

    Winemaking System : Config
    Author: http://steamcommunity.com/profiles/76561198144995316
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 8b97c70e286d8e0fc7168995e198d3deaee472ea8418e5fd6428ca0f355b34ee

    To make sure all changes are correctly applied restart your server after editing this file

]]--

-- Misc
Winemaking.Cfg.Language = "en"                                      -- Script language ("en", "fr")
Winemaking.Cfg.LoseBucketOnDeath = false                            -- true: players buckets will lose their buckets (grape inventory) on death
Winemaking.Cfg.LoseBucketOnTeamChange = true                        -- true: players buckets will lose their buckets (grape inventory) on team change
Winemaking.Cfg.LoseBarrelOnTransfer = false                         -- true: Barrels will be destroyed after it's wine is transfered in a tank

-- Gibs
Winemaking.Cfg.EnableClientGibs = true                              -- true: Enable fale client gibs when destroying some entities, false: Disable
Winemaking.Cfg.ClientGibsTime = 30                                  -- The delay before gibs are removed (in seconds), "EnableClientGibs" must be enabled
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198433914691

-- NPC/Shop
Winemaking.Cfg.NPCModel = "models/mossman.mdl"                      -- Model of the winemaker NPC
Winemaking.Cfg.EnableNPCShop = true                                 -- true: Enable custom items and make the NPC them, set to false if you want to add items manually in your F4 menu
Winemaking.Cfg.AllowItemResale = true                               -- true: Players will be able to sell their bought entities to the NPC
Winemaking.Cfg.ItemResalePercentage = 0.75                          -- Percentage of the item price that will be refunded on sell (0.5 = 50%, 1 = 100% ), "AllowItemResale" must be enabled

-- XP
Winemaking.Cfg.AddedXP = 0.2                                        -- XP won on sell (needs GlorifiedLeveling or VrondakisLeveling), 0 to disable
Winemaking.Cfg.AbsoluteXP = false                                   -- true: "AddedXP" XP won on sell, false: "AddedXP" % of the sell price won on sell (.2 = 20%, 1 = 100%, etc..)

-- Key binds
Winemaking.Cfg.Keys = {
    [ "Pickup" ] = KEY_E,                                           -- Key used to pickup grapes, items, ...
    [ "Inventory" ] = KEY_B,                                        -- Key used to open/close bucket inventory
}

-- Groups/Teams
Winemaking.Cfg.AdminRanks = {                                       -- UserGroups able to use admin features
    [ "superadmin" ] = true,
    [ "admin" ] = true
}

Winemaking.Cfg.DonatorRewards = {                                   -- Reward multiplier per usergroup (0.1 = +10% reward)
    [ "superadmin" ] = 0.2,
    [ "donator" ] = 0.15,
    [ "vip" ] = 0.1
}

Winemaking.Cfg.AllowedTeams = {                                     -- Teams able to use playable features. To allow all teams: Winemaking.Cfg.AllowedTeams = {}
    [ "Wine Maker" ] = true
}

-- Weight settings and restrictions
Winemaking.Cfg.MaxBucketWeight = 10000                              -- Max weight the bucket can contain (in grams)
Winemaking.Cfg.MaxPressWeight = 10000                               -- Max weight the press can contain (in grams)
Winemaking.Cfg.MaxBarrelWeight = 30000                              -- Max weight the barrel can contain (in grams)
Winemaking.Cfg.MaxTankWeight = 50000                                -- Max weight the tank can contain (in grams)
Winemaking.Cfg.BottleWeight = 750                                   -- How many grams of wine are needed to fill a bottle

-- Process/cooldowns
Winemaking.Cfg.PressProcessSpeed = 64                               -- How many grams of grapes are crushed each time press is used
Winemaking.Cfg.TankProcessSpeed = 128                               -- How many grams of wine are transfered from the barrel to the tank each second
Winemaking.Cfg.TankPurgeSpeed = 16                                  -- How many grams of wine are purged from the tank each second the valve is open

-- Time based stuff
Winemaking.Cfg.HarvestTime = 1.5                                    -- The time it take to pickup a grape (in seconds)
Winemaking.Cfg.BottlePouringTime = 5                                -- The time it take to fill a bottle of wine (in seconds)
Winemaking.Cfg.FermentationTime = 30                                -- The time it takes for a barrel to ferment once sealed (in seconds)

-- Items health
Winemaking.Cfg.HealthPress = 500                                    -- Press HP (0: unbreakabe)
Winemaking.Cfg.HealthTank = 800                                     -- Tank HP (0: unbreakabe)
Winemaking.Cfg.HealthBarrel = 500                                   -- Barrel HP (0: unbreakabe)
Winemaking.Cfg.HealthBucket = 150                                   -- Bucket HP (0: unbreakabe)
Winemaking.Cfg.HealthBottle = 25                                    -- Bottle HP (0: unbreakabe)
Winemaking.Cfg.HealthCrate = 1000                                   -- Crate HP (0: unbreakabe)
Winemaking.Cfg.HealthContainer = 250                                -- Container HP (0: unbreakabe)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 94db4b109a3b1f99e9e6bdf7b614a089f714627c4d37e21516fb1a750a403a75

-- Drinkable wine
Winemaking.Cfg.DrinkableWine = true                                 -- true: Players will be able to drink wine
Winemaking.Cfg.WineDrinkSteps = 4                                   -- How many times players can drink in a bottle, "DrinkableWine" must be enabled
Winemaking.Cfg.AlcoholDecreaseTime = 5                              -- Time it takes to éliminate 1% of alcohol (in seconds), "DrinkableWine" must be enabled
Winemaking.Cfg.DestroyEmptyBottle = true                            -- true: Bottles are destroyed after being emptied, false: Keep bottles, "DrinkableWine" must be enabled
Winemaking.Cfg.HungerPerBottle = 5                                  -- DarkRP Hungermod: How many hunger points will players win by drinking a bottle of wine (0 to disable)
Winemaking.Cfg.ThirstPerBottle = 20                                 -- Advanced Cooking Mod: How many thirst points will players win by drinking a bottle of wine (0 to disable)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- cedc4d8887b5147096f8189d74b79fb0672d6c8ce5628764397255a7539d3d6e

-- Alcohol FX
Winemaking.Cfg.DrunkVFX = true                                      -- true: Enable drunkness post effects, "DrinkableWine" must be enabled
Winemaking.Cfg.DrunkSFX = true                                      -- true: Enable drunkness sound filters, "DrinkableWine" must be enabled
Winemaking.Cfg.DrunkCam = true                                      -- true: Enable drunkness camera movements (Warning: This will force FPV), "DrinkableWine" must be enabled

-- Bone attachements (specific cases only, not necessary for most PMs)
Winemaking.Cfg.ModelBoneAttach = {                                  -- Bone ID used to attach bag depending on the playermodel [optionnal], default bone used: 4
    [ "models/player/combine_soldier.mdl" ] = 12,
    [ "models/player/combine_super_soldier.mdl" ] = 12,
    [ "models/player/combine_soldier_prisonguard.mdl" ] = 12,
}

