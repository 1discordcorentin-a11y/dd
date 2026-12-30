-- oink.industries
-- lua source: addons/ark_core/lua/autorun/sh_ark_touche_e.lua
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

-- LA TOUCHE E EST PARTAGEE. Par defaut, le coup special du katana (sword_special) et les actions de
-- pupille (saut Mugen, vision Hyuga, copie Sharingan, soleils Taiyogan) sont sur E, et des techniques
-- s'en servent aussi pendant qu'elles tournent : Sokuton : Impulsion Eclat (lancer la rafale), Boule
-- electrique (lancer les boules). Avant, un appui partait des deux cotes a la fois.
-- Regle : la technique en cours passe en premier. Chacune se declare ici, et les autres usages de E
-- demandent ARK_ToucheEPrise(ply) avant de partir.
-- Une entree est une fonction(ply) -> vrai tant que la technique tient la touche. Cote client, seules
-- les entrees partagees existent ; le serveur, seul juge, voit aussi les siennes.

if SERVER then AddCSLuaFile() end

ARK_TOUCHE_E = ARK_TOUCHE_E or {}

function ARK_ToucheEPrise(ply)
    if not IsValid(ply) then return false end
    for _, tient in pairs(ARK_TOUCHE_E) do
        if tient(ply) then return true end
    end
    return false
end

