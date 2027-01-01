-- oink.industries
-- lua source: addons/lp_artifice/lua/lp_artifice/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_artifice : configuration (partagée). Distances en unités (1 u ≈ 1,9 cm), durées en secondes.
---------------------------------------------------------------------------]]
LPArtifice.Config = {
    Chandelle = {
        Coups       = 15,      -- comètes par tube
        Meche       = 2,       -- s entre l'allumage et la première comète
        Intervalle  = 0.7,     -- s entre deux comètes
        Vitesse     = 1900,    -- u/s au départ
        Gravite     = 260,     -- u/s² (les comètes retombent doucement)
        Freinage    = 0.25,    -- perte de vitesse par seconde (air)
        Duree       = 1.7,     -- s de vol avant l'éclat en l'air
        Dispersion  = 1.5,     -- degrés de dispersion autour de la visée
        DegatsImpact = 1,      -- comète qui touche quelqu'un (brûlure) ; 1.3.2 : 10 → 1
        DegatsEclat  = 1,      -- autour de l'éclat (1 PV partout dans RayonEclat) ; 1.3.2 : 6 → 1
        RayonEclat   = 110,
        RayonSonne   = 170,    -- oreilles qui sifflent (DSP) et éblouissement
        DureeSonne   = 2.5,
        Tube = { Longueur = 34, Rayon = 1.4 },
        -- position du tube en main (réglable) — 3e personne : depuis la main droite, le long de la visée
        Main3P = { Recul = 7, Haut = 3.5, Droite = -1 },
        -- 1re personne : depuis l'œil (avant, droite, bas), légèrement orienté vers le centre de l'écran
        -- Lacet + = tourne vers la gauche (vers le centre de l'écran) ; Tangage − = bout du tube vers le haut
        Vue1P  = { Avant = 2, Droite = 7, Bas = 7.5, Lacet = 4, Tangage = -2 },
    },
    -- couleurs des comètes (tirées au hasard)
    Couleurs = {
        { 255, 70, 50 }, { 255, 190, 60 }, { 90, 255, 120 }, { 80, 150, 255 },
        { 220, 90, 255 }, { 255, 255, 235 }, { 255, 120, 200 }, { 60, 230, 255 },
    },
    -- témoin qui appelle le 17 quand un mortier d'artifice est allumé (lp_telephone)
    Temoin = { Chance = 0.6, DelaiMin = 15, DelaiMax = 35, Flou = 350 },
    Sons = {
        Meche   = "ambient/fire/fire_small_loop1.wav",
        Depart  = "weapons/grenade_launcher1.wav",
        Sifflet = "weapons/mortar/mortar_shell_incomming1.wav",
        Eclats  = { "weapons/explode3.wav", "weapons/explode4.wav", "weapons/explode5.wav" },
    },
}

