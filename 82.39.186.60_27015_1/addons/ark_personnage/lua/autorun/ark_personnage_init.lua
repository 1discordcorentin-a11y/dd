-- oink.industries
-- lua source: addons/ark_personnage/lua/autorun/ark_personnage_init.lua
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

-- Arkaia — Menu Personnage (F4)
--
-- L'ordre de chargement est le point sensible : sh_perso_arbres lit les six
-- configs d'arbres, qui vivent dans six autres addons. « ark_personnage » passe
-- apres tous alphabetiquement (ark_classes, ark_jutsu_*, ark_kekkei_genkai,
-- ark_kenjutsu, ark_naturechakra), mais on ne compte pas dessus : le module
-- resout ses globales A LA DEMANDE, jamais au chargement.
if SERVER then
    AddCSLuaFile("ark_personnage/sh_perso_arbres.lua")
    AddCSLuaFile("ark_personnage/cl_perso_etat.lua")
    AddCSLuaFile("ark_personnage/cl_perso_polices.lua")
    AddCSLuaFile("ark_personnage/cl_perso_reseau.lua")
    AddCSLuaFile("ark_personnage/cl_perso_garde.lua")
    AddCSLuaFile("ark_personnage/cl_perso_menu.lua")
end

include("ark_personnage/sh_perso_arbres.lua")
if CLIENT then
    include("ark_personnage/cl_perso_etat.lua")
    include("ark_personnage/cl_perso_polices.lua")
    include("ark_personnage/cl_perso_reseau.lua")
    -- La garde DRM avant le menu : il l'appelle a l'ouverture.
    include("ark_personnage/cl_perso_garde.lua")
    include("ark_personnage/cl_perso_menu.lua")
end

