-- oink.industries
-- lua source: gamemodes/jailbreak/gamemode/!config/sh_mine_exterieure.lua
-- ============================================================
--  LA MINE EXTÉRIEURE (vieux bâtiment de la mine, au sud-ouest)
--  Après un changement : redémarrer le serveur.
-- ============================================================
JailBreak.Config.MineExterieure = {

    -- ARGENT
    lingots_par_rocher = 3,        -- lingots lâchés par un rocher cassé
    argent_par_lingot = 80,        -- argent gagné par lingot ramassé (un rocher de la prison paie 100 en tout)

    -- DURÉES (en secondes)
    secondes_retour_rocher = 90,   -- un rocher cassé revient après ce temps
    secondes_vie_lingot = 120,     -- un lingot laissé au sol disparaît après ce temps

    -- ROCHERS : { position, direction en degrés }. Ajouter ou retirer une ligne = un rocher de plus ou de moins.
    rochers = {
        { Vector(-5220, -4585, 133.3), 40 },    -- devant la galerie
        { Vector(-5110, -4740, 133.3), 200 },   -- devant la galerie
        { Vector(-5375, -4985, 133.3), 130 },   -- devant la galerie
        { Vector(-5290, -5140, 133.3), 30 },    -- devant la galerie
        { Vector(-6700, -4640, 76.6), 70 },     -- dans la salle au fond du tunnel
        { Vector(-6717, -4825, 76.9), 160 },    -- dans la salle au fond du tunnel
        { Vector(-6395, -4838, 77.1), 250 },    -- dans la salle au fond du tunnel
    },

    -- MARCHAND D'ARMES (il ne vend qu'aux évadés)
    marchand = true,                                   -- false = pas de marchand à la mine
    marchand_position = Vector(-5370, -4640, 133),  -- devant la galerie
    marchand_direction = -45,                          -- en degrés
    -- Ce qu'il vend et à quel prix. Effacer une ligne = il ne vend plus cet article.
    marchand_articles = {
        { id = "arccw_ur_m1911", price = 350 },      -- Pistolet M1911
        { id = "arccw_ur_329", price = 500 },        -- Revolver 329
        { id = "arccw_ur_deagle", price = 800 },     -- Desert Eagle
        { id = "arccw_ur_mp5", price = 1200 },       -- MP5
        { id = "arccw_ur_db", price = 900 },         -- Fusil à pompe double canon
        { id = "arccw_ur_spas12", price = 1500 },    -- Fusil à pompe SPAS-12
        { id = "arccw_ur_ak", price = 1800 },        -- AK
        { id = "arccw_ur_g3", price = 2000 },        -- G3
        { id = "arccw_ur_aw", price = 2600 },        -- Fusil de précision AW
        { id = "uc_optic_micro_t1", price = 150 },   -- Viseur point rouge
        { id = "uc_optic_eotech553", price = 200 },  -- Viseur holographique
        { id = "uc_optic_leupold_dppro", price = 120 }, -- Petit viseur
        { id = "uc_optic_acog", price = 350 },       -- Lunette ACOG
        { id = "jb_optic_sniper", price = 500 },     -- Lunette de précision
        { id = "uc_muzzle_supp_tac", price = 400 },  -- Silencieux tactique
        { id = "uc_muzzle_supp_pbs1", price = 400 }, -- Silencieux PBS-1
        { id = "uc_muzzle_supp_salvo", price = 400 }, -- Silencieux Salvo
        { id = "uc_grip_kacvfg", price = 150 },      -- Poignée avant
        { id = "uc_grip_handstop", price = 150 },    -- Arrêt de main
        { id = "uc_stock_pistol", price = 180 },     -- Crosse de pistolet
        { id = "weapon_jb_lockpick", price = 120 },  -- Crochet
        { id = "weapon_jb_crowbar", price = 250 },   -- Pied-de-biche
        { id = "weapon_jb_cutter", price = 250 },    -- Pince coupante
        { id = "weapon_jb_hammer", price = 250 },    -- Marteau
        { id = "weapon_jb_bomb", price = 1000 },     -- Bombe
        { id = "helmet", price = 300 },              -- Casque
        { id = "kevlar50", price = 400 },            -- Gilet 50
        { id = "kevlar100", price = 750 },           -- Gilet 100
    },
}

