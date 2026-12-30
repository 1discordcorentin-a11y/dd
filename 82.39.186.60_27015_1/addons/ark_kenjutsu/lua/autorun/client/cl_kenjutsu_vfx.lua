-- oink.industries
-- lua source: addons/ark_kenjutsu/lua/autorun/client/cl_kenjutsu_vfx.lua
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

-- Le sceau du rituel Jashin est desormais un vrai model pose au sol cote
-- serveur (arkaia_jashin_sign_floor, cf sv_jashin_ritual). L'ancien quad
-- materiel client-side (ARK_JashinRitual_Start + jashin_symbol.png) a ete retire.

-- Petit flash DrawSobel a chaque coup que le jashiniste s'inflige (rituel).
-- Effet ecran leger (bref), joue pour les joueurs proches (SendPVS serveur).
-- DrawSobel n'a pas d'alpha : on module son SEUIL (haut = quasi rien, bas = net)
-- via une enveloppe sin(0->1->0) => fondu d'entree ET de sortie, plus doux.
local JASHIN_SOBEL_DUR = 0.7
local jashinSobelStart = -1

net.Receive("ARK_JashinSelfHit", function()
    jashinSobelStart = CurTime()
end)

hook.Add("RenderScreenspaceEffects", "ARK_JashinSelfHitSobel", function()
    local t = (CurTime() - jashinSobelStart) / JASHIN_SOBEL_DUR
    if t < 0 or t > 1 then return end

    local env = math.sin(t * math.pi)      -- 0 -> 1 -> 0 (fondu in/out)
    if env <= 0.02 then return end

    local threshold = Lerp(env, 1.0, 0.35)  -- env faible = quasi rien, env fort = net
    DrawSobel(threshold)
end)

-- Corps NOIR pendant le rituel Jashin. La tete est deja noircie par
-- ARK_ResolveEffectiveSkin (material tete via ARK_ForceSkinColor), mais le material
-- du CORPS (!ArkBodySkin) ignore SetPlayerColor -> il faut ARK_ApplyBodySkinColor
-- (meme mecanisme que la marque maudite). Poll 5Hz sur le flag reseau + restore.
local JASHIN_BLACK_VEC   = Vector(0, 0, 0)
local jashinBlackBody    = {}   -- [entIndex] = true si corps actuellement noirci

timer.Create("ARK_JashinBodyBlackPoll", 0.2, 0, function()
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) then
            local idx    = ply:EntIndex()
            local active = ply:Alive() and (ply:GetNWBool("Ark_JashinRitualActive", false)
                or ply:GetNWBool("Ark_JashinRituelRP", false))   -- version RP (visuel seul)

            if active and not jashinBlackBody[idx] then
                jashinBlackBody[idx] = true
                if ARK_ApplyBodySkinColor then ARK_ApplyBodySkinColor(ply, JASHIN_BLACK_VEC) end
            elseif not active and jashinBlackBody[idx] then
                jashinBlackBody[idx] = nil
                -- Restaure la peau d'origine (depuis le cache modele).
                local cached = _G.ArkPlayerModels and _G.ArkPlayerModels[idx]
                if cached and cached.skin and ARK_ApplyBodySkinColor and ARK_ToVector then
                    ARK_ApplyBodySkinColor(ply, ARK_ToVector(cached.skin))
                end
            end
        end
    end
end)

-- Camera orbitale courte au debut du rituel Jashin (caster uniquement) : la camera
-- fait un tour autour du jashiniste en se rapprochant, puis rend la main. ~2.5s.
local JASHIN_CINE_DUR = 2.5
local jashinCineStart  = nil
local jashinCineYaw    = 0

net.Receive("ARK_JashinCine", function()
    jashinCineStart = CurTime()
    local ply = LocalPlayer()
    jashinCineYaw = IsValid(ply) and ply:EyeAngles().y or 0  -- fige le yaw (pas de wobble a la souris)
    local hookName = "ARK_JashinCineView"

    hook.Add("CalcView", hookName, function(_, _, _, fov)
        local ply = LocalPlayer()
        if not IsValid(ply) or not jashinCineStart then
            hook.Remove("CalcView", hookName)
            return
        end

        local t = (CurTime() - jashinCineStart) / JASHIN_CINE_DUR
        if t >= 1 then
            jashinCineStart = nil
            hook.Remove("CalcView", hookName)
            return
        end

        local p      = t * t * (3 - 2 * t)          -- smoothstep
        local base   = ply:GetPos() + Vector(0, 0, 40)
        local camYaw = jashinCineYaw + 360 * p      -- tour complet (yaw fige au depart)
        local radius = Lerp(p, 260, 120)            -- se rapproche
        local height = Lerp(p, 130, 60)

        local dir    = Angle(0, camYaw, 0):Forward()
        local camPos = base + Vector(0, 0, height) + dir * radius
        local camAng = (base - camPos):Angle()

        -- Anti-clip mur.
        local tr = util.TraceHull({
            start  = base, endpos = camPos,
            mins   = Vector(-8, -8, -8), maxs = Vector(8, 8, 8),
            filter = ply, mask = MASK_SOLID,
        })
        if tr.Hit then camPos = tr.HitPos + tr.HitNormal * 8 end

        return {
            origin     = camPos,
            angles     = camAng,
            fov        = (ARK_CamFov and ARK_CamFov(fov) or fov),
            drawviewer = true,
        }
    end)
end)

local StunFlashData = { active = false, startTime = 0, duration = 0 }

net.Receive("ARK_StunFlash", function()
    local duration = net.ReadFloat()
    StunFlashData.active = true
    StunFlashData.startTime = CurTime()
    StunFlashData.duration = duration
end)

hook.Add("HUDPaint", "ARK_DrawStunFlash", function()
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if not StunFlashData.active then return end
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end

    local elapsed = CurTime() - StunFlashData.startTime

    if elapsed >= StunFlashData.duration then
        StunFlashData.active = false
        return
    end

    local alpha = 255

    if elapsed > 0.1 then
        local progress = (elapsed - 0.1) / (StunFlashData.duration - 0.1)
        alpha = 255 * (1 - progress)
    end

    surface.SetDrawColor(255, 255, 255, math.Clamp(alpha, 0, 255))
    surface.DrawRect(0, 0, ScrW(), ScrH())
end)

