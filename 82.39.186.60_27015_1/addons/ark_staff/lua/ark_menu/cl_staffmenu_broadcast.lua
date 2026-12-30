-- oink.industries
-- lua source: addons/ark_staff/lua/ark_menu/cl_staffmenu_broadcast.lua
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

local DANGER = Color(255, 70, 80)

do

    local announceText = ""
    local announceColor = Color(255, 170, 50)
    local announceDuration = 0
    local announceStart = 0
    local announceActive = false

    local announceStaffText = ""
    local announceStaffColor = Color(255, 170, 50)
    local announceStaffDuration = 0
    local announceStaffStart = 0
    local announceStaffActive = false

    local countdownLabel = ""
    local countdownEnd = 0
    local countdownTotal = 0
    local countdownActive = false

    surface.CreateFont("ArkAnnounce_Main", {
        font = "Chinese Rocks Rg", size = 52, weight = 500, antialias = true
    })
    surface.CreateFont("ArkAnnounce_Sub", {
        font = "Poppins SemiBold", size = 20, weight = 600, antialias = true
    })
    surface.CreateFont("ArkCountdown_Time", {
        font = "Chinese Rocks Rg", size = 46, weight = 500, antialias = true
    })
    surface.CreateFont("ArkCountdown_Label", {
        font = "Chinese Rocks Rg", size = 28, weight = 400, antialias = true
    })

    local ANN_BG = Color(0, 0, 0, 160)
    local ANN_SHADOW = Color(0, 0, 0, 200)
    local ANN_GLOW = Color(255, 255, 255, 8)
    local ANN_BORDER = Color(255, 255, 255, 20)
    local CD_BG = Color(10, 12, 18, 200)
    local CD_BORDER_CALM = Color(100, 150, 255, 80)
    local CD_BORDER_WARN = Color(230, 65, 65, 120)
    local CD_RED = Color(230, 65, 65)
    local CD_ORANGE = Color(240, 170, 50)
    local CD_WHITE = Color(240, 240, 245)
    local CD_DIM = Color(120, 125, 140)
    local CD_BAR_BG = Color(40, 45, 60)

    net.Receive("ARK_STAFF_ReceiveAnnounce", function()
        local msg = net.ReadString()
        local r = net.ReadUInt(8)
        local g = net.ReadUInt(8)
        local b = net.ReadUInt(8)
        local dur = net.ReadUInt(16)

        if msg == "" or dur == 0 then
            announceActive = false
            return
        end

        announceText = msg
        announceColor = Color(r, g, b)
        announceDuration = dur
        announceStart = CurTime()
        announceActive = true
    end)

    net.Receive("ARK_STAFF_ReceiveAnnounceStaff", function()
        local msg = net.ReadString()
        local r = net.ReadUInt(8)
        local g = net.ReadUInt(8)
        local b = net.ReadUInt(8)
        local dur = net.ReadUInt(16)

        if msg == "" or dur == 0 then
            announceStaffActive = false
            return
        end

        announceStaffText = msg
        announceStaffColor = Color(r, g, b)
        announceStaffDuration = dur
        announceStaffStart = CurTime()
        announceStaffActive = true
    end)

    net.Receive("ARK_STAFF_ReceiveCountdown", function()
        local label = net.ReadString()
        local seconds = net.ReadUInt(16)
        local endTime = net.ReadFloat()

        if label == "" or seconds == 0 then
            countdownActive = false
            return
        end

        countdownLabel = label
        countdownEnd = endTime
        countdownTotal = seconds
        countdownActive = true
    end)

    hook.Add("HUDPaint", "ARK_STAFF_AnnounceHUD", function()
        local scrW, scrH = ScrW(), ScrH()

        if announceActive then
            local elapsed = CurTime() - announceStart
            if elapsed > announceDuration then
                announceActive = false
            else

                local alpha = 1
                if elapsed < 0.5 then
                    alpha = elapsed / 0.5
                elseif elapsed > announceDuration - 1.5 then
                    alpha = (announceDuration - elapsed) / 1.5
                end
                alpha = math.Clamp(alpha, 0, 1)

                local slideY = 0
                if elapsed < 0.4 then
                    slideY = (1 - math.ease.OutBack(elapsed / 0.4)) * -60
                end

                surface.SetFont("ArkAnnounce_Main")
                local tw, th = surface.GetTextSize(announceText)

                local barW = tw + 80
                local barH = th + 30
                local barX = (scrW - barW) / 2
                local barY = 25 + slideY

                draw.RoundedBox(10, barX, barY, barW, barH, ColorAlpha(ANN_BG, 160 * alpha))
                draw.RoundedBox(10, barX, barY, barW, barH, ColorAlpha(ANN_GLOW, 8 * alpha))

                draw.RoundedBoxEx(10, barX, barY, barW, 4, ColorAlpha(announceColor, 255 * alpha), true, true, false, false)

                surface.SetDrawColor(ColorAlpha(ANN_BORDER, 20 * alpha))
                surface.DrawOutlinedRect(barX, barY, barW, barH, 1)

                draw.SimpleText(announceText, "ArkAnnounce_Main", scrW / 2 + 2, barY + barH / 2 + 2 + 2, ColorAlpha(ANN_SHADOW, 200 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                draw.SimpleText(announceText, "ArkAnnounce_Main", scrW / 2, barY + barH / 2 + 2, ColorAlpha(announceColor, 255 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

                draw.SimpleText(announceText, "ArkAnnounce_Main", scrW / 2, barY + barH / 2 + 2, ColorAlpha(announceColor, 30 * alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        if countdownActive then
            local remaining = math.max(0, countdownEnd - CurTime())
            if remaining <= 0 then
                countdownActive = false
                return
            end

            local minutes = math.floor(remaining / 60)
            local seconds = math.floor(remaining % 60)
            local timeStr = string.format("%d:%02d", minutes, seconds)

            local isUrgent = remaining < 60
            local isPulse = remaining < 30

            local pulseAlpha = 1
            if isPulse then
                pulseAlpha = 0.7 + 0.3 * math.abs(math.sin(CurTime() * 3))
            end

            local boxW = 260
            local boxH = 100
            local boxX = scrW * 0.68 - boxW / 2
            local boxY = 20

            draw.RoundedBox(10, boxX, boxY, boxW, boxH, CD_BG)

            local borderCol = isUrgent and CD_BORDER_WARN or CD_BORDER_CALM
            surface.SetDrawColor(ColorAlpha(borderCol, borderCol.a * pulseAlpha))
            surface.DrawOutlinedRect(boxX, boxY, boxW, boxH, 1)

            local accentCol = isUrgent and CD_RED or CD_ORANGE
            draw.RoundedBoxEx(10, boxX, boxY, boxW, 3, ColorAlpha(accentCol, 255 * pulseAlpha), true, true, false, false)

            draw.SimpleText(countdownLabel, "ArkCountdown_Label", boxX + boxW / 2, boxY + 24, CD_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local timeCol = isUrgent and CD_RED or CD_ORANGE
            draw.SimpleText(timeStr, "ArkCountdown_Time", boxX + boxW / 2, boxY + 58, ColorAlpha(timeCol, 255 * pulseAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local barPad = 15
            local barW = boxW - barPad * 2
            local barH = 4
            local barX = boxX + barPad
            local barY = boxY + boxH - 12

            draw.RoundedBox(2, barX, barY, barW, barH, CD_BAR_BG)

            local progress = math.Clamp(remaining / countdownTotal, 0, 1)
            local fillCol = isUrgent and CD_RED or CD_ORANGE
            draw.RoundedBox(2, barX, barY, barW * progress, barH, ColorAlpha(fillCol, 255 * pulseAlpha))
        end
    end)

    hook.Add("PostDrawHUD", "ARK_STAFF_StaffAnnounceOverlay", function()
        if _G.ARK_CINEMA_ACTIVE or (ArkCam and ArkCam.Propre) then return end
        if not announceStaffActive then return end

        local scrW = ScrW()
        local elapsed = CurTime() - announceStaffStart
        if elapsed > announceStaffDuration then
            announceStaffActive = false
            return
        end

        local alpha = 1
        if elapsed < 0.5 then
            alpha = elapsed / 0.5
        elseif elapsed > announceStaffDuration - 1.5 then
            alpha = (announceStaffDuration - elapsed) / 1.5
        end
        alpha = math.Clamp(alpha, 0, 1)

        local slideX = 0
        if elapsed < 0.4 then
            slideX = (1 - math.ease.OutBack(elapsed / 0.4)) * 80
        end

        local headerText = "ANNONCE STAFF ONLY :"
        surface.SetFont("ArkAnnounce_Sub")
        local hw, hh = surface.GetTextSize(headerText)
        surface.SetFont("ArkAnnounce_Main")
        local mw, mh = surface.GetTextSize(announceStaffText)

        local padX, padY = 20, 14
        local gap = 10
        local marginR = 20
        local barWs = math.max(hw, mw) + padX * 2
        local barHs = padY * 2 + hh + gap + mh
        local barXs = scrW - barWs - marginR + slideX
        local barYs = 22

        draw.RoundedBox(10, barXs, barYs, barWs, barHs, ColorAlpha(ANN_BG, 160 * alpha))
        draw.RoundedBox(10, barXs, barYs, barWs, barHs, ColorAlpha(ANN_GLOW, 8 * alpha))
        draw.RoundedBoxEx(10, barXs, barYs, barWs, 4, ColorAlpha(announceStaffColor, 255 * alpha), true, true, false, false)
        surface.SetDrawColor(ColorAlpha(ANN_BORDER, 20 * alpha))
        surface.DrawOutlinedRect(barXs, barYs, barWs, barHs, 1)

        local tx = barXs + padX
        local tyHead = barYs + padY
        local tyMsg = tyHead + hh + gap
        draw.SimpleText(headerText, "ArkAnnounce_Sub", tx + 1, tyHead + 1, ColorAlpha(ANN_SHADOW, 180 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(headerText, "ArkAnnounce_Sub", tx, tyHead, ColorAlpha(CD_WHITE, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(announceStaffText, "ArkAnnounce_Main", tx + 2, tyMsg + 2, ColorAlpha(ANN_SHADOW, 200 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        draw.SimpleText(announceStaffText, "ArkAnnounce_Main", tx, tyMsg, ColorAlpha(announceStaffColor, 255 * alpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end)
end

net.Receive("ARK_STAFF_SaveConfirmation", function()

    if IsValid(ARK_STAFF.ActiveSaveButton) then
        local btn = ARK_STAFF.ActiveSaveButton

        btn:SetText("Sauvegardé !")

        timer.Simple(1.5, function()
            if IsValid(btn) then
                btn:SetText("Sauvegarder les modifications")
                btn:SetEnabled(true)
            end
        end)
    end
end)

