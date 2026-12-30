-- oink.industries
-- lua source: addons/ark_doors/lua/autorun/sh_ark_doors_config.lua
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

-- Portes TP par paires : deux portes liees, Use (E) sur l'une -> fondu noir
-- puis teleport devant l'autre. Placement admin + persistance SQLite.

ARK_DOORS = ARK_DOORS or {}
ARK_DOORS.Config = ARK_DOORS.Config or {}

-- Racine des models custom renommes (convention arkaia).
local M = "models/slayn/arkaia/"
local function AK(name) return M .. name .. "/" .. name .. ".mdl" end

-- Son d'ouverture/fermeture (racine sound/).
ARK_DOORS.Config.Sound = "ark_door_open_close.wav"

-- Duree du fondu noir + moment du teleport (cache le pop).
ARK_DOORS.Config.FadeTime  = 1.5
ARK_DOORS.Config.UseCooldown = 3

-- Chaque type = cadre (sModel) + battant (sDoorModel) + fnAngOffset (utilise
-- serveur-side pour calculer la direction "vers l'exterieur" du teleport).
-- Base-game (ds6/ds8/echoes/props_*) : gardes tels quels, charges par le jeu.
ARK_DOORS.Config.tDoorsType = {
    -- 1 : Porte double
    {
        sModel     = AK("arkaia_frame_double"),
        sDoorModel = AK("arkaia_door_double"),
        fnAngOffset = function(ang) ang:RotateAroundAxis(ang:Up(), -180) return ang end,
    },
    -- 2 : Konoha (cadre sans toit)
    {
        sModel     = AK("arkaia_frame_konoha_no_roof"),
        sDoorModel = AK("arkaia_door_konoha_2"),
        fnAngOffset = function(ang) ang:RotateAroundAxis(ang:Up(), -90) return ang end,
    },
    -- 3 : Konoha double addon
    {
        sModel     = AK("arkaia_konoha_double_door_addon"),
        sDoorModel = AK("arkaia_door_konoha"),
        fnAngOffset = function(ang) ang:RotateAroundAxis(ang:Up(), -90) return ang end,
    },
    -- 4 : Konoha (variante)
    {
        sModel     = AK("arkaia_door_addon_fix"),
        sDoorModel = AK("arkaia_door_konoha_other_fix"),
        fnAngOffset = function(ang) ang:RotateAroundAxis(ang:Up(), -90) return ang end,
    },
    -- 5 : Senju
    {
        sModel     = AK("arkaia_konoha_senju_door"),
        sDoorModel = AK("arkaia_door_konoha"),
        fnAngOffset = function(ang) ang:RotateAroundAxis(ang:Up(), -90) return ang end,
    },
    -- 6 : Fusuma japonaise (base-game)
    {
        sModel     = "models/ds6/sm_a_004_doorfusuma_01f.mdl",
        sDoorModel = "models/ds6/sm_a_004_doorfusuma_02f.mdl",
        fnAngOffset = function(ang) return ang end,
    },
    -- 7 : Shoji japonaise (base-game)
    {
        sModel     = "models/ds6/sm_a_004_doorshoji_02a.mdl",
        sDoorModel = "models/ds6/sm_a_004_doorshoji_01a.mdl",
        fnAngOffset = function(ang) return ang end,
    },
    -- 8 : Bois japonaise (base-game)
    {
        sModel     = "models/ds6/sm_a_004_doorwood_01a.mdl",
        sDoorModel = "models/ds8/sm_b_011_door_01a.mdl",
        fnAngOffset = function(ang) return ang end,
    },
    -- 9 : ANBU 01
    {
        sModel     = AK("arkaia_anbu_door_01"),
        sDoorModel = AK("arkaia_door_konoha"),
        fnAngOffset = function(ang) ang:RotateAroundAxis(ang:Up(), -90) return ang end,
    },
    -- 10 : ANBU 02
    {
        sModel     = AK("arkaia_anbu_door_02"),
        sDoorModel = AK("arkaia_door_konoha"),
        fnAngOffset = function(ang) ang:RotateAroundAxis(ang:Up(), -90) return ang end,
    },
    -- 11 : Garde Konoha
    {
        sModel     = AK("arkaia_konoha_guard_door"),
        sDoorModel = AK("arkaia_door_konoha"),
        fnAngOffset = function(ang) ang:RotateAroundAxis(ang:Up(), -90) return ang end,
    },
    -- 12 : Secrete Uchiha
    {
        sModel     = AK("arkaia_uchiha_door_secret"),
        sDoorModel = AK("arkaia_door_konoha"),
        fnAngOffset = function(ang) ang:RotateAroundAxis(ang:Up(), -90) return ang end,
    },
    -- 13 : Prison Kiri
    {
        sModel     = AK("arkaia_kiri_frame_door"),
        sDoorModel = AK("arkaia_kiri_door_el01"),
        fnAngOffset = function(ang) return ang end,
    },
    -- 14 : Medievale (base-game)
    {
        sModel     = "models/props_medieval/medieval_doorandframe.mdl",
        sDoorModel = "models/props_manor/doorframe_01_door_01a.mdl",
        fnAngOffset = function(ang) return ang end,
    },
    -- 15 : Generique (base-game)
    {
        sModel     = "models/echoes/env/sm_b_013_gendoor_01a.mdl",
        sDoorModel = "models/echoes/env/sm_b_013_gendoor_01a.mdl",
        fnAngOffset = function(ang) return ang end,
    },
    -- 16 : Academie
    {
        sModel     = AK("arkaia_academy_door_l"),
        sDoorModel = AK("arkaia_academy_door_r"),
        fnAngOffset = function(ang) return ang end,
    },
}

-- La porte n'a pas de physique : rien a physgun. On bloque quand meme le
-- pickup au cas ou. (Ne renvoie RIEN pour les autres entites -> aucun impact
-- sur les props normaux.)
hook.Add("PhysgunPickup", "ARK_Doors_BlockPickup", function(_, eEntity)
    if IsValid(eEntity) and eEntity:GetClass() == "ark_door" then
        return false
    end
end)

