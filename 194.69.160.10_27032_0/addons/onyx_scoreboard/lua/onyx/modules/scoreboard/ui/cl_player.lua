-- oink.industries
-- lua source: addons/onyx_scoreboard/lua/onyx/modules/scoreboard/ui/cl_player.lua
-- by p1ng :D

local LD = onyx.scoreboard.LD
local C = LD and LD.C
local S = LD and LD.S

local COLOR_PRIMARY = C and Color(C.card.r, C.card.g, C.card.b) or onyx:Config('colors.primary')
local COLOR_SECONDARY = C and Color(C.raised.r, C.raised.g, C.raised.b) or onyx:Config('colors.secondary')
local COLOR_TERTIARY = C and Color(40, 40, 40) or onyx:Config('colors.tertiary')
local COLOR_HOVERED = C and Color(C.raised.r, C.raised.g, C.raised.b) or onyx.ColorBetween(COLOR_PRIMARY, COLOR_SECONDARY)

local COLOR_HIGH_PING = C and Color(C.err.r, C.err.g, C.err.b) or Color(196, 0, 0)
local COLOR_LOW_PING = C and Color(C.ok.r, C.ok.g, C.ok.b) or Color(98, 255, 108)
local COLOR_PING_BG = C and Color(C.inset.r, C.inset.g, C.inset.b) or onyx.OffsetColor(COLOR_PRIMARY, -10)

local COLOR_MUTED = C and Color(C.dim.r, C.dim.g, C.dim.b) or Color(195, 147, 147)
local COLOR_SHADOW = Color(0, 0, 0, 100)
local COLOR_PING_LABEL_BG = C and Color(C.void.r, C.void.g, C.void.b, 230) or Color(20, 40, 28, 230)

local WIMG_PING = onyx.wimg.Simple('onyx_scoreboard/ping.png', 'smooth mips')
local WIMG_MIC_COMMON = onyx.wimg.Simple('onyx_scoreboard/microphone.png', 'smooth mips')
local WIMG_MIC_MUTE = onyx.wimg.Simple('onyx_scoreboard/microphone_muted.png', 'smooth mips')

local FONT_PING = (LD and LD.font and LD.font.cap) or onyx.Font('Comfortaa Bold@14')
local PING_HOVER_DELAY = 0.45

local SHADOW_DISTANCE = 2

local drawPlayerName do
    local fontCommon = onyx.Font('Comfortaa SemiBold@16') -- the size got dynamically changed
    local fontGlow = onyx.Font('Comfortaa SemiBold@16', 'blursize:2') -- the size got dynamically changed

    local draw_SimpleText = draw.SimpleText

    function drawPlayerName(text, x, y, rankData, ax, ay, realX, realY)
        local color = istable(rankData) and rankData.color or color_white
        local effectIndex = istable(rankData) and rankData.effect or 1
        local effectData = onyx.scoreboard.nameEffects[effectIndex] or onyx.scoreboard.nameEffects[1]
        local effectDrawFn = effectData.func
        local textMode = istable(rankData) and rankData.textMode or 'white'
        local baseColor = onyx.scoreboard.ResolveNameBaseColor and onyx.scoreboard.ResolveNameBaseColor(textMode, color) or color_white

        effectDrawFn(text, x, y, color, ax, ay, realX + x, realY + y, baseColor)
    end
end

--[[------------------------------
PANEL
--------------------------------]]
local PANEL = {}

AccessorFunc(PANEL, 'm_ePlayer', 'Player')

function PANEL:Init()
    local font = onyx.Font('Comfortaa SemiBold@16')

    self.lineThickness = 1
    self.colorOutline = COLOR_TERTIARY
    self.blur = onyx.scoreboard.IsBlurActive()
    self.padding = onyx.ScaleTall(6)
    self.paddingX = onyx.ScaleTall(5)
    self.firstElementWidth = onyx.ScaleWide(175)

    self.avatar = self:Add('onyx.RoundedAvatar')
    self.avatar:SetMouseInputEnabled(false)
    self.avatar.PaintOver = function(panel, w, h)
        onyx.DrawOutlinedCircle(w * .5, h * .5, math.Round(h * .5), 5, panel.color or color_white)
    end

    self.lblName = self:Add('Panel')
    self.lblName:SetMouseInputEnabled(false)
    AccessorFunc(self.lblName, 'Text', 'Text')
    self.lblName.Paint = function(panel, w, h)
        drawPlayerName(panel.Text, 0, h * .5, self.rankData, 0, 1, panel:LocalToScreen(0, 0))
    end

    self.buttonMute = self:AddMuteButton()

    self.pingIcon = self:Add('Panel')
    self.pingIcon:SetMouseInputEnabled(true)
    self.pingIcon:SetCursor('hand')
    self.pingIcon.count = 4
    self.pingIcon.pingValue = 0
    self.pingIcon.hoverStart = nil
    self.pingIcon.showLabel = false
    self.pingIcon.OnCursorEntered = function(panel)
        panel.hoverStart = CurTime()
        panel.showLabel = false
    end
    self.pingIcon.OnCursorExited = function(panel)
        panel.hoverStart = nil
        panel.showLabel = false
    end
    self.pingIcon.Think = function(panel)
        if (panel.hoverStart and not panel.showLabel and (CurTime() - panel.hoverStart) >= PING_HOVER_DELAY) then
            panel.showLabel = true
        end
    end
    self.pingIcon.Paint = function(panel, w, h)
        local maxLines = 4
        local curLines = math.min(maxLines, panel.count)
        local fraction = (curLines / maxLines)
        local scissorWidth = w * fraction -- the image has perfect element distance
        local color = onyx.LerpColor(1 - fraction, COLOR_LOW_PING, COLOR_HIGH_PING)

        local x, y = panel:LocalToScreen(0, 0)

        WIMG_PING:Draw(0, 0, w, h, COLOR_PING_BG)

        render.SetScissorRect(x, y, x + scissorWidth, y + h, true)
            WIMG_PING:Draw(0, 0, w, h, color)
        render.SetScissorRect(0, 0, 0, 0, false)

        if (panel.showLabel) then
            local label = tostring(panel.pingValue) .. 'ms'
            local bgW = onyx.ScaleWide(36)
            local bgH = onyx.ScaleTall(16)

            DisableClipping(true)
                local bx = w * .5 - bgW * .5
                local by = -bgH - onyx.ScaleTall(2)
                if (C and onyx.scoreboard.PaintLDBevelAll) then
                    onyx.scoreboard.PaintLDBevelAll(bx, by, bgW, bgH, (S and S(3)) or 3, COLOR_PING_LABEL_BG, C.border)
                else
                    draw.RoundedBox(4, bx, by, bgW, bgH, COLOR_PING_LABEL_BG)
                    surface.SetDrawColor(C and C.border or Color(255, 248, 240, 14))
                    surface.DrawOutlinedRect(bx, by, bgW, bgH, 1)
                end
                draw.SimpleText(label, FONT_PING, w * .5, -bgH * .5 - onyx.ScaleTall(2), COLOR_LOW_PING, 1, 1)
            DisableClipping(false)
        end
    end

    self.content = self:Add('onyx.Scoreboard.ColumnsRow')
    self.content:SetMouseInputEnabled(false)
    self.content:Dock(FILL)
    self.content:InitColumns()
end

function PANEL:GetPingLineCount(playerPing)
    -- calculations on how many lines

    local goodPing = 95
    local step = 50
    local maxLines = 4

    for index = 0, (maxLines - 1) do
        local lineCount = maxLines - index
        local iterPing = goodPing + (index * step)
        if (playerPing < iterPing) then
            return lineCount
        end
    end

    return 1
end

function PANEL:AddMuteButton(url)
    local button = self:Add('onyx.ImageButton')
    button.DoClick = function(panel)
        local ply = self:GetPlayer()
        if (IsValid(ply)) then
            ply:SetMuted(not ply:IsMuted())
            panel:Update()
        end
    end
    button.Update = function(panel)
        local ply = self:GetPlayer()
        if (IsValid(ply)) then
            local state = ply:IsMuted()
            panel:SetColor(state and COLOR_MUTED or color_white)
            panel.m_WebImage = (state and WIMG_MIC_MUTE or WIMG_MIC_COMMON)
        end
    end

    return button
end

function PANEL:Paint(w, h)
    local lineThickness = self.lineThickness or 1
    local category = self.category
    local rounded = true
    if (IsValid(category) and IsValid(category.canvas)) then
        rounded = category.canvas:GetTall() < 1
    end
    local isHovered = self:IsHovered()
    local color = isHovered and COLOR_HOVERED or COLOR_PRIMARY
    local showGradient = self.colorGradient and (onyx.scoreboard:GetOptionValue('colored_players') or onyx.scoreboard.IsTTT())

    if (C and onyx.scoreboard.PaintLDRow) then
        local stripe = self.stripeColor or C.red
        -- Flat fill + stripe; team gradient drawn across the full row below
        onyx.scoreboard.PaintLDRow(w, h, color, stripe, isHovered, nil)

        if (showGradient) then
            onyx.DrawMatGradient(0, 0, w, h, LEFT, self.colorGradient)
        end
    elseif (self.blur) then
        draw.RoundedBoxEx(8, 0, 0, w, h, ColorAlpha(color, 230), true, true, rounded, rounded)

        if (showGradient) then
            onyx.DrawMatGradient(0, 0, w, h, LEFT, self.colorGradient)
        end
    else
        draw.RoundedBoxEx(8, 0, 0, w, h, self.colorOutline, true, true, rounded, rounded)
        draw.RoundedBoxEx(8, lineThickness, lineThickness, w - lineThickness * 2, h - lineThickness * 2, color, true, true, rounded, rounded)

        if (showGradient) then
            local mask = rounded and self.maskAllRounded or self.maskExpanded
            if (mask) then
                onyx.DrawWithPolyMask(mask, function()
                    onyx.DrawMatGradient(0, 0, w, h, LEFT, self.colorGradient)
                end)
            else
                onyx.DrawMatGradient(0, 0, w, h, LEFT, self.colorGradient)
            end
        end
    end
end

function PANEL:PerformLayout(w, h)
    local padding = self.padding or onyx.ScaleTall(6)
    local paddingX = (self.paddingX or onyx.ScaleTall(5)) + 1
    local firstElementWidth = self.firstElementWidth or onyx.ScaleWide(175)
    local height = math.max(0, h - padding * 2)
    local avatarMargin = onyx.ScaleTall(5)
    local lineThickness = self.lineThickness or 1

    self:DockPadding(paddingX, padding, paddingX, padding)

    self.avatar:Dock(LEFT)
    self.avatar:SetWide(height)
    self.avatar:DockMargin(0, 0, avatarMargin, 0)

    self.lblName:Dock(LEFT)
    self.lblName:SetWide(math.max(0, firstElementWidth - height - avatarMargin))
    self.lblName:DockMargin(0, 0, self.paddingX or onyx.ScaleTall(5), 0)

    self.buttonMute:SetWide(height)
    self.buttonMute:Dock(RIGHT)
    self.buttonMute:DockMargin(self.paddingX, 0, 0, 0)

    self.pingIcon:SetWide(height)
    self.pingIcon:Dock(RIGHT)
    self.pingIcon:DockMargin(self.paddingX, 0, 0, 0)

    if (onyx.scoreboard:GetOptionValue('colored_players') or onyx.scoreboard.IsTTT()) then
        self.maskAllRounded = onyx.CalculateRoundedBox(8, lineThickness, lineThickness, w - lineThickness * 2, h - lineThickness * 2)
        self.maskExpanded = onyx.CalculateRoundedBoxEx(8, lineThickness, lineThickness, w - lineThickness * 2, h - lineThickness * 2, true, false, false, true)
    end
end

function PANEL:SetupPlayer(ply)
    local teamIndex = ply:Team()
    local teamColor = team.GetColor(teamIndex)

    if (onyx.scoreboard.IsTTT()) then
        teamColor = onyx.scoreboard.GetRoleColorTTT(ply)
    end

    local convertedColor = onyx.scoreboard.ConvertTeamColor(teamColor)
    local usergroup = ply:GetUserGroup()

    self:SetPlayer(ply)

    -- Full-row team gradient (original Onyx colored_players look)
    self.colorGradient = ColorAlpha(onyx.LerpColor(.5, teamColor, color_black), 40)
    self.stripeColor = Color(convertedColor.r, convertedColor.g, convertedColor.b, 255)
    self.rankData = onyx.scoreboard:GetRankData(usergroup)

    self.avatar.color = convertedColor
    self.avatar:SetPlayer(ply, 64)

    self.lblName:SetText(ply:Name())

    self.buttonMute:Update()

    self:UpdateColumnValues(self.rankData)
end

function PANEL:UpdateColumnValues()
    local ply = self:GetPlayer()
    if (not IsValid(ply)) then return end

    for index, data in ipairs(onyx.scoreboard:GetActiveColumns()) do
        local value = data.getValue(ply)
        local formatted = data.formatValue and data.formatValue(value) or value

        self.content:SetValue(index, formatted, value)

        if (data.getColor) then
            self.content:SetColor(index, data.getColor(ply))
        end

        if (data.buildFunc) then
            data.buildFunc(self.content.columns[index], ply)
        end
    end
end

function PANEL:Think()
    local ply = self:GetPlayer()
    if (IsValid(ply)) then
        local ping = ply:Ping()
        self.pingIcon.count = self:GetPingLineCount(ping)
        self.pingIcon.pingValue = ping
    end
end

onyx.gui.Register('onyx.Scoreboard.PlayerLine', PANEL)

--[[------------------------------
// ANCHOR Debug
--------------------------------]]
-- onyx.gui.Test('onyx.Scoreboard.Frame', .66, .66, function(self)
--     self:Center()
--     self:MakePopup()
-- end)
