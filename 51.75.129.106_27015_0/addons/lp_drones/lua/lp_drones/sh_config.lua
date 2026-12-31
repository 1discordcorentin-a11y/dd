-- oink.industries
-- lua source: addons/lp_drones/lua/lp_drones/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_drones : réglages (partagé)
    Drone de reconnaissance du RAID, basé sur AVDrones (GModStore, licence d'Ayatoo) sans en modifier
    les fichiers. Un seul achat au F4 donne : la tablette de pilotage, le chargeur et le drone.
---------------------------------------------------------------------------]]
LPDrones = LPDrones or {}
LPDrones.Version = "1.0.2"   -- 28/12/2026 : pilotage — le joueur reçoit le numéro du drone relié (caméra, commandes, affichage) ; 1.0.1 (17/12) : portée 200 m, autonomie 15 min

LPDrones.Config = {
    -- métiers autorisés : catégorie DarkRP des métiers (jobs.lua : « RAID » = Opérateur et Chef du RAID)
    CategorieMetiers = "RAID",

    -- F4
    Categorie = "Équipement RAID",     -- catégorie F4 propre (jamais « Other »)
    Nom = "Drone de reconnaissance",
    Commande = "droneraid",
    Prix = 3000,                       -- PROVISOIRE, à fixer avec l'économie
    DelaiRachat = 30,                  -- s entre deux achats (après un rangement ou une destruction)

    -- le drone (propriétés AVDrones, type « base » : drone simple, sans arme ni action)
    Drone = {
        type = "base",
        name = "Drone RAID",
        health = 120,
        acceleration = 12,
        maxHeight = 1600,              -- altitude absolue (unités) ; sol de la carte vers 96, plafond du monde 1718
        maxRange = 110250000,          -- distance AU CARRÉ : 10 500 u ≈ 200 m autour du pilote (1.0.1, 17/12)
    },
    Autonomie = 0.0222,                -- énergie perdue toutes les 0,2 s en vol : 100 → 0 en ≈ 15 min (1.0.1, 17/12 ; AVDrones : 0,1 ≈ 3 min)

    -- E sur son drone posé (pas en vol) : drone et chargeur rangés, prix remboursé
    Rangement = true,
    DistanceRangement = 120,
}

