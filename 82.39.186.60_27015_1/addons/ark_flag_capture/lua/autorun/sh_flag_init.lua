-- oink.industries
-- lua source: addons/ark_flag_capture/lua/autorun/sh_flag_init.lua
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
    AddCSLuaFile("ark_flag_capture/sh_config.lua")
    AddCSLuaFile("ark_flag_capture/sh_rewards.lua")
    AddCSLuaFile("ark_flag_capture/sh_operations.lua")
end
include("ark_flag_capture/sh_config.lua")
include("ark_flag_capture/sh_rewards.lua")
include("ark_flag_capture/sh_operations.lua")

if SERVER then
    AddCSLuaFile("ark_flag_capture/sh_strategy.lua")
    AddCSLuaFile("ark_flag_capture/cl_strategy.lua")
end
include("ark_flag_capture/sh_strategy.lua")
if SERVER then
    include("ark_flag_capture/sv_strategy.lua")
else
    include("ark_flag_capture/cl_strategy.lua")
end

if SERVER then include("ark_sv_blocs/autorun/sh_flag_init.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sh_flag_init.lua, plus envoyee aux joueurs

