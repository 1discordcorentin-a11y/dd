-- oink.industries
-- lua source: addons/lp_inventaire/lua/lp_inventaire/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_inventaire : configuration (partagée)
    v1.1 : « sac à dos » — un objet de l'équipement (lp_sac_a_dos), sélectionné avec le sélecteur
    d'armes habituel, remplace la poche DarkRP. 4 emplacements, 6 pour les VIP.
---------------------------------------------------------------------------]]
LPInv.Config = {
    Cases     = 4,      -- tout le monde
    CasesVIP  = 6,      -- VIP / VIP+ (statut lp_vip, NW2 « LP_VIP » posé par lp_personnages)

    Sac       = "lp_sac_a_dos",   -- SWEP du sac à dos (donné à chaque apparition)

    -- Armes que l'on peut ranger : toute arme basée sur une de ces bases (TFA), plus ArmesRangeables.
    -- Jamais : armes du métier, armes par défaut (DarkRP), Equipement.
    BasesArmes      = { "tfa_gun_base", "fas2_base", "fas2_base_shotgun" },   -- 1.8.0 : armes à feu FA:S 2.0
    ArmesRangeables = {},   -- ex. { weapon_pistol = true }
    -- v1.4 (décision du 23/10 : « tout mettre dans le sac ») :
    ToutesLesArmes  = true, -- toute arme se range (pas seulement TFA), sauf Equipement
    -- Armes du métier / dotation / armes par défaut : se rangent aussi, marquées « de service » :
    -- elles restent liées au joueur (ni posées, ni mises dans un coffre, ni lâchées à la mort),
    -- sont retirées du sac au changement de métier, et ne se cumulent pas avec celles redonnées à l'apparition.
    ArmesDeService  = true,

    -- Entités (v1.4) : clic gauche avec le sac sur une entité du monde → 1 emplacement, état conservé
    -- (copie duplicator, comme la poche DarkRP), posée de nouveau avec « Poser au sol ».
    Entites = {
        Actives = true,
        TailleMax = 16000,      -- octets de la copie (JSON) ; au-delà : refusé (entité trop complexe)
        -- jamais (systèmes, carte, outils) : classes exactes et débuts de classe
        Exclues = { player = true, worldspawn = true, lp_objet = true, lp_sac = true, lp_garage_pnj = true,
                    fadmin_jail = true, meteor = true, beam = true, keypad = true, keypad_wire = true },
        ExcluesPrefixes = { "func_", "env_", "info_", "path_", "trigger_", "point_", "logic_", "prop_door",
                            "prop_dynamic", "prop_vehicle", "prop_ragdoll", "npc_", "gmod_", "lp_gofast_",
                            "lp_gl_", "glide_", "batm_" },
        -- liseré rouge et pré-coché à la fouille de police
        IllegalesPrefixes = { "zgo2_", "zmlab2_", "money_printer", "sent_elegant_printer", "tbfy_bagged_item" },
        -- 1.7.3 : noms affichés dans le sac et les coffres (sinon : nom DarkRP / PrintName de l'entité)
        Noms = {
            zmlab2_item_crate = "Caisse de méthamphétamine",
            zmlab2_item_meth  = "Sachet de méthamphétamine",
            sent_elegant_printer = "Imprimante",          -- 1.8.1
            tbfy_bagged_item     = "Sac de butin",        -- 1.8.1 : sac du braquage de banque (PAYDAY)
            zmlab2_item_palette  = "Palette de méthamphétamine",  -- 1.8.4
            zgo2_jar             = "Bocal de weed",                -- 1.8.4
            rfs_bag              = "Sac à emporter",               -- 1.8.6
        },
    },

    -- 1.8.1 (08/12) : entités qui entrent DIRECTEMENT dans le coffre d'un véhicule (fenêtre du coffre, « À côté du
    -- véhicule » → Ranger), en plus de celles de la liste blanche ; elles ne vont jamais dans le sac à dos.
    -- Sorties du coffre, elles sont posées au sol derrière le véhicule.
    CoffreVehicule = {
        EntitesEnPlus = {
            sent_elegant_printer = true,   -- imprimantes (argent stocké, encre, état gardés ; limites d'imprimantes revérifiées à la sortie)
            tbfy_bagged_item     = true,   -- sacs de butin PAYDAY posés au sol (pas un sac porté, ni le sac d'un coffre de dépôt)
            zmlab2_item_palette  = true,   -- 1.8.4 : palettes de meth (caisses chargées gardées : variété, quantité, qualité)
            zgo2_jar             = true,   -- 1.8.4 : bocaux de weed posés au sol (variété et grammes gardés : à vérifier en jeu)
        },
    },

    -- 1.7.0 (demande du 05/11) : LISTE BLANCHE. Seules ces classes (armes, objets, entités) entrent dans le sac à dos,
    -- dans le coffre de la banque depuis les mains et dans le coffre des véhicules. Tout le reste est refusé
    -- (props, imprimantes, entités DarkRP…).
    -- Les objets déjà rangés avant la 1.7.0 restent dans le sac et peuvent en sortir ; ils n'entrent plus dans un coffre de véhicule.
    ListeBlanche = {
        Active = true,
        Classes = {
           lp_gilet_leger = true, lp_gilet_moyen = true, lp_gilet_lourd = true,   -- gilets pare-balles (05/11)
            jewelry_robbery_hammer = true, hacktool = true, lp_jerrican = true, lp_kit_crevaison = true, lp_serflex = true,
            tfa_tear_launcher = true, tfa_ins2_ak12 = true, tfa_ins2_ak74_r = true, tfa_mwr_ak74u = true, tfa_ins2_cz75 = true,
            tfa_ins2_deagle = true, tfa_mwr_fang45 = true, tfa_ins2_glock_p80 = true, tfa_ins2_gol = true,
            tfa_ins2_gsh18 = true, tfa_ins2_k98 = true, tfa_ins2_thanez_cobra = true, tfa_ins2_krissv = true,
            tfa_ins2_m9 = true, tfa_mwr_mac10 = true, tfa_mwr_uzi = true, tfa_ins2_mp7 = true, tfa_ins2_nova = true,
            tfa_ins2_remington_m24_sws = true, tfa_ins2_rpk_r = true, tfa_mwr_vz61 = true, tfa_ins2_spectre = true,
            tfa_nmrih_bcd = true, tfa_nmrih_bat = true, tfa_nmrih_spade = true, tfa_nmrih_wrench = true,
            tfa_nmrih_cleaver = true, tfa_nmrih_fubar = true, tfa_nmrih_fireaxe = true, tfa_nmrih_hatchet = true,
            tfa_nmrih_kknife = true, tfa_nmrih_machete = true, tfa_nmrih_etool = true, tfa_nmrih_crowbar = true,
            tfa_nmrih_pickaxe = true, tfa_nmrih_asaw = true, tfa_nmrih_sledge = true, tfa_nmrih_chainsaw = true,
            tfa_nmrih_lpipe = true, tfa_ins2_glock_p80_metier = true, tfa_ins2_m9_metier = true,
            tfa_ins2_remington_m24_sws_metier = true, tfa_ins2_cw_ar15_police = true, tfa_ins2_m107_police = true,
            tfa_ins2_fas2_g36c_police = true, tfa_ins2_glock_p80_police = true, tfa_ins2_417_police = true,
            tfa_ins2_ksg_police = true, tfa_ins2_m590o_police = true, tfa_ins2_m9_police = true, tfa_ins2_ump45_police = true,
            tfa_csgo_c4 = true, tfa_csgo_flash = true, tfa_csgo_frag = true, tfa_csgo_molly = true, fire_molotov = true,
            fire_stopper_grenade = true, rfs_hand_burger = true, rfs_fries = true, rfs_cup = true, bandage = true,
            first_aid_kit = true, tfa_mwr_mp5_police = true, ent_gas_tank = true, tfa_ammo_357 = true, tfa_ammo_ar2 = true,
            tfa_ammo_buckshot = true, tfa_ammo_pistol = true, tfa_ammo_smg1_grenade = true, tfa_ammo_smg1_grenade_large = true,
            tfa_ammo_smg = true, tfa_ammo_sniper_rounds = true, tfa_ammo_winchester = true,
            -- 1.8.0 (08/12) : armes à feu FA:S 2.0 (remplacent les TFA ci-dessus, gardées pour la lecture des anciens objets)
            fas2_glock20 = true, fas2_m1911 = true, fas2_ots33 = true, fas2_p226 = true, fas2_deagle = true, fas2_ragingbull = true,
            fas2_uzi = true, fas2_mac11 = true, fas2_mp5k = true, fas2_pp19 = true, fas2_mp5a5 = true, fas2_mp5sd6 = true,
            fas2_ak12 = true, fas2_ak74 = true, fas2_ak47 = true, fas2_rpk = true, fas2_an94 = true, fas2_galil = true,
            fas2_rk95 = true, fas2_sks = true, fas2_g3 = true, fas2_famas = true, fas2_sg550 = true, fas2_sg552 = true,
            fas2_m4a1 = true, fas2_g36c = true, fas2_sr25 = true, fas2_rem870 = true, fas2_m3s90 = true, fas2_toz34 = true,
            fas2_ks23 = true, fas2_m24 = true, fas2_m14 = true, fas2_m21 = true, fas2_m82 = true,
            lp_fas_glock20_metier = true, lp_fas_glock20_police = true, lp_fas_m1911_metier = true, lp_fas_p226_police = true,
            lp_fas_mp5a5_police = true, lp_fas_mp5sd6_police = true, lp_fas_rem870_police = true, lp_fas_m24_metier = true,
            zmlab2_item_crate = true, zmlab2_item_meth = true,      -- 1.7.3 (17/11) : caisses et sachets de meth (quantité, qualité, variété gardées)
            rfs_bag = true,                                         -- 1.8.6 (10/12) : sac à emporter du Cuisinier (Realistic Fast Food), contenu gardé
        },
    },

    -- Équipement : ne se range jamais (outils, mains, objets de service…)
    Equipement = {
        weapon_physgun = true, gmod_tool = true, gmod_camera = true,
        lp_mains = true, weapon_fists = true, keys = true, pocket = true, lp_carte_identite = true,
        lp_menottes = true, lp_permis_conduire = true, lp_cartes_grises = true, lp_sac_a_dos = true,
    },
    -- 1.4.1 : outils du staff, jamais rangés dans le sac ni lâchés dans le sac de mort
    -- (s'ajoutent à GM.Config.AdminWeapons de DarkRP, lus automatiquement)
    ArmesStaff = {
        weapon_keypadchecker = true,
    },

    -- Armes du sac = objets illégaux (liseré rouge, pré-cochés à la fouille de police)
    ArmesIllegales = true,

    -- Mort : le sac à dos tombe au sol avec tout son contenu (+ les armes tenues en main)
    SacDuree      = 300,    -- secondes avant disparition (5 min après la mort)
    SacModele     = "models/libertyparis/sac/lp_sac.mdl",   -- sac à dos au sol (pack de contenu Liberty Paris)
    SacModeleSecours = "models/props_c17/BriefCase001a.mdl",  -- tant que le modèle ci-dessus n'est pas installé
    SacDistance   = 130,

    -- Objets posés au sol / ramassés avec le sac (clic gauche) ou E
    SolMax        = 10,     -- par joueur
    SolDuree      = 600,
    RamasserDistance = 110,

    -- 1.6.0 (29/10) : coffres de la banque — chaque personnage y garde armes et objets (tout ce qui va dans le sac).
    -- Casiers posés par le staff (lp_coffre_poser) ; on y accède à côté d'un casier (E).
    Coffre = {
        Cases       = 10,       -- sans VIP
        CasesVIP    = 15,       -- VIP   (NW2Int « LP_VIP_Niveau » = 1, lp_personnages)
        CasesVIPPlus = 20,      -- VIP+  (niveau 2)
        Distance    = 140,      -- u : rester à côté du casier
        Nom         = "Coffres de la banque",
        Modele      = "models/props/cs_militia/footlocker01_closed.mdl",   -- 1.6.1 : malle (contenu Counter-Strike: Source)
        ArmesDeService = false, -- armes du métier / de dotation : jamais dans le coffre
    },

    Sauvegarde    = 5,      -- secondes : écritures regroupées (immédiates à la déconnexion / au changement de personnage)

    -- 1.7.2 (15/11) : détruire un objet du sac fait du bruit, entendu par les joueurs autour (≈ 15 m) : on sait que
    -- quelqu'un casse quelque chose, sans savoir quoi. Niveau = niveau sonore Source (75 ≈ voix forte ; 55 = avant).
    Destruction = {
        Sons = {
            "physics/cardboard/cardboard_box_break1.wav", "physics/cardboard/cardboard_box_break2.wav",
            "physics/cardboard/cardboard_box_break3.wav", "physics/plastic/plastic_box_break1.wav",
            "physics/plastic/plastic_box_break2.wav",
        },
        Niveau = 78,
        Delai  = 1.5,   -- secondes : pas plus d'un son par joueur pendant ce temps (destructions en rafale)
    },

    -- Gilets pare-balles (v1.3) : objets du sac ; enfilés → kevlar (armure) + gilet visible sur le personnage.
    -- Modèle, texture et son : addon Workshop « Gilet Par Balles | Tactical Under Armour Kevlar » (2928648793),
    -- à GARDER dans la collection (on ne modifie pas ses fichiers). Son entité « kevlar vest » est reprise
    -- (= gilet lourd) et son dessin automatique (sur tout joueur ayant de l'armure) est désactivé.
    -- Nos entités : lp_gilet_leger / lp_gilet_moyen / lp_gilet_lourd (menu Q « Liberty Paris », boutiques).
    -- E = enfiler (ou ranger dans le sac si on porte déjà un gilet) ; clic gauche avec le sac à dos = ranger.
    Gilets = {
        Modele  = "models/weapons/thenextscp/vest_w.mdl",
        Texture = "models/thenextscp/gilletparballe/vest",
        Relief  = "models/thenextscp/gilletparballe/vest_n",
        Son     = "item_bag_pickup.wav",
        -- position sur le torse (celle de l'addon, validée en jeu) : os, décalage, angle
        Os = "ValveBiped.Bip01_Spine2", Decalage = Vector(-1, 1.8, 0), Angle = Angle(0, 91, 90),
        -- gilet visible sur le joueur SAUF pour ces catégories de métiers (uniformes : l'armure reste, pas le visuel)
        SansVisuel = { ["Police nationale"] = true, ["RAID"] = true, ["Sapeurs-pompiers"] = true },
        -- teinte = multiplicateur de la texture (gris foncé d'origine) ; couleur = interface et icônes
        Types = {
            { id = "gilet_leger", nom = "Gilet pare-balles léger", kevlar = 25,  teinte = { 3.0, 3.0, 3.1 },   couleur = { 150, 152, 158 }, entites = { "lp_gilet_leger" } },                 -- gris
            { id = "gilet_moyen", nom = "Gilet pare-balles moyen", kevlar = 50,  teinte = { 0.42, 0.42, 0.45 }, couleur = { 44, 44, 48 },   entites = { "lp_gilet_moyen" } },                 -- noir
            { id = "gilet_lourd", nom = "Gilet pare-balles lourd", kevlar = 100, teinte = { 1.55, 1.75, 0.7 },  couleur = { 104, 112, 62 },  entites = { "lp_gilet_lourd", "kevlar vest" } },  -- vert olive
        },
    },

    ------------------------------------------------------------ 1.8.2 / 1.8.3 : armes FA:S lâchables (/drop), tous métiers
    -- Toute arme FA:S en main se lâche (sauf armes de service de la police). L'arme offerte par le métier (job.weapons)
    -- aussi ; garde-fou : après un lâcher, cette arme n'est plus offerte à ce personnage pendant Delai secondes
    -- (mort, réapparition, changement de métier compris). Lâchée, c'est une arme normale.
    ArmeVIP = {
        Actif = true,
        Delai = 1800,          -- 30 min réelles
    },

}

-- 1.9.0 (17/12) : aperçu 3D des objets dans les cases (cl_apercu.lua). Actif = false : retour aux icônes à plat.
-- Angle : vue de la caméra (tangage, lacet, roulis) ; Fov : champ de vision (plus petit = objet plus gros).
LPInv.Config.Apercu3D = { Actif = true, Fov = 28, Angle = Angle(14, 205, 0) }

