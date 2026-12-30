-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/sub_hozuki_corne_sang_pur.lua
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

local JUTSU_ID = "sub_hozuki_corne_sang_pur"
local LAYER_KEY = "hozuki_corne_sang_pur"

ARK_JUTSU_HANDLER = ARK_JUTSU_HANDLER or {}

if SERVER then include("ark_sv_blocs/autorun/sub_hozuki_corne_sang_pur.lua")(LAYER_KEY, JUTSU_ID) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sub_hozuki_corne_sang_pur.lua, plus envoyee aux joueurs

if CLIENT then
    local PFX_AURA = "arkaia_aura_uzu"

    net.Receive("Ark_HozukiCorne_Toggle", function()
        local ply = net.ReadEntity()
        local on = net.ReadBool()
        if not IsValid(ply) then return end

        if ply.Ark_HozukiCorne_Aura and ply.Ark_HozukiCorne_Aura:IsValid() then
            ply.Ark_HozukiCorne_Aura:StopEmission()
            ply.Ark_HozukiCorne_Aura = nil
        end

        if on then
            ply.Ark_HozukiCorne_Aura = CreateParticleSystem(ply, PFX_AURA, PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
        else
            ply:EmitSound("ambient/water/water_splash3.wav", 64, 110, 0.45)
        end
    end)
end

