-- oink.industries
-- lua source: addons/ark_clan_aburame/lua/autorun/sh_ark_aburame.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
--
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
--
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- CLAN ABURAME : chargement. Les techniques (ark_ermite/techniques/aburame_*.lua) sont chargees par le moteur
-- ARK_ERMITE (ark_ermite_commun) ; ici, les outils communs, le passif et le rendu des insectes.
if SERVER then
    util.AddNetworkString("ArkAburame_Effets")
    util.AddNetworkString("ArkAburame_Cocon")
    util.AddNetworkString("ArkAburame_Mouchard")
    util.AddNetworkString("ArkAburame_Marquer")
    util.AddNetworkString("ArkAburame_Revele")
    util.AddNetworkString("ArkAburame_Parasites")
    util.AddNetworkString("ArkAburame_Purge")
    include("ark_aburame/sv_commun.lua")
    include("ark_aburame/sv_passif.lua")
    include("ark_aburame/sv_parasites.lua")
    AddCSLuaFile("ark_aburame/cl_essaim.lua")
    AddCSLuaFile("ark_aburame/cl_effets.lua")
    AddCSLuaFile("ark_aburame/cl_cocon.lua")
    AddCSLuaFile("ark_aburame/cl_mouchard.lua")
    AddCSLuaFile("ark_aburame/cl_revele.lua")
    AddCSLuaFile("ark_aburame/cl_parasites.lua")
    return
end
include("ark_aburame/cl_essaim.lua")
include("ark_aburame/cl_effets.lua")
include("ark_aburame/cl_cocon.lua")
include("ark_aburame/cl_mouchard.lua")
include("ark_aburame/cl_revele.lua")
include("ark_aburame/cl_parasites.lua")

