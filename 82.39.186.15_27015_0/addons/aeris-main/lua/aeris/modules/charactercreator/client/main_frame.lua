-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/charactercreator/client/main_frame.lua
local CFG = Aeris.CharacterCreator.Config.Choicer or {}
local cColors = CFG.Colors or {}
local mGradientDown = Material("vgui/gradient-d", "smooth noclamp")
local mGradientRight = Material("vgui/gradient-r", "smooth noclamp")

local function RY(x) return ScrH() * (x / 1080) end

local iCardW, iCardH = RY(436), RY(627)
local iCardGap = RY(65)
local iCardPanelH = RY(281)
local iCardRadius = RY(40)
local iCardPanelRadius = RY(37)

local function fGetMaterial(sKey)
    local sPath = CFG.Materials and CFG.Materials[sKey]
    if not sPath then return end
    return Argon:Material(sPath)
end

local function fGetIcon(sKey)
    local sPath = CFG.Icons and CFG.Icons[sKey]
    if not sPath then return end
    return Argon:Material(sPath)
end

local function fPaintCardIllustration(RNDX, iX, iY, iW, iIllusH, mIllustration, cAccent)
    local iCenterX = iX + iW / 2

    if mIllustration then
        local iMatH = RY(400)
        local old = DisableClipping(true)
        RNDX.DrawMaterial(0, iX, iY-(iMatH-iIllusH), iW, iMatH, color_white, mIllustration)
        DisableClipping(old)
    end
end

local function fCreateTypeCard(vParent, tType, iX, iY, fnOnSelect)
    local RNDX = Argon.RNDX
    local mIllustration = fGetMaterial(tType.illustration)
    local mIcon = fGetIcon(tType.icon)

    local vCard = vParent:Add("DPanel")
    vCard:SetSize(iCardW, iCardH)
    vCard:SetPos(iX, iY)
    vCard:SetPaintBackground(false)
    vCard.HoverCoef = 0

    vCard.Think = function(self)
        self.HoverCoef = Lerp(FrameTime() * 10, self.HoverCoef, self:IsHovered() and 1 or 0)
    end

    vCard.Paint = function(self, w, h)
        local iIllusH = h - iCardPanelH

        RNDX.Draw(iCardRadius, 0, 0, w, h, cColors.cardTop)
        RNDX.DrawMaterial(iCardRadius, 0, 0, w, h, cColors.cardBottom, mGradientDown)


        RNDX.Draw(iCardPanelRadius, 0, iIllusH, w, iCardPanelH, cColors.cardPanel, RNDX.NO_TL + RNDX.NO_TR)
        RNDX.Draw(0, 0, iIllusH - RY(1), w, RY(1), Color(255, 255, 255, 255 * 0.5))

        RNDX.DrawOutlined(iCardRadius, 0, 0, w, h, ColorAlpha(cColors.cardBorder, 255 * (0.85 + 0.15 * self.HoverCoef)), RY(3))
        fPaintCardIllustration(RNDX, 0, 0, w, iIllusH, mIllustration, cColors.iconBadge)

        local iBadgeR = RY(50)
        local iBadgeX = w / 2
        local iBadgeY = iIllusH
        RNDX.DrawShadows(RY(100), iBadgeX - iBadgeR, iBadgeY - iBadgeR + RY(4), iBadgeR * 2, iBadgeR * 2, Aeris:Color(0, 0, 0, 255 * 0.25), RY(4), RY(8), RNDX.SHAPE_CIRCLE)
        RNDX.DrawCircle(iBadgeX, iBadgeY, iBadgeR * 2, color_white)
        if mIcon then
            local iIconSize = iBadgeR*2
            RNDX.DrawMaterial(0, iBadgeX - iIconSize / 2, iBadgeY - iIconSize / 2, iIconSize, iIconSize, cColors.iconBadge, mIcon)
        end

        local iTitleY = iIllusH + RY(73)
        draw.SimpleText(tType.title, Aeris:Font(34, "ExtraBold"), w / 2, iTitleY, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    
        draw.DrawText(tType.description, Aeris:Font(22, "SemiBold"), w / 2, iTitleY + RY(43), cColors.description, TEXT_ALIGN_CENTER)
    
    end

    local iBtnW, iBtnH = RY(243), RY(52)
    local vChoose = vCard:Add("Aeris:Button")
    vChoose:SetSize(iBtnW, iBtnH)
    vChoose:SetPos(iCardW / 2 - iBtnW / 2, iCardH - RY(36) - iBtnH)
    vChoose:SetText("")
    vChoose.cTop = cColors.buttonTop
    vChoose.cBottom = cColors.buttonBottom

    vChoose.Paint = function(self, w, h)
        local bHovered = self:IsHovered()
        local cTop = bHovered and cColors.buttonHoverTop or self.cTop
        local cBottom = bHovered and cColors.buttonHoverBottom or self.cBottom

        RNDX.DrawShadows(RY(11), 0, RY(4), w, h, Aeris:Color(0, 0, 0, 255 * 0.25), RY(4), RY(4)*2)
        RNDX.Draw(RY(11), 0, 0, w, h, cTop)
        RNDX.DrawMaterial(RY(11), 0, 0, w, h, cBottom, mGradientDown)
        draw.SimpleText("Choisir ce type", Aeris:Font(24, "Bold"), w / 2, h / 2, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    vChoose.DoClick = function()
        if IsValid(vParent) then
            vParent:Remove()
        end
        Aeris:PlaySound("common_decide", 0.4)
        fnOnSelect()
    end

    return vCard
end

function Aeris.CharacterCreator:OpenMainFrame()
    if IsValid(self.vMainFrame) then
        self.vMainFrame:Remove()
    end

    local RNDX = Argon.RNDX
    local tTypes = CFG.Types or {}
    local mBackground = fGetMaterial("background")

    local vFrame = vgui.Create("EditablePanel")
    vFrame:SetSize(ScrW(), ScrH())
    vFrame:SetPos(0, 0)
    vFrame:MakePopup()
    self.vMainFrame = vFrame

    Aeris:DrawBackground(vFrame, true)

    local iCardsTotalW = iCardW * #tTypes + iCardGap * math.max(0, #tTypes - 1)
    local iCardsStartX = (ScrW() - iCardsTotalW) / 2
    local iCardsY = RY(215)
    local iHeaderY = RY(70)
    local iTitleY = RY(75)
    local iSubtitleY = RY(135)

    vFrame.Paint = function(self, w, h)
        if mBackground then
            RNDX.DrawMaterial(0, 0, 0, w, h, color_white, mBackground)
        else
            RNDX.Draw(0, 0, 0, w, h, Aeris:Color(228, 237, 246))
        end

        local iAccentX = w / 2 - RY(310)
        RNDX.Draw(RY(14), iAccentX, iHeaderY, RY(16), RY(71), cColors.accent1)
        RNDX.DrawMaterial(RY(14), iAccentX, iHeaderY, RY(16), RY(71), cColors.accent2, mGradientDown)

        draw.SimpleText("Nouveau personnage", Aeris:Font(66, "Bold"), w / 2, iTitleY, color_black, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
        draw.SimpleText("Choisissez le type de personnage que souhaitez créer", Aeris:Font(26, "Bold"), w / 2, iSubtitleY, cColors.subtitle, TEXT_ALIGN_CENTER, TEXT_ALIGN_TOP)
    end

    for i, tType in ipairs(tTypes) do
        local iX = iCardsStartX + (i - 1) * (iCardW + iCardGap)
        local fnOnSelect

        if tType.id == "trainer" then
            fnOnSelect = function()
                Aeris.CharacterCreator:OpenTrainerFrame()
            end
        elseif tType.id == "pokemon" then
            fnOnSelect = function()
                Aeris.CharacterCreator:OpenPokemonFrame()
            end
        end

        local vCard = fCreateTypeCard(vFrame, tType, iX, iCardsY, fnOnSelect or function() end)
        vCard:SetAlpha(0)
        vCard:AlphaTo(255, 0.25, 0.08 * i, function()
            if IsValid(vCard) then
                vCard:SetAlpha(255)
            end
        end)
    end

    local iTipW, iTipH = RY(770), RY(59)
    local vTip = vFrame:Add("DPanel")
    vTip:SetSize(iTipW, iTipH)
    vTip:SetPos((ScrW() - iTipW) / 2, RY(894))
    vTip:SetPaintBackground(false)
    vTip:SetAlpha(0)
    vTip:AlphaTo(255, 0.25, 0.2)

    vTip.Paint = function(_, w, h)
        RNDX.Draw(RY(33), 0, 0, w, h, cColors.tipTop, RNDX.SHAPE_CIRCLE)
        RNDX.DrawMaterial(RY(33), 0, 0, w, h, cColors.tipBottom, mGradientRight, RNDX.SHAPE_CIRCLE)

        local iIconR = RY(17)
        local iIconX = RY(15) + iIconR
        local iIconY = h / 2
        RNDX.DrawCircle(iIconX, iIconY, iIconR * 2, color_white)
        draw.SimpleText("i", Aeris:Font(24, "Bold"), iIconX, iIconY, cColors.tipTop, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

        draw.SimpleText(CFG.Tip or "", Aeris:Font(21, "SemiBold"), RY(64), h / 2, color_white, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    vFrame.OnRemove = function()
        Aeris.DrawFramesBackgroundCurrPanel = nil
        gui.EnableScreenClicker(false)
    end

    gui.EnableScreenClicker(true)

    vFrame:SetAlpha(0)
    vFrame:AlphaTo(255, 0.2, 0)
end

concommand.Add("aeris_ccc_debug", function()
    Aeris.CharacterCreator:OpenMainFrame()
end)
