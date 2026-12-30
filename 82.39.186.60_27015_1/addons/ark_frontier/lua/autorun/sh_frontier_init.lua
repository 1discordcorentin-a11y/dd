-- oink.industries
-- lua source: addons/ark_frontier/lua/autorun/sh_frontier_init.lua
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

local function includeShared(path)
    if SERVER then AddCSLuaFile(path) end
    include(path)
end

local function includeClient(path)
    if SERVER then AddCSLuaFile(path) end
    if CLIENT then include(path) end
end

local function includeServer(path)
    if SERVER then include(path) end
end

includeShared("ark_frontier/sh_frontier_config.lua")
includeServer("ark_frontier/sv_frontier.lua")
includeClient("ark_frontier/cl_frontier.lua")

print("[ARK FRONTIER] Système de frontières chargé.")

