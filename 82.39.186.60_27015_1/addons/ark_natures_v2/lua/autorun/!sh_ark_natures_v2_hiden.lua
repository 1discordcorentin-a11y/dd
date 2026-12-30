-- oink.industries
-- lua source: addons/ark_natures_v2/lua/autorun/!sh_ark_natures_v2_hiden.lua
-- ───────────────────────────────────────────────────────────────
-- © Copyright 2026 Arkaïa Community — Naruto Roleplay Server
-- Site : https://arkaia-community.com/
-- Développé par Slayn • Hébergé et propulsé par Safehost.fr
-- Tous droits réservés. Toute reproduction, redistribution,
-- modification, extraction ou réutilisation totale ou partielle
-- de ce code est interdite sans autorisation écrite de Slayn.
-- Les fichiers accessibles côté client restent la propriété
-- d'Arkaïa et ne peuvent être récupérés ou réutilisés ailleurs.
-- ───────────────────────────────────────────────────────────────

-- NATURES V2 : HIDEN RESERVES AUX MAITRES DU PASSIF DE LEUR NATURE (08/12/2026), modes 1 et 2.
--
-- Charge apres !sh_ark_natures_v2.lua (ordre alphabetique : « . » avant « _ »).
--   ark_nv2/sh_hiden_maitre.lua  qui a droit aux Hiden (deux cotes : l'arbre l'affiche) ;
--   ark_nv2/sv_hiden_maitre.lua  rang du passif, lancer, retrait unique, restauration.
-- Les portes d'achat et d'octroi sont dans sv_jutsu_menu.lua et
-- sv_combat_superadmin_learn.lua (ARK_NV2.HidenManque).

local N = ARK_NV2
if not N or (N.MODE or 0) < 1 then return end

if SERVER then AddCSLuaFile("ark_nv2/sh_hiden_maitre.lua") end
include("ark_nv2/sh_hiden_maitre.lua")
if SERVER then include("ark_nv2/sv_hiden_maitre.lua") end

