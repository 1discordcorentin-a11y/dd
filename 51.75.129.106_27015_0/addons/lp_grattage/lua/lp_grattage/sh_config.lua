-- oink.industries
-- lua source: addons/lp_grattage/lua/lp_grattage/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_grattage : configuration (partagée avec les joueurs : rien de secret ici).
    Gains = { montant en €, chance en %, symbole }. Le reste des tickets est perdant.
    Symbole = image materials/lp_grattage/sym_<symbole>.png (pack Workshop « Liberty Paris - Grattage »).
    11/11 (1.1.2, choix de l'utilisateur) : 1 ticket sur 3 gagnant, gros lot 1 sur 500.
    Le serveur rend en moyenne ≈ 76-82 % des mises : les tickets retirent encore un peu d'argent de l'économie.
    Vérifier une modification : lp_grattage_simuler <ticket> 1000000 (console du serveur).

    Positions (cases, tableau des gains, code-barres) en unités de la carte : 440 × 660, comme l'image du ticket.
    Une grille doit pouvoir être remplie sans faux triple : (nombre de gains) × 2 ≥ nombre de cases.
---------------------------------------------------------------------------]]
LPGrattage.Config = {
    Limite    = 10,          -- tickets par compte Steam…
    Fenetre   = 3600,        -- … sur cette durée glissante (s)
    Delai     = 120,         -- s pour gratter : ensuite toutes les cases sont dévoilées et le ticket est réglé
    BanqueDes = 5000,        -- gain ≥ ce montant : versé sur le compte bancaire (lp_economie) ; en dessous : liquide
    Annonce   = 5000,        -- gain ≥ ce montant : annonce dans le chat avec le nom du personnage (0 = jamais)
    Pellicule = "lp_grattage/pellicule.png",   -- texture argentée (se répète)

    Sons = {                 -- sons du jeu de base ; un fichier absent est simplement ignoré
        Gratter = "physics/cardboard/cardboard_box_scrape_smooth_loop1.wav",   -- boucle pendant le grattage
        Case    = "buttons/lightswitch2.wav",
        Gagne   = "buttons/bell1.wav",
        Perdu   = "buttons/button10.wav",
    },

    -- L'ordre compte (numéro envoyé par le serveur) : ne pas réordonner pendant que le serveur tourne.
    Tickets = {
        {
            -- machine à sous : 3 fenêtres sur la ligne de gain
            id = "pactole", nom = "Le Pactole", prix = 100,
            accroche = "Machine à sous · jusqu'à 10 000 €",
            fond = "lp_grattage/pactole.png",
            cases = { { 53, 283, 104, 76 }, { 168, 283, 104, 76 }, { 283, 283, 104, 76 } },
            tableau = { x = 46, y = 472, w = 348, ligne = 26 },
            code = { x = 172, y = 625, w = 230, h = 18 },
            couleurs = { fond = { 22, 92, 120 }, accent = { 255, 214, 74 }, texte = { 255, 255, 255 }, barre = { 10, 36, 60 } },
            gains = {
                { 10000, 0.2,  "sept" },      -- 1 sur 500
                { 2000,  0.8,  "bar" },       -- 1 sur 125
                { 500,   2,    "cloche" },    -- 1 sur 50
                { 200,   6,    "cerises" },   -- 1 sur 17
                { 100,   24,   "trefle" },    -- 1 sur 4 (mise remboursée)
            },                                -- 33 % de tickets gagnants ; retour moyen 82 %
        },
        {
            -- casino : grille de 9 cases
            id = "grandpalais", nom = "Grand Palais", prix = 1000,
            accroche = "Casino · jusqu'à 100 000 €",
            fond = "lp_grattage/grandpalais.png",
            cases = {
                { 44, 186, 104, 76 }, { 155, 186, 104, 76 }, { 266, 186, 104, 76 },
                { 44, 270, 104, 76 }, { 155, 270, 104, 76 }, { 266, 270, 104, 76 },
                { 44, 354, 104, 76 }, { 155, 354, 104, 76 }, { 266, 354, 104, 76 },
            },
            tableau = { x = 46, y = 478, w = 348, ligne = 26 },
            code = { x = 172, y = 625, w = 230, h = 18 },
            couleurs = { fond = { 70, 10, 22 }, accent = { 236, 196, 84 }, texte = { 255, 244, 214 }, barre = { 22, 8, 12 } },
            gains = {
                { 100000, 0.2,  "couronne" }, -- 1 sur 500
                { 25000,  0.4,  "diamant" },  -- 1 sur 250
                { 5000,   2,    "lingot" },   -- 1 sur 50
                { 2000,   6,    "as" },       -- 1 sur 17
                { 1000,   24.4, "jeton" },    -- 1 sur 4 (mise remboursée)
            },                                -- 33 % de tickets gagnants ; retour moyen 76 %
        },
    },
}

