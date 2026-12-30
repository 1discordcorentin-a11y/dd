-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_sub_vignes.lua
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

local FADE_TIME = 1.0

net.Receive("ARK_Vignes_Trapped", function()
    local start    = net.ReadBool()
    local duration = net.ReadFloat()

    local lp = LocalPlayer()
    if start then
        lp.Ark_InVignes    = true
        lp.Ark_VignesStart = CurTime()
        lp.Ark_VignesEnd   = CurTime() + duration
    else
        lp.Ark_InVignes    = false
        lp.Ark_VignesStart = nil
        lp.Ark_VignesEnd   = nil
    end
end)

local function DrawVignesPlayer(lp)
    render.SuppressEngineLighting(false)
    render.SetModelLighting(0, 0.35, 0.6, 0.35)
    render.SetModelLighting(1, 0.1, 0.2, 0.1)

    if IsValid(lp) and lp:Alive() then
        lp:DrawModel()
        local w = lp:GetActiveWeapon()
        if IsValid(w) then w:DrawModel() end
        if IsValid(lp.ARKHead) and not lp:GetNWBool("Ark_HideHead", false) then lp.ARKHead:DrawModel() if ARK_DessinerCheveux then ARK_DessinerCheveux(lp.ARKHead) end end
    end
end

-- Fade-in progressif vers le noir
hook.Add("PostDrawTranslucentRenderables", "Ark_Vignes_MasterRender", function()
    local lp = LocalPlayer()
    if not lp.Ark_InVignes or not lp.Ark_VignesStart then return end

    local now = CurTime()
    if lp.Ark_VignesEnd and now > lp.Ark_VignesEnd + 0.5 then
        lp.Ark_InVignes = false
        return
    end

    local fraction = math.Clamp((now - lp.Ark_VignesStart) / FADE_TIME, 0, 1)

    if fraction > 0 and fraction < 1 then
        cam.Start2D()
            surface.SetDrawColor(0, 0, 0, fraction * 255)
            surface.DrawRect(0, 0, ScrW(), ScrH())
        cam.End2D()

        cam.Start3D()
            DrawVignesPlayer(lp)
        cam.End3D()
    end
end)

-- Écran noir complet + personnage piégé visible
hook.Add("PreDrawOpaqueRenderables", "Ark_Vignes_VoidFinal", function()
    local lp = LocalPlayer()
    if not lp.Ark_InVignes or not lp.Ark_VignesStart then return end

    local now = CurTime()
    if lp.Ark_VignesEnd and now > lp.Ark_VignesEnd + 0.5 then return end

    if (now - lp.Ark_VignesStart) / FADE_TIME >= 1 then
        render.Clear(0, 0, 0, 255, true, true)
        cam.Start3D()
            DrawVignesPlayer(lp)
        cam.End3D()
        return true
    end
end)

-- Supprime les translucides du monde pendant l'effet complet
hook.Add("PreDrawTranslucentRenderables", "Ark_Vignes_VoidTranslucent", function()
    local lp = LocalPlayer()
    if not lp.Ark_InVignes or not lp.Ark_VignesStart then return end

    local now = CurTime()
    if lp.Ark_VignesEnd and now > lp.Ark_VignesEnd + 0.5 then return end

    if (now - lp.Ark_VignesStart) / FADE_TIME >= 1 then
        return true
    end
end)

-- Cache les autres joueurs une fois l'écran noir en place
hook.Add("PrePlayerDraw", "Ark_Vignes_HideOthers", function(ply)
    local lp = LocalPlayer()
    if not lp.Ark_InVignes then return end
    if (CurTime() - (lp.Ark_VignesStart or 0)) < FADE_TIME then return end

    if ply ~= lp then return true end
end)

-- Texte HUD
hook.Add("HUDPaint", "Ark_Vignes_Text", function()
    -- Un QTE ouvert doit se lire : cet effet attend sa fermeture (voir ARK_FX).
    if ARK_QTE and ARK_QTE.IsActive and ARK_QTE.IsActive() then return end
    local lp = LocalPlayer()
    if not lp.Ark_InVignes or not lp.Ark_VignesStart then return end

    local elapsed = CurTime() - lp.Ark_VignesStart
    if elapsed > 0.1 and elapsed < 1.8 then
        local alpha = 1
        if elapsed < 0.5 then
            alpha = (elapsed - 0.1) / 0.4
        elseif elapsed > 1.3 then
            alpha = 1 - ((elapsed - 1.3) / 0.5)
        end

        draw.SimpleText("Vous êtes piégé dans les vignes...", "DermaLarge", ScrW() / 2, ScrH() / 2, Color(30, 180, 30, alpha * 255), 1, 1)
    end
end)

