-- oink.industries
-- lua source: addons/ark_assassin_contracts/lua/autorun/sh_assassin_contracts_init.lua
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

ARK_ASSASSIN = ARK_ASSASSIN or {}
ARK_ASSASSIN.BIRDHOUSE_MODEL = "models/slayn/arkaia/arkaia_birdhouse/arkaia_birdhouse.mdl"
ARK_ASSASSIN.MIN_RYO = 100
ARK_ASSASSIN.MAX_RYO = 50000000
ARK_ASSASSIN.MENU_GRACE = 120

ARK_ASSASSIN.PROX_POLL = 0.28
ARK_ASSASSIN.PROX_VERY_CLOSE = 900
ARK_ASSASSIN.PROX_CLOSE = 2200
ARK_ASSASSIN.PROX_FAR = 5000
ARK_ASSASSIN.PROX_BAR_MAX = 6500

-- Plus de bonus de rapidite : il n'etait finance par personne (voir
-- completeContract dans sv_contracts.lua). L'assassin touche la mise affichee.

if SERVER then
    AddCSLuaFile("ark_assassin_contracts/cl_contracts.lua")
    include("ark_assassin_contracts/sv_contracts.lua")
elseif CLIENT then
    include("ark_assassin_contracts/cl_contracts.lua")
end

