-- oink.industries
-- lua source: addons/ark_camera/lua/catmullromcams/sh_gc_booster.lua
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

-- ───────────────────────────────────────────────────────────────
-- DESACTIVE (01/08/2026) — CAUSE MESUREE DES GELS SERVEUR
--
-- Ce "booster" (livre avec l'addon camera) appelait collectgarbage() toutes
-- les 30s. Sans argument, collectgarbage() = "collect" : un cycle COMPLET
-- stop-the-world. Sur le serveur (40 MB de RAM Lua, ~2100 entites) il gelait
-- le tick plusieurs centaines de ms. Et ce fichier est SHARED : les clients
-- payaient le meme freeze.
--
-- Preuves (Monitoring V2, dumps postmortem 31/07-01/08) :
--   gap 835ms -> -2534 KB de RAM Lua liberes pendant le gap
--   gap 328ms -> -2962 KB   (gel MESURE, profiler arme : AUCUN listener Lua
--                            au-dessus de 0.98ms — rien ne tournait en Lua,
--                            seule la memoire chutait = collect complet)
--   gap 284ms -> -921 KB  |  gap 302ms -> -546 KB
-- Signature systematique : gel + liberation massive + zero code Lua actif.
--
-- La memoire reste geree : ark_core/lua/autorun/server/sv_gc_tuning.lua fait
-- du GC INCREMENTAL (collectgarbage("step"), petits paquets a 10Hz) — c'est
-- la bonne approche, elle ne bloque pas le tick. Le collect complet
-- periodique etait redondant ET nuisible ; le GC Lua tourne de toute facon
-- automatiquement.
--
-- Ne PAS reactiver. Si un collect complet devient necessaire (fuite averee),
-- le faire hors-pointe et a la main : ark_gc_collect (chronometre la duree).
-- ───────────────────────────────────────────────────────────────

if CatmullRomCams.SH.GCStarted then return end

CatmullRomCams.SH.GCStarted = true

-- Fonction conservee (l'addon ou du code tiers peut la referencer) mais
-- neutralisee, et le timer de 30s n'est plus arme.
function CatmullRomCams.SH.GarbageCollectionBooster()
	return
end

