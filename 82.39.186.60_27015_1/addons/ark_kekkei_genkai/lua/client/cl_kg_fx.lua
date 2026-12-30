-- oink.industries
-- lua source: addons/ark_kekkei_genkai/lua/client/cl_kg_fx.lua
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

local fxEndTimeJiton = 0
net.Receive("Ark_JitonChamp_FX", function()
    fxEndTimeJiton = CurTime() + net.ReadFloat()
end)

-- table reutilisee (zero alloc par frame)
local jitonColorTab = {
    ["$pp_colour_addr"] = 0,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0,
    ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1,
    ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0,
    ["$pp_colour_mulb"] = 0
}

hook.Add("RenderScreenspaceEffects", "Ark_Jiton_VisionInstable", function()
    if CurTime() < fxEndTimeJiton then
        local intensity = math.Clamp((fxEndTimeJiton - CurTime()) / 5, 0, 1)
        DrawMotionBlur(0.1, 0.5 * intensity, 0.05)

        jitonColorTab["$pp_colour_addr"] = 0.02 * intensity
        jitonColorTab["$pp_colour_addg"] = 0.02 * intensity
        jitonColorTab["$pp_colour_addb"] = 0.05 * intensity
        jitonColorTab["$pp_colour_brightness"] = -0.05 * intensity
        jitonColorTab["$pp_colour_contrast"] = 1 + (0.2 * intensity)
        jitonColorTab["$pp_colour_colour"] = 1 - (0.5 * intensity)
        DrawColorModify(jitonColorTab)
    end
end)

hook.Add("CalcView", "Ark_Jiton_VisionShake", function(ply, pos, angles, fov)
    if CurTime() < fxEndTimeJiton then
        local intensity = math.Clamp((fxEndTimeJiton - CurTime()) / 2, 0, 1) * 2
        angles.roll = angles.roll + math.sin(CurTime() * 10) * intensity
        angles.pitch = angles.pitch + math.cos(CurTime() * 12) * intensity
        angles.yaw = angles.yaw + math.sin(CurTime() * 8) * intensity

        return {
            origin = pos,
            angles = angles,
            fov = (ARK_CamFov and ARK_CamFov(fov) or fov)
        }
    end
end)

local inkStandardPaths = {
    "ark_inkuton/ark_ink1.png",
    "ark_inkuton/ark_ink2.png",
    "ark_inkuton/ark_ink3.png",
    "ark_inkuton/ark_ink4.png",
}
local inkFullScreenPath = "ark_inkuton/ark_ink5.png"

local inkDrops = {}

net.Receive("Ark_Inkuton_Hit", function()
    -- Garde posee au RECEPTEUR : cinq techniques emettent ce message, un
    -- seul endroit le lit. L'encre masque la vue, une perception assez
    -- forte n'est pas atteinte.
    if ARK_IsPerceptionImmune and ARK_IsPerceptionImmune(LocalPlayer()) then return end

    for i=1, 2 do
        local isBigSplash = (math.random() < 0.2)
        local path

        if isBigSplash then
            path = inkFullScreenPath
        else
            path = inkStandardPaths[math.random(1, #inkStandardPaths)]
        end

        local mat = Material(path, "noclamp smooth")

        local newDrop = {
            mat = mat,
            x = ScrW() / 2,
            y = ScrH() / 2,
            w = ScrW(),
            h = ScrH(),
            rot = math.random(-5, 5),
            alpha = 255,
            fadeSpeed = math.random(80, 150)
        }

        table.insert(inkDrops, newDrop)
    end
end)

hook.Remove("RenderScreenspaceEffects", "Ark_Inkuton_InkEffect")

hook.Add("HUDPaint", "Ark_Inkuton_InkEffect", function()
    if #inkDrops == 0 then return end

    -- Un QTE ouvert doit se lire : l'encre ne se dessine pas par-dessus (voir
    -- ARK_FX). C'est le seul voile d'ecran des techniques Inkuton, et il avait
    -- ete oublie par la garde posee sur les autres. L'encre continue de secher
    -- en dessous, sinon elle reapparaitrait intacte a la fermeture du QTE.
    local qteOuvert = ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive()

    for i = #inkDrops, 1, -1 do
        local drop = inkDrops[i]

        if type(drop.mat) == "IMaterial" then
            if not qteOuvert then
                surface.SetMaterial(drop.mat)
                surface.SetDrawColor(255, 255, 255, drop.alpha)
                surface.DrawTexturedRectRotated(drop.x, drop.y, drop.w, drop.h, drop.rot)
            end

            drop.alpha = drop.alpha - (drop.fadeSpeed * FrameTime())

            if drop.alpha > 50 and not qteOuvert then
                DrawMotionBlur(0.1, 0.1 * (drop.alpha/255), 0.01)
            end

            if drop.alpha <= 0 then
                table.remove(inkDrops, i)
            end
        else
            table.remove(inkDrops, i)
        end
    end
end)

