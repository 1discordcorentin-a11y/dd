-- oink.industries
-- lua source: addons/ark_training_zone/lua/training_zone/sh_config.lua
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

ARK_MAP = ARK_MAP or ((game.GetMap() == "rp_arkaia_v2") and "rp_arkaia_v2" or "arkaia_v1_1")
ARK_MAP_CONSTRUCT = ARK_MAP_CONSTRUCT or "gm_construct"

ARK_TRAINING_CONFIG = ARK_TRAINING_CONFIG or {}

ARK_TRAINING_CONFIG.Zones = (ARK_COORDS and ARK_COORDS.TrainingZones and ARK_COORDS.TrainingZones[game.GetMap()]) or {}

-- Une boite { min, max } contient-elle pos ? Coins releves au getpos : rien ne garantit min <= max sur chaque
-- axe, d'ou l'echange ci-dessous (WithinAABox l'exigeait, sinon boite vide EN SILENCE). Bornes incluses, comme
-- WithinAABox. 18/12/2026 : sans creer de Vector. Le balayage des terrains fermes (chaque seconde, chaque joueur,
-- chaque boite : 20 pour le BG de Konoha) en creait deux par boite, 200 Ko par seconde a 91 joueurs.
-- 19/12/2026 : x, y, z lus une fois par ARK_TerrainContient, plus a chaque boite (3 lectures de Vector par boite).
local function DansBoite(x, y, z, a, b)
    if not a or not b then return false end
    local lo, hi = a.x, b.x
    if lo > hi then lo, hi = hi, lo end
    if not (x >= lo and x <= hi) then return false end
    lo, hi = a.y, b.y
    if lo > hi then lo, hi = hi, lo end
    if not (y >= lo and y <= hi) then return false end
    lo, hi = a.z, b.z
    if lo > hi then lo, hi = hi, lo end
    return z >= lo and z <= hi
end

-- Le terrain contient-il pos ? Sa boite min/max, puis ses boites `boites` en plus (07/12/2026 : un terrain qui
-- n'est pas un rectangle, comme le BG de Konoha agrandi sur le plateau est, se couvre de plusieurs boites sous
-- UN SEUL nom, donc une seule fermeture et une seule ligne dans les listes). Rend le numero de la boite (0 = min/max).
function ARK_TerrainContient(zone, pos)
    if not istable(zone) or not pos then return nil end
    local boites = istable(zone.boites) and zone.boites
    local zmin, zmax = zone.min, zone.max
    local x, y, z = pos.x, pos.y, pos.z
    if DansBoite(x, y, z, zmin, zmax) then return 0 end
    if boites then
        for k, b in ipairs(boites) do
            if DansBoite(x, y, z, b.min, b.max) then return k end
        end
    end
    return nil
end

print("[ARK] Configuration des zones d'entraînement installée.")

