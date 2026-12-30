-- oink.industries
-- lua source: addons/ark_promo/lua/autorun/sh_ark_promo_init.lua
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

ARK_PROMO = ARK_PROMO or {}

if SERVER then
    util.AddNetworkString("Ark_Promo_Show")
end

if SERVER then
    AddCSLuaFile("ark_promo/cl_promo.lua")
    AddCSLuaFile("ark_promo/sh_config.lua")
    include("ark_promo/sh_config.lua")
    include("ark_promo/sv_promo.lua")
else
    include("ark_promo/sh_config.lua")
    include("ark_promo/cl_promo.lua")
end

