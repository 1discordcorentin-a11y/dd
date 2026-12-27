-- oink.industries
-- lua source: addons/floridarp_munitions/lua/floridarp_munitions/config.lua
FloridaRPMunitions = FloridaRPMunitions or {}
FloridaRPMunitions.Config = {
    -- Ravitaillement gratuit, stock de l'armurerie inépuisable.
    ReservePerType = 999,
    RespectEngineAmmoLimit = false,
    RefillMagazine = false, -- true : remplit aussi les chargeurs
    UseDistance = 150,
    UseCooldown = 1.5,
    MaxStations = 32,
    Model = "models/items/ammocrate_ar2.mdl",
    MenuLifetime = 45,
    EquipCooldown = 2,
    MaxMenuWeapons = 160,
    -- Braquage RP du casier : indépendant de la banque et du laboratoire.
    RobberyEnabled = true,
    RobberyMinPolice = 4,
    RobberySeconds = 30,
    RobberyCooldown = 600,
    RobberyFailedCooldown = 30,
    RobberyAmmoPerType = 90,
    RobberyAlertPolice = true,
    -- Une arme de poing et une arme automatique légère à la fois.
    -- Seules les classes réellement installées seront proposées.
    WeaponGroups = {
        pistol = {
            "m9k_glock", "m9k_hk45", "m9k_m92beretta", "m9k_deagle",
            "m9k_colt1911", "m9k_m1911", "m9k_usp", "m9k_sig_p229r",
            "m9k_coltpython", "m9k_model500", "m9k_model627", "m9k_m29satan",
            "m9k_model3russian", "m9k_ragingbull", "m9k_remington1858",
            "m9k_fiveseven", "m9k_p99", "m9k_makarov", "m9k_luger",
            "m9k_p08", "m9k_browning", "m9k_scoped_taurus", "m9k_p226", "m9k_p228", "m9k_m9", "m9k_m9a1",
            "m9k_usp45", "m9k_glock18", "m9k_glock17", "m9k_p2000",
        },
        smg = {
            "m9k_mp5", "m9k_mp5sd", "m9k_mp5k", "m9k_mp7", "m9k_ump45",
            "m9k_p90", "m9k_uzi", "m9k_mac10", "m9k_vector", "m9k_bizon",
            "m9k_thompson", "m9k_sten", "m9k_tec9", "m9k_mp40",
            "m9k_magpulpdr", "m9k_kac_pdw", "m9k_smgp90", "m9k_smgp7",
        },
        lmg = {
            "m9k_m60", "m9k_m249lmg", "m9k_m249", "m9k_pkm",
            "m9k_ares_shrike", "m9k_rpk", "m9k_rpk74", "m9k_mg36",
            "m9k_mg42", "m9k_m240", "m9k_m240b", "m9k_mg3",
            "m9k_ls26", "m9k_m1918bar", "m9k_m1918", "m9k_negev", "m9k_m249para", "m9k_m60e4",
        }
    },
    -- Les packs additionnels dont la catégorie indique précisément
    -- pistolets, SMG ou LMG sont également reconnus automatiquement.
    WeaponCategories = {
        pistol = {"m9k pistols","m9k pistol","m9k handguns","m9k revolvers","m9k pistols+"},
        smg = {"m9k submachine guns","m9k submachineguns","m9k smgs","m9k smg","m9k submachine guns+"},
        lmg = {"m9k light machine guns","m9k machine guns","m9k lmgs","m9k lmg","m9k machine guns+"},
    },

    -- Pas besoin de saisir chaque arme : toutes les classes M9K.
    WeaponPrefixes = { "m9k_" },

    -- Les exclusions passent TOUJOURS avant les autorisations.
    ExcludedCommands = {
        asvp = true, policemunicipale = true, municipal = true,
        pm = true, police_municipale = true,
    },
    ExcludedNames = {
        ["ASVP"] = true, ["Police Municipale"] = true,
        ["Agent de surveillance de la voie publique"] = true,
    },
    AllowedCommands = {
        policenationale = true, pn = true, police = true,
        bst = true, crs = true, bac = true, bri = true,
        responsablegeneral = true, responsable_general = true,
        commissaire = true, agentpenitentiaire = true,
        eris = true, mirador = true, opj = true,
        directeurprison = true, armurierpolice = true,
    },
    AllowedNames = {
        ["Police Nationale"] = true,
        ["BST"] = true, ["Brigade spécialisée de terrain (BST)"] = true,
        ["CRS"] = true,
        ["BAC"] = true, ["Brigade anticriminalité (BAC)"] = true,
        ["BRI"] = true, ["Brigade de recherche et d'intervention (BRI)"] = true,
        ["Responsable général"] = true, ["Commissaire"] = true,
        ["Agent pénitentiaire"] = true, ["ERIS"] = true,
        ["Mirador"] = true, ["OPJ"] = true,
        ["Officier de police judiciaire"] = true,
        ["Directeur de la prison"] = true,
        ["Armurier de la police"] = true,
    },
}

