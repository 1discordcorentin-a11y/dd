-- oink.industries
-- lua source: addons/ark_natures_v2/lua/autorun/!sh_ark_natures_v2_passifs.lua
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

-- NATURES V2 : LES PASSIFS DE NATURE (06/12/2026), modes 1 et 2.
--
-- Charge juste apres !sh_ark_natures_v2.lua (ordre alphabetique : « . » avant « _ »),
-- donc apres ARK_NV2, N.Declarer et N.Payer, et avant ark_jutsu_nature, qui range les
-- techniques V2 dans les arbres puis les enregistre au panel d'equilibrage.
--   ark_nv2/sh_passifs.lua  ce qui se regle (deux cotes : les niveaux des arbres) ;
--   ark_nv2/sv_passifs.lua  ce qui s'applique (serveur).

local N = ARK_NV2
if not N or (N.MODE or 0) < 1 then return end

if SERVER then AddCSLuaFile("ark_nv2/sh_passifs.lua") end
include("ark_nv2/sh_passifs.lua")
if SERVER then include("ark_nv2/sv_passifs.lua") end

