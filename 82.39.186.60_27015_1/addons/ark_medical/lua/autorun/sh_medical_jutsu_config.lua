-- oink.industries
-- lua source: addons/ark_medical/lua/autorun/sh_medical_jutsu_config.lua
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
--  ARK_MEDICAL — déclaration des techniques médicales dans l'arbre sub-jutsu
--  (données pures ; la logique vit dans server/sv_medical_jutsu.lua)
--  Attribuées automatiquement au personnel de l'hôpital, non achetables.
-- ============================================================================

SUB_JUTSU_TREE = SUB_JUTSU_TREE or {}

SUB_JUTSU_TREE["sub_medic_radio"] = {
    name             = "Radiographie Medicale",
    rank             = "C",
    max_level        = 1,
    skill_point_cost = 0,        -- non achetable : donnée par l'hôpital
    category         = "Medical",
    icon             = "ark_medical_hd/sub_medic_radio",
    -- Se pose dans les slots MEDICAUX (13-14, touches 7-8), jamais dans la
    -- barre de combat ; 1 = sa place par defaut (ark_combat, sh_combat_slots_medicaux).
    slot_medical     = 1,
    -- Hors limite (Carmel, 18/12/2026) : outil donne d'office a l'hopital, il ne prend
    -- aucune des 2 places d'un membre de clan ou d'un heritier (sv_scroll_logic.lua).
    hors_limite      = true,
    levels = {
        [1] = {
            description = "Sonde le corps d'un patient allonge et affiche son dossier medical complet (lecture seule).",
            chakra_cost = 30,
            cooldown    = 8,
            cast_time   = 2.2,
            range       = 160,
        },
    },
}

SUB_JUTSU_TREE["sub_medic_chirurgie"] = {
    name             = "Chirurgie Medicale",
    rank             = "B",
    max_level        = 1,
    skill_point_cost = 0,
    category         = "Medical",
    icon             = "ark_medical_hd/sub_medic_chirurgie",
    slot_medical     = 2,
    hors_limite      = true,     -- outil de l'hopital : hors des 2 places (Carmel, 18/12/2026)
    levels = {
        [1] = {
            description = "Prend en charge un patient allonge : ouvre son dossier et permet de pratiquer les actes de soin.",
            chakra_cost = 60,
            cooldown    = 12,
            cast_time   = 3.0,
            range       = 160,
        },
    },
}

