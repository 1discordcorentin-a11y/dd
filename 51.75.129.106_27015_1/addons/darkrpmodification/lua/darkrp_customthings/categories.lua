-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/categories.lua
--[[-----------------------------------------------------------------------
Categories
---------------------------------------------------------------------------
The categories of the default F4 menu.

Please read this page for more information:
https://darkrp.miraheze.org/wiki/DarkRP:Categories

In case that page can't be reached, here's an example with explanation:

DarkRP.createCategory{
    name = "Citizens", -- The name of the category.
    categorises = "jobs", -- What it categorises. MUST be one of "jobs", "entities", "shipments", "weapons", "vehicles", "ammo".
    startExpanded = true, -- Whether the category is expanded when you open the F4 menu.
    color = Color(0, 107, 0, 255), -- The color of the category header.
    canSee = function(ply) return true end, -- OPTIONAL: whether the player can see this category AND EVERYTHING IN IT.
    sortOrder = 100, -- OPTIONAL: With this you can decide where your category is. Low numbers to put it on top, high numbers to put it on the bottom. It's 100 by default.
}


Add new categories under the next line!
---------------------------------------------------------------------------]]


-- Liberty Paris
DarkRP.createCategory{
    name = "Civils",
    categorises = "jobs",
    startExpanded = true,
    color = Color(120, 170, 120, 255),
    canSee = function(ply) return true end,
    sortOrder = 10,
}

DarkRP.createCategory{
    name = "Sapeurs-pompiers",
    categorises = "jobs",
    startExpanded = true,
    color = Color(200, 60, 50, 255),
    canSee = function(ply) return true end,
    sortOrder = 20,
}

DarkRP.createCategory{
    name = "Police nationale",
    categorises = "jobs",
    startExpanded = true,
    color = Color(40, 80, 170, 255),
    canSee = function(ply) return true end,
    sortOrder = 30,
}

DarkRP.createCategory{
    name = "RAID",
    categorises = "jobs",
    startExpanded = true,
    color = Color(30, 30, 40, 255),
    canSee = function(ply) return true end,
    sortOrder = 40,
}

DarkRP.createCategory{
    name = "Convoyeurs de fonds",  -- 28/10 : nom lu par lp_garage et lp_convoyeur, garder exact
    categorises = "jobs",
    startExpanded = true,
    color = Color(70, 130, 110, 255),
    canSee = function(ply) return true end,
    sortOrder = 46,
}

DarkRP.createCategory{
    name = "Transports",         -- chauffeurs de bus et de taxi (29/10)
    categorises = "jobs",
    startExpanded = true,
    color = Color(30, 110, 220, 255),
    canSee = function(ply) return true end,
    sortOrder = 44,
}

DarkRP.createCategory{
    name = "DIR",                -- agents de la DIR (28/10) : nom lu par lp_garage, garder exact
    categorises = "jobs",
    startExpanded = true,
    color = Color(240, 200, 40, 255),
    canSee = function(ply) return true end,
    sortOrder = 45,
}

DarkRP.createCategory{
    name = "Dépannage",          -- dépanneurs (23/10) : nom lu par lp_depannage, lp_garage, lp_telephone
    categorises = "jobs",
    startExpanded = true,
    color = Color(235, 160, 60, 255),
    canSee = function(ply) return true end,
    sortOrder = 47,
}

DarkRP.createCategory{
    name = "Mairie",             -- 28/10 : Maire (élu) et Garde du maire (lp_maire)
    categorises = "jobs",
    startExpanded = true,
    color = Color(198, 163, 94, 255),
    canSee = function(ply) return true end,
    sortOrder = 15,
}

DarkRP.createCategory{
    name = "Staff",              -- métier « Staff en service » : visible seulement par le staff
    categorises = "jobs",
    startExpanded = true,
    color = Color(229, 72, 77, 255),
    canSee = function(ply) return LPMod ~= nil and LPMod.Peut ~= nil and LPMod.Acces ~= nil and LPMod.Peut(ply, LPMod.Acces.service) end,
    sortOrder = 100,
}

DarkRP.createCategory{
    name = "Munitions",          -- munitions des armes à feu (ammo.lua), retirées du vendeur d'armes le 28/10
    categorises = "ammo",
    startExpanded = true,
    color = Color(200, 170, 90, 255),
    canSee = function(ply) return true end,
    sortOrder = 5,
}

DarkRP.createCategory{
    name = "Dépannage",          -- pièces détachées au F4 (munitions, lp_depannage)
    categorises = "ammo",
    startExpanded = true,
    color = Color(235, 160, 60, 255),
    canSee = function(ply) return true end,
    sortOrder = 10,
}

DarkRP.createCategory{
    name = "Illégal",
    categorises = "jobs",
    startExpanded = true,
    color = Color(150, 60, 70, 255),
    canSee = function(ply) return true end,
    sortOrder = 50,
}

DarkRP.createCategory{
    name = "Laboratoire",        -- 28/10 : tente et caisse d'équipement du Chimiste (zmlab2)
    categorises = "entities",
    startExpanded = true,
    color = Color(70, 150, 170, 255),
    canSee = function(ply) return true end,
    sortOrder = 20,
}

DarkRP.createCategory{
    name = "Pourboires",
    categorises = "entities",
    startExpanded = true,
    color = Color(198, 163, 94, 255),
    canSee = function(ply) return true end,
    sortOrder = 15,
}

DarkRP.createCategory{
    name = "Restauration",
    categorises = "entities",
    startExpanded = true,
    color = Color(214, 120, 64, 255),
    canSee = function(ply) return true end,
    sortOrder = 10,
}

DarkRP.createCategory{
    name = "Loisirs",            -- 05/12 : enceinte portable (lp_enceinte) ; « Other » est masquée au F4 par lp_hud
    categorises = "entities",
    startExpanded = true,
    color = Color(91, 141, 239, 255),
    canSee = function(ply) return true end,
    sortOrder = 30,
}

