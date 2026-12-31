-- oink.industries
-- lua source: addons/realistic-woodcutter_v2.3.0/lua/realistic_woodcutter/sh_config_rwc.lua
/*
    Addon id: 0bfa7c6e-0f6c-4756-928b-083281ad04b3
    Version: v2.3.0 (stable)
*/

-------------------------------------------------------------------------------------------------------------------
------------------------------------------ Main Configuration ----------------------------------------------------- 
-------------------------------------------------------------------------------------------------------------------

Realistic_Woodcutter = Realistic_Woodcutter or {}

Realistic_Woodcutter.Lang = "en" -- You can Choose fr , en 

Realistic_Woodcutter.WeaponAxe = "rwc_swep_axe" -- Change the weapon to cut the tree 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

Realistic_Woodcutter.DamageAxe = 5 -- Damage of the Rwc Axe 

Realistic_Woodcutter.SwepActivate = true -- Use Swep (true) or Gravity Gun (false)

Realistic_Woodcutter.DisablePhysicGunVehc = false 

Realistic_Woodcutter.JobTable = {
    ["Citizen"] = true,         --uses the basic citizen, if you want a specific job, create it.
}

Realistic_Woodcutter.AdminTable = {
    ["superadmin"] = true, 
    ["admin"] = true, 
}

-------------------------------------------------------------------------------------------------------------------
--------------------------------------- Configuration PnjSeller ---------------------------------------------------
-------------------------------------------------------------------------------------------------------------------

Realistic_Woodcutter.ModelPnjSeller = "models/breen.mdl" -- Set the model of the PnjSeller
 
Realistic_Woodcutter.NamePnjSeller = "WoodCutter NPC" -- Set the name of the PnjSeller
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

Realistic_Woodcutter.TextTopAxe = "WoodCutter Axe" -- Set the Top-Text of the PnjSeller

Realistic_Woodcutter.Take_Axe_Price = 150 -- the price of the axe on pnj

Realistic_Woodcutter.Sell_CutLog = 6 -- The price of one CuttedLog (*18)

Realistic_Woodcutter.Sell_Plank = 8 -- The price of one plank (*18)

-------------------------------------------------------------------------------------------------------------------
--------------------------------------- Configuration CarDealer ---------------------------------------------------
-------------------------------------------------------------------------------------------------------------------
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

Realistic_Woodcutter.ModelCarDealer = "models/breen.mdl" -- Set the model of the CarDealer

Realistic_Woodcutter.NameCarDealer = "WoodCutter CarDealer" -- Set the name of the CarDealer

Realistic_Woodcutter.TextTopCarDealer = "WoodCutter CarDealer" -- Set the Top-Text of the CarDealer

-------------------------------------------------------------------------------------------------------------------
------------------------------------------ Configuration Tree ----------------------------------------------------- 
-------------------------------------------------------------------------------------------------------------------

Realistic_Woodcutter.TimeforLog = 1 -- the time the tree takes to turn into a log

Realistic_Woodcutter.Respawn = 280 -- the Time the tree takes to respawn 

Realistic_Woodcutter.Stage1 = 1 -- the number of shots to pass the stage 1

Realistic_Woodcutter.Stage2 = 1 -- the number of shots to pass the stage 2
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 9efeb3dc5ac81d188e0890cb2434026a7617827b2d96b5efd47c5a16f35d3009

Realistic_Woodcutter.Stage3 = 1 -- the number of shots to pass the stage 3

Realistic_Woodcutter.Stage4 = 1 -- the number of shots to pass the stage 4

Realistic_Woodcutter.Stage5 = 1 -- the number of shots to pass the stage 5

-------------------------------------------------------------------------------------------------------------------
------------------------------------------   ChainSaw System  ----------------------------------------------------- 
-------------------------------------------------------------------------------------------------------------------

-- We create a system when the tree falls it does not disappear right away you have to use a chainsaw 
-- Addon ChainSaw : https://steamcommunity.com/sharedfiles/filedetails/?id=582366370

Realistic_Woodcutter.ActivateChainSaw = false -- Activate the ChainSaw system 
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e8dd8885efe6b790978c0e0944fa3fe96ab9375af27d59454fb76ada65e7a8c6

Realistic_Woodcutter.ChainSaw = "tfa_nmrih_chainsaw" -- The weapon how can cut the tree 

Realistic_Woodcutter.PriceChainSaw = 250 -- The price of the ChainSaw 

Realistic_Woodcutter.ChainSawTreehealth = 100 -- the health of the fall tree 

-------------------------------------------------------------------------------------------------------------------
---------------------------------------- Configuration Debarker ---------------------------------------------------
-------------------------------------------------------------------------------------------------------------------

Realistic_Woodcutter.Debarker_Timer = 30 -- in seconds

-------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------
-------------------------------------------------------------------------------------------------------------------

