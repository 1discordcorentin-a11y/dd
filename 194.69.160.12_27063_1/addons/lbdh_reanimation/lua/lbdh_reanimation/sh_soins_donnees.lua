-- oink.industries
-- lua source: addons/lbdh_reanimation/lua/lbdh_reanimation/sh_soins_donnees.lua
-- Généré par revive-fushaa/animations/generer_donnees_lua.py (offsets.json de construire_soins.py) :
-- ne pas éditer à la main. Disposition canonique du soin et position des accessoires dans le
-- repère de la main (X doigts, Y dos de la main), telles que rendues dans Blender.
LBDH_REA = LBDH_REA or {}
LBDH_REA.SoinsDonnees = {
    -- position du médecin dans le repère du blessé (origine, cap 0) et son cap relatif
    medecin = Vector(-8.0000, -16.7068, 0.0000),
    yaw = 90.0,
    tangage = 45, -- vue du médecin pendant le soin (vers le blessé)
    cycleBlesse = 0.300,
    phases = {
        { nom = "piqure", sequence = "lbdh_soin_piqure", duree = 8.00 },
        { nom = "sulfa", sequence = "lbdh_soin_sulfa", duree = 7.00 },
        { nom = "pansement", sequence = "lbdh_soin_pansement", duree = 13.00 },
        { nom = "ciseaux", sequence = "lbdh_soin_ciseaux", duree = 7.00 },
    },
    accessoires = {
        seringue = { main = "R", echelle = 1.00, matrice = { { -0.07210, 0.51042, 0.85690, 7.80496 }, { -0.11289, 0.84944, -0.51547, -0.99966 }, { -0.99099, -0.13390, -0.00362, 2.16269 }, { 0.00000, 0.00000, 0.00000, 1.00000 } } },
        bande = { main = "L", echelle = 1.60, matrice = { { 0.00000, 0.00000, 1.00000, 3.40000 }, { 0.00000, -1.00000, 0.00000, -3.00000 }, { 1.00000, 0.00000, 0.00000, 0.00000 }, { 0.00000, 0.00000, 0.00000, 1.00000 } } },
        sulfa = { main = "R", echelle = 1.60, matrice = { { 1.00000, 0.00000, 0.00000, 3.00000 }, { 0.00000, 1.00000, 0.00000, -3.10000 }, { 0.00000, 0.00000, 1.00000, -2.70000 }, { 0.00000, 0.00000, 0.00000, 1.00000 } } },
        ciseaux = { main = "R", echelle = 1.20, matrice = { { 0.75653, 0.63390, 0.16070, 7.23856 }, { 0.06490, 0.17174, -0.98300, -1.44533 }, { -0.65073, 0.75410, 0.08879, -4.81095 }, { 0.00000, 0.00000, 0.00000, 1.00000 } } },
    },
    -- le blessé pendant le soin : sa propre séquence (respiration, sursaut, regards)
    blesse = { sequence = "lbdh_blesse_soin", duree = 35.00 },
    -- ciseaux : cadence de coupe (ouverts/fermés) et fenêtre dans la phase
    ciseaux = { hz = 0.90, coupe = { 1.40, 4.60 } },
}

