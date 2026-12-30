-- oink.industries
-- lua source: addons/ark_flag_capture/lua/ark_flag_capture/sh_operations.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Serveur : 82.39.186.60:27015
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- ============================================================================
--  OPÉRATIONS DE DRAPEAU — ce que serveur et client partagent
--
--  Un drapeau ne se prend plus en marchant dessus : un chef d'escouade lance
--  une OPÉRATION depuis la cloche de guerre de son village. Elle passe par une
--  préparation (chacun se met en place, le défenseur peut contester), puis par
--  la capture elle-même, et se termine sur un délai pendant lequel le drapeau
--  ne peut plus être visé. Le règlement des captures (effectif, grades, délai,
--  annonce, interdiction aux tiers) est appliqué par le jeu.
--
--  Les codes ci-dessous circulent sur le réseau : ajouter A LA FIN.
-- ============================================================================

ARK_FLAGOPS = ARK_FLAGOPS or {}
local O = ARK_FLAGOPS

O.PHASE = { PREPARATION = 1, CAPTURE = 2 }

-- Ce qui se passe sur la zone, pour la jauge.
O.ETAT = { VIDE = 0, ATTAQUE = 1, DEFENSE = 2, CONTESTE = 3 }

O.ISSUE = { SUCCES = 1, TEMPS = 2, ELIMINES = 3, INCOMPLETE = 4, ANNULEE = 5, RENONCEE = 6 }

-- Rôle de qui reçoit l'état d'une opération.
O.ROLE = { VILLAGE = 0, ATTAQUANT = 1, DEFENSEUR = 2 }

-- État d'un drapeau vu de la cloche de guerre.
O.STATUT = { DISPONIBLE = 0, A_VOUS = 1, PROTEGE = 2, DELAI = 3, OPERATION = 4, VERROUILLE = 5 }

-- Actions envoyées par la carte, depuis la cloche de guerre.
O.ACTION = { LANCER = 1, CONTESTER = 2, RAFRAICHIR = 3, RENONCER = 4 }

-- Le coffre de guerre : au sol ou porté, et comment il finit.
O.COFFRE = { SOL = 0, PORTE = 1 }

-- Les grandes annonces (feuille de la cloche du village, chez tout le monde).
O.ANNONCE = { LANCEE = 1, CONTESTEE = 2, REUSSIE = 3, ECHEC = 4, LIVRE = 5, PERDU = 6 }
O.FIN_COFFRE = { LIVRE = 1, PERDU = 2, ANNULE = 3 }

-- Villages qui capturent et défendent.
O.VILLAGES = { Konoha = true, Kiri = true }

-- Grades admis dans une escouade de capture (les plafonds par grade sont des
-- réglages : un kakunin, trois chûnin au plus).
O.GRADES = { genin = true, genin_confirme = true, chunin = true, kakunin = true }

O.GRADE_NOM = { genin = "genin", genin_confirme = "genin confirmé", chunin = "chûnin", kakunin = "kakunin" }

-- Réglages exposés au panel d'équilibrage (catégorie Drapeaux) :
-- { défaut, libellé, min, max, pas }.
O.REGLAGES = {
    flagop_prep          = { 600,  "Opérations — préparation et négociation avant la capture (s)", 30, 1800, 10 },
    flagop_duree         = { 900,  "Opérations — durée maximale de la capture (s)", 120, 3600, 30 },
    flagop_capture       = { 180,  "Opérations — présence nécessaire pour 100 % (s)", 30, 1200, 10 },
    flagop_delai         = { 2700, "Opérations — délai sur un drapeau après une tentative (s)", 0, 14400, 60 },
    flagop_protection    = { 7200, "Opérations — protection après une capture réussie (s)", 0, 14400, 60 },
    flagop_ouverture     = { 3600, "Opérations — attente après le démarrage du serveur avant toute capture (s)", 0, 14400, 60 },
    flagop_min           = { 3,    "Opérations — effectif minimum de l'escouade", 1, 10, 1 },
    flagop_max           = { 5,    "Opérations — effectif maximum de l'escouade", 1, 15, 1 },
    flagop_max_kakunin   = { 1,    "Opérations — kakunin au plus par escouade", 0, 15, 1 },
    flagop_max_chunin    = { 3,    "Opérations — chûnin au plus par escouade", 0, 15, 1 },
    flagop_min_defenseurs = { 3,   "Opérations — défenseurs éligibles en ligne pour attaquer un drapeau tenu", 0, 30, 1 },
    flagop_rayon         = { 400,  "Opérations — rayon de la zone de capture (u)", 100, 2000, 25 },
    flagop_coffre_duree  = { 600,  "Opérations — temps pour livrer le coffre de guerre (s)", 60, 3600, 30 },
    flagop_coffre_vitesse = { 0.7, "Opérations — vitesse du porteur du coffre (fraction de la normale)", 0.3, 1, 0.05 },
    -- Le butin du coffre de guerre : un BONUS (la prime de capture et le dépôt
    -- périodique au coffre du village ne changent pas). Une PART par ninja de
    -- l'opération présent à la livraison, toutes remises au LIVREUR, qui
    -- partage lui-même.
    flagop_butin_ryos_min   = { 8000, "Opérations — butin du coffre : ryos minimum (par part)", 0, 100000, 100 },
    flagop_butin_ryos_max   = { 12000, "Opérations — butin du coffre : ryos maximum (par part)", 0, 100000, 100 },
    flagop_butin_ressources = { 3,    "Opérations — butin du coffre : ressources différentes (par part)", 0, 8, 1 },
    flagop_butin_qte_min    = { 6,    "Opérations — butin du coffre : quantité minimum par ressource", 1, 100, 1 },
    flagop_butin_qte_max    = { 16,   "Opérations — butin du coffre : quantité maximum par ressource", 1, 100, 1 },
    flagop_butin_parts_max  = { 5,    "Opérations — butin du coffre : parts au plus (une par ninja présent)", 1, 15, 1 },
    -- Chance relative de chaque ressource selon sa rareté d'artisanat
    -- (0 = jamais). Sans rareté déclarée, une ressource compte comme commune.
    flagop_butin_poids_commun = { 10, "Opérations — butin du coffre : chance d'une ressource commune (0 = jamais)", 0, 100, 1 },
    flagop_butin_poids_rare   = { 3,  "Opérations — butin du coffre : chance d'une ressource rare (0 = jamais)", 0, 100, 1 },
    flagop_butin_poids_epique = { 1,  "Opérations — butin du coffre : chance d'une ressource épique (0 = jamais)", 0, 100, 1 },
}

--- Ce que la carte propose sur un drapeau, vu de la cloche de guerre :
--- rend l'action (O.ACTION.*) ou nil, si elle est permise, et une ligne qui
--- l'explique. `fl` vient de ARK_FlagOp_Table (statut, owner, op).
function O.ActionPour(fl, village, escOk, escMsg)
    if not fl then return nil, false, "" end
    local S = O.STATUT
    if fl.op then
        local op = fl.op
        if op.att == village then return nil, false, "Votre village mène cette opération." end
        if op.def ~= "" then return nil, false, "Déjà contestée par " .. op.def .. "." end
        if not O.VILLAGES[village] then return nil, false, "Votre village ne défend pas." end
        if O.VILLAGES[fl.owner] and fl.owner ~= village then
            return nil, false, "Seul " .. fl.owner .. " peut contester."
        end
        return O.ACTION.CONTESTER, true, ("Escouade de %d au plus."):format(op.nAtt)
    end
    if fl.statut == S.A_VOUS then return nil, false, "Ce drapeau est à votre village." end
    if fl.statut == S.PROTEGE then return nil, false, "Protégé après sa dernière capture." end
    if fl.statut == S.DELAI then return nil, false, "Délai réglementaire en cours." end
    if fl.statut == S.VERROUILLE then return nil, false, "Trop peu de défenseurs en ligne." end
    if fl.statut ~= S.DISPONIBLE then return nil, false, "" end
    if not O.VILLAGES[village] then return nil, false, "Votre village ne capture pas." end
    return O.ACTION.LANCER, escOk == true, escMsg or ""
end

--- Valeur d'un réglage (panel, sinon défaut).
function O.R(cle)
    local v = ARK_E and ARK_E(cle)
    v = tonumber(v)
    if v == nil then
        local d = O.REGLAGES[cle]
        v = d and d[1] or 0
    end
    return v
end

