-- oink.industries
-- lua source: addons/ark_jutsu_subs/lua/subjutsu/cl_scroll_mudra_ui.lua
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

-- Couleurs fixes des Paint, creees une fois au chargement au lieu d'un Color() neuf a chaque image
-- (09/12/2026, FPS ; outil hisser_couleurs.py du labo fps_menus).
local _CP = { Color(80, 90, 100), Color(0, 0, 0, 120) }

if not CLIENT then return end

local baseW, baseH = 1920, 1080
local function SX(v) return v * (ScrW() / baseW) end
local function SY(v) return v * (ScrH() / baseH) end
local function SF(v) return v * math.min(ScrW() / baseW, ScrH() / baseH) end

local CLR_BG           = Color(15, 20, 30, 245)
local CLR_PANEL        = Color(22, 30, 42)
local CLR_PANEL_LIGHT  = Color(30, 40, 55)
local CLR_PANEL_HOVER  = Color(38, 52, 70)
local CLR_ACCENT       = Color(100, 200, 255)
local CLR_ACCENT_DIM   = Color(60, 130, 180)
local CLR_GOLD         = Color(255, 200, 60)
local CLR_SUCCESS      = Color(80, 220, 120)
local CLR_ERROR        = Color(255, 80, 80)
local CLR_WHITE        = Color(255, 255, 255)
local CLR_TEXT_DIM     = Color(180, 190, 200)
local CLR_BORDER       = Color(50, 65, 85)
local CLR_SELECTED     = Color(100, 200, 255, 40)
local CLR_SLOT_EMPTY   = Color(35, 45, 60, 200)
local CLR_SLOT_FILLED  = Color(50, 70, 95, 220)
local CLR_OVERLAY      = Color(0, 0, 0, 180)

surface.CreateFont("ArkScroll_Title", { font = "Poppins SemiBold", size = SF(26), weight = 700, antialias = true })
surface.CreateFont("ArkScroll_Subtitle", { font = "Poppins", size = SF(16), weight = 500, antialias = true })
surface.CreateFont("ArkScroll_MudraName", { font = "Poppins", size = SF(12), weight = 500, antialias = true })
surface.CreateFont("ArkScroll_SeqNum", { font = "Poppins SemiBold", size = SF(14), weight = 700, antialias = true })
surface.CreateFont("ArkScroll_Button", { font = "Poppins SemiBold", size = SF(16), weight = 600, antialias = true })
surface.CreateFont("ArkScroll_Result", { font = "Poppins SemiBold", size = SF(22), weight = 700, antialias = true })
surface.CreateFont("ArkScroll_Cooldown", { font = "Poppins SemiBold", size = SF(18), weight = 600, antialias = true })
surface.CreateFont("ArkScroll_Rank", { font = "Poppins SemiBold", size = SF(14), weight = 600, antialias = true })

local MudraMaterials = {}
for _, name in ipairs(ARK_MUDRAS or {}) do
    MudraMaterials[name] = Material("ark_mudras/" .. name .. ".png", "smooth mips")
end

local scrollFrame = nil
local currentSequence = {}
local maxComboLength = 4
local currentJutsuKey = ""
local currentJutsuName = ""
local currentJutsuRank = ""
local currentJutsuIcon = ""
local isSubmitting = false
local resultMessage = ""
local resultSuccess = false
local resultShowTime = 0
local cooldownEndTime = 0
local shakeOffset = 0
local shakeTime = 0

local function FormatCooldown(seconds)
    local h = math.floor(seconds / 3600)
    local m = math.floor((seconds % 3600) / 60)
    local s = seconds % 60
    if h > 0 then
        return string.format("%dh %02dmin %02ds", h, m, s)
    elseif m > 0 then
        return string.format("%dmin %02ds", m, s)
    else
        return string.format("%ds", s)
    end
end

local function DrawRoundedOutline(radius, x, y, w, h, color)
    draw.RoundedBox(radius, x, y, w, h, color)
    draw.RoundedBox(radius, x + 1, y + 1, w - 2, h - 2, CLR_BG)
end

local function OpenScrollMudraUI(jutsuKey, jutsuName, jutsuRank, jutsuIcon, comboLength)

    if IsValid(scrollFrame) then scrollFrame:Remove() end

    currentSequence = {}
    maxComboLength = comboLength
    currentJutsuKey = jutsuKey
    currentJutsuName = jutsuName
    currentJutsuRank = jutsuRank
    currentJutsuIcon = jutsuIcon
    isSubmitting = false
    resultMessage = ""
    resultShowTime = 0
    cooldownEndTime = 0
    shakeOffset = 0
    shakeTime = 0

    local panelW = SX(750)
    local panelH = SY(680)

    scrollFrame = vgui.Create("DFrame")
    scrollFrame:SetSize(panelW, panelH)
    scrollFrame:Center()
    scrollFrame:SetTitle("")
    scrollFrame:SetDraggable(false)
    scrollFrame:ShowCloseButton(false)
    scrollFrame:MakePopup()

    -- ECHAP referme cet ecran, par la pile d'`ark_ui`.
    --
    -- Sans cette inscription, ECHAP ouvre le menu du serveur PAR-DESSUS :
    -- le menu echap et la barre de menus interrogent `ARK_EscapeCapture`
    -- avant de s'ouvrir, et personne ne repondait pour cet ecran-ci.
    --
    -- Le garde est necessaire : `ark_ui` se charge apres la plupart des
    -- addons, mais ce code tourne a l'ouverture, donc la globale est la.
    if ARK_UI and ARK_UI.PrendreEchap then
        ARK_UI.PrendreEchap(scrollFrame, function(p) p:Remove() end)
    end

    scrollFrame.Paint = function(self, w, h)

        local shakeX = 0
        if shakeTime > RealTime() then
            local intensity = (shakeTime - RealTime()) * 15
            shakeX = math.sin(RealTime() * 50) * intensity
            shakeOffset = shakeX
        else
            shakeOffset = 0
        end

        local x = shakeX

        draw.RoundedBox(SX(12), x, 0, w, h, CLR_BG)

        draw.RoundedBox(SX(12), x, 0, w, h, CLR_BORDER)
        draw.RoundedBox(SX(12), x + 1, 1, w - 2, h - 2, CLR_BG)

        draw.RoundedBoxEx(SX(12), x + 1, 1, w - 2, SY(4), CLR_ACCENT, true, true, false, false)

        draw.SimpleText(jutsuName, "ArkScroll_Title", x + w / 2, SY(30), CLR_WHITE, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        local rankColor = CLR_GOLD
        if jutsuRank == "S" or jutsuRank == "SSS+" then rankColor = Color(255, 80, 80) end
        draw.SimpleText("Rang " .. jutsuRank, "ArkScroll_Rank", x + w / 2, SY(55), rankColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.SimpleText(
            "Entrez la combinaison de mudras (" .. comboLength .. " signes)",
            "ArkScroll_Subtitle", x + w / 2, SY(78), CLR_TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER
        )

        surface.SetDrawColor(CLR_BORDER)
        surface.DrawRect(x + SX(30), SY(96), w - SX(60), 1)
    end

    local closeBtn = vgui.Create("DButton", scrollFrame)
    closeBtn:SetSize(SX(36), SY(36))
    closeBtn:SetPos(panelW - SX(46), SY(8))
    closeBtn:SetText("")
    closeBtn.Paint = function(self, w, h)
        local col = self:IsHovered() and CLR_ERROR or CLR_TEXT_DIM
        local cx, cy = w / 2, h / 2
        local s = SX(8)
        surface.SetDrawColor(col)
        surface.DrawLine(cx - s, cy - s, cx + s, cy + s)
        surface.DrawLine(cx + s, cy - s, cx - s, cy + s)
    end
    closeBtn.DoClick = function()
        if IsValid(scrollFrame) then scrollFrame:Remove() end
    end

    local gridPanel = vgui.Create("EditablePanel", scrollFrame)
    local gridStartY = SY(110)
    local mudraSize = SX(82)
    local mudraSpacing = SX(12)
    local cols = 6
    local rows = 2
    local gridW = cols * mudraSize + (cols - 1) * mudraSpacing
    local gridH = rows * (mudraSize + SY(20)) + (rows - 1) * mudraSpacing
    local gridX = (panelW - gridW) / 2

    gridPanel:SetPos(gridX, gridStartY)
    gridPanel:SetSize(gridW, gridH)
    gridPanel.Paint = function() end

    local mudraButtons = {}
    for i, mudraName in ipairs(ARK_MUDRAS) do
        local col = (i - 1) % cols
        local row = math.floor((i - 1) / cols)
        local btnX = col * (mudraSize + mudraSpacing)
        local btnY = row * (mudraSize + SY(20) + mudraSpacing)

        local btn = vgui.Create("DButton", gridPanel)
        btn:SetPos(btnX, btnY)
        btn:SetSize(mudraSize, mudraSize + SY(18))
        btn:SetText("")
        btn.mudraName = mudraName
        btn.hoverAnim = 0
        btn.clickAnim = 0

        btn.Paint = function(self, w, h)
            local imgSize = mudraSize - SX(10)
            local imgX = (w - imgSize) / 2
            local imgY = SY(2)

            if self:IsHovered() and not isSubmitting then
                self.hoverAnim = math.Approach(self.hoverAnim, 1, FrameTime() * 6)
            else
                self.hoverAnim = math.Approach(self.hoverAnim, 0, FrameTime() * 6)
            end

            if self.clickAnim > 0 then
                self.clickAnim = math.Approach(self.clickAnim, 0, FrameTime() * 4)
            end

            local isInSequence = false
            for _, name in ipairs(currentSequence) do
                if name == self.mudraName then
                    isInSequence = true
                    break
                end
            end

            local bgAlpha = 100 + self.hoverAnim * 60
            local bgCol = Color(CLR_PANEL.r, CLR_PANEL.g, CLR_PANEL.b, bgAlpha)
            if isInSequence then
                bgCol = Color(CLR_ACCENT.r, CLR_ACCENT.g, CLR_ACCENT.b, 30 + self.hoverAnim * 30)
            end
            draw.RoundedBox(SX(8), 0, 0, w, h, bgCol)

            if self.hoverAnim > 0.1 then
                local borderCol = Color(CLR_ACCENT.r, CLR_ACCENT.g, CLR_ACCENT.b, 80 * self.hoverAnim)
                draw.RoundedBox(SX(8), 0, 0, w, h, borderCol)
                draw.RoundedBox(SX(8), 1, 1, w - 2, h - 2, bgCol)
            end

            local mat = MudraMaterials[self.mudraName]
            if mat and not mat:IsError() then
                local scale = 1 + self.hoverAnim * 0.08 + self.clickAnim * 0.12
                local scaledSize = imgSize * scale
                local scaledX = (w - scaledSize) / 2
                local scaledY = imgY - (scaledSize - imgSize) / 2

                surface.SetDrawColor(255, 255, 255, 255)
                surface.SetMaterial(mat)
                surface.DrawTexturedRect(scaledX, scaledY, scaledSize, scaledSize)
            end

            local nameY = imgY + imgSize + SY(3)
            local nameCol = isInSequence and CLR_ACCENT or CLR_TEXT_DIM
            draw.SimpleText(
                string.upper(string.sub(self.mudraName, 1, 1)) .. string.sub(self.mudraName, 2),
                "ArkScroll_MudraName", w / 2, nameY, nameCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP
            )
        end

        btn.DoClick = function(self)
            if isSubmitting then return end
            if cooldownEndTime > RealTime() then return end

            if #currentSequence < maxComboLength then
                table.insert(currentSequence, self.mudraName)
                self.clickAnim = 1
                surface.PlaySound("ark_sound/ark_mudras.wav")
            end
        end

        btn.OnCursorEntered = function(self)
            if not isSubmitting and cooldownEndTime <= RealTime() then
                self:SetCursor("hand")
            end
        end

        mudraButtons[i] = btn
    end

    local seqY = gridStartY + gridH + SY(15)
    local seqPanel = vgui.Create("EditablePanel", scrollFrame)
    seqPanel:SetPos(0, seqY)
    seqPanel:SetSize(panelW, SY(120))

    seqPanel.Paint = function(self, w, h)

        draw.SimpleText("Votre combinaison :", "ArkScroll_Subtitle", w / 2, SY(2), CLR_TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)

        surface.SetDrawColor(CLR_BORDER)
        surface.DrawRect(SX(30), SY(22), w - SX(60), 1)

        local slotSize = SX(65)
        local slotSpacing = SX(10)
        local totalW = maxComboLength * slotSize + (maxComboLength - 1) * slotSpacing
        local startX = (w - totalW) / 2
        local slotY = SY(32)

        for i = 1, maxComboLength do
            local sx = startX + (i - 1) * (slotSize + slotSpacing)
            local mudra = currentSequence[i]

            if mudra then
                draw.RoundedBox(SX(8), sx, slotY, slotSize, slotSize, CLR_SLOT_FILLED)

                draw.RoundedBox(SX(8), sx, slotY, slotSize, slotSize, Color(CLR_ACCENT.r, CLR_ACCENT.g, CLR_ACCENT.b, 40))
                draw.RoundedBox(SX(8), sx + 1, slotY + 1, slotSize - 2, slotSize - 2, CLR_SLOT_FILLED)

                local mat = MudraMaterials[mudra]
                if mat and not mat:IsError() then
                    local imgPad = SX(6)
                    surface.SetDrawColor(255, 255, 255, 255)
                    surface.SetMaterial(mat)
                    surface.DrawTexturedRect(sx + imgPad, slotY + imgPad, slotSize - imgPad * 2, slotSize - imgPad * 2)
                end

                draw.SimpleText(tostring(i), "ArkScroll_SeqNum", sx + SX(5), slotY + SY(2), CLR_ACCENT, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
            else
                draw.RoundedBox(SX(8), sx, slotY, slotSize, slotSize, CLR_SLOT_EMPTY)

                draw.SimpleText(tostring(i), "ArkScroll_SeqNum", sx + slotSize / 2, slotY + slotSize / 2, _CP[1], TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end
    end

    seqPanel.OnMousePressed = function(self, mc)
        if mc ~= MOUSE_LEFT then return end
        if isSubmitting or cooldownEndTime > RealTime() then return end

        local mx, my = self:CursorPos()
        local slotSize = SX(65)
        local slotSpacing = SX(10)
        local totalW = maxComboLength * slotSize + (maxComboLength - 1) * slotSpacing
        local startX = (panelW - totalW) / 2
        local slotY = SY(32)

        for i = 1, maxComboLength do
            local sx = startX + (i - 1) * (slotSize + slotSpacing)
            if mx >= sx and mx <= sx + slotSize and my >= slotY and my <= slotY + slotSize then
                if currentSequence[i] then
                    table.remove(currentSequence, i)
                    surface.PlaySound("ui/buttonclick.wav")
                end
                break
            end
        end
    end

    local btnY = seqY + SY(122)
    local btnW = SX(160)
    local btnH = SY(42)
    local btnSpacing = SX(20)

    local clearBtn = vgui.Create("DButton", scrollFrame)
    clearBtn:SetSize(btnW, btnH)
    clearBtn:SetPos(panelW / 2 - btnW - btnSpacing / 2, btnY)
    clearBtn:SetText("")
    clearBtn.hoverAnim = 0

    clearBtn.Paint = function(self, w, h)
        if self:IsHovered() then
            self.hoverAnim = math.Approach(self.hoverAnim, 1, FrameTime() * 6)
        else
            self.hoverAnim = math.Approach(self.hoverAnim, 0, FrameTime() * 6)
        end

        local bgCol = Color(
            CLR_PANEL_LIGHT.r + (CLR_PANEL_HOVER.r - CLR_PANEL_LIGHT.r) * self.hoverAnim,
            CLR_PANEL_LIGHT.g + (CLR_PANEL_HOVER.g - CLR_PANEL_LIGHT.g) * self.hoverAnim,
            CLR_PANEL_LIGHT.b + (CLR_PANEL_HOVER.b - CLR_PANEL_LIGHT.b) * self.hoverAnim
        )
        draw.RoundedBox(SX(8), 0, 0, w, h, bgCol)
        draw.SimpleText("Effacer", "ArkScroll_Button", w / 2, h / 2, CLR_TEXT_DIM, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    clearBtn.DoClick = function()
        if isSubmitting then return end
        currentSequence = {}
        surface.PlaySound("ui/buttonclick.wav")
    end

    local submitBtn = vgui.Create("DButton", scrollFrame)
    submitBtn:SetSize(btnW, btnH)
    submitBtn:SetPos(panelW / 2 + btnSpacing / 2, btnY)
    submitBtn:SetText("")
    submitBtn.hoverAnim = 0
    submitBtn.pulseAnim = 0

    submitBtn.Paint = function(self, w, h)
        local isReady = (#currentSequence == maxComboLength) and not isSubmitting and cooldownEndTime <= RealTime()

        if self:IsHovered() and isReady then
            self.hoverAnim = math.Approach(self.hoverAnim, 1, FrameTime() * 6)
        else
            self.hoverAnim = math.Approach(self.hoverAnim, 0, FrameTime() * 6)
        end

        if isReady then
            self.pulseAnim = self.pulseAnim + FrameTime() * 2
        end

        local alpha = isReady and (200 + math.sin(self.pulseAnim) * 55) or 80
        local accentR = isReady and CLR_ACCENT.r or 50
        local accentG = isReady and CLR_ACCENT.g or 60
        local accentB = isReady and CLR_ACCENT.b or 70

        local bgCol = Color(
            accentR + self.hoverAnim * 30,
            accentG + self.hoverAnim * 20,
            accentB + self.hoverAnim * 10,
            alpha
        )
        draw.RoundedBox(SX(8), 0, 0, w, h, bgCol)

        local textCol = isReady and CLR_WHITE or Color(100, 110, 120)
        draw.SimpleText("Valider", "ArkScroll_Button", w / 2, h / 2, textCol, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    submitBtn.DoClick = function()
        if isSubmitting then return end
        if cooldownEndTime > RealTime() then return end
        if #currentSequence ~= maxComboLength then return end

        isSubmitting = true

        net.Start("ARK_Scroll_SubmitMudras")
            net.WriteUInt(#currentSequence, 8)
            for _, mudraName in ipairs(currentSequence) do
                local idx = ARK_MUDRA_INDEX[mudraName] or 0
                net.WriteUInt(idx, 8)
            end
        net.SendToServer()
    end

    local resultPanel = vgui.Create("EditablePanel", scrollFrame)
    resultPanel:SetPos(0, btnY + btnH + SY(10))
    resultPanel:SetSize(panelW, SY(50))
    resultPanel.Paint = function(self, w, h)

        if resultMessage ~= "" and resultShowTime > RealTime() then
            local fadeAlpha = math.min(1, (resultShowTime - RealTime()) / 0.5) * 255
            local col = resultSuccess and Color(CLR_SUCCESS.r, CLR_SUCCESS.g, CLR_SUCCESS.b, fadeAlpha)
                or Color(CLR_ERROR.r, CLR_ERROR.g, CLR_ERROR.b, fadeAlpha)
            draw.SimpleText(resultMessage, "ArkScroll_Result", w / 2, SY(5), col, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end

        if cooldownEndTime > RealTime() then
            local remaining = math.ceil(cooldownEndTime - RealTime())
            local text = "Prochain essai dans : " .. FormatCooldown(remaining)
            draw.SimpleText(text, "ArkScroll_Cooldown", w / 2, SY(30), CLR_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        end
    end

    scrollFrame.PaintOver = function(self, w, h)
        if cooldownEndTime > RealTime() and resultShowTime < RealTime() then

            draw.RoundedBox(SX(12), 0, SY(96), w, h - SY(96) - SY(60), _CP[2])

            local remaining = math.ceil(cooldownEndTime - RealTime())
            local text = "Prochain essai dans : " .. FormatCooldown(remaining)
            draw.SimpleText(text, "ArkScroll_Cooldown", w / 2, h / 2, CLR_GOLD, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        end
    end
end

net.Receive("ARK_Scroll_OpenUI", function()
    local jutsuKey = net.ReadString()
    local jutsuName = net.ReadString()
    local jutsuRank = net.ReadString()
    local jutsuIcon = net.ReadString()
    local comboLength = net.ReadUInt(8)

    OpenScrollMudraUI(jutsuKey, jutsuName, jutsuRank, jutsuIcon, comboLength)
end)

net.Receive("ARK_Scroll_Result", function()
    local success = net.ReadBool()
    local message = net.ReadString()
    local cooldownRemaining = net.ReadUInt(32)

    isSubmitting = false
    resultMessage = message
    resultSuccess = success
    resultShowTime = RealTime() + 5

    if success then

        surface.PlaySound("garrysmod/save_load1.wav")

        timer.Simple(3, function()
            if IsValid(scrollFrame) then
                scrollFrame:Remove()
            end
        end)
    else

        surface.PlaySound("buttons/button10.wav")
        shakeTime = RealTime() + 0.5

        -- Refus a l'OUVERTURE (clan, classe, voie, heritage, limite) : la fenetre des mudras, ou s'ecrit le
        -- resultat, n'existe pas. Sans ceci le joueur n'entendait qu'un son.
        if not IsValid(scrollFrame) and ARK_ShowLocalNotification then
            ARK_ShowLocalNotification("Parchemin", message, "error", 7)
        end

        if cooldownRemaining > 0 then
            cooldownEndTime = RealTime() + cooldownRemaining
            currentSequence = {}
        end
    end
end)

