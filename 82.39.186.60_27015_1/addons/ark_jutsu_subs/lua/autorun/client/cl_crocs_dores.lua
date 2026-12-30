-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_crocs_dores.lua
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

if not CLIENT then return end

local activeFist = nil

hook.Add("Think", "Ark_CrocsDores_FistFX", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local charging = ply:GetNWBool("Ark_CrocsDoresCharging", false)

    if charging and not activeFist then
        local hand = ply:LookupAttachment("anim_attachment_RH")
        if hand and hand > 0 then
            activeFist = CreateParticleSystem(ply, "arkaia_6_sand_charge", PATTACH_POINT_FOLLOW, hand)
        else
            activeFist = CreateParticleSystem(ply, "arkaia_6_sand_charge", PATTACH_ABSORIGIN_FOLLOW, 0)
        end
    elseif not charging and activeFist then
        if IsValid(activeFist) then
            activeFist:StopEmissionAndDestroyImmediately()
        end
        activeFist = nil
    end
end)

local camLerpPos = nil
local camLerpAng = nil
local impactTime = 0
local CAM_SPEED = 10

hook.Add("CalcView", "Ark_CrocsDores_Camera", function(ply, pos, angles, fov)
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_CrocsDoresActive", false) then
        camLerpPos = nil
        camLerpAng = nil
        return
    end

    local dt = FrameTime() * CAM_SPEED
    local targetPos
    local targetAng
    local targetFov = fov

    local charging = ply:GetNWBool("Ark_CrocsDoresCharging", false)

    if charging then

        local right = angles:Right() * 80
        local back = -angles:Forward() * 200
        local up = Vector(0, 0, 50)
        targetPos = pos + back + up + right
        targetAng = (pos - targetPos):Angle()
        targetFov = 75
    else

        local back = -angles:Forward() * 280
        local up = Vector(0, 0, 70)
        targetPos = pos + back + up
        targetAng = angles
        targetFov = 95
    end

    if camLerpPos then
        camLerpPos = LerpVector(dt, camLerpPos, targetPos)
        camLerpAng = LerpAngle(dt, camLerpAng, targetAng)
    else
        camLerpPos = targetPos
        camLerpAng = targetAng
    end

    return {
        origin = camLerpPos,
        angles = camLerpAng,
        fov = Lerp(dt, fov, targetFov),
        drawviewer = true
    }
end)

hook.Add("RenderScreenspaceEffects", "Ark_CrocsDores_SpeedFX", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_CrocsDoresActive", false) then return end
    if ply:GetNWBool("Ark_CrocsDoresCharging", false) then return end

    DrawMotionBlur(0.15, 0.8, 0.01)
end)

hook.Add("PlayerDeath", "Ark_CrocsDores_CleanupCL", function(ply)
    if ply == LocalPlayer() then
        if activeFist and IsValid(activeFist) then
            activeFist:StopEmissionAndDestroyImmediately()
        end
        activeFist = nil
        camLerpPos = nil
        camLerpAng = nil
    end
end)

print("[ARK SUBJUTSU] Crocs Dorés loaded (Client)")

