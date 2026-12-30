-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/sh_mission_especes.lua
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
--  ESPECES DES BOTS DE MISSION (entite ark_mission_creature)
--
--  Une espece dit a quoi ressemble le bot, comment il bouge et ce qu'il dit.
--  Le serveur y lit tailles, vitesses et sequences ; le client, les sons.
--
--  Sequences du chat (arkaia_narutocat.mdl, lues dans le modele) :
--    idle_all_01 (4 s, boucle), sit (28 s), idle_crouch (28 s, boucle),
--    walk_all et run_all_01 : FONDUS 9 DIRECTIONS (poses move_x / move_y) —
--    sans la pose move_x = 1 le chat marcherait sur place en biais.
--  Pelages (familles de peau) : 0 noir, 1 gris raye, 2 blanc.
-- ============================================================================

ARK_MISSIONS = ARK_MISSIONS or {}

ARK_MISSIONS.ESPECES = {
    chat = {
        nom = "chat",
        modele = "models/slayn/arkaia/arkaia_narutocat/arkaia_narutocat.mdl",
        -- le modele fait 49 u de long a l'echelle 1 : un vrai chat en fait ~30
        echelle = 0.62,
        -- coque de deplacement (deja a l'echelle), et marge gardee aux murs
        coque_min = Vector(-9, -9, 0), coque_max = Vector(9, 9, 14),
        marge_mur = 30,
        -- vitesses (u/s) et virage (degres/s)
        marche = 42, course = 230, acceleration = 420,
        virage_marche = 260, virage_course = 620,
        -- pas franchissable, chute acceptee sans sauter
        marche_max = 18, chute_max = 56,
        seq = {
            repos = "idle_all_01", assis = "sit", couche = "idle_crouch",
            marche = "walk_all", course = "run_all_01",
        },
        -- vitesse propre des animations a l'echelle 1 (repli si le modele n'en donne pas)
        vitesse_anim = { marche = 64, course = 300 },
        poses = { move_x = 1, move_y = 0 },
        pelages = { "noir", "gris rayé", "blanc" },
        sons = {
            miaule = "slayn/arkaia/arkaia_chat/chatmiole.wav",
            feule  = "slayn/arkaia/arkaia_sfx/chatattaque.wav",
        },
    },
}

--- Humeur du bot, visible du client (sons, repere a l'ecran).
ARK_MISSIONS.HUMEUR = { CALME = 0, CURIEUX = 1, MEFIANT = 2, EFFRAYE = 3, APPRIVOISE = 4 }

if SERVER then
    for _, e in pairs(ARK_MISSIONS.ESPECES) do
        util.PrecacheModel(e.modele)
        for _, s in pairs(e.sons or {}) do util.PrecacheSound(s) end
    end
end

