-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/categories.lua


















DarkRP.createCategory{
    name = "Légal",
    categorises = "jobs",
    startExpanded = true,
    color = Color(34, 201, 190, 255),
    canSee = function(ply) return true end,
    sortOrder = 10,
}

DarkRP.createCategory{
    name = "Criminels",
    categorises = "jobs",
    startExpanded = true,
    color = Color(240, 106, 90, 255),
    canSee = function(ply) return true end,
    sortOrder = 20,
}

DarkRP.createCategory{
    name = "Police",
    categorises = "jobs",
    startExpanded = true,
    color = Color(140, 200, 255, 255),
    canSee = function(ply) return true end,
    sortOrder = 30,
}

DarkRP.createCategory{
    name = "Gouvernement",
    categorises = "jobs",
    startExpanded = true,
    color = Color(183, 140, 242, 255),
    canSee = function(ply) return true end,
    sortOrder = 40,
}

DarkRP.createCategory{
    name = "Farm légal",
    categorises = "jobs",
    startExpanded = true,
    color = Color(255, 209, 102, 255),
    canSee = function(ply) return true end,
    sortOrder = 50,
}

DarkRP.createCategory{
    name = "Farm illégal",
    categorises = "jobs",
    startExpanded = true,
    color = Color(248, 144, 127, 255),
    canSee = function(ply) return true end,
    sortOrder = 60,
}

DarkRP.createCategory{
    name = "Service public",
    categorises = "jobs",
    startExpanded = true,
    color = Color(78, 168, 240, 255),
    canSee = function(ply) return true end,
    sortOrder = 70,
}





DarkRP.createCategory{
    name = "Famille",
    categorises = "jobs",
    startExpanded = true,
    color = Color(244, 154, 193, 255),
    canSee = function(ply) return true end,
    sortOrder = 75,
}




DarkRP.createCategory{
    name = "Staff",
    categorises = "jobs",
    startExpanded = true,
    color = Color(127, 232, 220, 255),
    canSee = function(ply) return KvnStaff ~= nil and KvnStaff.EstStaff(ply) end,
    sortOrder = 80,
}






DarkRP.createCategory{
    name = "Labo de méth",
    categorises = "entities",
    startExpanded = true,
    color = Color(248, 144, 127, 255),
    canSee = function(ply) return true end,
    sortOrder = 10,
}

DarkRP.createCategory{
    name = "Mine",
    categorises = "entities",
    startExpanded = true,
    color = Color(255, 209, 102, 255),
    canSee = function(ply) return true end,
    sortOrder = 20,
}




DarkRP.createCategory{
    name = "Pétrole",
    categorises = "entities",
    startExpanded = true,
    color = Color(255, 209, 102, 255),
    canSee = function(ply) return true end,
    sortOrder = 21,
}

DarkRP.createCategory{
    name = "Distillerie",
    categorises = "entities",
    startExpanded = true,
    color = Color(255, 209, 102, 255),
    canSee = function(ply) return true end,
    sortOrder = 22,
}

DarkRP.createCategory{
    name = "Smoothies",
    categorises = "entities",
    startExpanded = true,
    color = Color(255, 209, 102, 255),
    canSee = function(ply) return true end,
    sortOrder = 23,
}

DarkRP.createCategory{
    name = "Recyclage",
    categorises = "entities",
    startExpanded = true,
    color = Color(78, 168, 240, 255),
    canSee = function(ply) return true end,
    sortOrder = 30,
}



DarkRP.createCategory{
    name = "Imprimantes",
    categorises = "entities",
    startExpanded = true,
    color = Color(248, 144, 127, 255),
    canSee = function(ply) return true end,
    sortOrder = 40,
}








local function objets(nom, couleur, sortOrder)
    DarkRP.createCategory{
        name = nom,
        categorises = "entities",
        startExpanded = true,
        color = couleur,
        canSee = function(ply) return true end,
        sortOrder = sortOrder,
    }
end

local TURQUOISE = Color(34, 201, 190, 255)
local OR        = Color(255, 209, 102, 255)
local SAUMON    = Color(248, 144, 127, 255)
local ALERTE    = Color(240, 106, 90, 255)
local AZUR      = Color(78, 168, 240, 255)
local VIOLET    = Color(183, 140, 242, 255)
local CIEL      = Color(140, 200, 255, 255)
local LAGON     = Color(127, 232, 220, 255)

objets("Minage de crypto", OR, 24)
objets("Commerce", TURQUOISE, 5)
objets("Protection", LAGON, 6)

objets("Véhicules", TURQUOISE, 7)

objets("Cuisine", TURQUOISE, 8)

objets("Vigne", OR, 25)
objets("Soins", AZUR, 31)
objets("Braquage", ALERTE, 45)


objets("Entreprise", TURQUOISE, 4)




DarkRP.createCategory{
    name = "Braquage",
    categorises = "weapons",
    startExpanded = true,
    color = ALERTE,
    canSee = function(ply) return true end,
    sortOrder = 45,
}
















local function armurerie(nom, couleur, sortOrder)
    for _, sorte in ipairs({ "shipments", "weapons" }) do
        DarkRP.createCategory{
            name = nom,
            categorises = sorte,
            startExpanded = true,
            color = couleur,
            canSee = function(ply) return true end,
            sortOrder = sortOrder,
        }
    end
end

armurerie("Pistolets", AZUR, 10)
armurerie("Fusils à pompe", SAUMON, 20)
armurerie("Mitraillettes", VIOLET, 30)
armurerie("Fusils d'assaut", ALERTE, 40)
armurerie("Fusils de précision", OR, 50)

DarkRP.createCategory{
    name = "Munitions",
    categorises = "ammo",
    startExpanded = true,
    color = LAGON,
    canSee = function(ply) return true end,
    sortOrder = 10,
}











do
    local retirer = { ["Citizens"] = true, ["Civil Protection"] = true, ["Gangsters"] = true }
    local metiers = DarkRP.getCategories().jobs
    for i = #metiers, 1, -1 do
        if retirer[metiers[i].name] then table.remove(metiers, i) end
    end
end

