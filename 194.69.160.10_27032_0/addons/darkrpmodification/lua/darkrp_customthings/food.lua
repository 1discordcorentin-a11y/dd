-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/food.lua
--[[---------------------------------------------------------------------------
DarkRP custom food
---------------------------------------------------------------------------

This file contains your custom food.
This file should also contain food from DarkRP that you edited.

THIS WILL ONLY LOAD IF HUNGERMOD IS ENABLED IN darkrp_config/disabled_defaults.lua.
IT IS DISABLED BY DEFAULT.

Note: If you want to edit a default DarkRP food, first disable it in darkrp_config/disabled_defaults.lua
    Once you've done that, copy and paste the food item to this file and edit it.

The default food can be found here:
https://github.com/FPtje/DarkRP/blob/master/gamemode/modules/hungermod/sh_init.lua#L33

Add food under the following line:
---------------------------------------------------------------------------]]

DarkRP.createFood("Banane", {
    model = "models/props/cs_italy/bananna.mdl",
    energy = 10,
    requiresCook = true,
    price = 0
})
DarkRP.createFood("Bananes", {
    model = "models/props/cs_italy/bananna_bunch.mdl",
    energy = 15,
    requiresCook = true,
    price = 0
})
DarkRP.createFood("Melon", {
    model = "models/props_junk/watermelon01.mdl",
    energy = 10,
    requiresCook = true,
    price = 0
})
DarkRP.createFood("Canette", {
    model = "models/props_junk/PopCan01a.mdl",
    energy = 5,
    requiresCook = true,
    price = 0
})
DarkRP.createFood("Bouteille en plastique", {
    model = "models/props_junk/garbage_plasticbottle003a.mdl",
    energy = 5,
    requiresCook = true,
    price = 0
})
DarkRP.createFood("Lait", {
    model = "models/props_junk/garbage_milkcarton002a.mdl",
    energy = 10,
    requiresCook = true,
    price = 0
})
DarkRP.createFood("Bouteille 1", {
    model = "models/props_junk/garbage_glassbottle001a.mdl",
    energy = 5,
    requiresCook = true,
    price = 0
})
DarkRP.createFood("Bouteille 2", {
    model = "models/props_junk/garbage_glassbottle002a.mdl",
    energy = 5,
    requiresCook = true,
    price = 0
})
DarkRP.createFood("Bouteille 3", {
    model = "models/props_junk/garbage_glassbottle003a.mdl",
    energy = 5,
    requiresCook = true,
    price = 0
})
DarkRP.createFood("Orange", {
    model = "models/props/cs_italy/orange.mdl",
    energy = 10,
    requiresCook = true,
    price = 0
})
