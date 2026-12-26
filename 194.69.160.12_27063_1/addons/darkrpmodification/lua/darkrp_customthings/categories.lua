-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/categories.lua
-- [resync serveur] Catégories de jobs. Les jobs référencent "Au spawn" et "Citizens"
-- (et non "Spawn"/"Civil") : garder les deux fichiers cohérents.

----- US -----

DarkRP.createCategory{
    name = "506th PIR (101st Airborne)",
    categorises = "jobs",
    startExpanded = true,
    color = Color(218, 184, 0),
    canSee = function(ply) return true end,
    sortOrder = 1,
}

DarkRP.createCategory{
    name = "67th Armored Regiment (2nd Armored)",
    categorises = "jobs",
    startExpanded = true,
    color = Color(100, 250, 45),
    canSee = function(ply) return true end,
    sortOrder = 2,
}

DarkRP.createCategory{
    name = "41st Armored Infantry Regiment (2nd Armored)",
    categorises = "jobs",
    startExpanded = true,
    color = Color(15, 250, 45),
    canSee = function(ply) return true end,
    sortOrder = 3,
}

DarkRP.createCategory{
    name = "2nd Military Police Platoon",
    categorises = "jobs",
    startExpanded = true,
    color = Color(52, 110, 255),
    canSee = function(ply) return true end,
    sortOrder = 4,
}

DarkRP.createCategory{
    name = "USAAF – IX Tactical Air Command",
    categorises = "jobs",
    startExpanded = true,
    color = Color(74, 98, 138),
    canSee = function(ply) return true end,
    sortOrder = 5,
}

----- ALL -----

DarkRP.createCategory{
    name = "37. Panzergrenadier-Regiment",
    categorises = "jobs",
    startExpanded = true,
    color = Color(150, 57, 45),
    canSee = function(ply) return true end,
    sortOrder = 10,
}

DarkRP.createCategory{
    name = "17. Panzer-Abteilung",
    categorises = "jobs",
    startExpanded = true,
    color = Color(243, 130, 177),
    canSee = function(ply) return true end,
    sortOrder = 11,
}

DarkRP.createCategory{
    name = "8. Fallschirmjäger Regiment",
    categorises = "jobs",
    startExpanded = true,
    color = Color(66, 53, 213),
    canSee = function(ply) return true end,
    sortOrder = 12,
}

DarkRP.createCategory{
    name = "Feldgendarmerie-Kompanie 17",
    categorises = "jobs",
    startExpanded = true,
    color = Color(255, 124, 0),
    canSee = function(ply) return true end,
    sortOrder = 13,
}

DarkRP.createCategory{
    name = "Luftwaffe – Luftflotte 3",
    categorises = "jobs",
    startExpanded = true,
    color = Color(96, 106, 126),
    canSee = function(ply) return true end,
    sortOrder = 14,
}

----- AUTRES -----

DarkRP.createCategory{
    name = "Recrue",
    categorises = "jobs",
    startExpanded = true,
    color = Color(0, 0, 0),
    canSee = function(ply) return true end,
    sortOrder = 90,
}

DarkRP.createCategory{
    name = "Au spawn",
    categorises = "jobs",
    startExpanded = true,
    color = Color(200, 200, 200),
    canSee = function(ply) return true end,
    sortOrder = 100,
}

DarkRP.createCategory{
    name = "FFI",
    categorises = "jobs",
    startExpanded = true,
    color = Color(98, 96, 145),
    canSee = function(ply) return true end,
    sortOrder = 101,
}

DarkRP.createCategory{
    name = "Job Perso",
    categorises = "jobs",
    startExpanded = true,
    color = Color(100, 250, 45),
    canSee = function(ply) return true end,
    sortOrder = 102,
}

DarkRP.createCategory{
    name = "Citizens",
    categorises = "jobs",
    startExpanded = true,
    color = Color(176, 176, 176),
    canSee = function(ply) return true end,
    sortOrder = 103,
}

-- Clergé (addon lbdh_clerge). Les jobs portent aussi isCivil : le F4 LBDH les
-- range dans l'onglet civil ; cette catégorie sert au menu Whitelist de GAS.
DarkRP.createCategory{
    name = "Clergé",
    categorises = "jobs",
    startExpanded = true,
    color = Color(120, 95, 60),
    canSee = function(ply) return true end,
    sortOrder = 104,
}

-- Événements : les cinq emplacements réutilisables de jobs.lua (LBDH_EventJob).
-- Le F4 LBDH les range dans son onglet Événement d'après le champ isEvent ;
-- cette catégorie sert au menu Whitelist de GAS.
DarkRP.createCategory{
    name = "Événement",
    categorises = "jobs",
    startExpanded = true,
    color = Color(170, 130, 60),
    canSee = function(ply) return true end,
    sortOrder = 105,
}

----- STAFF -----

DarkRP.createCategory{
    name = "Staff",
    categorises = "jobs",
    startExpanded = true,
    color = Color(52, 110, 255),
    canSee = function(ply) return true end,
    sortOrder = 200,
}

DarkRP.createCategory{
    name = "Prestige",
    categorises = "jobs",
    startExpanded = true,
    color = Color(176, 97, 255),
    canSee = function(ply) return true end,
    sortOrder = 201,
}

DarkRP.createCategory{
    name = "Animation",
    categorises = "jobs",
    startExpanded = true,
    color = Color(247, 112, 45),
    canSee = function(ply) return true end,
    sortOrder = 202,
}

-- Brevets : jobs PORTEURS, jamais jouables. Ils n'existent que pour porter une
-- whitelist GAS qui sert de qualification (voir addons/lbdh_dca). GAS liste les
-- jobs par categorie DarkRP sans regarder canSee (jobwhitelist/cl_menu.lua) :
-- la categorie reste donc visible dans le menu Whitelist alors que canSee la
-- masque partout ailleurs. Le F4 LBDH, lui, ignore ces jobs faute de side et de
-- regiment (mojito_f4/lua/lbdh_f4/cl_data.lua).
DarkRP.createCategory{
    name = "Brevets",
    categorises = "jobs",
    startExpanded = false,
    color = Color(150, 150, 150),
    canSee = function(ply) return false end,
    sortOrder = 203,
}

----- ENTITÉS -----

DarkRP.createCategory{
    name = "Sous Off",
    categorises = "entities",
    startExpanded = true,
    color = Color(176, 176, 176),
    canSee = function(ply) return true end,
    sortOrder = 2,
}

DarkRP.createCategory{
    name = "Clergé",
    categorises = "entities",
    startExpanded = true,
    color = Color(120, 95, 60),
    canSee = function(ply) return true end,
    sortOrder = 3,
}

-- Objets des régiments (table stratégique, postes radio, caisse de mines) : entities.lua les range sous
-- « Régiments ». Sans cette déclaration, DarkRP levait une erreur par objet au chargement de chaque joueur.
DarkRP.createCategory{
    name = "Régiments",
    categorises = "entities",
    startExpanded = true,
    color = Color(176, 176, 176),
    canSee = function(ply) return true end,
    sortOrder = 4,
}

