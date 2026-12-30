-- oink.industries
-- lua source: addons/ark_forge/lua/autorun/ark_forge_load.lua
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

-- ============================================================================
--  CE SYSTEME EST MIS DE COTE — IL NE SE CHARGE PLUS
-- ============================================================================
--
--  C'est la forge d'AVANT. Le jeu en a une autre depuis : un poste d'artisanat,
--  `ark_craft_forge`, avec ses vingt-neuf recettes, son ecran et ses reglages
--  au panneau d'equilibrage. Les deux ne peuvent pas coexister sans que les
--  joueurs tombent sur l'ancienne par erreur.
--
--  RIEN N'EST SUPPRIME, ET C'EST VOULU. Le code entier reste au depot : sa
--  configuration, son ecran, ses messages reseau, son entite. On coupe
--  seulement l'alimentation — une ligne, et elle se retire aussi facilement
--  qu'elle se pose. C'est le meme traitement que les anciens nodes.
--
--  CE QUE CE `return` EMPECHE : les cinq messages reseau `ArkForge_*`, la table
--  `ArkForgeConfig`, l'ecran client et les trois fichiers serveur. L'entite
--  `ark_forge`, elle, est chargee par le moteur lui-meme depuis
--  `lua/entities/` : ce n'est pas d'ici qu'on la retire, mais de sa propre
--  fiche, ou elle a cesse d'etre posable.
--
--  POUR LA REMETTRE EN SERVICE : effacer ce `return`, et repasser
--  `ENT.Spawnable` a `true` dans `lua/entities/ark_forge/shared.lua`.
if true then return end

local function LoadFiles()

    AddCSLuaFile("ark_forge/sh_config.lua")
    include("ark_forge/sh_config.lua")

    if SERVER then
        util.AddNetworkString("ArkForge_OpenUI")
        util.AddNetworkString("ArkForge_CraftRequest")
        util.AddNetworkString("ArkForge_RecipeSync")
        util.AddNetworkString("ArkForge_UpgradeRequest")
        util.AddNetworkString("ArkForge_UpgradeSync")

        include("ark_forge/sv_forge_config.lua")

        AddCSLuaFile("ark_forge/ui/cl_forge_ui.lua")
        include("ark_forge/net/sv_forge_net.lua")
        include("ark_forge/net/sv_forge_balance.lua")
        include("ark_forge/net/sv_forge_upgrade.lua")
    end

    if CLIENT then
        include("ark_forge/ui/cl_forge_ui.lua")
    end
end

LoadFiles()
hook.Add("Initialize", "ArkForge_Load", LoadFiles)

