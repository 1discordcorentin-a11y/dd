-- oink.industries
-- lua source: addons/ark_flag_capture/lua/ark_flag_capture/sh_config.lua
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

ARK_MAP = ARK_MAP or ((game.GetMap() == "rp_arkaia_v2") and "rp_arkaia_v2" or "arkaia_v1_1")

ARK_FLAG_CONFIG = ARK_FLAG_CONFIG or {}

-- Un drapeau se prend par une OPÉRATION lancée à la cloche de guerre du
-- village (sv_flag_operations.lua) : escouade vérifiée, préparation,
-- contestation, délai. A 100 %, un coffre de guerre apparaît sur le drapeau ;
-- on le porte jusqu'au trésorier du village pour toucher la récompense
-- (sv_flag_coffre.lua). A false, on revient à l'ancienne capture libre
-- ci-dessous (zone, CaptureTime, AllowedGrades), sans rien d'autre à toucher.
-- Les deux systèmes tournent ensemble, le temps d'introduire le nouveau :
--  · ModeOperations : la carte des territoires et les opérations (escouade,
--    préparation, contestation, protection contre les tiers) ;
--  · CaptureLibre   : on prend aussi un drapeau en se tenant dessus, comme
--    avant, sauf celui qu'une opération vise (elle a la priorité).
-- Un coffre de guerre apparaît à chaque capture, quelle qu'en soit la voie.
-- ModeOperations = false : capture libre seule, carte fermée.
-- CaptureLibre = false   : opérations seules.
ARK_FLAG_CONFIG.ModeOperations = true
ARK_FLAG_CONFIG.CaptureLibre = true

-- Les modèles du système d'opérations. Un modèle se change ici, en une ligne.
ARK_FLAG_CONFIG.Modeles = {
    -- la carte des territoires posée au village : E dessus ouvre la carte, d'où
    -- l'on lance ou conteste une opération (seul moyen d'ouvrir la carte)
    carte = "models/arkaia/slayn/15/naruto_accessories/naruto's scroll.mdl",
    -- le coffre de guerre qui apparaît sur le drapeau capturé
    coffre = "models/slayn/arkaia/arkaia_treasurechest_bounty/arkaia_treasurechest_bounty.mdl",
    -- le trésorier de chaque village, à qui on remet le coffre
    tresorier = {
        Konoha = "models/slayn/arkaia/arkaia_pnj_clothes/arkaia_pnj_clothes.mdl",
        Kiri   = "models/slayn/arkaia/arkaia_pnj_weapons_a/arkaia_pnj_weapons_a.mdl",
    },
}

-- Le coffre de guerre sur le dos de son porteur, accroché à l'os du haut du
-- dos (ValveBiped.Bip01_Spine2) : il suit le corps. echelle = taille du coffre,
-- recul = distance entre l'os et le dos du coffre (u), hauteur = décalage
-- vertical depuis l'os (u), lacet = rotation du coffre (180 = serrure vers
-- l'arrière).
ARK_FLAG_CONFIG.CoffreDos = { echelle = 0.45, recul = 7, hauteur = -4, lacet = 180 }

ARK_FLAG_CONFIG.CaptureTime = 300

ARK_FLAG_CONFIG.DecayTime = 240

ARK_FLAG_CONFIG.CaptureRadius = 400

ARK_FLAG_CONFIG.MinPlayers = 1

ARK_FLAG_CONFIG.AllowedGrades = {
    ["genin"] = true,
    ["genin_confirme"] = true,
    ["chunin"] = true
}

ARK_FLAG_CONFIG.Skins = {
    ["Neutral"] = 2,
    ["Konoha"] = 0,
    ["Suna"] = 1,
    ["Kiri"] = 4
}

-- Seuls les emplacements du pays neutre ont été vérifiés sur la VMF actuelle.
-- Les autres étages ont changé : ne pas y faire tomber d'anciens drapeaux au
-- travers du sol. Une configuration explicite de la nouvelle map reste prioritaire.
if game.GetMap() == "rp_arkaia_actuelle" and ARK_COORDS and ARK_COORDS.FlagPoints
    and not ARK_COORDS.FlagPoints.rp_arkaia_actuelle then
    local points = {}
    for id, point in pairs(ARK_COORDS.FlagPoints.arkaia_v1_1 or {}) do
        if point.pos.z >= -5900 and point.pos.z <= 2100 then points[id] = point end
    end
    ARK_COORDS.FlagPoints.rp_arkaia_actuelle = points
end
ARK_FLAG_CONFIG.Points = (ARK_COORDS and ARK_COORDS.FlagPoints and ARK_COORDS.FlagPoints[game.GetMap()]) or {}

-- La règle « Vallée sans loi » (capture gelée tant que le village adverse n'a
-- pas N tokubetsu jônin+ en ligne) n'a plus de sujet : son drapeau est retiré.
-- Le mécanisme reste dans l'entité et lit ARK_FLAG_CONFIG.SansLoi ; sans cette
-- table il est inerte. Pour le rendre à un autre drapeau, la reposer ici avec
-- flag_ids = { [id] = true }, min_enemy_jonin et jonin_plus_grades.

