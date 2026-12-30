-- oink.industries
-- lua source: addons/ark_clan_suiko/lua/autorun/!sh_ark_suiko.lua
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

-- CLAN SUIKO : « Fleurs, Médecine, Poison » (demande de Slayn, 09/12/2026).
--
-- Cinq techniques au total (Slayn, 10/12/2026 : « C'est 5 techniques au total avec le dojutsu ») : en mode classique,
-- quatre dans l'arbre du clan (ARK_CLANS.Suiko, comme les autres clans), et le dōjutsu dans SUB_JUTSU_TREE (pupille) :
--   sub_suiko_ronces    D  Ronces empoisonnées      piege au sol : entrave des jambes + poison qui monte
--   sub_suiko_pollen    C  Pollen du Sommeil        cinq fleurs geantes : endorment les ennemis, soignent les allies
--   sub_suiko_bourgeon  B  Bourgeon de renaissance  avale un allie, le porte sous terre jusqu'a soi, l'y fait renaitre
--   sub_suiko_jardin    S  Le Jardin du Renouveau   arbre geant : prend une part des coups des allies, puis la rend
--   sub_suiko_yeux      dōjutsu « Les Yeux du Renouveau » : soins renforces, diagnostic, soin a distance
--
-- Ce fichier se charge AVANT les configurations (« ! » en tete de nom, comme les Natures V2) : sh_subjutsu_config_2.lua
-- et sh_clans_config.lua appellent ARK_SUIKO.Declarer() / ARK_SUIKO.DeclarerClan() juste avant leur enregistrement au
-- panel. Plan de conception : Documents\Arkaia Project\Clan_Suiko\PLAN_CONCEPTION.md.

ARK_SUIKO = ARK_SUIKO or {}
local S = ARK_SUIKO

-- TROIS POSITIONS, DECIDEES ICI DANS LE CODE (meme choix que !sh_ark_natures_v2.lua, pour les memes raisons : server.cfg
-- passe apres le chargement des addons, une convar archivee dans server.vdf ecrase le code en silence, et le client lit
-- ce meme fichier) :
--   0  eteint     rien n'est declare ni charge.
--   1  dev        les cinq techniques existent mais ne servent qu'aux personnages d'equilibrage (ark_equilibreur) et au
--                 staff ; le clan n'est pas declare (ni attribuable, ni nom reserve) ; les effets et les entites ne
--                 partent qu'a eux (les autres n'ont pas encore les textures).
--   2  classique  le clan est ouvert : /setclan, naissances de clan, arbre du clan (onglet CLAN, points).
-- Changer de mode = changer ce chiffre, pousser, redemarrer.
-- Slayn, 10/12/2026 : clan ouvert comme un clan classique ; seuls les admins le donnent (/setclan).
S.MODE = 2

S.CLES = { "sub_suiko_ronces", "sub_suiko_pollen", "sub_suiko_bourgeon", "sub_suiko_jardin", "sub_suiko_yeux" }
S.CLAN = "Suiko"

if S.MODE < 1 then return end

local function Partage(p) if SERVER then AddCSLuaFile(p) end include(p) end
local function Client(p) if SERVER then AddCSLuaFile(p) else include(p) end end
local function Serveur(p) if SERVER then include(p) end end

Partage("ark_suiko/sh_config.lua")
Serveur("ark_suiko/sv_commun.lua")
Client("ark_suiko/cl_fx.lua")
-- briques communes : le sol qui s'ouvre, le sol fleuri, la plante qui pousse
Client("ark_suiko/cl_sol.lua")
Client("ark_suiko/cl_fleurs.lua")
Client("ark_suiko/cl_pousse.lua")

-- rang D : Ronces empoisonnees (+ entite ent_ark_suiko_ronces)
Serveur("ark_suiko/sv_ronces.lua")
Client("ark_suiko/cl_ronces.lua")
-- rang C : Pollen du Sommeil (+ entites ent_ark_suiko_pollen et ent_ark_suiko_pollen_fleur)
Serveur("ark_suiko/sv_pollen.lua")
Client("ark_suiko/cl_pollen.lua")
-- rang B : Bourgeon de renaissance (+ entite ent_ark_suiko_bourgeon)
Serveur("ark_suiko/sv_bourgeon.lua")
Client("ark_suiko/cl_bourgeon.lua")
-- rang S : Le Jardin du Renouveau (+ entite ent_ark_suiko_jardin ; attaches des grappes generees d'abord)
Serveur("ark_suiko/sv_jardin.lua")
Client("ark_suiko/cl_jardin_ancres.lua")
Client("ark_suiko/cl_jardin.lua")
-- dōjutsu : Les Yeux du Renouveau (pas d'entite : l'etat vit sur le porteur)
Serveur("ark_suiko/sv_yeux.lua")
Client("ark_suiko/cl_yeux.lua")

