-- oink.industries
-- lua source: addons/lp_dealer/lua/lp_dealer/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_dealer : configuration (partagée)
---------------------------------------------------------------------------]]
LPDealer.Config = {
    -- métiers autorisés à conditionner (nom exact du métier). Le superadmin passe toujours (tests).
    Metiers = { ["Dealer"] = true },

    -- 0.3.0 : la table s'achète au F4 (onglet Entités, catégorie ci-dessous), une par dealer
    F4 = { Actif = true, Categorie = "Dealer", Nom = "Table de conditionnement", Prix = 1500, Commande = "buytabledealer" },

    DistanceTable = 110,          -- u : au-delà, la séance se ferme
    PochonsParColis = 10,
    DureeMaxSeance = 600,         -- s sans action : la table est libérée

    -- pesée : précision → qualité du pochon
    Parfait   = 0.06,             -- écart ≤ 6 % du poids cible
    Correct   = 0.15,             -- écart ≤ 15 % ; au-delà : « mal dosé » (vendu moins cher)
    Debordement = 2.0,            -- × le poids cible : la dose déborde du plateau et est perdue
    DureeVerse = 1.6,             -- s de versement continu pour atteindre le poids cible
    Pincee    = 0.04,             -- part du poids cible retirée par une pincée (clic droit)
    VerseMax  = 5,                -- s : durée maximale comptée pour un versement
    CoupMin   = 0.2,              -- s minimum entre deux coups de préparation
    ScelleMin = 0.7,              -- s de maintien pour sceller

    -- ordre = numéro envoyé sur le réseau (ne pas réordonner une fois en production)
    Produits = {
        { id = "weed",    nom = "Weed",              unite = "g", cible = 2.0, coups = 3, geste = "Effriter les têtes",
          brut = "models/lp_dealer/pochon_weed.mdl", brutEchelle = 1.7, pochon = "models/lp_dealer/pochon_weed.mdl",
          vrac = "models/lp_dealer/vrac_weed.mdl", miette = "models/lp_dealer/vrac_weed_miette.mdl", sachet = { 1, 1 },
          couleur = Color(96, 122, 60),  lame = false, nomPochon = "Pochon de weed" },
        { id = "meth",    nom = "Meth",              unite = "g", cible = 1.0, coups = 3, geste = "Casser les cristaux",
          brut = "models/lp_dealer/pochon_meth.mdl", brutEchelle = 2.0, pochon = "models/lp_dealer/pochon_meth.mdl",
          vrac = "models/lp_dealer/vrac_meth.mdl", miette = "models/lp_dealer/vrac_meth_miette.mdl", sachet = { 0.86, 0.75 },
          couleur = Color(150, 205, 240), lame = true,  nomPochon = "Pochon de meth" },
        { id = "cocaine", nom = "Cocaïne",           unite = "g", cible = 1.0, coups = 3, geste = "Couper le pain",
          brut = "models/lp_dealer/pain.mdl",        brutEchelle = 0.62, tranche = 7.1, brutHaut = 2.5, pochon = "models/lp_dealer/pochon_coke.mdl",
          vrac = "models/lp_dealer/vrac_coke.mdl", miette = "models/lp_dealer/vrac_coke_miette.mdl", sachet = { 0.75, 0.7 }, miettes = 0.7,
          couleur = Color(238, 238, 232), lame = true,  nomPochon = "Pochon de cocaïne" },
        { id = "resine",  nom = "Résine de cannabis", unite = "g", cible = 2.5, coups = 2, geste = "Découper la plaquette",
          brut = "models/lp_dealer/plaquette.mdl",   brutEchelle = 0.9, tranche = 5.1, brutHaut = 0.4, pochon = "models/lp_dealer/barrette.mdl",
          vrac = "models/lp_dealer/vrac_resine.mdl", miette = "models/lp_dealer/vrac_resine_miette.mdl", sachet = { 0.8, 0.7 },
          couleur = Color(70, 50, 36),    lame = true,  nomPochon = "Barrette de résine" },
    },

    Modeles = {
        Table   = "models/lp_dealer/table.mdl",
        Balance = "models/lp_dealer/balance.mdl",
        Colis   = "models/lp_dealer/colis.mdl",
        Lame    = "models/lp_dealer/lame.mdl",
        Sachet  = "models/lp_dealer/sachet_vide.mdl",       -- 0.2.0 : sachet zip vide, translucide
        Pelle   = "models/lp_dealer/pelle.mdl",             -- 0.2.0 : pelle doseuse
    },
    -- 0.2.0 — produit en vrac : `vrac` (tas, dose, contenu du sachet) et `miette` (fragments qui volent) par produit ;
    -- `sachet` = { longueur, largeur } du sachet par rapport au modèle (2,8 × 2,0 u) ; `miettes` = taille des fragments.
    -- 0.2.1 — `tranche` = longueur du modèle brut (u) : le brut est coupé en tranches par un bout et raccourcit (pain, plaquette) ;
    -- sans `tranche`, il rétrécit en entier (sachet qui se vide). `brutHaut` = hauteur du modèle, pour poser le repère de coupe dessus.
    Balance = { Plateau = -0.9, Haut = 0.84 },   -- centre du plateau par rapport au centre de la balance (u, vers la droite), hauteur du plateau
    Sachet  = { Inclinaison = 52, Approche = 1.5, Retourne = false },   -- Retourne = true si le zip apparaît du mauvais côté

    -- table : hauteur du plateau au-dessus de l'origine du modèle, et axe long du modèle ("x" ou "y")
    Table = { Hauteur = 31.7, AxeLong = "x" },   -- 0.1.1 : +0,2 u de marge au-dessus du bois

    -- vue de travail (caméra au-dessus de la table, côté joueur)
    Vue = { Recul = 9, Hauteur = 12, Fov = 52, Transition = 0.45 },   -- 0.1.2 : caméra rapprochée (12 / 15 : objets trop petits à l'écran)

    Sons = {
        Coup     = { "physics/wood/wood_box_impact_soft1.wav", "physics/wood/wood_box_impact_soft2.wav", "physics/wood/wood_box_impact_soft3.wav" },
        Effriter = { "physics/cardboard/cardboard_box_impact_soft1.wav", "physics/cardboard/cardboard_box_impact_soft3.wav" },
        Verser   = "physics/surfaces/sand_impact_bullet1.wav",
        Stable   = "buttons/blip1.wav",
        Sachet   = "physics/plastic/plastic_box_impact_soft2.wav",
        Sceller  = "physics/plastic/plastic_box_scrape_smooth_loop1.wav",
        Pose     = "physics/cardboard/cardboard_box_impact_soft6.wav",
        Rate     = "buttons/button10.wav",
        Colis    = "physics/cardboard/cardboard_box_break1.wav",
    },
}

