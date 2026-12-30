-- oink.industries
-- lua source: addons/ark_bdm/lua/autorun/sh_ark_bdm_loader.lua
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

Ark = Ark or {}
Ark.BDM = Ark.BDM or {}

include("ark_bdm/sh_config.lua")
AddCSLuaFile("ark_bdm/sh_config.lua")

if SERVER then
    print("[Ark.BDM] Chargement des modules serveur...")

    if file.Exists("ark_bdm/sv_database.lua", "LUA") then
        include("ark_bdm/sv_database.lua")
    end

    if file.Exists("ark_bdm/sv_functions.lua", "LUA") then
        include("ark_bdm/sv_functions.lua")
    end

    AddCSLuaFile("ark_bdm/cl_interface.lua")
    AddCSLuaFile("ark_bdm/cl_card_display.lua")

    print("[Ark.BDM] Modules serveur charges avec succes !")
end

if CLIENT then
    print("[Ark.BDM] Chargement des modules client...")

    include("ark_bdm/cl_interface.lua")
    include("ark_bdm/cl_card_display.lua")

    print("[Ark.BDM] Modules client charges avec succes !")
end

print("[Ark.BDM] Systeme Bureau des Missions initialise avec succes !")

