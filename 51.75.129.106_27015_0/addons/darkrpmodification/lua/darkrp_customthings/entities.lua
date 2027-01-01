-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_customthings/entities.lua
--[[---------------------------------------------------------------------------
DarkRP custom entities
---------------------------------------------------------------------------

This file contains your custom entities.
This file should also contain entities from DarkRP that you edited.

Note: If you want to edit a default DarkRP entity, first disable it in darkrp_config/disabled_defaults.lua
    Once you've done that, copy and paste the entity to this file and edit it.

The default entities can be found here:
https://github.com/FPtje/DarkRP/blob/master/gamemode/config/addentities.lua

For examples and explanation please visit this wiki page:
https://darkrp.miraheze.org/wiki/DarkRP:CustomEntityFields

Add entities under the following line:
---------------------------------------------------------------------------]]

--[[---------------------------------------------------------------------------
Liberty Paris : équipement du Cuisinier (addon Realistic Fast Food v2.0.2)
Remplace les entités anglaises de l'addon (module « rfs_job_module » désactivé dans settings.lua).
Prix PROVISOIRES (ceux de l'addon) : fixés plus tard par le modèle économique.
Non repris : « Dishes » (commandes PNJ désactivées) et le distributeur (pas de nourriture sans cuisinier).
---------------------------------------------------------------------------]]

DarkRP.createEntity("Comptoir de commande (borne)", {
    ent = "rfs_terminal",
    model = "models/realistic_food_system/terminal.mdl",
    price = 200,
    max = 2,
    cmd = "lp_rfs_terminal",
    allowed = {TEAM_CUISINIER},
    category = "Restauration",
})

DarkRP.createEntity("Écran des commandes", {
    ent = "rfs_screen",
    model = "models/realistic_food_system/screen.mdl",
    price = 200,
    max = 1,
    cmd = "lp_rfs_screen",
    allowed = {TEAM_CUISINIER},
    category = "Restauration",
})

DarkRP.createEntity("Grill", {
    ent = "rfs_grill",
    model = "models/realistic_food_system/grill.mdl",
    price = 300,
    max = 1,
    cmd = "lp_rfs_grill",
    allowed = {TEAM_CUISINIER},
    category = "Restauration",
})

DarkRP.createEntity("Friteuse", {
    ent = "rfs_fryer",
    model = "models/realistic_food_system/fryer.mdl",
    price = 300,
    max = 1,
    cmd = "lp_rfs_fryer",
    allowed = {TEAM_CUISINIER},
    category = "Restauration",
})

DarkRP.createEntity("Fontaine à soda", {
    ent = "rfs_fountain",
    model = "models/realistic_food_system/soda_fountain_.mdl",
    price = 300,
    max = 1,
    cmd = "lp_rfs_fountain",
    allowed = {TEAM_CUISINIER},
    category = "Restauration",
})

DarkRP.createEntity("Planche à découper", {
    ent = "rfs_plank",
    model = "models/realistic_food_system/cutting_plank.mdl",
    price = 100,
    max = 1,
    cmd = "lp_rfs_plank",
    allowed = {TEAM_CUISINIER},
    category = "Restauration",
})

DarkRP.createEntity("Plan de montage des burgers", {
    ent = "rfs_plank_burger",
    model = "models/realistic_food_system/presentation_table.mdl",
    price = 100,
    max = 1,
    cmd = "lp_rfs_plank_burger",
    allowed = {TEAM_CUISINIER},
    category = "Restauration",
})

DarkRP.createEntity("Table de préparation", {
    ent = "rfs_table",
    model = "models/realistic_food_system/table.mdl",
    price = 200,
    max = 1,
    cmd = "lp_rfs_table",
    allowed = {TEAM_CUISINIER},
    category = "Restauration",
})

DarkRP.createEntity("Bac à condiments", {
    ent = "rfs_condiment_container",
    model = "models/realistic_food_system/condiment_container.mdl",
    price = 100,
    max = 1,
    cmd = "lp_rfs_condiment_container",
    allowed = {TEAM_CUISINIER},
    category = "Restauration",
})

DarkRP.createEntity("Plateau", {
    ent = "rfs_tray",
    model = "models/realistic_food_system/tray.mdl",
    price = 200,
    max = 2,
    cmd = "lp_rfs_tray",
    allowed = {TEAM_CUISINIER},
    category = "Restauration",
})

DarkRP.createEntity("Sac de livraison", {
    ent = "rfs_bag",
    model = "models/realistic_food_system/paper_bag.mdl",
    price = 150,
    max = 2,
    cmd = "lp_rfs_bag",
    allowed = {TEAM_CUISINIER},
    category = "Restauration",
})

DarkRP.createEntity("Carton de livraison", {
    ent = "rfs_box",
    model = "models/realistic_food_system/carton.mdl",
    price = 100,
    max = 1,
    cmd = "lp_rfs_box",
    allowed = {TEAM_CUISINIER},
    category = "Restauration",
})

-- Le F4 et le contrôle des dons côté serveur utilisent cette même liste.
DarkRP.createEntity("Pot à pourboires", {
    ent = "lp_pourboires",
    model = "models/hunter/blocks/cube025x025x025.mdl",
    price = 0,
    max = 1,
    cmd = "lp_tipjar",
    allowTools = true,
    allowed = {
        TEAM_CUISINIER, TEAM_BARMAN, TEAM_CHAUFFEUR_TAXI,
        TEAM_LIVREUR, TEAM_DEPANNEUR, TEAM_SDF,
    },
    category = "Pourboires",
})

-- 28/10 : laboratoire de meth (Zero's Methlab 2, adapté par lp_illegal 1.4.0) — réservé au Chimiste.
-- (le module F4 anglais de zmlab2 est désactivé dans settings.lua : DisabledCustomModules["zmlab2"])
DarkRP.createEntity("Tente-laboratoire (kit)", {
    ent = "zmlab2_tent",
    model = "models/zerochain/props_methlab/zmlab2_tentkit.mdl",
    price = 1000,
    max = 1,
    cmd = "lp_meth_tente",
    allowTools = true,
    allowed = {TEAM_CHIMISTE},
    category = "Laboratoire",
})
DarkRP.createEntity("Caisse d'équipement", {
    ent = "zmlab2_equipment",
    model = "models/zerochain/props_methlab/zmlab2_chest.mdl",
    price = 1000,
    max = 1,
    cmd = "lp_meth_equipement",
    allowed = {TEAM_CHIMISTE},
    category = "Laboratoire",
})

-- 05/12 : enceinte portable des joueurs (lp_enceinte 2.0.0, extension de 3D Stream Radio, Workshop 246756300).
-- Ouverte à tous les métiers. L'entité achetée est remplacée par une radio 3D Stream Radio appartenant au joueur ;
-- la limite réelle (1 par joueur, 20 sur le serveur) est contrôlée par lp_enceinte.
DarkRP.createEntity("Enceinte portable", {
    ent = "lp_enceinte_achat",
    model = "models/sligwolf/grocel/radio/ghettoblaster.mdl",
    price = 200,
    max = 1,
    cmd = "acheterenceinte",
    category = "Loisirs",   -- catégorie créée dans categories.lua (« Other » est masquée au F4 par lp_hud)
})

