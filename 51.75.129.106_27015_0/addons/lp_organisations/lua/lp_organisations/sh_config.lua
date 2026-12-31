-- oink.industries
-- lua source: addons/lp_organisations/lua/lp_organisations/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_organisations : réglages (partagé)
    Montants en euros (argent DarkRP), durées en secondes.
    Valeurs de départ (29/10/2026) : à rééquilibrer avec l'économie globale.
---------------------------------------------------------------------------]]
LPOrg.Config = {
    ---------------------------------------------------------------- création
    Creation = {
        Cout = 25000,              -- liquide
        AncienneteMin = 24 * 3600, -- âge minimal du personnage (anti-création jetable) ; 0 = aucun
        MembresMin = 2,            -- membres (chef compris) à réunir… (1.3.0 : 2, décision du 29/10)
        DelaiMembres = 24 * 3600,  -- … dans ce délai, sinon dissolution
        Remboursement = 0.5,       -- part du coût rendue au chef en cas de dissolution automatique
        DelaiChangement = 24 * 3600, -- après avoir quitté une organisation, avant d'en rejoindre une autre
        InvitationDuree = 600,     -- une invitation reste valable 10 min
        InviterDistance = 200,     -- u : on invite le joueur qu'on vise, de près
    },
    Nom = { Min = 3, Max = 24 },
    Sigle = { Min = 2, Max = 4 },
    MotsInterdits = { "admin", "staff", "police", "gendarm", "nazi", "hitler", "fdp", "nique", "pute", "salope", "bougnoul", "negro", "nègre" },

    -- couleurs et emblèmes au choix (index stockés en base : ne pas réordonner, seulement ajouter à la fin)
    Couleurs = {
        { 229, 72, 77 }, { 255, 150, 60 }, { 240, 200, 70 }, { 70, 190, 110 }, { 60, 190, 200 },
        { 62, 130, 255 }, { 140, 108, 255 }, { 230, 90, 180 }, { 200, 205, 215 }, { 120, 90, 60 },
    },
    Emblemes = { "shield", "etoile", "key", "moon", "hash", "lock", "wallet", "nav", "bell", "camera" },

    ---------------------------------------------------------------- grades
    GradesMax = 6,                 -- chef compris
    GradesDefaut = {               -- créés avec l'organisation (le premier est le chef, non supprimable)
        { nom = "Chef" },
        { nom = "Lieutenant", perms = { "INVITER", "EXCLURE", "DEPOSER", "RETIRER", "POINTS", "MESSAGES" }, plafond = 20000 },
        { nom = "Membre", perms = { "DEPOSER", "MESSAGES" }, plafond = 0 },
    },

    ---------------------------------------------------------------- niveaux
    -- influence = influence minimale pour monter ; cout = payé par la caisse au passage de niveau
    Niveaux = {
        { nom = "Bande",  membres = 8,  caisse = 250000 },
        { nom = "Gang",   membres = 12, caisse = 500000,  influence = 2000, cout = 100000 },
        { nom = "Cartel", membres = 16, caisse = 1000000, influence = 6000, cout = 250000 },
    },

    ---------------------------------------------------------------- caisse
    Caisse = {
        DepotDuree = 120,          -- transfert en cours avant que l'argent arrive dans la caisse
        DepotMin = 100,
        BlessureDelai = 60,        -- pas de dépôt / retrait si blessé depuis moins de 60 s
        Saisie = 0.10,             -- part saisie quand la police écroue un membre qui a accès à la caisse
        SaisieMax = 50000,
        SaisieDelai = 3600,        -- une saisie par heure au plus et par organisation
        ActiviteRecente = 1800,    -- l'écrou compte s'il suit une activité illégale de moins de 30 min
    },

    ---------------------------------------------------------------- influence
    Influence = {
        -- par source : fixe (points par action) et/ou parMille (points par tranche de 1 000 € gagnés)
        Sources = {
            drogue     = { parMille = 1 },     -- ventes de weed / meth au PNJ
            payday     = { parMille = 2 },     -- butin du braquage de la banque revendu
            convoyeur  = { parMille = 2 },     -- mallette du fourgon forcée
            bijouterie = { parMille = 1.5 },
            magasin    = { fixe = 50 },        -- braquage de supérette réussi
            gofast     = { fixe = 150 },       -- go-fast livré (une fois par organisation)
            vol        = { fixe = 30 },        -- véhicule volé revendu
        },
        PointHeure = 10,           -- par point de deal tenu, chaque heure
        PrisePoint = 100,          -- point pris (le perdant perd autant)
        Ecrou = -50,               -- membre écroué après une activité illégale récente
        Saisie = -100,             -- caisse saisie
        Confiscation = -10,        -- objet illégal confisqué à un membre (par objet)
        Erosion = 0.15,            -- chaque lundi à 6 h
        EvolutionJours = 7,        -- « évolution » affichée au classement
    },

    ---------------------------------------------------------------- points de deal
    Points = {
        Taxe = 0.10,               -- part prélevée sur les ventes de drogue d'un non-membre dans un point tenu
        RayonDefaut = 600,         -- u (~11 m)
        -- 1.3.0 (29/10) : prise EN JEU uniquement : E sur le mât du drapeau, arme en main, au moins 2 membres armés dans la zone,
        -- 3 min ; pas d'appel 17 ni de minimum de policiers ; l'organisation qui tient le point est prévenue
        PriseDuree = 180,          -- s de présence
        PriseMax = 900,            -- abandon au-delà
        AttaquantsMin = 2,         -- membres ARMÉS (arme en main) dans la zone
        PoliceMin = 0,             -- policiers en service exigés (0 = aucun)
        AlertePolice = false,      -- appel 17 « rassemblement suspect » au lancement
        ArmeRequise = true,        -- arme en main pour lancer et pour compter parmi les attaquants
        -- armes reconnues : armes FA:S (fas2_*, lp_fas_*, base fas2_base), armes TFA (tfa_*, base tfa_gun_base), et cette liste
        ArmesAutres = { weapon_pistol = true, weapon_357 = true, weapon_smg1 = true, weapon_ar2 = true, weapon_shotgun = true,
            weapon_crossbow = true, weapon_rpg = true, weapon_crowbar = true, weapon_stunstick = true },
        PriseConfirmation = 5,     -- s : 2ᵉ appui sur E pour confirmer
        Protection = 2 * 3600,     -- après une prise, le point ne peut pas être repris
        Afficher = true,           -- nom du point et organisation visibles de tous à proximité
        AfficherDistance = 900,
        -- 1.2.0 : drapeau planté sur chaque point (dessiné par le client, aucun contenu à télécharger) :
        -- couleur et sigle de l'organisation qui le tient, blanc cassé quand il est libre
        Drapeau = { Actif = true, Distance = 3500, Hauteur = 150, Largeur = 64, HauteurToile = 40 },
    },

    ---------------------------------------------------------------- diplomatie et guerres
    Guerre = {
        Cout = 50000,              -- payé par la caisse du déclarant
        Preavis = 1800,
        Duree = 24 * 3600,
        Cooldown = 72 * 3600,      -- entre les deux mêmes organisations
        PointsPrise = 3,
        PointsEcrou = 1,           -- membre adverse écroué par la police
        PointsActivite = 1,        -- activité criminelle réussie pendant la guerre
        Tribut = 0.15,             -- part de la caisse du perdant versée au vainqueur
        TributMax = 150000,
        InfluenceGain = 0.20,      -- part de l'influence du perdant gagnée par le vainqueur…
        InfluenceGainMax = 1000,   -- … plafonnée
        InfluencePerte = 0.20,     -- part de son influence perdue par le perdant
    },
    AlliesMax = 2,
    PropositionDuree = 600,

    ---------------------------------------------------------------- saisons (un mois calendaire)
    Saison = {
        Reste = 0.30,              -- part de l'influence gardée au début d'une saison
        -- récompenses du podium : argent versé dans la caisse + lot d'armes à retirer pendant la saison suivante
        Recompenses = {
            { titre = "or",     argent = 300000, armes = { "fas2_ak74", "fas2_ak74", "fas2_deagle", "fas2_deagle" } },
            { titre = "argent", argent = 200000, armes = { "fas2_ak47", "fas2_ak47", "fas2_pp19" } },
            { titre = "bronze", argent = 100000, armes = { "fas2_uzi", "fas2_uzi", "fas2_m1911" } },
        },
        LotDuree = 31 * 24 * 3600, -- un lot non retiré expire
    },

    ---------------------------------------------------------------- membres
    -- métiers « service public » : le personnage reste membre mais ne peut plus rien faire pour l'organisation
    CategoriesService = { ["Police nationale"] = true, ["RAID"] = true, ["Sapeurs-pompiers"] = true,
        ["Mairie"] = true, ["Staff"] = true, ["DIR"] = true },
    -- repère (pastille) au-dessus des membres de son organisation, vu des seuls membres.
    -- 1.1.1 (29/10) : désactivé à la demande de l'utilisateur ; Actif = true pour le remettre.
    Reperes = { Actif = false, Distance = 1500 },

    Messages = { Max = 160, ParMinute = 8 },
    Journal = { Memoire = 60, Jours = 90 },
}

