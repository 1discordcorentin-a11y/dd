-- oink.industries
-- lua source: addons/realistic_fastfood_v2.0.2/lua/realistic_fastfood/sh_config.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/

RFS = RFS or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

--[[ Admin rank ]]
RFS.AdminRank = {
    ["superadmin"] = true,
    ["admin"] = false,
}

--[[ Language available fr, en ]]
RFS.Lang = "fr"

--[[ Do you want to use custom notify ? ]]
RFS.UseNotify = true

--[[ Do you want to use mysql ]]
RFS.Mysql = false

--[[ Which job can interact with screen and modify terminal settings ]]
RFS.FastFoodJob = {
    ["Cuisinier"] = true, -- Liberty Paris : nom exact du métier dans jobs.lua
}

--[[ Which job is considered to not be able to buy food on the distributor ]]
RFS.FastFoodJobDistributor = {
    ["Cuisinier"] = true,
}

--[[ Does it give health or food ]]
RFS.GiveHealth = false
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a75323028d9a9ffd76231d11f8cdcefcbb6b748843763dc365a5a59d167687f2

--[[ Give swep when he try to eat something ]]
RFS.GiveSwep = true

--[[ Enable this feature permit to put multiple ingredients without need to open the box again (not for all ingredients) ]]
RFS.MultipleAlimentWithSwep = false

--[[ This feature permit to enable/disable the service of the cooker to permit to order on the terminal or not ]]
RFS.ServiceSystem = false

--[[ Amount of food or health that give entities ]]
RFS.AmountFood = {
    --[[ Amount of swep ]]
    ["rfs_hand_burger"] = 50, 
    ["rfs_cup"] = 15,
    ["rfs_fries"] = 25,

    --[[ Amount of entities ]]
    ["rfs_burger"] = 50, 
    ["rfs_sodacup"] = 15,
    ["rfs_friesbag"] = 25,
}

--[[ Max bag by player ]]
RFS.MaxBagByPlayer = 2

--[[ Max burger size (10 = 10 condiments) ]]
RFS.MaxBurgerSize = 15

--[[ Time cooking of the steak ]]
RFS.SteakTime = 10

--[[ Time to wait before the steak carbonise ]]
RFS.CarboniseTime = 10

--[[ Disable sound when eating food ]]
RFS.DisableSoundWhenEating = true

--[[ Max menu per command ]]
RFS.MaxMenu = 5

--[[ Max order by player ]]
RFS.MaxOrder = 1

--[[ Max inventories items ]]
RFS.MaxInventories = 12

--[[ Does you accept player to do mission ]]
RFS.MissionAccepted = false -- Liberty Paris : pas de commandes PNJ (argent créé sans client)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3e94f21a7e032025b4b0210696501c634e23a14bc6a0ba6214c2019bdf909f29

--[[ Max and min time for a mission appear]]
RFS.MaxMinNewMissionTime = {2, 5}

--[[ 
    class --> You can only put rfs_burger, rfs_friesbag, rfs_sodacup.
    price --> Price earn by the player if he complete perfectly the command.
    maxTime --> Min and Max time for the command.
    sizeIcon --> Size of the icon when we create the renderTarget.
    returnValue --> Multiple models for the dModel draw on the mission.
]]
RFS.Missions = {
    {
        ["class"] = "rfs_burger",
        ["price"] = 1000,
        ["maxTime"] = {180, 220},
        ["sizeIcon"] = {500, 500}, -- You don't need to touch to this params (you can increase if you want a better quality)
        ["ingredientsTable"] = { --[[ Start by the bottom and finish by the top ]]
            "models/realistic_food_system/burger_bottom_bun.mdl",
            "models/realistic_food_system/burger_steak.mdl",
            "models/realistic_food_system/burger_cheese.mdl",
            "models/realistic_food_system/burger_onion.mdl",
            "models/realistic_food_system/burger_tomato.mdl",
            "models/realistic_food_system/burger_salad.mdl",
            "models/realistic_food_system/burger_top_bun.mdl",
        },
    },
    {
        ["class"] = "rfs_burger",
        ["price"] = 2400,
        ["maxTime"] = {180, 220},
        ["sizeIcon"] = {500, 500}, -- You don't need to touch to this params (you can increase if you want a better quality)
        ["ingredientsTable"] = { --[[ Start by the bottom and finish by the top ]]
            "models/realistic_food_system/burger_bottom_bun.mdl",
            "models/realistic_food_system/burger_steak.mdl",
            "models/realistic_food_system/burger_cheese.mdl",
            "models/realistic_food_system/burger_bottom_bun.mdl",
            "models/realistic_food_system/burger_steak.mdl",
            "models/realistic_food_system/burger_cheese.mdl",
            "models/realistic_food_system/burger_tomato.mdl",
            "models/realistic_food_system/burger_onion.mdl",
            "models/realistic_food_system/burger_salad.mdl",
            "models/realistic_food_system/burger_top_bun.mdl",
        },
    },
    {
        ["class"] = "rfs_friesbag",
        ["price"] = 500,
        ["maxTime"] = {20, 60}, --[[ Random time maximum to cook ]]
        ["sizeIcon"] = {500, 500}, -- You don't need to touch to this params (you can increase if you want a better quality)
        ["ingredientsTable"] = { --[[ Start by the bottom and finish by the top ]]
            "models/realistic_food_system/fries_bag.mdl",
        },
        ["check"] = function(ent)
            if ent:GetBodygroup(1) != 1 then return false end

            return true
        end,
        ["func"] = function(ent)
            ent:SetBodygroup(1, 1)
        end,
    },
    {
        ["class"] = "rfs_sodacup",
        ["price"] = 500,
        ["maxTime"] = {20, 60}, --[[ Random time maximum to cook ]]
        ["sizeIcon"] = {500, 500}, -- You don't need to touch to this params (you can increase if you want a better quality)
        ["ingredientsTable"] = { --[[ Start by the bottom and finish by the top ]]
            "models/realistic_food_system/cup.mdl",
        },
        ["check"] = function(ent)
            if ent:GetBodygroup(1) == 0 then return false end

            return true
        end,
        ["func"] = function(ent)
            ent:SetBodygroup(1, 1)
        end,
    },
}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a75323028d9a9ffd76231d11f8cdcefcbb6b748843763dc365a5a59d167687f2

--[[ Price for the cooker for each ingredients ]] 
-- Liberty Paris (21/12/2026) : économie du Cuisinier revue (échelle ≈ 4 000 €/h de travail légal actif).
-- Prix payés par le cuisinier pour UN achat dans la boîte (argent détruit) :
--   tomate et oignon = 3 tranches une fois coupés ; frites = 3 portions par friteuse ;
--   steak, fromage, salade, pain, gobelet, cornet = 1 unité.
-- Coût d'un menu classique (burger complet + frites + boisson) ≈ 80 € (avant : ≈ 600 €).
RFS.PriceForCooker = {
    ["steak"] = 25,
    ["cheese"] = 8,
    ["salad"] = 8,
    ["tomato"] = 12,
    ["onion"] = 12,
    ["fries"] = 18,
    ["friesCup"] = 4,
    ["soda"] = 8,
    ["bun"] = 6,
    ["bun2"] = 6,
}

-- [[ Base price for the burger without ingredients ]]
-- Liberty Paris : part fixe payée par le client pour chaque menu (pain + service). 200 -> 100.
RFS.BasePriceWithoutIngredients = 100

--[[ Max price per ingredients for the terminal ]]
-- Liberty Paris : prix MAXIMUM qu'un cuisinier peut demander par ingrédient sur sa borne
-- (il peut baisser, jamais monter au-dessus). C'est aussi le prix par défaut.
-- Menu classique au prix max = 100 + 40 + 4 x 15 + 40 + 30 = 270 € (avant : 850 €).
RFS.MaxPrice = {
    ["steak"] = 40,
    ["cheese"] = 15,
    ["salad"] = 15,
    ["tomato"] = 15,
    ["onion"] = 15,
    ["fries"] = 40,
    ["soda"] = 30,
}

--[[ Max quantity per ingredients for the terminal ]]
RFS.MaxQuantity = {
    ["fries"] = 3,
    ["tomato"] = 3,
    ["salad"] = 3,
    ["onion"] = 3,
    ["cheese"] = 3,
    ["fries"] = 3,
    ["steak"] = 3,
    ["soda"] = 1,
}

--[[ Set the amount food that give product for your burger ]]
RFS.FoodPerModelBurger = {
    ["models/realistic_food_system/burger_top_bun.mdl"] = 5,
    ["models/realistic_food_system/burger_cheese.mdl"] = 5,
    ["models/realistic_food_system/burger_bottom_bun.mdl"] = 5,
    ["models/realistic_food_system/burger_onion.mdl"] = 5,
    ["models/realistic_food_system/burger_salad.mdl"] = 5,
    ["models/realistic_food_system/burger_steak.mdl"] = 5,
}

--[[ Currencies available €, $ ]]
RFS.Currency = "€"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

--[[ You can add more currency here ]]
RFS.Currencies = {
    ["$"] = function(money)
        return "$"..money
    end,
    ["€"] = function(money)
        return money.."€"
    end
}

--[[ All colors used on the addon ]]
RFS.Colors = {
    ["white"] = Color(243, 239, 227),
    ["white100"] = Color(243, 239, 227, 150),
    ["grey"] = Color(19, 30, 54, 80),
    ["grey2"] = Color(19, 30, 54, 225),
    ["grey3"] = Color(19, 30, 54, 150),
    ["grey4"] = Color(19, 30, 54, 50),
    ["black25"] = Color(19, 30, 54, 25),
    ["black50"] = Color(19, 30, 54, 50),
    ["black0255"] = Color(0, 0, 0, 240),
    ["black200"] = Color(19, 30, 54, 220),
    ["black2"] = Color(0, 0, 0),
    ["black25200"] = Color(11, 20, 40, 200),
    ["black"] = Color(19, 30, 54),
    ["purple"] = Color(81, 56, 237),
    ["black18220"] = Color(11, 20, 40, 220),
    ["black18100"] = Color(11, 20, 40, 100),
    ["white246"] = Color(243, 239, 227),
    ["white246200"] = Color(243, 239, 227, 200),
    ["white246100"] = Color(243, 239, 227, 120),
    ["white255100"] = Color(255, 255, 255, 100),
    ["white25510"] = Color(255, 255, 255, 10),
    ["white234"] = Color(234, 216, 206),
    ["orange100"] = Color(255, 153, 0, 100),
    ["orange2"] = Color(255, 153, 0, 200),
    ["orange"] = Color(255, 153, 0),
    ["red"] = Color(255, 50, 109, 200),
    ["red2"] = Color(255, 30, 30, 200),
    ["red3"] = Color(255, 30, 30, 150),
    ["red4"] = Color(255, 30, 30, 255),
    ["red5"] = Color(255, 30, 30, 50),
    ["green"] = Color(125,247,109,200),
    ["green2"] = Color(125,247,109,255),
    ["green3"] = Color(125,247,109,50),
    ["grilledSteak"] = Color(100,100,100),
} 

