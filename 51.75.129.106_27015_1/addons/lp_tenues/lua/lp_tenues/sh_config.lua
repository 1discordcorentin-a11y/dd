-- oink.industries
-- lua source: addons/lp_tenues/lua/lp_tenues/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_tenues : configuration (partagée)
---------------------------------------------------------------------------]]
LPTenues.Config = {
    Delai = 3,                -- secondes minimum entre deux changements en jeu
    Skins = true,             -- proposer aussi les variantes de skin du modèle

    -- Noms affichés : nom du bodygroup dans le modèle (en minuscules) → libellé.
    -- Un nom absent est affiché tel quel, mis en forme (« jacket_open » → « Jacket open »).
    -- Pour connaître les noms exacts : lp_bodygroups.lua (relevé), ou l'éditeur en jeu.
    Libelles = {
        torso = "Haut", top = "Haut", tops = "Haut", shirt = "Chemise", shirts = "Chemise",
        jacket = "Veste", jackets = "Veste", coat = "Manteau", hoodie = "Sweat",
        body = "Corps", legs = "Bas", leg = "Bas", pants = "Pantalon", trousers = "Pantalon",
        shoes = "Chaussures", shoe = "Chaussures", feet = "Chaussures", boots = "Chaussures",
        hat = "Couvre-chef", hats = "Couvre-chef", cap = "Casquette", headwear = "Couvre-chef",
        hair = "Cheveux", beard = "Barbe", facialhair = "Barbe", glasses = "Lunettes", eyewear = "Lunettes",
        gloves = "Gants", hands = "Mains", tie = "Cravate", ties = "Cravate", watch = "Montre",
        bag = "Sac", backpack = "Sac à dos", mask = "Masque", necklace = "Collier", chain = "Chaîne",
        earrings = "Boucles d'oreilles", scarf = "Écharpe", belt = "Ceinture", vest = "Gilet",
    },

    -- Bodygroups jamais proposés ni acceptés (noms en minuscules) : équipement de métier, etc.
    Masquer = {
        -- police = true, badge = true, kevlar = true,
    },

    LibelleSkin = "Variante",

    -- 1.6.0 (25/12) : tenue modulable de la Police nationale (pack « pn_tenues », voir sh_pn.lua).
    -- Le grade et l'écusson de la tenue ne se choisissent pas au vestiaire : ils suivent lp_police.
    PN = {
        -- numéro de grade lp_police (par corps) → rang de l'écusson de grade dans PNTenues.Grades du pack
        --   police / raid : PA, GPX, SBC, BC, MAJ, ELT, LTN, CNE, CDT ; commissaire : COM, CDV, CG
        Grades = {
            police      = { 2, 5, 6, 8, 9, 12, 14, 15, 16 },
            raid        = { 2, 5, 6, 8, 9, 12, 14, 15, 16 },
            commissaire = { 20, 21, 21 },
        },
        -- écusson d'épaule (rang dans PNTenues.Ecussons) : 1 Sécurité publique, 4 DOPC CM, 9 DCPJ Paris,
        -- 13 BAC 75N, 16 RAID, 18 CRS. Un agent qui a plusieurs spécialités porte la première d'OrdreEcussons.
        Ecussons = { defaut = 1, raid = 16, pj = 9, bac = 13, crs = 18, cmp = 4 },
        OrdreEcussons = { "pj", "bac", "crs", "cmp" },
        -- 1.6.5 (26/12, décision de Nika : « je veux rien d'automatique, tout est modulable par les joueurs eux-mêmes ») :
        -- le GRADE et l'ÉCUSSON se choisissent au vestiaire comme le reste (lignes « Grade » et « Écusson »), sans
        -- aucune restriction. Les tables Grades / Ecussons ci-dessus ne servent plus que si on remet une ligne à true :
        -- la ligne disparaît alors de l'éditeur et la valeur suit de nouveau le grade / la spécialité de lp_police.
        Automatique = { grade = false, ecusson = false },
    },

    -- 1.5.0 (17/11) : tenues enregistrées (« Mes tenues ») dans chaque vestiaire, par personnage et par vestiaire
    Favoris = {
        Max = 8,              -- tenues enregistrées par vestiaire
        NomMax = 24,          -- caractères
    },
}

