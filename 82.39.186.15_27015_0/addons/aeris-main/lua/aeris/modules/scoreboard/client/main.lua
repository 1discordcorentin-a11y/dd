-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/scoreboard/client/main.lua
local CFG = Aeris.Scoreboard.Config
local cColors = CFG.Colors
local cIconColors = CFG.IconColors
local tAnim = CFG.Anim
local mGradientDown = Material("vgui/gradient-d", "smooth noclamp")
local mPattern = Material(CFG.Materials.pattern)
local tPattern = CFG.Pattern
local LAST_CHAR_PATTERN = utf8.charpattern .. "$"

local function DrawFigmaPatternFill(RNDX, iX, iY, iW, iH, mMaterial, cColor, tOptions)
    tOptions = tOptions or {}

    local iSourceSize = tOptions.sourceSize or tPattern.sourceSize or 500
    local flScale = tOptions.scale or tPattern.scale or 0.5
    local iCorner = tOptions.corner or 0

    local iTile = RY(iSourceSize * flScale)
    if iTile <= 0 then return end

    local iCenterX = iX + iW / 2
    local iCenterY = iY + iH / 2
    local iBaseX = iCenterX - iTile / 2
    local iBaseY = iCenterY - iTile / 2

    local iMinCol = math.floor((iX - iBaseX) / iTile)
    local iMaxCol = math.ceil((iX + iW - iBaseX) / iTile) - 1
    local iMinRow = math.floor((iY - iBaseY) / iTile)
    local iMaxRow = math.ceil((iY + iH - iBaseY) / iTile) - 1

    local function PaintTiles()
        for iCol = iMinCol, iMaxCol do
            for iRow = iMinRow, iMaxRow do
                RNDX.DrawMaterial(
                    0,
                    iBaseX + iCol * iTile,
                    iBaseY + iRow * iTile,
                    iTile,
                    iTile,
                    cColor,
                    mMaterial
                )
            end
        end
    end

    if iCorner > 0 then
        Argon:StencilMask(function()
            RNDX.Draw(iCorner, iX, iY, iW, iH, color_white)
        end, PaintTiles)
    else
        PaintTiles()
    end
end

Aeris.Scoreboard.DrawFigmaPatternFill = DrawFigmaPatternFill

local function EaseOutCubic(fl)
    return 1 - (1 - fl) ^ 3
end

local function CleanupScoreboard(vFrame)
    if vFrame and IsValid(Aeris.Scoreboard.vMainFrame) and Aeris.Scoreboard.vMainFrame ~= vFrame then return end
    Aeris.Scoreboard.vMainFrame = nil
    Aeris.Scoreboard.vScrollPanel = nil
    gui.EnableScreenClicker(false)
end

local function AnimatePanelIn(vPanel, flDuration, flDelay)
    if not IsValid(vPanel) then return end

    vPanel:SetAlpha(0)
    vPanel:AlphaTo(255, flDuration, flDelay or 0)
end

local function SetupScrollBar(vBar, RNDX)
    vBar:SetWide(RY(6))
    vBar:SetHideButtons(true)
    vBar:DockMargin(RY(6), 0, 0, RY(30))

    vBar.Paint = function(_, w, h)
        RNDX.Draw(RY(20), 0, 0, w, h, cColors.scrollTrack)
    end

    vBar.btnGrip.Paint = function(_, w, h)
        RNDX.Draw(RY(20), 0, 0, w, h, cColors.scrollGrip)
    end
end

local function PaintTextEntryPlaceholder(self)
    if self.GetPlaceholderText and self:GetPlaceholderText() and self:GetPlaceholderText():Trim() ~= "" and (not self:GetText() or self:GetText() == "") then
        local sOld = self:GetText()
        self:SetText(self:GetPlaceholderText())
        self:DrawTextEntryText(self:GetPlaceholderColor(), self:GetHighlightColor(), self:GetCursorColor())
        self:SetText(sOld)
        return
    end

    self:DrawTextEntryText(self:GetTextColor(), self:GetHighlightColor(), self:GetCursorColor())
end

local function IsViewerOnDuty()
    local pViewer = LocalPlayer()

    return Aeris:IsStaff(pViewer) and pViewer:GetNWBool("Aeris.Admin:OnDuty")
end

local function GetPlayerName(pPlayer)
    if not IsValid(pPlayer) then return "" end
    if IsViewerOnDuty() or pPlayer:GetNWBool("Aeris.Admin:OnDuty") then return pPlayer:SteamName() end
    return pPlayer:Nick()
end

local function FitName(sName, sFont, iMaxW)
    if Argon:GetTextWidth(sName, sFont) <= iMaxW then return sName end

    local sShort = utf8.force(sName)
    while sShort ~= "" and Argon:GetTextWidth(sShort .. "...", sFont) > iMaxW do
        sShort = string.gsub(sShort, LAST_CHAR_PATTERN, "")
    end

    return sShort .. "..."
end

local function GetPlayerJob(pPlayer)
    if not IsValid(pPlayer) then return "—", nil, nil end

    local sType = pPlayer:GetCharacterType()

    if sType == "trainer" then
        return "Dresseur", CFG.Icons.trainer, cIconColors.trainer
    end

    if sType == "pokemon" then
        return "Pokemon", CFG.Icons.pokemon, cIconColors.pokemon
    end

    return "—", nil, nil
end

local function GetPlayerLevel(pPlayer)
    if not IsValid(pPlayer) then return 1, 0 end

    local flProgress = pPlayer:GetAerisXPProgress() or 0
    return pPlayer:GetAerisLevel() or 1, flProgress
end

local function GetPlayerMoney(pPlayer)
    if not IsValid(pPlayer) then return 0 end

    return pPlayer:getDarkRPVar("money") or 0
end

local function GetPingColor(iPing)
    local tPing = CFG.Ping

    if iPing <= tPing.good then
        return tPing.colors.good
    end

    if iPing <= tPing.medium then
        return tPing.colors.medium
    end

    return tPing.colors.bad
end

local function GetConnectedLabel(iCount)
    if iCount <= 1 then
        return iCount .. " joueur connecté"
    end

    return iCount .. " joueurs connectés"
end

local function GetFilteredPlayers(sFilter)
    local tPlayers = {}
    sFilter = string.Trim(string.lower(sFilter or ""))

    for _, pPlayer in ipairs(player.GetAll()) do
        if not IsValid(pPlayer) then continue end

        if sFilter == "" or string.find(string.lower(GetPlayerName(pPlayer)), sFilter, 1, true) then
            tPlayers[#tPlayers + 1] = pPlayer
        end
    end

    table.sort(tPlayers, function(a, b)
        if not IsValid(a) then return false end
        if not IsValid(b) then return true end

        return string.lower(GetPlayerName(a)) < string.lower(GetPlayerName(b))
    end)

    return tPlayers
end

local function PaintColumnHeader(RNDX, w, h)
    RNDX.DrawShadows(RY(12), 0, RY(2), w, h, cColors.rowShadow, RY(2), RY(4))
    RNDX.Draw(RY(12), 0, 0, w, h, cColors.headerBg)

    local iCenterY = h / 2
    draw.SimpleText("#", Aeris:Font(22, "Bold"), RY(30), iCenterY, cColors.headerText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("JOUEUR", Aeris:Font(22, "Bold"), RY(160), iCenterY, cColors.headerText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    draw.SimpleText("MÉTIER", Aeris:Font(22, "Bold"), w * 0.395, iCenterY, cColors.headerText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("NIVEAU", Aeris:Font(22, "Bold"), w * 0.585, iCenterY, cColors.headerText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("ARGENT", Aeris:Font(22, "Bold"), w * 0.795, iCenterY, cColors.headerText, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.SimpleText("PING", Aeris:Font(22, "Bold"), w - RY(30), iCenterY, cColors.headerText, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
end

local function PaintJobBadge(RNDX, iCenterX, iCenterY, sLabel, sIconPath, cIconColor)
    local iIconSize = RY(20)
    local iPadX = RY(12)
    local iGap = RY(10)
    local iTextW = Argon:GetTextWidth(sLabel, Aeris:Font(22, "Bold"))
    local iBadgeW = iPadX * 2 + iIconSize + iGap + iTextW
    local iBadgeH = RY(30)
    local iBadgeX = iCenterX - iBadgeW / 2
    local iBadgeY = iCenterY - iBadgeH / 2

    RNDX.Draw(RY(20), iBadgeX, iBadgeY, iBadgeW, iBadgeH, color_white)
    RNDX.DrawOutlined(RY(20), iBadgeX, iBadgeY, iBadgeW, iBadgeH, cColors.jobOutline, RY(1))

    if sIconPath then
        RNDX.DrawMaterial(0, iBadgeX + iPadX, iCenterY - iIconSize / 2, iIconSize, iIconSize, cIconColor or color_white, Argon:Material(sIconPath))
    end

    draw.SimpleText(sLabel, Aeris:Font(22, "Bold"), iBadgeX + iPadX + iIconSize + iGap, iCenterY, cColors.headerText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function PaintPlayerRow(RNDX, w, h, iRank, pPlayer, flHover, flLevelAnim, iSlideX)
    if not IsValid(pPlayer) then return end

    iSlideX = iSlideX or 0

    if flHover > 0 then
        RNDX.Draw(RY(12), iSlideX, 0, w, h, ColorAlpha(cColors.playerName, 255 * 0.08 * flHover))
    end

    RNDX.Draw(RY(12), iSlideX, 0, w, h, color_white)

    local iCenterY = h / 2
    draw.SimpleText(tostring(iRank), Aeris:Font(22, "Bold"), iSlideX + RY(30), iCenterY, cColors.headerText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local sNameFont = Aeris:Font(24, "Bold")
    local sName = GetPlayerName(pPlayer)
    if IsViewerOnDuty() then
        sName = FitName(sName, sNameFont, RY(CFG.SteamNameMaxWidth))
    end

    local iNameW = draw.SimpleText(sName, sNameFont, iSlideX + RY(160), iCenterY, cColors.playerName, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    if Aeris.ArenaBadges and Aeris.ArenaBadges.Draw then
        Aeris.ArenaBadges.Draw(pPlayer, iSlideX + RY(160) + iNameW + RY(8), iCenterY, RY(24))
    end

    local sJob, sJobIcon, cJobIcon = GetPlayerJob(pPlayer)
    PaintJobBadge(RNDX, iSlideX + w * 0.395, iCenterY, sJob, sJobIcon, cJobIcon)

    local iLevel, flProgress = GetPlayerLevel(pPlayer)
    local iLevelW = RY(100)
    local iLevelX = iSlideX + w * 0.585 - iLevelW / 2
    local iLevelY = iCenterY - RY(8)

    draw.SimpleText(tostring(iLevel), Aeris:Font(22, "Bold"), iLevelX, iLevelY, cColors.headerText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    RNDX.Draw(RY(4), iLevelX, iLevelY + RY(12), iLevelW, RY(4), cColors.levelBarBg)
    RNDX.Draw(RY(4), iLevelX, iLevelY + RY(12), iLevelW * math.Clamp(flLevelAnim or flProgress, 0, 1), RY(4), cColors.levelBarFill)

    local iMoney = GetPlayerMoney(pPlayer)
    local sMoney = Aeris:FormatMoney(iMoney)
    local iCoinSize = RY(20)
    local iMoneyTextW = Argon:GetTextWidth(sMoney, Aeris:Font(22, "Bold"))
    local iMoneyW = iCoinSize + RY(6) + iMoneyTextW
    local iMoneyX = iSlideX + w * 0.795 - iMoneyW / 2

    RNDX.DrawMaterial(0, iMoneyX, iCenterY - iCoinSize / 2, iCoinSize, iCoinSize, cIconColors.coin, Argon:Material(CFG.Icons.coin))
    draw.SimpleText(sMoney, Aeris:Font(22, "Bold"), iMoneyX + iCoinSize + RY(6), iCenterY, cColors.headerText, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

    local iPing = pPlayer:Ping()
    local sPing = tostring(iPing)
    local cPing = GetPingColor(iPing)
    local iSignalSize = RY(20)
    local iPingTextW = Argon:GetTextWidth(sPing, Aeris:Font(22, "Bold"))
    local iPingW = iSignalSize + RY(10) + iPingTextW
    local iPingX = iSlideX + w - RY(30) - iPingW

    RNDX.DrawMaterial(0, iPingX, iCenterY - iSignalSize / 2, iSignalSize, iSignalSize, cPing, Argon:Material(CFG.Icons.signal))
    draw.SimpleText(sPing, Aeris:Font(22, "Bold"), iPingX + iSignalSize + RY(10), iCenterY, cPing, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
end

local function CreatePlayerRow(vScrollPanel, iRank, pPlayer, bAnimated)
    local vRow = vScrollPanel:Add("DPanel")
    vRow:Dock(TOP)
    vRow:DockMargin(0, 0, RY(20), RY(6))
    vRow:SetTall(RY(60))
    vRow:SetPaintBackground(false)
    vRow:SetMouseInputEnabled(true)
    vRow.pPlayer = pPlayer
    vRow.HoverCoef = 0
    vRow.iSlide = bAnimated and RY(tAnim.rowSlide) or 0
    local _, flInitLevel = GetPlayerLevel(pPlayer)
    vRow.flLevelAnim = flInitLevel

    vRow.Think = function(self)
        if not IsValid(self.pPlayer) then return end

        self.HoverCoef = Lerp(FrameTime() * 12, self.HoverCoef, self:IsHovered() and 1 or 0)
        self.iSlide = Lerp(FrameTime() * 14, self.iSlide, 0)

        local _, flTargetLevel = GetPlayerLevel(self.pPlayer)
        self.flLevelAnim = Lerp(FrameTime() * 6, self.flLevelAnim, flTargetLevel)
    end

    vRow.bStaff = Aeris.Scoreboard.vMainFrame.bStaff
    if vRow.bStaff then
        vRow:SetCursor("hand")
        vRow.OnMousePressed = function(self, iButton)
            if iButton ~= MOUSE_LEFT or not IsValid(self.pPlayer) then return end

            Aeris:PlaySound("common_decide", 0.4)
            Aeris.Scoreboard:OpenStaffPanel(self.pPlayer)
        end
    end

    local iAvatarSize = RY(42)
    local vAvatarPanel = vRow:Add("DPanel")
    vAvatarPanel:SetSize(iAvatarSize, iAvatarSize)
    vAvatarPanel:SetPaintBackground(false)
    vAvatarPanel:SetMouseInputEnabled(false)

    vAvatarPanel.Think = function(self)
        if not IsValid(vRow) then return end
        self:SetPos(RY(102) + vRow.iSlide, RY(60) / 2 - iAvatarSize / 2)
    end

    local vAvatarImage = vAvatarPanel:Add("AvatarImage")
    vAvatarImage:Dock(FILL)
    vAvatarImage:SetPlayer(pPlayer, RY(64))
    vAvatarImage:SetPaintedManually(true)

    vAvatarPanel.Paint = function(_, w, h)
        if not IsValid(vRow.pPlayer) then return end

        Argon:StencilMask(function()
            Argon.RNDX.Draw(RY(8), 0, 0, w, h, color_white)
        end, function()
            vAvatarImage:PaintManual()
        end)
    end

    vRow.Paint = function(self, w, h)
        if not IsValid(self.pPlayer) then return end

        PaintPlayerRow(Argon.RNDX, w, h, iRank, self.pPlayer, self.HoverCoef, self.flLevelAnim, self.iSlide)
        if not self.bStaff then return end

        local flOutline = Aeris.Scoreboard:GetStaffTarget() == self.pPlayer and 1 or self.HoverCoef * 0.5
        if flOutline > 0.01 then
            Argon.RNDX.DrawOutlined(RY(12), self.iSlide, 0, w, h, ColorAlpha(cColors.playerName, 255 * flOutline), RY(2))
        end
    end

    if bAnimated then
        AnimatePanelIn(vRow, tAnim.row, (iRank - 1) * tAnim.rowStagger)
    else
        vRow:SetAlpha(255)
    end

    return vRow
end

function Aeris.Scoreboard:RefreshPlayerList(sFilter, bAnimated)
    if not IsValid(self.vScrollPanel) then return end

    sFilter = sFilter or self.sSearchFilter or ""
    self.sSearchFilter = sFilter

    self.vScrollPanel:Clear()

    local tPlayers = GetFilteredPlayers(sFilter)
    for iRank, pPlayer in ipairs(tPlayers) do
        if IsValid(pPlayer) then
            CreatePlayerRow(self.vScrollPanel, iRank, pPlayer, bAnimated)
        end
    end
end

local function RefreshScoreboardIfOpen(bAnimated)
    if not IsValid(Aeris.Scoreboard.vMainFrame) then return end
    if Aeris.Scoreboard.vMainFrame.bClosing then return end

    Aeris.Scoreboard.vMainFrame.iPlayerCount = player.GetCount()
    Aeris.Scoreboard:RefreshPlayerList(nil, bAnimated)
end

function Aeris.Scoreboard:OpenScoreboard()
    if IsValid(self.vMainFrame) then
        if self.vMainFrame.bClosing then return end
        self.vMainFrame:Remove()
    end

    gui.EnableScreenClicker(true)

    local RNDX = Argon.RNDX
    local iPadding = RY(34)

    local iFrameW, iFrameH = RY(1338), RY(738)

    local vFrame = vgui.Create("Aeris:Frame")
    vFrame:SetSize(iFrameW, iFrameH)
    vFrame:Center()
    vFrame.iOpenAnim = 0
    vFrame.bClosing = false
    vFrame.iPlayerCount = player.GetCount()
    vFrame.bViewerOnDuty = IsViewerOnDuty()
    vFrame.bStaff = Aeris.StaffMenu:CanOpen(LocalPlayer())
    self.vMainFrame = vFrame

    Aeris:DrawBackground(vFrame, true)

    local fnBaseThink = vFrame.Think
    vFrame.Think = function(self)
        if fnBaseThink then fnBaseThink(self) end
        if self.bClosing then return end

        local iCount = player.GetCount()
        local bViewerOnDuty = IsViewerOnDuty()
        if iCount ~= self.iPlayerCount or bViewerOnDuty ~= self.bViewerOnDuty then
            self.iPlayerCount = iCount
            self.bViewerOnDuty = bViewerOnDuty
            Aeris.Scoreboard:RefreshPlayerList(nil, false)
        end

        if self.iOpenAnim >= 1 then return end

        self.iOpenAnim = math.min(1, self.iOpenAnim + FrameTime() * 8)
        local flScale = Lerp(EaseOutCubic(self.iOpenAnim), tAnim.scaleFrom, 1)
        self:SetSize(iFrameW * flScale, iFrameH * flScale)
        self:Center()
    end

    local vSearchBG = vFrame:Add("DTextEntry")
    vSearchBG:SetSize(RY(386), RY(52))
    vSearchBG:SetPos(vFrame:GetWide() - iPadding - RY(52) - RY(20) - RY(386), RY(34))
    vSearchBG.FocusCoef = 0
    vSearchBG.BGColor = color_white
    vSearchBG.Paint = function(self, w, h)
        local bFocused = IsValid(vSearch) and vSearch:HasFocus()
        self.FocusCoef = Lerp(FrameTime() * 10, self.FocusCoef, bFocused and 1 or 0)

        local cTarget = (self:IsHovered() or bFocused) and Aeris:Color(245, 248, 255) or color_white
        self.BGColor = self.BGColor:Lerp(cTarget, FrameTime() * 12)

        RNDX.DrawShadows(RY(30), 0, RY(4), w, h, Aeris:Color(0, 0, 0, 255 * 0.2), RY(4), RY(4) * 2)
        RNDX.Draw(RY(30), 0, 0, w, h, self.BGColor)

        if self.FocusCoef > 0 then
            RNDX.DrawOutlined(RY(30), 0, 0, w, h, ColorAlpha(cColors.playerName, 255 * self.FocusCoef), RY(2))
        end

        RNDX.DrawMaterial(0, RY(23), h / 2 - RY(22) / 2, RY(22), RY(22), cIconColors.search, Argon:Material(CFG.Icons.search))
    end

    local vSearch = vSearchBG:Add("DTextEntry")
    vSearch:Dock(FILL)
    vSearch:DockMargin(RY(64), 0, RY(20), 0)
    vSearch:SetFont(Aeris:Font(22, "Medium"))
    vSearch:SetTextColor(cColors.headerText)
    vSearch:SetHighlightColor(cColors.playerName)
    vSearch:SetCursorColor(cColors.headerText)
    vSearch:SetPlaceholderText("Rechercher un joueur...")
    vSearch:SetPlaceholderColor(cColors.placeholder)
    vSearch:SetDrawLanguageID(false)
    vSearch.Paint = function(self, w, h)
        PaintTextEntryPlaceholder(self)
    end
    vSearch.OnChange = function(self)
        Aeris.Scoreboard:RefreshPlayerList(self:GetText(), false)
    end
    vSearch.OnMousePressed = function(self)
        vFrame:MakePopup()
        self.ListeningForFocus = true
    end
    vSearch.Think = function(self)
        if self.ListeningForFocus and not self:HasFocus() then
            if input.IsKeyDown(KEY_TAB) then return end
            self:RequestFocus()
            self.ListeningForFocus = false
        end
    end

    local vClose = vFrame:Add("Aeris:Button")
    vClose:SetSize(RY(52), RY(52))
    vClose:SetPos(vFrame:GetWide() - iPadding - RY(52), RY(34))
    vClose:SetText("")
    vClose.BGColor = color_white
    vClose.Paint = function(self, w, h)
        local cTarget = self:IsHovered() and Aeris:Color(255, 235, 235) or color_white
        self.BGColor = self.BGColor:Lerp(cTarget, FrameTime() * 12)

        RNDX.DrawShadows(RY(13), 0, RY(4), w, h, Aeris:Color(0, 0, 0, 255 * 0.25), RY(4), RY(4) * 2)
        RNDX.Draw(RY(13), 0, 0, w, h, self.BGColor)

        local cIcon = self:IsHovered() and Aeris:Color(228, 53, 46) or cIconColors.close
        RNDX.DrawMaterial(0, w / 2 - RY(16) / 2, h / 2 - RY(16) / 2, RY(16), RY(16), cIcon, Argon:Material(CFG.Icons.close))
    end
    vClose.ClickSound = false
    vClose.DoClick = function()
        Aeris.Scoreboard:CloseScoreboard()
    end

    local vTable = vFrame:Add("DPanel")
    vTable:SetPos(iPadding, RY(114))
    vTable:SetSize(vFrame:GetWide() - iPadding * 2, RY(590))
    vTable:SetPaintBackground(false)

    local vHeader = vTable:Add("DPanel")
    vHeader:Dock(TOP)
    vHeader:DockMargin(RY(15), RY(15), RY(15)+RY(20), 0)
    vHeader:SetTall(RY(50))
    vHeader.Paint = function(_, w, h)
        PaintColumnHeader(RNDX, w, h)
    end

    local vScrollPanel = vTable:Add("DScrollPanel")
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RY(15), RY(6), RY(15), RY(15))
    self.vScrollPanel = vScrollPanel

    local vBar = vScrollPanel:GetVBar()
    SetupScrollBar(vBar, RNDX)
    Aeris.SetupSmoothScroll(vScrollPanel, vBar)

    local vFade = vTable:Add("DPanel")
    vFade:SetMouseInputEnabled(false)
    vFade:SetPaintBackground(false)
    vFade:SetZPos(10)
    vFade.Paint = function(_, w, h)
        RNDX.DrawMaterial(RY(20), 0, 0, w, h, cColors.tableBg, mGradientDown, RNDX.NO_TL + RNDX.NO_TR)
    end
    vFade.PerformLayout = function(self)
        self:SetSize(vTable:GetWide(), RY(60))
        self:SetPos(0, vTable:GetTall() - RY(60))
    end

    vFrame.Paint = function(_, w, h)
        RNDX.DrawShadows(0, 0, 0, w, h, Aeris:Color(255, 255, 255, 255*0.5), RY(20), RY(20) * 2)
        RNDX.Draw(RY(20), 0, 0, w, h, cColors.background)
        DrawFigmaPatternFill(RNDX, 0, 0, w, h, mPattern, cColors.pattern, { corner = RY(20) })
        RNDX.DrawOutlined(RY(20), 0, 0, w, h, cColors.border, RY(6))

        RNDX.Draw(RY(14), iPadding, RY(24), RY(15), RY(60), cColors.accent1)
        RNDX.DrawMaterial(RY(14), iPadding, RY(24), RY(15), RY(60), cColors.accent2, mGradientDown)

        draw.SimpleText("SCOREBOARD", Aeris:Font(48, "ExtraBold"), iPadding + RY(40), RY(20), color_black, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
        local sSubtitle = GetConnectedLabel(player.GetCount())
        if vFrame.bStaff then sSubtitle = sSubtitle .. CFG.StaffHint end
        draw.SimpleText(sSubtitle, Aeris:Font(24, "Bold"), iPadding + RY(40), RY(64), cColors.subtitle, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

        RNDX.Draw(RY(20), iPadding, RY(114), w - iPadding * 2, RY(590), cColors.tableBg)
    end

    self.sSearchFilter = ""
    self:RefreshPlayerList("", true)

    vFrame.OnKeyCodePressed = function(self, key)
        if key == KEY_TAB and self:IsPopup() then
            Aeris.Scoreboard:CloseScoreboard()
        end
    end

    vFrame.OnRemove = function(self)
        CleanupScoreboard(self)
    end

    vFrame:SetAlpha(0)
    vFrame:AlphaTo(255, tAnim.open, 0)

    AnimatePanelIn(vSearchBG, tAnim.open, 0.05)
    AnimatePanelIn(vClose, tAnim.open, 0.08)
    AnimatePanelIn(vTable, tAnim.open + 0.05, 0.1)
end

function Aeris.Scoreboard:CloseScoreboard(bInstant)
    if not IsValid(self.vMainFrame) then
        CleanupScoreboard()
        return
    end

    local vFrame = self.vMainFrame
    if vFrame.bClosing then return end

    if bInstant then
        vFrame:Remove()
        return
    end

    vFrame.bClosing = true
    vFrame:AlphaTo(0, tAnim.close, 0, function()
        if IsValid(vFrame) then
            vFrame:Remove()
        end
    end)
end

hook.Add("ScoreboardShow", "Aeris:Scoreboard:OpenScoreboard", function()
    Aeris.Scoreboard:OpenScoreboard()
    return true
end)

hook.Add("ScoreboardHide", "Aeris:Scoreboard:CloseScoreboard", function()
    if IsValid(Aeris.Scoreboard.vMainFrame) and Aeris.Scoreboard.vMainFrame:IsPopup() then return end
    Aeris.Scoreboard:CloseScoreboard()
end)

hook.Add("PlayerDisconnected", "Aeris:Scoreboard:PlayerDisconnected", function()
    RefreshScoreboardIfOpen(false)
end)

