-- oink.industries
-- lua source: addons/lp_imprimantes/lua/lp_imprimantes/sh_config.lua
--[[-------------------------------------------------------------------------
    lp_imprimantes : configuration (partagée). 1.1.0 (18/11) : montants relevés à la demande de l'utilisateur
    (≈ 11 400 / 14 400 / 18 000 €/h brut, au-dessus de l'illégal actif : écart assumé, compensé par le témoin et la saisie).
    Revenu brut d'une imprimante = Montant × 3600 / Intervalle ; l'encre (cartouche 200 € = 10 impressions) en retire ≈ 240 €/h.
---------------------------------------------------------------------------]]
LPImp.Config = {
    -- 1.2.0 (20/11) : TOUS les métiers achètent, sauf les forces de l'ordre (avant : Citoyen / Citoyen VIP seulement).
    -- Métiers de police = ceux de LPPolice.Config.Metiers (lp_police) ; à défaut, la liste ci-dessous.
    MetiersPolice = { ["Police Nationale"] = true, ["Commissaire Police Nationale WL"] = true,
                      ["Opérateur du RAID"] = true, ["Chef du RAID WL"] = true },
    MetiersExclus = {},       -- autres métiers interdits si besoin, par nom exact : { ["Maire"] = true }
    MaxParJoueur  = 1,        -- toutes imprimantes confondues (décision du 28/10 : une par personne)
    MaxServeur    = 30,
    RetirerSiMetierQuitte = true,   -- le propriétaire passe dans un métier interdit (police…) → ses imprimantes sont retirées
    Categorie     = "Imprimantes",
    PasServeur    = 1,        -- s entre deux calculs d'une imprimante (l'addon : chaque tick)
    DistanceEcran = 350,      -- l'écran n'est dessiné qu'à moins de cette distance

    -- niveau = niveau VIP minimum (0 = tout le monde, 1 = VIP, 2 = VIP+) ; couleur = accent de l'écran
    Modeles = {
        -- Max = argent stocké au plus (1 h d'impression) ; refroidie = livrée avec le refroidissement haute qualité
        { tier = "Normale", nom = "Imprimante",      cmd = "lp_imprimante",      niveau = 0, prix = 5000,
          Montant = 950, Intervalle = 300, Max = 11400, couleur = { 77, 141, 255 } },                    -- ≈ 11 400 €/h brut (1.0.2 : 85)
        { tier = "VIP",     nom = "Imprimante VIP",  cmd = "lp_imprimante_vip",  niveau = 1, prix = 7000, refroidie = true,
          Montant = 1200, Intervalle = 300, Max = 14400, couleur = { 198, 163, 94 } },                    -- ≈ 14 400 €/h brut (1.0.2 : 105)
        { tier = "VIPPlus", nom = "Imprimante VIP+", cmd = "lp_imprimante_vipp", niveau = 2, prix = 9000, refroidie = true,
          Montant = 1500, Intervalle = 300, Max = 18000, couleur = { 170, 120, 255 } },                   -- ≈ 18 000 €/h brut (1.0.2 : 125)
    },

    -- réglages communs imposés à l'addon
    -- 1.1.0 : une cartouche donne toujours ses 10 impressions. Elle n'est prise que s'il y a la place pour toute la cartouche
    -- (avant : l'addon remplissait jusqu'au bord et jetait le reste → 200 € pour 1 impression si le réservoir était presque plein).
    -- Imprimante neuve : réservoir de 10, plein. Réservoir supplémentaire : +10 (20 au plus).
    Encre = { Depart = 10, ParCartouche = 10, MaxAmeliore = 20 },
    Surchauffe = 15,          -- s : -1 % d'état à chaque fois sans refroidissement (100 % ≈ 25 min)
    Couleur = Color(28, 31, 33),

    -- consommables (entités de l'addon) : nom, prix
    Consommables = {
        sent_elegant_printer_ink     = { "Cartouche d'encre", 200 },
        sent_elegant_printer_slot    = { "Réservoir d'encre supplémentaire", 1000 },
        sent_elegant_printer_repair  = { "Kit de réparation d'imprimante", 800 },
        sent_elegant_printer_cooling = { "Refroidissement haute qualité", 1500 },
    },

    Temoin = { Actif = false, Intervalle = 300, Chance = 0.15, Delai = 1200 },   -- 1.2.1 (10/12) : appels 17 « Imprimante » coupés (Actif = true pour les remettre)   -- 1.1.0 : 8 % → 15 %   -- appel 17 : tirage toutes les 5 min par imprimante qui tourne
    Feu    = { Chance = 0.5, Feux = { 1, 2 } },                    -- imprimante qui explose : chance de départ de feu
}

