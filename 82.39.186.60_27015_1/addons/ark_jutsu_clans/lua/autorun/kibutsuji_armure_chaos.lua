-- oink.industries
-- lua source: addons/ark_jutsu_clans/lua/autorun/kibutsuji_armure_chaos.lua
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

AddCSLuaFile()
include("autorun/kibutsuji_00_fx_constants.lua")
AddCSLuaFile("autorun/kibutsuji_00_fx_constants.lua")

local JUTSU_ID = "kibutsuji_armure_chaos"
local CONTACT_TICK = 1.5
local FX_FLAME = KIBUTSUJI_PFX_GROUND_FIRE or "arkaia_nnk_kibugroundfire_v2"
local FX_HEATWAVE = "arkaia_fire_medium_heatwave_2"
local FX_SLASH = "arkaia_nnk_kibuslash"

local SPAWN_DURATION_FALLBACK = 1.15
local DISPAWN_DURATION_FALLBACK = 1.15
local MODEL_PATH = "models/slayn/arkaia/arkaia_susanoo/arkaia_susanoo.mdl"
local M1_COOLDOWN = 3

local SLASH_WINDUP_FRAC = 0.25

if SERVER then include("ark_sv_blocs/autorun/kibutsuji_armure_chaos.lua")(MODEL_PATH, FX_SLASH, DISPAWN_DURATION_FALLBACK, JUTSU_ID, SPAWN_DURATION_FALLBACK, FX_FLAME, FX_HEATWAVE, CONTACT_TICK, M1_COOLDOWN, SLASH_WINDUP_FRAC) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/kibutsuji_armure_chaos.lua, plus envoyee aux joueurs

