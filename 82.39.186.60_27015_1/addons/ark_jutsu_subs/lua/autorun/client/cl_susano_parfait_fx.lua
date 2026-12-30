-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_susano_parfait_fx.lua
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

--
-- Susanoo Parfait — tout ce qui se passe à l'écran.
--
-- Trois couches, qui ne vivent que pendant la technique :
--   · l'invocation : caméra qui tourne, flou, saturation qui explose
--   · le port      : teinte violette tenue, respiration lente, bloom
--   · les coups    : à-coup de couleur bref sur chaque technique
--
-- Aucun hook de rendu n'est posé en permanence : ils s'installent quand la
-- technique démarre et se retirent quand elle s'arrête. Rien ne tourne par
-- frame en jeu normal, et aucune table n'est allouée dans le rendu.

if not CLIENT then return end

local MAT_BLUR = Material("pp/blurscreen")

-- Tables réutilisées : DrawColorModify et DrawBloom sont appelés par frame.
local CMOD = {
    ["$pp_colour_addr"] = 0, ["$pp_colour_addg"] = 0, ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0, ["$pp_colour_contrast"] = 1,
    ["$pp_colour_colour"] = 1, ["$pp_colour_mulr"] = 0,
    ["$pp_colour_mulg"] = 0, ["$pp_colour_mulb"] = 0,
}

local active   = false   -- le joueur local porte le Susano
local castAt   = 0       -- début de l'invocation
local flashAt  = 0       -- début du dernier à-coup de technique
local flashHue = 0

local CAST_LEN  = 2.4
local FLASH_LEN = 0.45

local function Smooth(t)
    t = math.Clamp(t, 0, 1)
    return t * t * (3 - 2 * t)
end

-- ── Le rendu ───────────────────────────────────────────────────────────

local function DrawFx()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local now = CurTime()

    -- Invocation : le monde se sature et se brouille, puis revient.
    local cast = 0
    if castAt > 0 then
        local e = now - castAt
        if e < CAST_LEN then
            -- Monte vite, retombe lentement : l'à-coup se sent, la retombée
            -- se savoure.
            cast = e < 0.35 and Smooth(e / 0.35)
                or (1 - Smooth((e - 0.35) / (CAST_LEN - 0.35)))
        else
            castAt = 0
        end
    end

    -- À-coup de technique : très court, très net.
    local flash = 0
    if flashAt > 0 then
        local e = now - flashAt
        if e < FLASH_LEN then
            flash = 1 - Smooth(e / FLASH_LEN)
        else
            flashAt = 0
        end
    end

    -- Fond permanent tant que le Susano est porté : une teinte violette qui
    -- respire, assez discrète pour qu'on joue, assez présente pour qu'on
    -- sache qu'on est dedans.
    local hold = active and (0.5 + math.sin(now * 1.1) * 0.12) or 0

    if cast <= 0.005 and flash <= 0.005 and hold <= 0.005 then return end

    local k = math.max(cast, flash * 0.8, hold * 0.42)

    CMOD["$pp_colour_brightness"] = 0.045 * cast - 0.02 * hold
    CMOD["$pp_colour_contrast"]   = 1 + 0.34 * cast + 0.12 * hold + 0.25 * flash
    CMOD["$pp_colour_colour"]     = 1 + 0.85 * cast + 0.22 * hold
    CMOD["$pp_colour_addr"]       = 0.075 * cast + 0.030 * hold + 0.05 * flash * (1 - flashHue)
    CMOD["$pp_colour_addg"]       = 0.010 * cast + 0.004 * hold
    CMOD["$pp_colour_addb"]       = 0.110 * cast + 0.048 * hold + 0.06 * flash * flashHue
    DrawColorModify(CMOD)

    if cast > 0.01 or flash > 0.01 then
        DrawBloom(0.55, 1.7 * math.max(cast, flash), 5, 5, 1.4, 1, 1, 1, 1)
    end

    -- Flou d'invocation seulement : le tenir en permanence rendrait le jeu
    -- illisible.
    if cast > 0.02 then
        render.UpdateScreenEffectTexture()
        MAT_BLUR:SetTexture("$basetexture", render.GetScreenEffectTexture())
        for i = 1, 3 do
            MAT_BLUR:SetFloat("$blur", (i / 3) * 6 * cast)
            MAT_BLUR:Recompute()
            render.SetMaterial(MAT_BLUR)
            render.DrawScreenQuad()
        end
    end
end

local function EnableFx()
    hook.Add("RenderScreenspaceEffects", "ArkSusanoParfait_Fx", DrawFx)
end

local function DisableFx()
    hook.Remove("RenderScreenspaceEffects", "ArkSusanoParfait_Fx")
end

-- ── La caméra d'invocation ─────────────────────────────────────────────

-- L'invocation se raconte en DEUX temps, comme l'éveil du Mangekyou.
--
--  1. On tourne autour du lanceur, serré sur son visage. C'est lui qui
--     déclenche, on doit le voir décider.
--  2. La caméra décroche et s'éloigne pour cadrer le COLOSSE en entier
--     pendant qu'il se déploie. C'est ce qui manquait : le plan restait
--     collé au personnage, on ne voyait jamais ce qu'on venait d'invoquer.
-- Part du plan passée collée à la TÊTE DU COLOSSE avant de reculer. Assez
-- longue pour qu'on ait le temps de la regarder : c'est elle qu'on vient
-- voir, et une caméra qui décroche aussitôt ne montre rien.
local FACE_TIME  = 0.44

-- Hauteur du colosse, pour le cadrer. Dérivée de l'échelle du modèle : si
-- ark_susano_parfait_scale change, le cadrage suit tout seul.
local BODY_H_BASE = 520

local function ColossusHeight()
    local cv = GetConVar("ark_susano_parfait_scale")
    return BODY_H_BASE * (cv and cv:GetFloat() or 1.6)
end

local function PlayCastShot()
    if not ARK_CINE or not ARK_CINE.Play then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    -- Cap figé : sans ça le joueur ferait tourner son propre plan à la souris.
    local yaw = ply:EyeAngles().y

    ARK_CINE.Play({
        duration = 3.4,
        blendIn  = 0.4,
        blendOut = 1.1,

        -- UN SEUL MOUVEMENT, continu du début à la fin.
        --
        -- Le plan était en deux temps, et ils n'orbitaient pas autour du même
        -- point : le premier tournait autour de la tête du colosse, le second
        -- autour des pieds du joueur. Au raccord la caméra repassait donc par
        -- le porteur — une étape inutile, et qui ne montrait rien puisqu'il
        -- est masqué pendant la technique.
        --
        -- Tout est interpolé d'un bloc : la caméra tourne autour du colosse
        -- en reculant et en montant, sans jamais le lâcher des yeux.
        shot = function(p, t)
            local base = p:GetPos()
            local H    = ColossusHeight()
            local k    = Smooth(t)

            local ang   = Angle(0, yaw + Lerp(k, 205, -35), 0)
            local dist  = Lerp(k, H * 2.25, H * 3.15)
            local camH  = Lerp(k, H * 0.70, H * 1.30)
            local aimAt = Lerp(k, H * 0.92, H * 0.68)

            local origin = base + ang:Forward() * dist + Vector(0, 0, camH)
            local look   = (base + Vector(0, 0, aimAt)) - origin

            return origin, look:Angle(), Lerp(k, 72, 94)
        end,
    })
end

-- ── Le porteur disparaît dans son Susano ───────────────────────────────
--
-- La tête est déjà masquée par le serveur (Ark_HideHead). Ici on coupe le
-- CORPS : sans ça on voit le joueur debout entre les jambes du colosse, et
-- comme la caméra est reculée pour cadrer le Susano, ça saute aux yeux.
hook.Add("PrePlayerDraw", "ArkSusanoParfait_HideBody", function(ply)
    if ply:GetNWBool("Ark_SusanoParfait_Active", false) then return true end
end)

-- ── Touche E : les trois techniques, en rotation ───────────────────────

timer.Simple(1, function()
    hook.Add("PlayerBindPress", "ArkSusanoParfait_SkillE", function(ply, bind, pressed)
        if not pressed then return end
        if ply ~= LocalPlayer() then return end
        if string.lower(bind or "") ~= "+use" then return end
        if not ply:GetNWBool("Ark_SusanoParfait_Active", false) then return end

        ply.ArkSP_NextE = ply.ArkSP_NextE or 0
        if CurTime() < ply.ArkSP_NextE then return end
        ply.ArkSP_NextE = CurTime() + 0.35

        net.Start("Ark_SusanoParfait_RequestSkill")
        net.SendToServer()

        return true
    end)
end)

-- L'état est diffusé par NWBool : on le suit par le scan partagé plutôt que
-- de le lire à chaque frame.
timer.Create("ArkSusanoParfait_Watch", 0.25, 0, function()
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local on = ply:GetNWBool("Ark_SusanoParfait_Active", false)
    if on == active then return end

    active = on
    if on then
        EnableFx()
    else
        -- On laisse la couche vivre le temps que l'à-coup en cours retombe,
        -- sinon la couleur se coupe net à l'extinction.
        timer.Simple(FLASH_LEN + 0.1, function()
            if not active then DisableFx() end
        end)
    end
end)

