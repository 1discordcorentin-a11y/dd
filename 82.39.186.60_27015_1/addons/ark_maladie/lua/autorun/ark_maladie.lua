-- oink.industries
-- lua source: addons/ark_maladie/lua/autorun/ark_maladie.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- ───────────────────────────────────────────────────────────────
--
-- LA MALADIE FICTIVE : bonbonnes de gaz, contamination par l'air, symptomes,
-- masque, traitement et outils staff. Mode d'emploi : docs/maladie.md.
--
-- Cet addon se charge AVANT ark_medical et ark_ui : les globales des autres
-- addons se lisent a l'appel, jamais a la racine d'un fichier.

ARK_MALADIE = ARK_MALADIE or {}

if SERVER then
    AddCSLuaFile()
    AddCSLuaFile("ark_maladie/sh_maladie_config.lua")
    AddCSLuaFile("ark_maladie/sh_maladie.lua")
    AddCSLuaFile("ark_maladie/cl_maladie.lua")
    AddCSLuaFile("ark_maladie/cl_maladie_gaz.lua")
end

include("ark_maladie/sh_maladie_config.lua")
include("ark_maladie/sh_maladie.lua")

if SERVER then
    include("ark_maladie/sv_maladie.lua")
    include("ark_maladie/sv_maladie_balance.lua")
else
    include("ark_maladie/cl_maladie.lua")
    include("ark_maladie/cl_maladie_gaz.lua")
end

