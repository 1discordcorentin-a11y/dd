-- oink.industries
-- lua source: addons/ark_jutsu_nature/lua/entities/jutsu_raiton_ring/cl_init.lua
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

include("shared.lua")

local SND_RING_LOOP = "ark_sound/Raiton/raiton_ring_ongoing.wav"
local RING_SND_LEVEL = 75

if CLIENT then
    hook.Add("InitPostEntity", "JutsuRaitonRing_PrecacheLoopSnd", function()
        if util and util.PrecacheSound then
            util.PrecacheSound(SND_RING_LOOP)
        end
    end)

    -- Active-set : evite ents.FindByClass a chaque frame sur tous les clients.
    local _activeRings = {}

    hook.Add("OnEntityCreated", "JutsuRaitonRing_Track", function(ent)
        if IsValid(ent) and ent:GetClass() == "jutsu_raiton_ring" then
            _activeRings[ent] = true
        end
    end)

    for _, e in ipairs(ents.FindByClass("jutsu_raiton_ring")) do
        _activeRings[e] = true
    end

    hook.Add("Think", "JutsuRaitonRing_ClientLoopSnd", function()
        if not next(_activeRings) then return end
        local ct = CurTime()
        for e in pairs(_activeRings) do
            if not IsValid(e) then _activeRings[e] = nil; continue end
            local fadeAt = e:GetNW2Float("ArkRR_FadeAt", 0)
            if fadeAt <= 0 then continue end

            if not e._arkRRLoopSnd then
                e._arkRRLoopSnd = CreateSound(e, SND_RING_LOOP)
                if e._arkRRLoopSnd then
                    e._arkRRLoopSnd:SetSoundLevel(RING_SND_LEVEL)
                    e._arkRRLoopSnd:Play()
                end
                e._arkRRLoopFaded = false
            end

            if not e._arkRRLoopFaded and ct >= fadeAt then
                e._arkRRLoopFaded = true
                if e._arkRRLoopSnd then
                    e._arkRRLoopSnd:FadeOut(0.5)
                end
            end
        end
    end)

    hook.Add("EntityRemoved", "JutsuRaitonRing_StopLoopSnd", function(ent)
        _activeRings[ent] = nil
        if not IsValid(ent) or ent:GetClass() ~= "jutsu_raiton_ring" then return end
        if ent._arkRRLoopSnd then
            ent._arkRRLoopSnd:Stop()
            ent._arkRRLoopSnd = nil
        end
    end)

    local CV_DEBUG = CreateClientConVar("ark_raiton_ring_debug", "0", true, false, "1 = sphères wireframe (5 zones dégâts + trou central orange)")

    hook.Add("PostDrawTranslucentRenderables", "ArkRaitonRing_DebugSpheres", function()
        local cv = CV_DEBUG   -- 19/12/2026 : l'objet garde, plus cherche par son nom a chaque passage
        if not cv or cv:GetInt() < 1 then return end

        for _, e in ipairs(ents.FindByClass("jutsu_raiton_ring")) do
            if not IsValid(e) then continue end
            local r = e:GetNWFloat("ArkRR", 0)
            if r < 1 then continue end
            local ir = e:GetNWFloat("ArkRInner", 0)
            local ctr = e:GetNWVector("ArkRCtr", vector_origin)

            for i = 1, 5 do
                local c = e:GetNWVector("ArkRL" .. i, vector_origin)
                if c:LengthSqr() > 4 then
                    render.DrawWireframeSphere(c, r, 20, 20, Color(0, 255, 255, 220), true)
                end
            end

            if ir > 1 and ctr:LengthSqr() > 4 then
                render.DrawWireframeSphere(ctr, ir, 20, 20, Color(255, 180, 0, 200), true)
            end
        end
    end)
end

function ENT:Initialize() end

function ENT:Draw() end

