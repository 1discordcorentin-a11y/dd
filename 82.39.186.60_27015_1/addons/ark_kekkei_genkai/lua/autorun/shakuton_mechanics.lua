-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/autorun/shakuton_mechanics.lua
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

SHAKUTON_KG = "Shakuton"
SHAKUTON_SECHE_CAP = 20
SHAKUTON_SECHE_DECAY = 15

if SERVER then include("ark_sv_blocs/autorun/shakuton_mechanics.lua")() end  -- 08/12 (Lua envoye aux joueurs) : partie serveur sortie dans ark_sv_blocs/autorun/shakuton_mechanics.lua, plus envoyee aux joueurs

if CLIENT then

    CreateClientConVar("ark_shakuton_debug", "0", true, false, "1 = sphères wireframe rayons sorts Shakuton en temps réel")

    hook.Add("PostDrawTranslucentRenderables", "Ark_ShakutonDebugWire", function()
        local cv = GetConVar("ark_shakuton_debug")
        if not cv or cv:GetInt() < 1 then return end

        for _, ply in ipairs(player.GetAll()) do
            if not IsValid(ply) or not ply:IsPlayer() then continue end
            if ply:GetNW2Float("ArkShakutonDbg1End", 0) > CurTime() then
                local r = ply:GetNW2Float("ArkShakutonDbg1Rad", 0)
                if r > 1 then
                    local c = ply:GetPos() + Vector(0, 0, 32)
                    render.DrawWireframeSphere(c, r, 20, 12, Color(255, 120, 0, 200), true)
                end
            end
        end

        for _, e in ipairs(ents.FindByClass("ent_shakuton_fog")) do
            if not IsValid(e) then continue end
            local r = e:GetNW2Float("ArkShakutonFogRad", 0)
            if r > 1 then
                render.DrawWireframeSphere(e:GetPos(), r, 22, 12, Color(80, 255, 120, 180), true)
            end
        end

        for _, e in ipairs(ents.FindByClass("ent_shakuton_orb_big")) do
            if not IsValid(e) then continue end
            local r = e:GetNW2Float("ArkShakutonOrbExplRad", 0)
            if r > 1 then
                render.DrawWireframeSphere(e:GetPos(), r, 20, 12, Color(80, 200, 255, 210), true)
            end
        end

        for _, e in ipairs(ents.FindByClass("ent_shakuton_inferno")) do
            if not IsValid(e) then continue end
            local ip = e:GetPos()
            local ri = e:GetNW2Float("ArkShakutonInfImpactRad", 0)
            local rf = e:GetNW2Float("ArkShakutonInfFogRad", 0)
            if rf > 1 then
                render.DrawWireframeSphere(ip, rf, 24, 14, Color(255, 80, 200, 130), true)
            end
            if ri > 1 then
                render.DrawWireframeSphere(ip, ri, 20, 12, Color(255, 60, 60, 200), true)
            end
        end
    end)
end

