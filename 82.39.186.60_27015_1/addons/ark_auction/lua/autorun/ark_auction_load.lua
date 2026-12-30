-- oink.industries
-- lua source: addons/ark_auction/lua/autorun/ark_auction_load.lua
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

--
-- Chargeur manifeste ark_auction (pas de file.Find — ordre explicite).

local function LoadFiles()
    AddCSLuaFile("ark_auction/sh_auction_config.lua")
    include("ark_auction/sh_auction_config.lua")

    if SERVER then
        util.AddNetworkString("ArkAuction_OpenUI")
        util.AddNetworkString("ArkAuction_Interact")
        util.AddNetworkString("ArkAuction_Create")
        util.AddNetworkString("ArkAuction_PlaceBid")
        util.AddNetworkString("ArkAuction_Cancel")
        util.AddNetworkString("ArkAuction_RemoveBoard")
        util.AddNetworkString("ArkAuction_SetScale")
        util.AddNetworkString("ArkAuction_SetTitle")
        util.AddNetworkString("ArkAuction_Register")
        util.AddNetworkString("ArkAuction_Unregister")
        util.AddNetworkString("ArkAuction_Registered")
        util.AddNetworkString("ArkAuction_Participants")
        util.AddNetworkString("ArkAuction_Response")
        util.AddNetworkString("ArkAuction_BidFeed")
        util.AddNetworkString("ArkAuction_Settled")

        -- Fichiers client à télécharger
        AddCSLuaFile("ark_auction/cl_auction_theme.lua")
        AddCSLuaFile("ark_auction/cl_auction_net.lua")
        AddCSLuaFile("ark_auction/cl_auction_panel.lua")

        -- Entité temporaire : AUCUNE persistance SQL. Tout est en RAM (session).
        include("ark_auction/sv_auction_offline.lua")   -- helpers livraison ryōs/objets
        include("ark_auction/sv_auction_core.lua")      -- logique enchère (RAM)
        include("ark_auction/sv_auction_board.lua")     -- owner + physgun
        include("ark_auction/sv_auction_net.lua")       -- receivers
    end

    if CLIENT then
        include("ark_auction/cl_auction_theme.lua")
        include("ark_auction/cl_auction_net.lua")
        include("ark_auction/cl_auction_panel.lua")
    end
end

-- Un seul chargement au démarrage.
LoadFiles()

