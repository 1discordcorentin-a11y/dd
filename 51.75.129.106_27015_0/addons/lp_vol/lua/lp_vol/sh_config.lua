-- oink.industries
-- lua source: addons/lp_vol/lua/lp_vol/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_vol : configuration (partagée). Montants PROVISOIRES (à recaler avec l'économie).
---------------------------------------------------------------------------]]
LPVol.Config = {
    -- 1.2.0 (29/10) : plus de métier « Voleur » ; l'outil s'achète au vendeur d'armes (lp_armurier) et sert à tous,
    -- SAUF aux métiers de service public (catégorie DarkRP du métier, jobs.lua) : ils ne peuvent ni s'en servir ni revendre.
    CategoriesInterdites = { ["Police nationale"] = true, ["RAID"] = true, ["Sapeurs-pompiers"] = true,
        ["Mairie"] = true, ["Staff"] = true, ["DIR"] = true },
    Outil = "hacktool",                 -- arme de l'addon Hackable server cabinet
    PoliceMin = 2,                      -- agents en service (lp_police) pour vider une armoire (1.3.0 : plus pour le receleur)
    PortesPubliques = false,            -- 1.3.1 (06/12) : false = TOUTES les portes se crackent (banque, commissariat, prison…) ;
                                        -- true = portes avec un groupe ou des métiers DarkRP refusées (ancien réglage)

    Vehicules = {
        Distance = 100,                 -- portée de l'outil (u), comme l'addon
        PoliceMin = 0,                  -- policiers en service pour cracker un véhicule (0 = aucun minimum, décision du 23/10)
        AlerteChance = 0.5,             -- appel 17 « vol de véhicule » une fois sur deux ; le propriétaire est toujours prévenu
        Expire = 3600,                  -- s : un véhicule volé non revendu n'est plus « volé » après ce délai
    },

    Receleur = {
        Nom = "Receleur",
        Modele = "models/player/group03/male_06.mdl",
        Rayon = 500,                    -- le véhicule doit être à moins de Rayon u du PNJ
        PoliceMin = 0,                  -- 1.3.0 (11/11) : revente possible sans policier en service
        -- 1.3.0 (11/11) : plus besoin d'avoir forcé le véhicule avec l'outil : le receleur prend aussi un véhicule que le vendeur
        -- vient de CONDUIRE (siège conducteur), garé près de lui depuis moins de DelaiConduite secondes.
        DelaiConduite = 600,
        Part = 0.15,                    -- rachat : 15 % du prix catalogue (lp_garage)
        Plafond = 30000,                -- rachat maximum
        -- 1.3.0 : 10 % → 20 %. Frais > rachat : un propriétaire qui fait revendre sa voiture par un complice puis la récupère
        -- au garage perd de l'argent (15 % touchés, 20 % payés) au lieu d'en gagner.
        Frais = 0.20,                   -- frais de récupération du propriétaire : 20 % du prix (payés au garage)
        DelaiVoleur = 900,              -- s entre deux reventes d'un même voleur
        DelaiVehicule = 7200,           -- s avant qu'un même véhicule puisse être revendu à nouveau
        Confirmation = 10,              -- s pour confirmer (2ᵉ appui sur E)
    },

    -- 1.4.0 (17/12) : pirater les distributeurs Blue's ATM avec l'outil (mini-jeu de l'outil, comme une porte)
    Distributeurs = {
        Actif = true,
        Classes = { atm_wall = true },  -- entités Blue's ATM (lp_blueatm)
        Distance = 150,                 -- u : distance max au début et à la fin du piratage
        PoliceMin = 2,                  -- agents en service (lp_police) ; ignoré en mode test (lp_vol_test)
        AlerteApres = 15,               -- s après le DÉBUT du piratage : appel 17 automatique (alarme), même si le pirate abandonne
        MontantMin = 3000,              -- liquide éjecté par le distributeur (tiré au hasard entre les deux), PROVISOIRE
        MontantMax = 6000,
        DelaiDistributeur = 1800,       -- s avant de pouvoir pirater à nouveau le même distributeur
        DelaiPirate = 900,              -- s entre deux piratages réussis d'un même joueur
    },

    Armoire = {
        Montant = 3000,                 -- argent liquide volé
        Delai = 1800,                   -- s : une armoire vidée ne peut plus l'être pendant ce délai
        Langue = "french",              -- langue par défaut de l'addon
        Options = { stealmoney = true },-- options gardées (décision du 23/10 : seulement « Voler de l'argent »)
    },
}

