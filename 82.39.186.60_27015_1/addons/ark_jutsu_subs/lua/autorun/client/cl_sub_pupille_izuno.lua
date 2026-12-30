-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/autorun/client/cl_sub_pupille_izuno.lua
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

local detectedPlayers = {}
local ORANGE_HALO = Color(255, 140, 40)

surface.CreateFont("Ark_IzunoRollHUD_Title", {
    font = "Tahoma",
    size = 15,
    weight = 800,
    antialias = true,
})
surface.CreateFont("Ark_IzunoRollHUD_Body", {
    font = "Tahoma",
    size = 14,
    weight = 500,
    antialias = true,
})

hook.Add("HUDPaint", "Ark_Izuno_RollStatusHUD", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:Alive() then return end
    if not lp:GetNWBool("Ark_IzunoPupilleActive", false) then return end

    local body = lp:GetNWString("Ark_IzunoRollHUD", "")
    local rows = {}

    local nextAt = lp:GetNWFloat("Ark_IzunoNextRollAt", 0)
    local remain = 0
    if nextAt > 0 then
        remain = math.max(0, math.ceil(nextAt - CurTime()))
    end
    rows[#rows + 1] = ("Prochain tirage : %ds"):format(remain)

    local tInv = lp:GetNWFloat("Ark_IzunoInvertKeysUntil", 0)
    if tInv > CurTime() then
        rows[#rows + 1] = ("• Touches inversées (%ds)"):format(math.max(0, math.ceil(tInv - CurTime())))
    end
    local tZm = lp:GetNWFloat("Ark_IzunoZoomChaosUntil", 0)
    if tZm > CurTime() then
        rows[#rows + 1] = ("• FoV réduit ~60 (%ds)"):format(math.max(0, math.ceil(tZm - CurTime())))
    end

    if body ~= "" then
        for _, line in ipairs(string.Explode("\n", body)) do
            if line ~= "" then rows[#rows + 1] = line end
        end
    end

    local title = "Izuno — effets actifs"
    local margin = 16
    local lineGap = 2
    surface.SetFont("Ark_IzunoRollHUD_Title")
    local tw, th = surface.GetTextSize(title)
    surface.SetFont("Ark_IzunoRollHUD_Body")
    local maxW = tw
    local bh = 0
    for _, r in ipairs(rows) do
        local w, h = surface.GetTextSize(r)
        if w > maxW then maxW = w end
        bh = bh + h + lineGap
    end
    bh = bh - lineGap

    local padX, padY = 10, 8
    local boxW = maxW + padX * 2
    local titleH = th + 4
    local boxH = padY * 2 + titleH + bh

    local x0 = ScrW() - margin - boxW
    local y0 = ScrH() - margin - boxH

    draw.RoundedBox(6, x0, y0, boxW, boxH, Color(12, 10, 8, 200))
    draw.RoundedBoxEx(6, x0, y0, boxW, titleH + padY, Color(255, 120, 40, 35), true, true, false, false)

    draw.SimpleTextOutlined(title, "Ark_IzunoRollHUD_Title", x0 + boxW - padX, y0 + padY + 2,
        Color(255, 190, 120), TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 220))

    local cy = y0 + padY + titleH + 2
    local rx = x0 + boxW - padX
    for _, r in ipairs(rows) do
        local col = Color(236, 234, 230)

        if r:find("%(%d+s%)", 1) then
            col = Color(255, 205, 140)
        end
        draw.SimpleTextOutlined(r, "Ark_IzunoRollHUD_Body", rx, cy, col, TEXT_ALIGN_RIGHT, TEXT_ALIGN_TOP, 1, Color(0, 0, 0, 200))
        surface.SetFont("Ark_IzunoRollHUD_Body")
        local _, h = surface.GetTextSize(r)
        cy = cy + h + lineGap
    end
end)

net.Receive("IZUNO_DETECT", function()
    detectedPlayers = {}
    local n = net.ReadUInt(16)
    for i = 1, n do
        local e = net.ReadEntity()
        if IsValid(e) then detectedPlayers[#detectedPlayers + 1] = e end
    end
end)

hook.Add("PreDrawTranslucentRenderables", "Ark_Izuno_PupilleHalos", function(bDepth, bSky)
    -- Les passes profondeur/skybox ne demandent pas de contours.
    if bDepth or bSky then return end
    local lp = LocalPlayer()
    if not IsValid(lp) then return end
    if not lp:GetNWBool("Ark_IzunoPupilleActive", false) then
        -- 19/12 : pupille fermee (chaque image, chez tous les clients) : plus de table neuve si elle est deja vide
        if detectedPlayers[1] ~= nil then detectedPlayers = {} end
        return
    end
    if #detectedPlayers == 0 then return end

    local visionRange = lp:GetNWFloat("Izuno_VisionRange", 8000)
    local maxDistSqr  = visionRange * visionRange
    local myPos       = lp:GetPos()

    local t = {}
    for _, p in ipairs(detectedPlayers) do
        if IsValid(p) and p:Alive() and myPos:DistToSqr(p:GetPos()) <= maxDistSqr then
            t[#t + 1] = p
        end
    end
    if CustomOutline then CustomOutline.AddOutline(t, ORANGE_HALO, "Izuno.Targets") end
end)


-- table reutilisee (zero alloc par frame)
local izunoDrunkColorTab = {
    ["$pp_colour_addr"] = 0,
    ["$pp_colour_addg"] = 0,
    ["$pp_colour_addb"] = 0,
    ["$pp_colour_brightness"] = 0.02,
    ["$pp_colour_contrast"] = 1.08,
    ["$pp_colour_colour"] = 0.88,
    ["$pp_colour_mulr"] = 1,
    ["$pp_colour_mulg"] = 1,
    ["$pp_colour_mulb"] = 1,
}

hook.Add("RenderScreenspaceEffects", "Ark_Izuno_Drunk", function()
    local lp = LocalPlayer()
    if not IsValid(lp) or not lp:GetNWBool("Ark_IzunoDrunkFX", false) then return end

    DrawColorModify(izunoDrunkColorTab)
    DrawSharpen(1.18, 1.18)
    if DrawSobel then
        DrawSobel(0.75)
    end
end)

-- Meme calcul que le serveur (sub_pupille_izuno.lua), pour que le porteur voie son mouvement sans a-coup.
hook.Add("SetupMove", "Ark_Izuno_Invert", function(ply, mv)
    if ply:GetNWFloat("Ark_IzunoInvertKeysUntil", 0) <= CurTime() then return end
    mv:SetForwardSpeed(-mv:GetForwardSpeed())
    mv:SetSideSpeed(-mv:GetSideSpeed())
end)

local IZUNO_ZOOM_FOV = 60

-- Dirty-guard : SetFOV appele uniquement aux transitions (nil au chargement = le
-- premier passage force un SetFOV d'etat initial).
-- Ecarts assumes vs l'ancien stomp par frame :
--  1) easing de transition lineaire (SetFOV interne) au lieu du re-appel exponentiel
--     par frame — rendu legerement plus net ;
--  2) plus de SetFOV(0) permanent hors zoom — corrige l'interference avec le FOV
--     de la taupe doton.
local izunoWasZooming = nil

hook.Add("Think", "Ark_Izuno_ZoomChaos_ForceFOV", function()
    local lp = LocalPlayer()
    if not IsValid(lp) then return end

    local zooming = lp:GetNWFloat("Ark_IzunoZoomChaosUntil", 0) > CurTime()
    if zooming == izunoWasZooming then return end
    izunoWasZooming = zooming

    if zooming then
        lp:SetFOV(IZUNO_ZOOM_FOV, 0.05)
    else
        lp:SetFOV(0, 0.15)
    end
end)

hook.Add("ShutDown", "Ark_Izuno_ZoomChaos_ResetFOV", function()
    local lp = LocalPlayer()
    if IsValid(lp) then
        lp:SetFOV(0, 0)
    end
end)

