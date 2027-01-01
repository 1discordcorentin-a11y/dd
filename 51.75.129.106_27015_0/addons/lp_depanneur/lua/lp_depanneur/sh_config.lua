-- oink.industries
-- lua source: addons/lp_depanneur/lua/lp_depanneur/sh_config.lua
LPDepanneur.Config = {
    -- Métiers (nom exact du métier DarkRP) qui peuvent utiliser le matériel Feu Vert :
    -- outils et treuil des camions, équipements d'atelier, peinture.
    Metiers = { ["Dépanneur"] = true },

    F4 = {
        Actif = true,
        -- Ne pas l'appeler « Dépannage » : lp_hud réserve cette catégorie à l'ancien lp_depannage,
        -- elle serait masquée pour tout le monde. Ne jamais mettre « Other ».
        Categorie = "Atelier",
        Max = 1,                       -- un exemplaire de chaque par dépanneur
        Equipements = {
            { classe = "fva_ciseaux",     nom = "Pont à ciseaux",     prix = 2500, cmd = "buypontciseaux",  modele = "models/feu_vert_atelier/ciseaux_socle.mdl" },
            { classe = "fva_pont2",       nom = "Pont deux colonnes", prix = 3000, cmd = "buypontcolonnes", modele = "models/feu_vert_atelier/pont2_base.mdl" },
            { classe = "fva_compresseur", nom = "Kit de peinture",    prix = 2000, cmd = "buykitpeinture",  modele = "models/feu_vert_atelier/compresseur.mdl" },
            { classe = "fva_banc",        nom = "Banc à rouleaux",    prix = 3000, cmd = "buybancrouleaux", modele = "models/feu_vert_atelier/banc_socle.mdl" },
        },
    },

    Pose = {
        Distance = 190,                -- l'équipement est posé à cette distance devant le joueur (unités)
        Minimum = 110,                 -- refus s'il y a un mur plus près que ça
    },

    Ranger = {
        Commande = "rangeratelier",    -- /rangeratelier en visant son équipement
        Portee = 300,
        Remboursement = 1,             -- part du prix rendue (1 = tout, 0 = rien)
    },

    -- 1.1.0 : déplacer SON équipement, gravity gun en main (clic droit dessus, clic droit pour poser, clic gauche pour annuler).
    Deplacer = {
        Actif = true,
        Arme = "weapon_physcannon",    -- gravity gun
        Portee = 250,                  -- distance maximale pour le prendre (unités)
        Duree = 90,                    -- s : au-delà, il retourne à sa place
        Opacite = 150,                 -- 0 à 255 : translucide pendant le déplacement
    },

    -- Menu Q : le matériel du développeur (camions, équipements, outils) réservé aux admins.
    MenuQAdmin = true,
}

