-- oink.industries
-- lua source: addons/lp_payday/lua/lp_payday/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_payday : réglages appliqués à PAYDAY Bank Robbery (GModStore, non modifié) — 28/10/2026
    Coffres-forts : ButinTotal (350 000 € par braquage complet, 28/12). Coffres de dépôt : montants de base
    multipliés par l'indice économique du vendeur d'armes (0,8 à 1,5).
---------------------------------------------------------------------------]]
LPPD.Config = {
    ---------------------------------------------------------------- qui, quand (décisions du 28/10)
    PoliceMin = 4,             -- policiers (métiers de GAMEMODE.CivilProtection) pour toucher à la banque
    JoueursMin = 2,
    Delai     = 7200,          -- s entre deux braquages de la banque (tout le serveur), compté depuis le début
    Fenetre   = 900,           -- s pendant lesquelles l'équipe peut percer / faire sauter / crocheter après le début
    Alarme    = 60,            -- s : alarme silencieuse après le début (crochetage) ; perceuse / explosif = tout de suite
    AlarmeSon = "ambient/alarms/alarm1.wav",
    AlarmeDuree = 120,         -- s de sirène à la banque
    -- musique au lancement du braquage (demandée le 28/10) : joueurs à moins de MusiqueRayon de la banque ;
    -- coupée à la fin de la fenêtre ; volume par joueur : lp_braquage_musique (0 à 1)
    Musique = "music/hl2_song20_submix0.mp3",
    MusiqueRayon = 2000,

    ---------------------------------------------------------------- réglages PAYDAY forcés
    PAYDAY = {
        -- caméras et détecteurs de métaux : NON utilisés (décision du 28/10) ; badges : supprimés
        EnableCCTVScanWeapons = false, DetectModeWeapon = 4, DetectModeJob = 4, DetectorWanted = false,
        AlarmNotifyCops = false,               -- l'alarme passe par lp_payday (appel 17 + carte Situation)
        KeycardRemoveOnJobSwitch = true,
        SafeHealth = 0,                        -- un coffre ne s'ouvre pas en tirant dessus : perceuse ou explosif
        -- PAYDAY tire math.random(DrillMaxTime, DrillMinTime) (arguments inversés) : on inverse aussi les valeurs pour
        -- obtenir un intervalle valide (120 à 180 s) quelle que soit la version de Lua
        DrillMaxTime = 120, DrillMinTime = 180, DrillJamChance = 10,
        ExplosiveTime = 8,
        DoorRespawnTimer = 600,                -- porte de la salle des coffres « soufflée » pendant 10 min
        RequirementScale = false, RequiredBankers = 0,
        PolicePercentAmount = 0.05,            -- prime de la police au dépôt (comme le convoyeur)
        CacheResetCD = 3600,                   -- caches d'armes : 1 h
        CacheLockpickTime = 15, DepositboxLockpickTime = 25,
        ExplosivesSafes = true,
    },

    -- caches d'armes du commissariat
    -- 1.0.11 (21/12) : plus de pistolets : PM au minimum, fusils d'assaut et armes de précision (demande de l'utilisateur).
    -- Une arme est tirée au hasard dans la liste : une classe répétée sort plus souvent.
    --   PM ≈ 44 % (12/27) · fusils ≈ 33 % (9/27) · précision ≈ 19 % (5/27) · Barrett M82 ≈ 4 % (1/27, ajouté à la demande de l'utilisateur).
    ArmesCaches = {
        "fas2_mac11", "fas2_mac11", "fas2_mac11", "fas2_uzi", "fas2_uzi", "fas2_uzi",
        "fas2_mp5k", "fas2_mp5k", "fas2_mp5k", "fas2_pp19", "fas2_pp19", "fas2_pp19",
        "fas2_ak47", "fas2_ak74", "fas2_ak12", "fas2_sks", "fas2_galil", "fas2_an94", "fas2_rk95", "fas2_rpk", "fas2_g3",
        "fas2_m14", "fas2_m14", "fas2_m24", "fas2_m24", "fas2_m21",
        "fas2_m82",
    },
    -- 1.0.10 (10/12) : caisses d'armes posées au commissariat → la police est prévenue dès qu'on force un cadenas
    AlerteCaches = {
        Actif = true,
        Delai = 120,            -- s : une seule alerte par caisse pendant ce délai
        Duree = 300,            -- s : point sur la carte Situation de la tablette
        Texte = "Alarme : effraction des caisses d'armes du commissariat !",
        Son   = "ambient/alarms/klaxon1.wav",
    },

    ---------------------------------------------------------------- butin des coffres-forts (1.0.12, 28/12)
    -- Demande du 28/12 : la banque doit être le plus gros gain du serveur.
    -- ButinTotal = ce que rapporte un braquage COMPLET (tous les coffres-forts vidés), en euros. La somme est
    -- partagée à parts égales entre les coffres-forts posés : 3 coffres = 116 670 € chacun, 5 coffres = 70 000 €.
    -- Elle ne dépend plus de l'indice économique ni du hasard. Chaque coffre-fort contient un sac de liasses.
    -- 0 = anciens montants (liste Coffres ci-dessous × indice).
    -- Les coffres de dépôt (grilles) restent à part : liste CoffresDepot × indice, en plus du total.
    ButinTotal = 350000,

    ---------------------------------------------------------------- contenu (valeurs de base × indice)
    -- Coffres : utilisé seulement si ButinTotal = 0 (sauf la 1re ligne, qui donne le modèle du sac de liasses)
    -- ≈ 3 coffres-forts + 2 grilles de coffres de dépôt ≈ 36 000 € × indice par braquage
    -- 1.0.9 (07/11, économie « 4 000 €/h ») : toutes les valeurs × 0,6
    Coffres = {
        { Name = "Liasses de billets", Model = "models/tobadforyou/cash_stack.mdl", Skin = 2, ModelScale = 2.5, Value = { 6000, 9000 }, SpawnChance = 80, VectorAdj = Vector(0, 0, 11.5) },
        { Name = "Lingots d'or", Model = "models/okxapack/valuables/valuable_bar_small_stack_double.mdl", Skin = 0, ModelScale = 1, Value = { 10800, 14400 }, SpawnChance = 15, VectorAdj = Vector(0, 0, 3) },
        { Name = "Lingots d'argent", Model = "models/okxapack/valuables/valuable_bar_small_stack_double.mdl", Skin = 2, ModelScale = 1, Value = { 8400, 10800 }, SpawnChance = 15, VectorAdj = Vector(0, 0, 3) },
        { Name = "Lingots de platine", Model = "models/okxapack/valuables/valuable_bar_small_stack_double.mdl", Skin = 1, ModelScale = 1, Value = { 7200, 9600 }, SpawnChance = 15, VectorAdj = Vector(0, 0, 3) },
        { Name = "Documents confidentiels", Model = "models/props_c17/BriefCase001a.mdl", Skin = 0, ModelScale = 1, Value = { 15000, 21000 }, SpawnChance = 3, VectorAdj = Vector(0, 0, 11) },
    },
    CoffresDepot = {
        { Name = "Liasses de billets", Model = "models/tobadforyou/cash_stack.mdl", Skin = 2, ModelScale = 1, Value = { 480, 900 }, SpawnChance = 80, VectorAdj = Vector(0, 0, 0) },
        { Name = "Lingot d'or", Model = "models/okxapack/valuables/valuable_bar_small.mdl", Skin = 0, ModelScale = 1.3, Value = { 900, 1500 }, SpawnChance = 25, VectorAdj = Vector(0, 0, -4.5) },
        { Name = "Lingot d'argent", Model = "models/okxapack/valuables/valuable_bar_small.mdl", Skin = 2, ModelScale = 1.3, Value = { 720, 1080 }, SpawnChance = 25, VectorAdj = Vector(0, 0, -4.5) },
        { Name = "Lingot de platine", Model = "models/okxapack/valuables/valuable_bar_small.mdl", Skin = 1, ModelScale = 1.3, Value = { 600, 900 }, SpawnChance = 25, VectorAdj = Vector(0, 0, -4.5) },
        { Name = "Médicaments", Model = "models/props_lab/jar01b.mdl", Skin = 0, ModelScale = 0.7, Value = { 480, 900 }, SpawnChance = 25, VectorAdj = Vector(0, 0, 0) },
        { Name = "Disque de données", Model = "models/props_lab/reciever01a.mdl", Skin = 0, ModelScale = 0.6, Value = { 1200, 1800 }, SpawnChance = 10, VectorAdj = Vector(0, 0, -2) },
    },

    -- matériel PAYDAY retiré du F4 (vendu par le vendeur d'armes)
    MaterielF4 = { tbfy_pdr_emp = true, tbfy_pdr_drill = true, tbfy_pdr_explosives = true },
}

