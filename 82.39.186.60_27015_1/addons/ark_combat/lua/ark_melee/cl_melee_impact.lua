-- oink.industries
-- lua source: addons/ark_combat/lua/ark_melee/cl_melee_impact.lua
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

-- ============================================================================
-- IMPACT MELEE — client : flash d'ecran directionnel quand on encaisse un coup.
-- Le screenshake (ViewPunch) est deja gere natif cote serveur ; ici on ajoute
-- juste la vignette rouge, douce, qui apparait du cote d'ou vient le coup et
-- s'estompe vite. Volontairement subtil (elegant, pas clignotant).
-- ============================================================================

if not CLIENT then return end

local GRAD_L = Material("vgui/gradient-l")
local GRAD_R = Material("vgui/gradient-r")
local GRAD_U = Material("vgui/gradient-u")
local GRAD_D = Material("vgui/gradient-d")

local FLASH_COLOR = Color(200, 30, 30)

local flash = { start = -1, dur = 0.32, intensity = 0, mat = GRAD_D }

net.Receive("ARK_Melee_Impact", function()
    local dir = net.ReadVector()          -- direction du coup (attaquant -> victime), a plat
    local intensity = net.ReadFloat()

    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- La source du coup est a l'oppose de la poussee.
    local srcYaw = (-dir):Angle().yaw
    local rel = math.NormalizeAngle(srcYaw - ply:EyeAngles().yaw)

    -- Cote de l'ecran ou faire glow (yaw positif = gauche en repere GMod).
    local a = math.abs(rel)
    if a <= 50 then
        flash.mat = GRAD_U          -- de face -> haut
    elseif a >= 130 then
        flash.mat = GRAD_D          -- dans le dos -> bas
    elseif rel > 0 then
        flash.mat = GRAD_L          -- gauche
    else
        flash.mat = GRAD_R          -- droite
    end

    flash.intensity = math.Clamp(intensity, 0.15, 1)
    flash.start = CurTime()
end)

hook.Add("HUDPaint", "ARK_MeleeImpact_Flash", function()
    if flash.start < 0 then return end
    local elapsed = CurTime() - flash.start
    if elapsed >= flash.dur then return end

    local frac = 1 - (elapsed / flash.dur)      -- 1 -> 0
    local ease = frac * frac                     -- ease-out doux
    local w, h = ScrW(), ScrH()

    -- Bande directionnelle (cote d'ou vient le coup).
    local bandAlpha = ease * 150 * flash.intensity
    local band = math.max(w, h) * 0.28
    surface.SetDrawColor(FLASH_COLOR.r, FLASH_COLOR.g, FLASH_COLOR.b, bandAlpha)
    surface.SetMaterial(flash.mat)
    if flash.mat == GRAD_L then
        surface.DrawTexturedRect(0, 0, band, h)
    elseif flash.mat == GRAD_R then
        surface.DrawTexturedRect(w - band, 0, band, h)
    elseif flash.mat == GRAD_U then
        surface.DrawTexturedRect(0, 0, w, band)
    else
        surface.DrawTexturedRect(0, h - band, w, band)
    end

    -- Voile rouge global tres leger (le "punch" ressenti).
    local veilAlpha = ease * 40 * flash.intensity
    surface.SetDrawColor(FLASH_COLOR.r, FLASH_COLOR.g, FLASH_COLOR.b, veilAlpha)
    surface.SetMaterial(GRAD_U)
    surface.DrawTexturedRect(0, 0, w, h)
end)

