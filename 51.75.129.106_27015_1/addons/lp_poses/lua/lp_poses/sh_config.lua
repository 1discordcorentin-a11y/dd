-- oink.industries
-- lua source: addons/lp_poses/lua/lp_poses/sh_config.lua
-- lp_poses : réglages (partagés)
-- Postures fixes. Deux sortes :
--   • bras placés par le script (D = bras droit, G = bras gauche ; sans G, le bras gauche est le miroir du droit) :
--       main  = Vector(avant, écart, hauteur) : position de la main, en unités, depuis le milieu des épaules
--               (avant > 0 devant le torse, écart > 0 vers l'extérieur du bras, hauteur < 0 vers le bas)
--       coude = Vector(avant, écart, hauteur) : direction vers laquelle pointe le coude
--       poignet = Vector(avant, écart, hauteur) (facultatif) : la main prolonge l'avant-bras, inclinée de ce vecteur
--       paume = Vector(avant, écart, hauteur) (facultatif) : direction vers laquelle la paume est tournée
--       plate = true (facultatif) : doigts tendus et serrés, pouce le long de l'index (salut)
--     Jambes = { ecart = n } (facultatif) : pieds rapprochés, à n unités de l'axe du corps (talons joints)
--     Le corps garde l'attente normale debout. Réglage en jeu sans redémarrer : lp_poses_reglage (voir README).
--   • seq = séquence du jeu de base, jouée en boucle (ex. assis par terre)
-- Valeurs de départ réglées sur aperçu hors jeu (modèle de joueur ValveBiped) : à confirmer en jeu.
LPPoses.Config = {
    Touche = KEY_K,                -- touche par défaut du menu (chaque joueur peut la changer : lp_poses_touche)
    Camera = true,                 -- vue à la 3e personne pendant une posture (chaque joueur : lp_poses_camera 0/1)
    SequenceDebout = "idle_all_01",-- corps pendant les postures de bras (attente « mains vides »)

    Postures = {
        -- salut militaire : coude à hauteur d'épaule, main droite au bord du front ; bras gauche le long du corps ; talons joints
        { nom = "Garde-à-vous",          D = { main = Vector(5.5, 9, 9.5),       coude = Vector(0.5, 1, 0.3), poignet = Vector(0.3, -2.2, 0.1),
                                               paume = Vector(0.6, 0.2, -1), plate = true },
                                         G = { main = Vector(-0.5, 7.6, -22.5),  coude = Vector(-1, -0.2, 0) },
                                         Jambes = { ecart = 1.8 } },
        { nom = "Bras croisés",          D = { main = Vector(5.5, -2.5, -11), coude = Vector(0.3, 0.9, -0.8) },
                                         G = { main = Vector(7, -2, -8),      coude = Vector(0.3, 0.9, -0.8) } },
        { nom = "Mains sur les hanches", D = { main = Vector(0.5, 7.5, -19), coude = Vector(-0.3, 1, 0) } },
        { nom = "Mains dans les poches", D = { main = Vector(2.5, 5.5, -21), coude = Vector(-0.6, 0.6, 0) } },
        { nom = "Assis par terre",       seq = "sit" },
    },
}

