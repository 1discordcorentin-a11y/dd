-- oink.industries
-- lua source: addons/ark_training_zone/lua/autorun/sh_training_init.lua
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

if SERVER then
    AddCSLuaFile("training_zone/cl_core.lua")
    AddCSLuaFile("training_zone/sh_config.lua")
    AddCSLuaFile("training_zone/cl_training_status.lua")

    include("training_zone/sh_config.lua")
    include("training_zone/sv_core.lua")
    include("training_zone/sv_training_status.lua")
else
    include("training_zone/sh_config.lua")
    include("training_zone/cl_core.lua")

    pcall(include, "training_zone/cl_training_status.lua")
end

