-- oink.industries
-- lua source: addons/lp_tirs/lua/lp_tirs/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_tirs : configuration (partagée)
---------------------------------------------------------------------------]]
LPTirs = LPTirs or {}
LPTirs.Config = {
    Active = true,

    ---------------------------------------------------------------- serveur
    -- un tir n'est envoyé qu'aux joueurs à moins de cette distance (unités ; 16 000 u ≈ 300 m). DWR l'envoyait aux 80.
    DistanceEnvoi = 16000,
    -- au plus un écho par tireur toutes les X secondes (une rafale à 900 coups/min = 0,067 s : chaque balle passe)
    IntervalleTireur = 0.05,
    -- tir plus court que ça = mêlée (pas d'écho)
    DistanceMelee = 200,
    -- armes sans écho (classes)
    Exclues = { weapon_physgun = true, gmod_tool = true, lp_taser = true, lp_pipi = true, lp_jerrican = true },
    -- forcer un type de son pour une arme : pistol, smg1, ar2, buckshot, 357, other
    Forcer = {
        -- tfa_ins2_deagle = "357",
    },

    ---------------------------------------------------------------- client (chaque joueur peut baisser via ses convars)
    SeuilLointain = 7874,      -- au-delà (≈ 150 m) : sons « lointains » (comme DWR)
    VitesseSon    = 343,       -- m/s : l'écho d'un tir lointain arrive en retard (0 = immédiat)
    MaxParSeconde = 20,        -- au plus N échos traités par seconde (fusillade à 10 tireurs : le reste est fondu dans la masse)
    Rayons        = { [0] = 0, [1] = 8, [2] = 16 },   -- rayons d'occlusion par qualité (DWR : 32 par défaut, 4 traces chacun)
    QualiteDefaut = 1,
    Claquements   = true,      -- « claquement » d'une balle qui passe à moins de DistanceClaquement
    DistanceClaquement = 525,  -- unités (≈ 10 m, comme DWR)
    Explosions    = true,      -- écho des explosions (sons du jeu commençant par « ^ » et contenant « explo »)
}

