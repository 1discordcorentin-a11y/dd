-- oink.industries
-- lua source: addons/lp_lbd/lua/lp_lbd/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_lbd : configuration (partagée)
---------------------------------------------------------------------------]]
LPLBD.Config = {
    Classe  = "lp_lbd",
    Modele  = "models/lp_lbd/lbd40.mdl",
    Munition = "lp_lbd",              -- type de munition (créé par l'addon)

    -- armurerie
    MaxSortis   = 2,                  -- LBD portés en même temps sur le serveur (0 = pas de limite)
    MaxReserve  = 6,                  -- balles en poche au plus (en plus de celle dans le canon)

    -- tir
    Vitesse     = 3600,               -- u/s à la bouche (≈ 250 km/h ; le vrai : 330 km/h)
    Gravite     = 500,                -- u/s² : la balle retombe (≈ 55 cm à 30 m, ≈ 1,6 m à 50 m)
    DureeVol    = 2.5,                -- s : au-delà, la balle disparaît
    Rayon       = 1.6,                -- demi-largeur de la balle (40 mm ≈ 2,1 u de diamètre)
    Dispersion      = 0.012,          -- à la hanche
    DispersionVise  = 0.002,          -- en visant (clic droit maintenu)
    FovVise     = 60,                 -- champ de vision en visant
    DelaiTir    = 0.6,                -- s après un tir avant de pouvoir recharger / retirer
    DelaiRecharge = 2.4,              -- s entre le début du rechargement et le tir suivant

    -- effets sur la cible
    Degats      = 3,                  -- 1.1.5 : 15 → 5 → 3. Corps 3, tête 4, à bout portant 5 (tête 7), au-delà de 50 m 2
    DegatsTete  = 1.4,                -- multiplicateur à la tête
    DistProche  = 160,                -- u (≈ 3 m) : en dessous, dégâts × DegatsProche
    DegatsProche = 1.6,
    DistLoin    = 2600,               -- u (≈ 50 m) : au-delà, dégâts × DegatsLoin et ralenti plus court
    DegatsLoin  = 0.6,
    PVMin       = 10,                 -- le LBD ne tue jamais : la cible garde au moins ces PV
    DureeRalenti = 5,                 -- s
    DureeRalentiTete = 7,
    Ralenti     = 0.5,                -- vitesse × 0,5 pendant le ralenti (pas de cumul : la durée repart)
    Poussee     = 140,                -- recul subi par la cible (u/s), 0 = aucun

    -- qui peut tirer : agents en service (lp_police). false = tout porteur de l'arme.
    ReserveAgents = true,

    -- viser (clic droit maintenu) : l'arme se recentre toute seule pour que la fenêtre du viseur soit au milieu de l'écran
    Mire        = Vector(3.52, 0, 7.02),   -- centre de la fenêtre du viseur dans le repère du modèle (origine = poignée pistolet)
    ViseRecul   = 3.5,                -- l'arme recule vers l'œil en visant (u) : fenêtre du viseur plus grande
    ViseVitesse = 7,                  -- rapidité du passage hanche ↔ visée
    Reticule    = { Rayon = 15, Couleur = Color(255, 45, 35) },   -- cercle + point rouges, en pixels pour 1080 de haut

    LacetModele = -90,                -- redresse le modèle (canon tourné d'un quart de tour dans le .mdl). Si le canon part vers l'arrière : 90.

    -- placement du modèle en main (1.1.0). Le modèle a son origine au centre de la poignée pistolet, canon vers +X.
    -- Vue (1re personne) : l'arme est parallèle au regard ; sa poignée est posée sur la main droite des bras c_smg1.
    -- Monde (3e personne) : la poignée est posée sur la main droite, le canon suit le regard du joueur.
    -- pos = décalage (avant, droite, haut) depuis le poignet ; ang = correction (tangage, lacet, roulis).
    -- Réglable en jeu avec « lp_lbd_reglage » (superadmin), puis coller les lignes ici.
    Vue   = { pos = Vector(2.5, -0.8, 0.3), ang = Angle(0, 0, 0), echelle = 1 },
    Monde = { pos = Vector(5.5, 0, -1.5),   ang = Angle(0, 0, 0), echelle = 1 },   -- 1.1.2 : avancée de 4 u et descendue de 2 u (capture du 21/12 : poignée derrière et au-dessus de la main)

    Sons = {
        Tir      = "weapons/grenade_launcher1.wav",
        Vide     = "weapons/pistol/pistol_empty.wav",
        Ouvrir   = "weapons/shotgun/shotgun_cock.wav",
        Charger  = "weapons/smg1/smg1_reload.wav",
        Impact   = "physics/body/body_medium_impact_hard3.wav",
        Mur      = "physics/rubber/rubber_tire_impact_hard2.wav",
        Touche   = "buttons/lightswitch2.wav",
    },
}

