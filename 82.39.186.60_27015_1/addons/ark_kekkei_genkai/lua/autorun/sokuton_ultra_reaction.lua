-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/sokuton_ultra_reaction.lua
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

local JUTSU_ID = "sokuton_3"
local KG_NAME = "Sokuton"

local ACTIVE = {}

local function spawnTimedParticle(effectName, pos, ang, life)
    local fx = ents.Create("info_particle_system")
    if not IsValid(fx) then return nil end
    fx:SetKeyValue("effect_name", effectName)
    fx:SetKeyValue("start_active", "1")
    fx:SetPos(pos)
    fx:SetAngles(ang or angle_zero)
    fx:Spawn()
    fx:Activate()
    fx:Fire("Start")
    fx:Fire("Stop", "", math.max(0.04, (life or 0.5) - 0.04))
    fx:Fire("Kill", "", math.max(0.1, life or 0.5))
    return fx
end

if SERVER then include("ark_sv_blocs/autorun/sokuton_ultra_reaction.lua")(ACTIVE, JUTSU_ID, spawnTimedParticle, KG_NAME) end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/sokuton_ultra_reaction.lua, plus envoyee aux joueurs

if CLIENT then
    -- table reutilisee (zero alloc par frame)
    local ultraReactionBwColorTab = {
        ["$pp_colour_addr"] = 0,
        ["$pp_colour_addg"] = 0,
        ["$pp_colour_addb"] = 0,
        ["$pp_colour_brightness"] = -0.03,
        ["$pp_colour_contrast"] = 1.05,
        ["$pp_colour_colour"] = 0,
        ["$pp_colour_mulr"] = 0,
        ["$pp_colour_mulg"] = 0,
        ["$pp_colour_mulb"] = 0,
    }

    hook.Add("RenderScreenspaceEffects", "Ark_Sokuton_UltraReaction_BW", function()
        local lp = LocalPlayer()
        if not IsValid(lp) then return end
        local tEnd = lp:GetNWFloat("Ark_Sokuton_UltraBWEnd", 0)
        if tEnd <= CurTime() then return end

        local k = math.Clamp((tEnd - CurTime()) / 0.35, 0, 1)
        ultraReactionBwColorTab["$pp_colour_contrast"] = 1.05 + (0.1 * k)
        DrawColorModify(ultraReactionBwColorTab)
    end)
end

