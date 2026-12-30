-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_vol_destructeur.lua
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

local activeFireball = nil

hook.Add("Think", "Ark_VolDestructeur_Fireball", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local flying = ply:GetNWBool("Ark_VolDestructeurFlying", false)

    if flying and not activeFireball then

        local hand = ply:LookupAttachment("anim_attachment_RH")
        if hand and hand > 0 then
            activeFireball = CreateParticleSystem(ply, "arkaia_amaterasu_2", PATTACH_POINT_FOLLOW, hand)
        else
            activeFireball = CreateParticleSystem(ply, "arkaia_amaterasu_2", PATTACH_ABSORIGIN_FOLLOW, 0)
        end
    elseif not flying and activeFireball then
        if IsValid(activeFireball) then
            activeFireball:StopEmissionAndDestroyImmediately()
        end
        activeFireball = nil
    end
end)

local camLerpPos = nil
local camLerpAng = nil
local CAM_LERP_SPEED = 6

hook.Add("CalcView", "Ark_VolDestructeur_Camera", function(ply, pos, angles, fov)
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_VolDestructeurActive", false) then

        camLerpPos = nil
        camLerpAng = nil
        return
    end

    local flying = ply:GetNWBool("Ark_VolDestructeurFlying", false)

    local targetPos
    local targetAng
    local targetFov = fov

    if flying then

        local back = -angles:Forward() * 350
        local up = Vector(0, 0, 120)
        targetPos = pos + back + up
        targetAng = (pos - targetPos + Vector(0, 0, -30)):Angle()
        targetFov = 85
    else

        local back = -angles:Forward() * 300
        local up = Vector(0, 0, 80)
        local side = angles:Right() * 60
        targetPos = pos + back + up + side
        targetAng = (pos - targetPos):Angle()
        targetFov = fov
    end

    local dt = FrameTime() * CAM_LERP_SPEED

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

local matMotionBlur = Material("pp/motionblur")

hook.Add("RenderScreenspaceEffects", "Ark_VolDestructeur_SpeedFX", function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end
    if not ply:GetNWBool("Ark_VolDestructeurFlying", false) then return end

    DrawMotionBlur(0.2, 0.7, 0.01)
end)

hook.Add("PlayerDeath", "Ark_VolDestructeur_CleanupCL", function(ply)
    if ply == LocalPlayer() then
        if activeFireball and IsValid(activeFireball) then
            activeFireball:StopEmissionAndDestroyImmediately()
        end
        activeFireball = nil
        camLerpPos = nil
        camLerpAng = nil
    end
end)

print("[ARK SUBJUTSU] Vol du Destructeur loaded (Client)")

