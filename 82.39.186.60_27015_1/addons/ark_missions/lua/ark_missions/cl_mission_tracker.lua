-- oink.industries
-- lua source: addons/ark_missions/lua/ark_missions/cl_mission_tracker.lua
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

if SERVER then return end

ARK_MISSIONS = ARK_MISSIONS or {}
ARK_MISSIONS.Client = ARK_MISSIONS.Client or {}

local COLORS = {
    bg = Color(26, 26, 30, 215),
    bgDark = Color(18, 18, 22, 220),
    border = Color(55, 58, 66, 160),
    accent = Color(168, 172, 182),
    success = Color(110, 145, 118),
    danger = Color(244, 67, 54),
    warning = Color(180, 155, 95),
    text = Color(228, 230, 235),
    textDim = Color(140, 144, 154),
    progress = Color(95, 105, 125),
    sep = Color(48, 50, 58, 200)
}

-- Colors scratch par site de draw, mutees par frame (JAMAIS muter les
-- entrees de COLORS : notif.color pointe dessus par reference)
local scFrame     = Color(22, 24, 28, 255)
local scTitle     = Color(COLORS.textDim.r, COLORS.textDim.g, COLORS.textDim.b, 255)
local scName      = Color(COLORS.text.r, COLORS.text.g, COLORS.text.b, 255)
local scObjIcon   = Color(255, 255, 255, 255)
local scObjText   = Color(COLORS.text.r, COLORS.text.g, COLORS.text.b, 255)
local scBarBG     = Color(COLORS.bgDark.r, COLORS.bgDark.g, COLORS.bgDark.b, 255)
local scBarFG     = Color(255, 255, 255, 255)
local scPerc      = Color(COLORS.textDim.r, COLORS.textDim.g, COLORS.textDim.b, 255)
local scHint1     = Color(COLORS.textDim.r, COLORS.textDim.g, COLORS.textDim.b, 255)
local scHint2     = Color(COLORS.textDim.r, COLORS.textDim.g, COLORS.textDim.b, 255)
local scHint3     = Color(COLORS.textDim.r, COLORS.textDim.g, COLORS.textDim.b, 255)
local scNotifBG   = Color(COLORS.bg.r, COLORS.bg.g, COLORS.bg.b, 255)
local scNotifIcon = Color(255, 255, 255, 255)
local scNotifText = Color(COLORS.text.r, COLORS.text.g, COLORS.text.b, 255)

-- Cache des strings de pourcentage (0..100 entrees max)
local percCache = {}

local hudAlpha = 0
local targetAlpha = 0
local slideOffset = 0
local targetSlideOffset = 0

local function LerpColor(frac, from, to)
    return Color(
        Lerp(frac, from.r, to.r),
        Lerp(frac, from.g, to.g),
        Lerp(frac, from.b, to.b),
        Lerp(frac, from.a or 255, to.a or 255)
    )
end

local function DrawCircularProgress(x, y, radius, progress, col)
    local segments = 50
    local angleStart = -90
    local angleEnd = angleStart + (360 * progress)

    surface.SetDrawColor(col.r, col.g, col.b, col.a or 255)

    for i = 0, segments do
        local angle1 = math.rad(angleStart + (angleEnd - angleStart) * (i / segments))
        local angle2 = math.rad(angleStart + (angleEnd - angleStart) * ((i + 1) / segments))

        local x1 = x + math.cos(angle1) * radius
        local y1 = y + math.sin(angle1) * radius
        local x2 = x + math.cos(angle2) * radius
        local y2 = y + math.sin(angle2) * radius

        surface.DrawLine(x1, y1, x2, y2)
    end
end

function ARK_MISSIONS.HUDObjectiveProgress(obj, progress)
    local completed, progressValue = false, 0
        if obj.type == ARK_MISSIONS.ObjectiveType.COLLECT then
            local count = 0
            if obj.item == "raw_forge" then
                count = progress.raw_forge_count or 0
            else
                -- cle memoisee sur la table config (zero concat par frame)
                obj._countKey = obj._countKey or ((obj.item or "") .. "_count")
                count = progress[obj._countKey] or 0
            end
            progressValue = math.Clamp(count / obj.required, 0, 1)
            completed = count >= obj.required
        elseif obj.type == ARK_MISSIONS.ObjectiveType.KILL then
            local kills = 0
            if obj.target == "pvp_rival" then
                kills = progress.pvp_kill_valid and 1 or 0
            elseif obj.target == "territory_flag" then
                kills = progress.flag_territory_captured and 1 or 0
            else
                kills = progress.wolves_killed or progress.kills or 0
            end
            progressValue = math.Clamp(kills / obj.required, 0, 1)
            completed = kills >= obj.required
        elseif obj.type == ARK_MISSIONS.ObjectiveType.FIND then
            completed = progress.found == true
            progressValue = completed and 1 or 0
        elseif obj.type == ARK_MISSIONS.ObjectiveType.TIME then
            local timeSpent = progress.time_spent or 0
            progressValue = math.Clamp(timeSpent / obj.duration, 0, 1)
            completed = timeSpent >= obj.duration
        elseif obj.type == ARK_MISSIONS.ObjectiveType.DELIVER then
            local delivered = progress.deliveries_made or 0
            progressValue = math.Clamp(delivered / obj.required, 0, 1)
            completed = delivered >= obj.required
        elseif obj.type == ARK_MISSIONS.ObjectiveType.ETAPE then
            -- mission de terrain : une etape est faite des que la suivante a commence
            completed = progress.terrain_fini == true or (tonumber(progress.etape) or 1) > (obj.index or 1)
            progressValue = completed and 1 or 0
        end

    return progressValue, completed
end

hook.Add("HUDPaint", "ARK_MISSIONS_DrawTracker", function()
    if ArkHUD and ArkHUD.IsEnabled and ArkHUD.IsEnabled() then return end
    local ply = LocalPlayer()
    if not IsValid(ply) then return end

    local activeMission = ARK_MISSIONS.Client.ActiveMission
    local progress = ARK_MISSIONS.Client.ActiveProgress or {}

    if activeMission then
        targetAlpha = 255
        targetSlideOffset = 0
    else
        targetAlpha = 0
        targetSlideOffset = 56
    end

    hudAlpha = Lerp(FrameTime() * 5, hudAlpha, targetAlpha)
    slideOffset = Lerp(FrameTime() * 8, slideOffset, targetSlideOffset)

    if hudAlpha < 1 then return end
    if not activeMission then return end

    local config = ARK_MISSIONS.GetMissionConfig(activeMission)
    if not config then return end

    local scrW = ScrW()
    local hudW = math.min(340, scrW * 0.22)
    local pad = 12
    local titleBlock = 52
    local footH = 34

    local objTextH = 18
    local objBarGap = 6
    local barH = 5
    local objPctGap = 4
    local objPctH = 14
    local objGapBetween = 8
    local objBlockH = objTextH + objBarGap + barH + objPctGap + objPctH + objGapBetween
    local objCount = math.min(#(config.objectives or {}), 3)
    local objAreaH = math.max(objCount * objBlockH, objCount > 0 and 0 or 8)
    local hudH = titleBlock + objAreaH + footH + pad * 2
    local margin = 16
    local hudX = scrW - hudW - margin

    local hudY = ScrH() - hudH - margin + slideOffset

    local frameA = math.floor(hudAlpha * 0.35)
    scFrame.a = frameA
    draw.RoundedBox(4, hudX, hudY, hudW, hudH, scFrame)
    surface.SetDrawColor(255, 255, 255, math.floor(hudAlpha * 0.06))
    surface.DrawOutlinedRect(hudX, hudY, hudW, hudH, 1)

    scTitle.a = hudAlpha
    draw.SimpleText("Mission en cours", "DermaDefault", hudX + pad, hudY + pad, scTitle, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    scName.a = hudAlpha
    draw.SimpleText(config.name, "DermaDefaultBold", hudX + pad, hudY + pad + 16, scName, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    surface.SetDrawColor(COLORS.sep.r, COLORS.sep.g, COLORS.sep.b, hudAlpha * 0.18)
    surface.DrawRect(hudX + pad, hudY + titleBlock - 6, hudW - pad * 2, 1)

    local objY = hudY + titleBlock + 4
    local objectives = config.objectives or {}

    for i, obj in ipairs(objectives) do
        if i > 3 then break end

        local completed = false
        local progressValue = 0

        progressValue, completed = ARK_MISSIONS.HUDObjectiveProgress(obj, progress)

        local textTop = objY

        local icon = completed and "✓" or "○"
        local iconCol = completed and COLORS.success or COLORS.textDim
        scObjIcon.r, scObjIcon.g, scObjIcon.b, scObjIcon.a = iconCol.r, iconCol.g, iconCol.b, hudAlpha
        draw.SimpleText(icon, "DermaDefault", hudX + pad, textTop, scObjIcon, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        scObjText.a = hudAlpha
        draw.SimpleText(obj.description, "DermaDefault", hudX + pad + 18, textTop, scObjText, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        local cx = hudX + hudW * 0.5
        local innerW = hudW - pad * 2
        local barW = math.Clamp(math.floor(innerW * 0.92), 48, innerW)
        local barX = cx - barW * 0.5
        local barY = textTop + objTextH + objBarGap

        scBarBG.a = math.floor(hudAlpha * 0.35)
        draw.RoundedBox(3, barX, barY, barW, barH, scBarBG)
        local progCol = completed and COLORS.success or COLORS.progress
        scBarFG.r, scBarFG.g, scBarFG.b, scBarFG.a = progCol.r, progCol.g, progCol.b, hudAlpha
        draw.RoundedBox(3, barX, barY, barW * progressValue, barH, scBarFG)

        local perc = math.floor(progressValue * 100)
        local percText = percCache[perc]
        if not percText then
            percText = perc .. "%"
            percCache[perc] = percText
        end
        scPerc.a = hudAlpha
        draw.SimpleText(percText, "DermaDefault", cx, barY + barH + objPctGap, scPerc, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        objY = objY + objBlockH
    end

    local hintY = hudY + hudH - pad - 14
    if config.mission_kind == "capture_territoire" then
        scHint1.a = hudAlpha * 0.85
        draw.SimpleText("Se valide en zone lors de la capture d'un drapeau", "DermaDefault", hudX + pad, hintY, scHint1, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    elseif config.mission_kind == "terrain" then
        scHint1.a = hudAlpha * 0.85
        draw.SimpleText("Suivez la balise dorée : la mission se valide sur place", "DermaDefault", hudX + pad, hintY, scHint1, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    elseif config.complete_at_board_only then
        scHint2.a = hudAlpha * 0.85
        draw.SimpleText("Validation au tableau des missions", "DermaDefault", hudX + pad, hintY, scHint2, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    else
        scHint3.a = hudAlpha * 0.75
        draw.SimpleText("Ouvrez le menu missions pour compléter ou abandonner", "DermaDefault", hudX + pad, hintY, scHint3, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
end)

local notifications = {}

function ARK_MISSIONS.Client.ShowProgressNotification(text, icon, color)
    table.insert(notifications, {
        text = text,
        icon = icon or "🎯",
        color = color or COLORS.accent,
        time = CurTime(),
        alpha = 0
    })

    surface.PlaySound("buttons/button15.wav")
end

hook.Add("HUDPaint", "ARK_MISSIONS_DrawNotifications", function()
    local scrW, scrH = ScrW(), ScrH()
    local notifW = 400
    local notifH = 60
    local notifX = scrW / 2 - notifW / 2
    local notifY = scrH - 200

    for i = #notifications, 1, -1 do
        local notif = notifications[i]
        local lifetime = CurTime() - notif.time
        local maxLife = 3

        if lifetime > maxLife then
            table.remove(notifications, i)
            continue
        end

        if lifetime < 0.3 then
            notif.alpha = Lerp(lifetime / 0.3, 0, 255)
        elseif lifetime > maxLife - 0.3 then
            notif.alpha = Lerp((maxLife - lifetime) / 0.3, 0, 255)
        else
            notif.alpha = 255
        end

        local yOffset = (i - 1) * (notifH + 10)
        local currentY = notifY - yOffset

        scNotifBG.a = notif.alpha
        draw.RoundedBox(6, notifX, currentY, notifW, notifH, scNotifBG)
        surface.SetDrawColor(COLORS.border.r, COLORS.border.g, COLORS.border.b, notif.alpha * 0.8)
        surface.DrawOutlinedRect(notifX, currentY, notifW, notifH, 1)
        surface.SetDrawColor(notif.color.r, notif.color.g, notif.color.b, notif.alpha * 0.45)
        surface.DrawRect(notifX, currentY, 3, notifH)

        scNotifIcon.r, scNotifIcon.g, scNotifIcon.b, scNotifIcon.a = notif.color.r, notif.color.g, notif.color.b, notif.alpha
        draw.SimpleText(notif.icon, "DermaLarge", notifX + 30, currentY + notifH / 2, scNotifIcon, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        scNotifText.a = notif.alpha
        draw.SimpleText(notif.text, "DermaDefaultBold", notifX + 60, currentY + notifH / 2, scNotifText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end
end)

print("[ARK MISSIONS] HUD moderne chargé")

