-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/chatbox/client/cl_interface.lua
local CFG = Aeris.Chatbox.Config
local cvSize = CreateClientConVar(
    "aeris_chat_taille", tostring(CFG.Size.default), true, false, "Taille du chat en pourcentage", CFG.Size.min, CFG.Size.max
)

function Aeris.Chatbox.Scale(iSize)
    return ScrH() * (iSize / 1080) * cvSize:GetInt() / 100
end

function Aeris.Chatbox.Font(iSize, sType)
    return Aeris:Font(math.Round(iSize * cvSize:GetInt() / 100), sType)
end

local RY, ChatFont = Aeris.Chatbox.Scale, Aeris.Chatbox.Font

local cColors = CFG.Colors
local tAnim = CFG.Anim
local mPattern = Material(CFG.Materials.pattern)
local tPattern = CFG.Pattern

local COLOR_PRIMARY = cColors.primary or Color(22, 119, 242)
local tContentColor = cColors.content or { 100, 100, 100 }
local COLOR_TEXT_VISIBLE = Color(tContentColor[1], tContentColor[2], tContentColor[3])
local flLightTextLuminance = CFG.LightTextLuminance or 180
local iLightTextMinChannel = CFG.LightTextMinChannel or 210
local iLightTextMaxDelta = CFG.LightTextMaxDelta or 60

Aeris.Chatbox.tMessages = Aeris.Chatbox.tMessages or {}
Aeris.Chatbox.tMessagePanels = Aeris.Chatbox.tMessagePanels or {}
Aeris.Chatbox.iMessageCount = Aeris.Chatbox.iMessageCount or #Aeris.Chatbox.tMessages
Aeris.Chatbox.tInputHistory = Aeris.Chatbox.tInputHistory or {}
Aeris.Chatbox.iHistoryIndex = 0
Aeris.Chatbox.sHistoryDraft = ""
Aeris.Chatbox.sFilterMode = Aeris.Chatbox.sFilterMode or "all"
Aeris.Chatbox.sSendMode = Aeris.Chatbox.sSendMode or "all"

local iMaxInputHistory = 50
local iMaxMessages = 200
local iMaxInputBytes = 123

local iMessageContentX
local iFrameW, iFrameH, iFrameX, iFrameMarginBottom
local iTopBarTall, iTopBarMarginTop, iBottomBarTall, iBottomBarMargin, iChatboxMargin
local iMessageAreaTop, iMessageAreaBottom

local function UpdateSizes()
    iMessageContentX = Argon:GetTextWidth("00:00:00", ChatFont(16, "Medium")) + RY(6)

    iFrameX = ScrH() * CFG.ScreenMargin / 1080
    iFrameMarginBottom = iFrameX

    local iPartyBottom = Aeris.Party and #Aeris.Party.Members > 0 and Aeris.Party.iHudBottom or 0
    iFrameW = RY(500)
    iFrameH = math.min(RY(270), ScrH() - iFrameMarginBottom - iPartyBottom - RY(10))

    iTopBarTall = RY(30)
    iTopBarMarginTop = RY(10)
    iBottomBarTall = RY(40)
    iBottomBarMargin = RY(10)
    iChatboxMargin = RY(10)

    iMessageAreaTop = iTopBarMarginTop + iTopBarTall + iChatboxMargin
    iMessageAreaBottom = iBottomBarMargin + iBottomBarTall + iBottomBarMargin
end

local function EaseOutCubic(fl)
    return 1 - (1 - fl) ^ 3
end

local function GetTextHeight(sText, sFont)
    surface.SetFont(sFont)
    local _, iH = surface.GetTextSize(sText)
    return iH
end

local function DrawFigmaPatternFill(iX, iY, iW, iH, mMaterial, cColor, tOptions)
    
    local RNDX = Argon.RNDX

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

local function GetFrameY()
    return ScrH() - iFrameH - iFrameMarginBottom
end

local function CreateClickPanel(vParent)
    
    local RNDX = Argon.RNDX

    local vPanel = vParent:Add("DPanel")

    vPanel:SetCursor("hand")
    vPanel:SetPaintBackground(false)
    vPanel.HoverCoef = 0
    vPanel.PressCoef = 0

    vPanel.Think = function(self)
        self.HoverCoef = Lerp(FrameTime() * 12, self.HoverCoef, self:IsHovered() and 1 or 0)
        self.PressCoef = Lerp(FrameTime() * 16, self.PressCoef, self:IsDown() and 1 or 0)
    end

    vPanel.OnMousePressed = function(self, iCode)
        if iCode ~= MOUSE_LEFT then return end

        self.bDown = true

        if self.DoClick then
            self:DoClick()
        end
    end

    vPanel.OnMouseReleased = function(self, iCode)
        if iCode ~= MOUSE_LEFT then return end
        self.bDown = false
    end

    vPanel.IsDown = function(self)
        return self.bDown == true
    end

    return vPanel
end

local function AnimateFadeIn(vPanel, fDelay, fDuration)
    if not IsValid(vPanel) then return end

    vPanel:SetAlpha(0)
    vPanel:AlphaTo(255, fDuration or tAnim.fade, fDelay or 0)
end

function Aeris.Chatbox:GetMessageAreaBounds()
    local iFrameY = GetFrameY()

    local iX = iFrameX + iChatboxMargin
    local iY = iFrameY + iMessageAreaTop
    local iW = iFrameW - iChatboxMargin * 2
    local iH = iFrameH - iMessageAreaTop - iMessageAreaBottom

    return iX, iY, iW, iH
end

local function GetMessageLineHeight()
    return GetTextHeight("Ay", ChatFont(16, "Medium"))
end

local function GetColorLuminance(cColor)
    return 0.299 * (cColor.r or 0) + 0.587 * (cColor.g or 0) + 0.114 * (cColor.b or 0)
end

local function IsColorTooLight(cColor)
    if not cColor then return true end

    local iR, iG, iB = cColor.r or 0, cColor.g or 0, cColor.b or 0
    local iMin = math.min(iR, iG, iB)
    local iMax = math.max(iR, iG, iB)

    if iMin >= iLightTextMinChannel then
        return true
    end

    if GetColorLuminance(cColor) >= flLightTextLuminance and (iMax - iMin) <= iLightTextMaxDelta then
        return true
    end

    return false
end

local function EnsureVisibleColor(cColor)
    if IsColorTooLight(cColor) then
        return COLOR_TEXT_VISIBLE
    end

    return cColor
end

local function ParseMessageSegments(tParts)
    local tSegments = {}
    local cColor = COLOR_TEXT_VISIBLE

    for _, vPart in ipairs(tParts) do
        if IsColor(vPart) then
            cColor = EnsureVisibleColor(vPart)
        elseif isstring(vPart) then
            tSegments[#tSegments + 1] = { text = vPart, color = cColor }
        end
    end

    return tSegments
end

local function WrapColoredText(tSegments, sFont, iMaxWidth)
    local tLines = { {} }
    local iLineWidth = 0

    surface.SetFont(sFont)

    local function AddChar(sChar, cColor)
        if sChar == " " and iLineWidth == 0 then
            return
        end

        local iCharWidth = surface.GetTextSize(sChar)

        if iLineWidth + iCharWidth > iMaxWidth and iLineWidth > 0 then
            tLines[#tLines + 1] = {}
            iLineWidth = 0

            if sChar == " " then
                return
            end
        end

        local tLine = tLines[#tLines]
        local tLast = tLine[#tLine]

        if tLast and tLast.color == cColor then
            tLast.text = tLast.text .. sChar
        else
            tLine[#tLine + 1] = { text = sChar, color = cColor }
        end

        iLineWidth = iLineWidth + iCharWidth
    end

    for _, tSeg in ipairs(tSegments) do
        local sText = tSeg.text
        local cColor = tSeg.color

        if utf8 and utf8.codes then
            for _, iCode in utf8.codes(sText) do
                AddChar(utf8.char(iCode), cColor)
            end
        else
            for i = 1, #sText do
                AddChar(sText:sub(i, i), cColor)
            end
        end
    end

    return tLines
end

function Aeris.Chatbox:MessageMatchesFilter(tData, sMode)
    if not sMode or sMode == "all" then return true end

    local tTags = tData.tags or {}

    if sMode == "local" then
        for _, sTag in ipairs(tTags) do
            if sTag == "hrp" then
                return false
            end
        end

        for _, sTag in ipairs(tTags) do
            if sTag == "local" then return true end
        end

        return false
    end

    for _, sTag in ipairs(tTags) do
        if sTag == sMode then return true end
    end

    return false
end

function Aeris.Chatbox:UpdateMessageVisibility()
    if not IsValid(self.vChatboxList) then return end

    local bPreview = self.bPreviewMode == true
    local iFrom = self.iPreviewFromIndex or 1
    local sFilter = bPreview and "all" or (self.sFilterMode or "all")
    local vCanvas = self.vChatboxList.GetCanvas and self.vChatboxList:GetCanvas()

    if not IsValid(vCanvas) then return end

    vCanvas:SetVisible(true)

    for _, vMessage in ipairs(vCanvas:GetChildren()) do
        if not vMessage.iMessageIndex then continue end

        local bVisible

        if bPreview then
            bVisible = vMessage.iMessageIndex >= iFrom
        else
            bVisible = self:MessageMatchesFilter(vMessage.tMessage, sFilter)
        end

        vMessage:SetVisible(bVisible)
    end

    local vBar = self.vChatboxList.GetVBar and self.vChatboxList:GetVBar()
    if IsValid(vBar) then
        vBar:SetWide(bPreview and 0 or RY(2))
    end

    if IsValid(self.vChatboxList) then
        self.vChatboxList:InvalidateLayout(true)
    end
end

function Aeris.Chatbox:SetPreviewMode(bPreview)
    self.bPreviewMode = bPreview == true
    self:UpdateMessageVisibility()
end

local function DrawMessageText(sText, sFont, iX, iY, cColor, iAlpha)
    iAlpha = iAlpha or 255

    draw.SimpleText(sText, sFont, iX, iY, ColorAlpha(cColor, iAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    if Aeris.Chatbox.bPreviewMode then
        draw.SimpleText(sText, sFont, iX, iY, Color(255, 255, 255, 255 * (CFG.PreviewColorOverlay or 0.2) * (iAlpha / 255)), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end
end

local function DrawColoredLines(tLines, sFont, iX, iY, iLineHeight, iAlpha)
    iAlpha = iAlpha or 255

    for iLine, tLine in ipairs(tLines) do
        local iCurX = iX
        local iCurY = iY + (iLine - 1) * iLineHeight

        for _, tWord in ipairs(tLine) do
            DrawMessageText(tWord.text, sFont, iCurX, iCurY, tWord.color, iAlpha)
            iCurX = iCurX + Argon:GetTextWidth(tWord.text, sFont)
        end
    end
end

local function SetupMessagePanel(vMessage, tMessage, tSegments)
    vMessage:SetPaintBackground(false)
    vMessage.tMessage = tMessage
    vMessage.tLines = {}

    vMessage.PerformLayout = function(self, w, h)
        if w <= 0 then return end

        local iMaxWidth = w - iMessageContentX
        if self.iLastW == w and self.tLines then return end

        local iLineHeight = GetMessageLineHeight()

        self.iLastW = w
        self.iLineHeight = iLineHeight
        self.tLines = WrapColoredText(tSegments, ChatFont(16, "Medium"), iMaxWidth)

        local iContentW = 0
        for _, tLine in ipairs(self.tLines) do
            local iLineW = 0
            for _, tWord in ipairs(tLine) do
                iLineW = iLineW + Argon:GetTextWidth(tWord.text, ChatFont(16, "Medium"))
            end
            iContentW = math.max(iContentW, iLineW)
        end
        self.iContentW = iMessageContentX + iContentW

        local iNewTall = math.max(iLineHeight, #self.tLines * iLineHeight)
        if self:GetTall() ~= iNewTall then
            self:SetTall(iNewTall)
            timer.Simple(0, function()
                Aeris.Chatbox:ScrollToBottom()
            end)
        end
    end

    vMessage.Paint = function(self, w, h)
        local iAlpha = self:GetAlpha()
        if iAlpha <= 0 then return end

        if Aeris.Chatbox.bPreviewMode then
            Argon.RNDX.Draw(RY(4), 0, 0, math.min((self.iContentW or w) + RY(6), w), h, Color(0, 0, 0, 255 * (CFG.PreviewBackgroundAlpha or 0.5) * (iAlpha / 255)))
        end

        local sFont = ChatFont(16, "Medium")
        DrawMessageText(os.date("%H:%M:%S", tMessage.time), sFont, 0, 0, Aeris:Color(100, 100, 100), iAlpha)
        DrawColoredLines(self.tLines or {}, sFont, iMessageContentX, 0, self.iLineHeight or h, iAlpha)
    end
end

function Aeris.Chatbox:InitHistory()
    if IsValid(self.vChatboxList) then return end
    
    local RNDX = Argon.RNDX

    UpdateSizes()
    local iX, iY, iW, iH = self:GetMessageAreaBounds()

    local vHolder = vgui.Create("EditablePanel")
    vHolder:SetSize(iW, iH)
    vHolder:SetPos(iX, iY)
    vHolder:SetVisible(false)
    vHolder:SetMouseInputEnabled(false)
    vHolder:SetKeyboardInputEnabled(false)
    self.vHistoryHolder = vHolder

    vHolder.Think = function(vSelf)
        local tChatbox = Aeris.Chatbox

        if IsValid(tChatbox.vFrame) then
            vSelf:SetVisible(false)
            return
        end

        local fExpire = tChatbox.fPreviewExpireAt
        if not fExpire then
            if vSelf:IsVisible() then
                vSelf:SetVisible(false)
                vSelf:SetAlpha(255)
            end

            return
        end

        local fTimeLeft = fExpire - CurTime()

        if fTimeLeft <= 0 then
            tChatbox.fPreviewExpireAt = nil
            tChatbox.iPreviewFromIndex = nil
            tChatbox:SetPreviewMode(false)
            vSelf:SetVisible(false)
            vSelf:SetAlpha(255)
            return
        end

        vSelf:SetVisible(true)

        local iAlpha = 255
        if fTimeLeft < CFG.HudFade then
            iAlpha = 255 * (fTimeLeft / CFG.HudFade)
        end

        vSelf:SetAlpha(iAlpha)
    end

    local vChatbox = vgui.Create("DPanel", vHolder)
    vChatbox:Dock(FILL)
    vChatbox.Paint = function(_, w, h)
        if not Aeris.Chatbox.bPreviewMode then
            RNDX.DrawOutlined(RY(4), 0, 0, w, h, Aeris:Color(255, 255, 255, 255 * 0.1))
        end
    end
    self.vChatbox = vChatbox

    local vChatboxList = vChatbox:Add("DScrollPanel")
    vChatboxList:Dock(FILL)
    vChatboxList:DockMargin(0, RY(10), 0, RY(10))

    local vBar = vChatboxList:GetVBar()
    Aeris.SetupSmoothScroll(vChatboxList, vBar)

    vBar.Paint = function(_, w, h) end
    vBar:SetHideButtons(true)
    vBar.btnGrip.Paint = function(_, w, h)
        RNDX.Draw(RY(4), 0, 0, w, h, Aeris:Color(140, 140, 140))
    end

    self.vChatboxList = vChatboxList
end

function Aeris.Chatbox:SyncPreviewBounds()
    if not IsValid(self.vHistoryHolder) then return end

    if IsValid(self.vChatbox) and IsValid(self.vFrame) then
        local iX, iY = self.vChatbox:LocalToScreen(0, 0)
        local iW, iH = self.vChatbox:GetSize()

        self.vHistoryHolder:SetPos(iX, iY)
        self.vHistoryHolder:SetSize(iW, iH)
    else
        local iX, iY, iW, iH = self:GetMessageAreaBounds()

        self.vHistoryHolder:SetPos(iX, iY)
        self.vHistoryHolder:SetSize(iW, iH)
    end

    if IsValid(self.vChatboxList) then
        self.vChatboxList:InvalidateLayout(true)
    end
end

function Aeris.Chatbox:ShowPreview()
    if IsValid(self.vFrame) then return end

    UpdateSizes()
    self:InitHistory()
    self:SyncPreviewBounds()

    local bNewSession = not self.fPreviewExpireAt or CurTime() >= self.fPreviewExpireAt
    if bNewSession then
        self.iPreviewFromIndex = self.iMessageCount
    end

    self.fPreviewExpireAt = CurTime() + CFG.HudDuration
    self:SetPreviewMode(true)

    if IsValid(self.vChatbox) then
        self.vChatbox:SetAlpha(255)
    end

    self.vHistoryHolder:SetVisible(true)
    self.vHistoryHolder:SetAlpha(255)

    self:ScrollToBottom()
end

function Aeris.Chatbox:ScrollChat(iDelta)
    if not IsValid(self.vChatboxList) then return end

    self.vChatboxList:SetScrollTarget(self.vChatboxList.iTargetScroll - iDelta * 25)
end

function Aeris.Chatbox:PushInputHistory(sText)
    if not isstring(sText) or sText == "" then return end

    local tHistory = self.tInputHistory
    local iCount = #tHistory

    if iCount > 0 and tHistory[iCount] == sText then
        self.iHistoryIndex = 0
        self.sHistoryDraft = ""
        return
    end

    tHistory[iCount + 1] = sText

    while #tHistory > iMaxInputHistory do
        table.remove(tHistory, 1)
    end

    self.iHistoryIndex = 0
    self.sHistoryDraft = ""
end

function Aeris.Chatbox:NavigateInputHistory(iDir)
    if not IsValid(self.vInput) then return end

    local tHistory = self.tInputHistory
    local iCount = #tHistory
    if iCount == 0 then return end

    local iIndex = self.iHistoryIndex or 0

    if iDir > 0 then
        if iIndex == 0 then
            self.sHistoryDraft = self.vInput:GetText()
        end

        iIndex = math.min(iIndex + 1, iCount)
    else
        if iIndex == 0 then return end

        iIndex = iIndex - 1
    end

    self.iHistoryIndex = iIndex

    local sText
    if iIndex == 0 then
        sText = self.sHistoryDraft or ""
    else
        sText = tHistory[iCount - iIndex + 1] or ""
    end

    self.vInput:SetText(sText)
    self.vInput:SetCaretPos(#sText)
end

function Aeris.Chatbox:ScrollToBottom()
    if not IsValid(self.vChatboxList) then return end

    local tChatbox = self

    local function DoScroll()
        if not IsValid(tChatbox.vChatboxList) then return end

        local vList = tChatbox.vChatboxList
        vList:InvalidateLayout(true)

        local vCanvas = vList.GetCanvas and vList:GetCanvas()
        if IsValid(vCanvas) then
            vCanvas:InvalidateLayout(true)
        end

        local vBar = vList.GetVBar and vList:GetVBar() or vList.VBar
        if not IsValid(vBar) then return end

        vBar:InvalidateLayout(true)
        vList:SetScrollTarget(vBar.CanvasSize, true)
    end

    DoScroll()
    timer.Simple(0, DoScroll)
    timer.Simple(0.05, DoScroll)
end

local function SizeMessagePanel(vMessage)
    vMessage.iLastW = nil
    vMessage:DockMargin(RY(10), 0, RY(10), RY(4))
    vMessage:SetTall(GetMessageLineHeight())
    vMessage:InvalidateLayout()
end

function Aeris.Chatbox:CreateMessagePanel(tMessage)
    self:InitHistory()

    local tSegments = ParseMessageSegments(tMessage.message)

    local vMessage = self.vChatboxList:Add("DPanel")
    vMessage:Dock(TOP)
    SizeMessagePanel(vMessage)
    vMessage.iMessageIndex = self.iMessageCount
    self.tMessagePanels[#self.tMessagePanels + 1] = vMessage

    SetupMessagePanel(vMessage, tMessage, tSegments)

    return vMessage
end

function Aeris.Chatbox:AddMessage(tData)
    tData.time = tData.time or os.time()

    self.tMessages[#self.tMessages + 1] = tData
    self.iMessageCount = self.iMessageCount + 1
    self:CreateMessagePanel(tData)

    if #self.tMessages > iMaxMessages then
        table.remove(self.tMessages, 1)

        local vOldest = table.remove(self.tMessagePanels, 1)
        if IsValid(vOldest) then vOldest:Remove() end
    end

    if IsValid(self.vFrame) then
        self:UpdateMessageVisibility()
        self:ScrollToBottom()
    else
        self:ShowPreview()
        self:ScrollToBottom()
    end
end

function Aeris.Chatbox:SendMessage()
    if not IsValid(self.vInput) then return end

    local sText = string.Trim(self.vInput:GetText())
    if sText == "" then
        self:CloseInterface()
        return
    end

    self:PushInputHistory(sText)

    local tCommand = self:FindCommand(sText)
    if tCommand then
        sText = tCommand.name:sub(1, 1) .. sText:sub(2)
    end

    if hook.Run("Aeris:Chatbox:PreSend", sText) then
        self:CloseInterface()
        return
    end

    local sLower = sText:lower()
    local bHasCommand = sLower:sub(1, 2) == "//"
        or sLower:match("^/ooc%s")
        or sLower:match("^[/!]roll$")
        or sLower:match("^[/!]roll%s")
        or tCommand ~= nil
        or sLower:match("^!%a")

    if self.sSendMode == "hrp" and not bHasCommand then
        sText = "// " .. sText
    end

    RunConsoleCommand("say", sText)
    self:CloseInterface()
end

function Aeris.Chatbox:CloseOnEscape()
    if not IsValid(self.vFrame) then return end

    self:CloseInterface()
end

function Aeris.Chatbox:DiscardFrame(vFrame)
    if not IsValid(vFrame) then return end

    if IsValid(self.vChatbox) and IsValid(self.vHistoryHolder) and self.vChatbox:GetParent() == vFrame then
        self.vChatbox:SetParent(self.vHistoryHolder)
        self.vChatbox:Dock(FILL)
        self.vChatbox:DockMargin(0, 0, 0, 0)
        self.vChatbox:SetAlpha(255)
        self.vChatbox.Think = nil
    end

    vFrame:Remove()
end

function Aeris.Chatbox:OpenInterface()
    UpdateSizes()
    self:InitHistory()

    local RNDX = Argon.RNDX

    self.sFilterMode = self.sFilterMode or "all"
    self.sSendMode = self.sFilterMode

    local bChatAlreadyOpen = IsValid(self.vFrame) or IsValid(self.vClosingFrame)
    self.iCloseGeneration = (self.iCloseGeneration or 0) + 1

    self:DiscardFrame(self.vClosingFrame)
    self.vClosingFrame = nil

    self:DiscardFrame(self.vFrame)
    self.vFrame = nil

    local vFrame = vgui.Create("EditablePanel")
    self.vFrame = vFrame
    vFrame:SetSize(iFrameW, iFrameH)
    vFrame:MakePopup()
    vFrame:SetAlpha(0)

    local iTargetY = GetFrameY()
    local iStartY = iTargetY + RY(tAnim.slide)
    local fStartTime = SysTime()
    local fSlideDuration = tAnim.open

    vFrame:SetPos(iFrameX, iStartY)
    vFrame:AlphaTo(255, fSlideDuration, 0)

    vFrame.Think = function(self)
        local fProgress = math.Clamp((SysTime() - fStartTime) / fSlideDuration, 0, 1)
        local fEase = EaseOutCubic(fProgress)

        self:SetPos(iFrameX, Lerp(fEase, iStartY, iTargetY))

        if fProgress >= 1 then
            self:SetPos(iFrameX, iTargetY)
            self.Think = nil
        end
    end

    vFrame.Paint = function(_, w, h)
        Argon:StencilMask(function()
            RNDX.Draw(0, 0, 0, w, h, color_white)
        end, function()
            RNDX.DrawShadows(RY(8), 0, RY(4), w, h, ColorAlpha(color_black, 255 * 0.5), RY(10), RY(10) * 2)
        end, true)

        RNDX.Draw(RY(8), 0, 0, w, h, color_white, RNDX.BLUR)
        RNDX.Draw(RY(8), 0, 0, w, h, Aeris:Color(238, 242, 251))
        DrawFigmaPatternFill(0, 0, w, h, mPattern, cColors.pattern, { corner = RY(8), scale = 0.3 })
        RNDX.DrawOutlined(RY(8), 0, 0, w, h, Aeris:Color(255, 255, 255, 255 * 0.1))


        local iX, iY, iW, iH = RY(10), RY(50), w-RY(10)*2, h-RY(50)-RY(60)

        local vBottomBar = vFrame.vBottomBar
        if not IsValid(vBottomBar) then return end

        local iAlpha = vBottomBar:GetAlpha()/255

        Argon:StencilMask(function()
            RNDX.Draw(RY(4), iX, iY, iW, iH, color_white)
        end, function()
            RNDX.DrawShadows(RY(4), iX, iY+RY(2), iW, iH, ColorAlpha(color_black, 255 * 0.05), RY(4), RY(4) * 2)
        end, true)
        RNDX.Draw(RY(4), iX, iY, iW, iH, Aeris:Color(255, 255, 255, 255 * 0.5 * iAlpha))
    end

    vFrame.OnKeyCodePressed = function(_, iCode)
        if iCode == KEY_ESCAPE then
            Aeris.Chatbox:CloseOnEscape()
            return true
        end

        if iCode == KEY_UP then
            if Aeris.Chatbox:MoveCommandSelection(-1) then return true end

            Aeris.Chatbox:NavigateInputHistory(1)
            return true
        end

        if iCode == KEY_DOWN then
            if Aeris.Chatbox:MoveCommandSelection(1) then return true end

            Aeris.Chatbox:NavigateInputHistory(-1)
            return true
        end
    end

    local vTopBar = vFrame:Add("DPanel")
    vTopBar:Dock(TOP)
    vTopBar:SetTall(iTopBarTall)
    vTopBar:SetPaintBackground(false)
    vTopBar:DockMargin(iChatboxMargin, iTopBarMarginTop, iChatboxMargin, 0)
    AnimateFadeIn(vTopBar, 0.02, tAnim.fade)

    local sSelectedMode = self.sFilterMode

    local tModes = {
        ["all"] = { name = "TOUS", order = 1, icon = "aeris/chatbox/all.png" },
        ["local"] = { name = "LOCAL", order = 2, icon = "aeris/chatbox/local.png" },
        ["hrp"] = { name = "HRP", order = 3, icon = "aeris/chatbox/hrp.png" },
    }

    local iTabIndex = 0

    for sModeID, tMode in SortedPairsByMemberValue(tModes, "order") do
        iTabIndex = iTabIndex + 1

        local vButton = CreateClickPanel(vTopBar)
        vButton:Dock(LEFT)
        vButton:DockMargin(RY(4), 0, 0, 0)

        local iTextW = Argon:GetTextWidth(tMode.name, ChatFont(16, "SemiBold"))
        local iTotalW = RY(16) * 2 + RY(14) + iTextW + RY(8)

        vButton:SetWide(iTotalW)

        local mMaterial = Material(tMode.icon)

        vButton.Paint = function(self, w, h)
            local fHover = self.HoverCoef or 0
            local fPress = self.PressCoef or 0
            local bSelected = sSelectedMode == sModeID
            local cColor = Aeris:Color(140, 140, 140)

            if bSelected then
                RNDX.Draw(RY(4), 0, 0, w, h, ColorAlpha(COLOR_PRIMARY, 255 * 0.1))
                cColor = COLOR_PRIMARY
            elseif fHover > 0 then
                RNDX.Draw(RY(4), 0, 0, w, h, Aeris:Color(255, 255, 255, 255 * 0.05 * fHover))
                local iGray = 140 + 30 * fHover
                cColor = Aeris:Color(iGray, iGray, iGray)
            end

            if fPress > 0 then
                RNDX.Draw(RY(4), 0, 0, w, h, Aeris:Color(255, 255, 255, 255 * 0.08 * fPress))
            end

            RNDX.DrawMaterial(0, RY(16), h / 2 - RY(14) / 2, RY(14), RY(14), cColor, mMaterial)
            draw.SimpleText(tMode.name, ChatFont(16, "SemiBold"), RY(16) + RY(14) + RY(8), h / 2, cColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        end

        vButton.DoClick = function()
            sSelectedMode = sModeID
            Aeris.Chatbox.sSendMode = sModeID
            Aeris.Chatbox.sFilterMode = sModeID
            Aeris.Chatbox:UpdateMessageVisibility()
            Aeris.Chatbox:ScrollToBottom()
        end

        AnimateFadeIn(vButton, 0.04 + tAnim.tabStagger * iTabIndex, 0.2)
    end

    local vCloseButton = CreateClickPanel(vTopBar)
    vCloseButton:Dock(RIGHT)
    vCloseButton:SetWide(vTopBar:GetTall())
    vCloseButton.BGColor = color_white
    vCloseButton.Paint = function(self, w, h)
        local cTarget = self:IsHovered() and Aeris:Color(255, 235, 235) or color_white
        self.BGColor = self.BGColor:Lerp(cTarget, FrameTime() * 12)

        Argon:StencilMask(function()
            RNDX.Draw(RY(10), 0, 0, w, h, color_white)
        end, function()
            RNDX.DrawShadows(RY(4), 0, RY(2), w, h, ColorAlpha(color_black, 255 * 0.05), RY(4), RY(4) * 2)
        end, true)
        RNDX.Draw(RY(10), 0, 0, w, h, self.BGColor)

        local cIcon = self:IsHovered() and Aeris:Color(228, 53, 46) or color_black
        RNDX.DrawMaterial(0, w / 2 - RY(10) / 2, h / 2 - RY(10) / 2, RY(10), RY(10), cIcon, Argon:Material("aeris/close_icon.png"))
    end
    vCloseButton.DoClick = function()
        Aeris.Chatbox:CloseInterface()
    end
    AnimateFadeIn(vCloseButton, 0.08, 0.2)

    local vBottomBar = vFrame:Add("DPanel")
    vBottomBar:Dock(BOTTOM)
    vBottomBar:SetTall(iBottomBarTall)
    vBottomBar:DockMargin(iChatboxMargin, iBottomBarMargin, iChatboxMargin, iBottomBarMargin)
    vBottomBar.Paint = function(_, w, h)
        Argon:StencilMask(function()
            RNDX.Draw(RY(4), 0, 0, w, h, color_white)
        end, function()
            RNDX.DrawShadows(RY(4), 0, RY(2), w, h, ColorAlpha(color_black, 255 * 0.05), RY(4), RY(4) * 2)
        end, true)
        RNDX.Draw(RY(4), 0, 0, w, h, Aeris:Color(255, 255, 255, 255 * 0.5))
    end
    AnimateFadeIn(vBottomBar, 0.1, tAnim.fade)
    vFrame.vBottomBar = vBottomBar

    local vSendButton = CreateClickPanel(vBottomBar)
    vSendButton:Dock(RIGHT)
    vSendButton:SetWide(RY(40))
    vSendButton.Paint = function(self, w, h)
        local fHover = self.HoverCoef or 0
        local fPress = self.PressCoef or 0
        local cColor = Color(
            math.min(255, COLOR_PRIMARY.r + 40 * fHover),
            math.min(255, COLOR_PRIMARY.g + 40 * fHover),
            math.min(255, COLOR_PRIMARY.b + 40 * fHover)
        )

        if fPress > 0 then
            RNDX.Draw(0, 0, 0, w, h, Aeris:Color(255, 255, 255, 255 * 0.12 * fPress))
        end

        RNDX.DrawMaterial(0, 0, 0, w, h, cColor, Material("aeris/chatbox/send.png"))
    end
    vSendButton.DoClick = function()
        Aeris.Chatbox:SendMessage()
    end

    local vInput = vBottomBar:Add("DTextEntry")
    vInput:Dock(FILL)
    vInput:DockMargin(RY(10), 0, RY(10), 0)
    vInput:SetPlaceholderText("Écrire un message...")
    vInput:SetFont(ChatFont(16, "SemiBold"))
    vInput:SetTextColor(Aeris:Color(140, 140, 140))
    vInput:SetCursorColor(Aeris:Color(140, 140, 140))
    vInput:SetPlaceholderColor(Aeris:Color(100, 100, 100))
    vInput:SetPaintBackground(false)
    vInput:SetDrawLanguageID(false)
    vInput.AllowInput = function(vSelf, sChar)
        return #vSelf:GetText() + #sChar > iMaxInputBytes
    end
    vInput.OnKeyCodeTyped = function(_, iCode)
        if iCode == KEY_ESCAPE then
            Aeris.Chatbox:CloseOnEscape()
            return true
        end

        if iCode == KEY_ENTER or iCode == KEY_PAD_ENTER then
            Aeris.Chatbox:SendMessage()
            return true
        end

        if iCode == KEY_TAB then
            Aeris.Chatbox:CompleteCommand()
            return true
        end

        if iCode == KEY_UP then
            if Aeris.Chatbox:MoveCommandSelection(-1) then return true end

            Aeris.Chatbox:NavigateInputHistory(1)
            return true
        end

        if iCode == KEY_DOWN then
            if Aeris.Chatbox:MoveCommandSelection(1) then return true end

            Aeris.Chatbox:NavigateInputHistory(-1)
            return true
        end
    end
    self.vInput = vInput
    self:CreateCommandList(vFrame, vInput)
    self.iHistoryIndex = 0
    self.sHistoryDraft = ""

    if not bChatAlreadyOpen then
        hook.Run("StartChat")
    end

    vInput:RequestFocus()

    self.vChatbox:SetParent(vFrame)
    self.vChatbox:Dock(FILL)
    self.vChatbox:DockMargin(iChatboxMargin, iChatboxMargin, iChatboxMargin, 0)
    AnimateFadeIn(self.vChatbox, 0.06, tAnim.fade)
    self:SetPreviewMode(false)
    self.vHistoryHolder:SetVisible(false)
    self:UpdateMessageVisibility()

    self:ScrollToBottom()
end

function Aeris.Chatbox:CloseInterface()
    if IsValid(self.vClosingFrame) and not IsValid(self.vFrame) then
        return
    end

    if IsValid(self.vChatbox) and IsValid(self.vHistoryHolder) then
        if IsValid(self.vFrame) then
            self:SyncPreviewBounds()
        end

        self.vChatbox:SetParent(self.vHistoryHolder)
        self.vChatbox:Dock(FILL)
        self.vChatbox:DockMargin(0, 0, 0, 0)
        self.vChatbox:SetAlpha(255)
        self.vChatbox.Think = nil
    end

    if IsValid(self.vInput) then
        self.vInput:SetText("")
    end

    self.vInput = nil

    local function FinishClose()
        self.vFrame = nil
        self.vClosingFrame = nil

        if IsValid(self.vHistoryHolder) then
            local bPreviewActive = self.fPreviewExpireAt and CurTime() < self.fPreviewExpireAt

            if not bPreviewActive then
                self.vHistoryHolder:SetVisible(false)
            end
        end

        hook.Run("FinishChat")
        hook.Run("ChatTextChanged", "")
    end

    if IsValid(self.vFrame) then
        local vFrame = self.vFrame
        local iGeneration = (self.iCloseGeneration or 0) + 1
        self.iCloseGeneration = iGeneration
        self.vFrame = nil
        self.vClosingFrame = vFrame

        local fStart = SysTime()
        local fDuration = tAnim.close
        local iStartY = vFrame:GetY()
        local iEndY = iStartY + RY(tAnim.slide)

        vFrame:SetKeyboardInputEnabled(false)
        vFrame:SetMouseInputEnabled(false)
        vFrame:AlphaTo(0, fDuration, 0)

        vFrame.Think = function(vSelf)
            local fProgress = math.Clamp((SysTime() - fStart) / fDuration, 0, 1)
            local fEase = EaseOutCubic(fProgress)

            vSelf:SetPos(iFrameX, Lerp(fEase, iStartY, iEndY))

            if fProgress >= 1 then
                vSelf:Remove()

                if Aeris.Chatbox.iCloseGeneration == iGeneration then
                    FinishClose()
                end
            end
        end

        return
    end

    FinishClose()
end

function Aeris.Chatbox:ApplySize()
    UpdateSizes()

    if not IsValid(self.vChatboxList) then return end

    self.vChatboxList:DockMargin(0, RY(10), 0, RY(10))

    for _, vMessage in ipairs(self.tMessagePanels) do
        if IsValid(vMessage) then SizeMessagePanel(vMessage) end
    end

    if IsValid(self.vFrame) then
        self:OpenInterface()
    else
        self:SyncPreviewBounds()
        self:ScrollToBottom()
    end
end

hook.Add("OnScreenSizeChanged", "Aeris:Chatbox:OnScreenSizeChanged", function()
    timer.Simple(0, function() Aeris.Chatbox:ApplySize() end)
end)

cvars.AddChangeCallback("aeris_chat_taille", function()
    local tChatbox = Aeris.Chatbox
    tChatbox:ApplySize()

    if IsValid(tChatbox.vFrame) then return end

    tChatbox:ShowPreview()
    tChatbox.iPreviewFromIndex = tChatbox.iMessageCount - CFG.SizePreviewCount + 1
    tChatbox:UpdateMessageVisibility()
end, "aeris/chatbox/apply-size")

