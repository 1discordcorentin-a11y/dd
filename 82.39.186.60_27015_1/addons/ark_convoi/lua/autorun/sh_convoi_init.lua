-- oink.industries
-- lua source: addons/ark_convoi/lua/autorun/sh_convoi_init.lua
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

-- Convoi officiel : chargement. Le traceur de routes (outil du staff) et
-- l'événement lui-même. Le module SAM « Convoi » vit dans sam/modules.

if SERVER then
    AddCSLuaFile("ark_convoi/sh_convoi.lua")
    AddCSLuaFile("ark_convoi/cl_convoi_traceur.lua")
    AddCSLuaFile("ark_convoi/cl_convoi.lua")
end

include("ark_convoi/sh_convoi.lua")

if SERVER then
    include("ark_convoi/sv_convoi_traceur.lua")
    include("ark_convoi/sv_convoi_moteur.lua")
    include("ark_convoi/sv_convoi_tombe.lua")
    include("ark_convoi/sv_convoi_bas_grades.lua")       -- le mardi : bas grades seulement
    include("ark_convoi/sv_convoi_butin.lua")
    include("ark_convoi/sv_convoi_horaire.lua")
else
    include("ark_convoi/cl_convoi_traceur.lua")
    include("ark_convoi/cl_convoi.lua")
end

