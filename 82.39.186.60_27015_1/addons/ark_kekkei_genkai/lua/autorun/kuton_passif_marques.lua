-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/kuton_passif_marques.lua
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

local LAYER_KEY = "kuton_void_passive"
local KG_NAME = "Kuton"
local SOURCE_JUTSU = "kuton_ph_1"

local STEP_BONUS = 0.10
local MAX_STACKS = 5

local FX_LOW = {
    "arkaia_0_ki_aura_black_add_1",
    "arkaia_0_ki_aura_black_add_2",
    "arkaia_0_ki_aura_black_add_3",
}
local FX_MAX = "arkaia_0_ki_aura_black"
local FX_COOLDOWN_PULSE = "arkaia_5_blackexplosion8"

local function isKutonPlayer(ply)
    return IsValid(ply) and ply:IsPlayer() and ply.Ark_Kekkeigenkai == KG_NAME
end

if CLIENT then
    net.Receive("ARK_KutonVoidPassive_Sync", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        lp.ARK_KutonPassive_stacks   = net.ReadInt(8)
        lp.ARK_KutonPassive_pct      = net.ReadFloat()
        lp.ARK_KutonPassive_expireAt = net.ReadFloat()
    end)
end

if SERVER then include("ark_sv_blocs/autorun/kuton_passif_marques.lua")(SOURCE_JUTSU, KG_NAME, FX_LOW, FX_MAX, FX_COOLDOWN_PULSE, MAX_STACKS, STEP_BONUS, LAYER_KEY, isKutonPlayer) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/kuton_passif_marques.lua, plus envoyee aux joueurs

