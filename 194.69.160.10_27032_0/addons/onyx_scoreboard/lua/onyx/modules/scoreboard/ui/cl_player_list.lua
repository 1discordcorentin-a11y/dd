-- oink.industries
-- lua source: addons/onyx_scoreboard/lua/onyx/modules/scoreboard/ui/cl_player_list.lua
--[[

Author: tochnonement
Email: tochnonement@gmail.com

02/03/2024

--]]

local LD = onyx.scoreboard.LD
local C = LD and LD.C

local COLOR_PRIMARY = C and Color(C.card.r, C.card.g, C.card.b) or onyx:Config('colors.primary')
local COLOR_SECONDARY = C and Color(C.raised.r, C.raised.g, C.raised.b) or onyx:Config('colors.secondary')
local COLOR_TERTIARY = C and Color(40, 40, 40) or onyx:Config('colors.tertiary')
local COLOR_ACCENT = C and Color(C.red.r, C.red.g, C.red.b) or onyx:Config('colors.accent')
local COLOR_GRAY = C and Color(C.muted.r, C.muted.g, C.muted.b) or Color(149, 149, 149)
local COLOR_GRAY_LIGHT = C and Color(C.text.r, C.text.g, C.text.b) or Color(198, 198, 198)

local WIMG_ARROW = onyx.wimg.Simple('onyx_scoreboard/arrow_right.png', 'smooth mips')
local MAT_CAT_ARROW = Material('onyx_framework/wing.png', 'smooth mips')

local function parseString(str)
    return onyx.utf8.lower(str)
end

local function processSearch(prompt, parentList)
    local prompt = string.lower(prompt):Trim()
    local categories = parentList:GetItems()

    for _, category in ipairs(categories) do
        if (category.ClassName ~= 'onyx.Category') then continue end

        for _, panel in ipairs(category:GetItems()) do
            local line = panel.button:GetChild(0)
            local name = line.parsedName
            local steamID32 = line.steamID32

            if (string.find(name, prompt, nil, true) or steamID32 == prompt or (prompt == '^' and line.isLocalPlayer)) then
                panel:Show()
                category:SetExpanded(true)
            else
                panel:Hide()
            end
        end

        category:Update()
    end
end

--[[------------------------------
// PANEL
--------------------------------]]
local PANEL = {}

function PANEL:Init()
    local toolbarPadding = onyx.ScaleTall(5)
    local elementSpace = onyx.ScaleTall(10)
    local playerLineHeight = onyx.ScaleTall(34)
    local playerLinePadding = onyx.ScaleTall(6)
    local playerLineRealHeight = playerLineHeight - playerLinePadding * 2

    self.toolbarPadding = toolbarPadding
    self.playerLineHeight = playerLineHeight
    self.playerLinePadding = playerLinePadding

    self.toolbar = self:Add('Panel')
    self.toolbar.Paint = function(panel, w, h)
        if (C and onyx.scoreboard.PaintLDBevelAll) then
            local cut = (LD and LD.S and LD.S(6)) or 6
            onyx.scoreboard.PaintLDBevelAll(0, 0, w, h, cut, C.raised, C.border)
        elseif (onyx.scoreboard.PaintLDCard) then
            onyx.scoreboard.PaintLDCard(w, h, COLOR_SECONDARY, 6)
        else
            draw.RoundedBox(8, 0, 0, w, h, COLOR_SECONDARY)
        end
    end
    self.toolbar.PerformLayout = function(panel, w, h)
        local contentMarginLeft = toolbarPadding * 3 + playerLineRealHeight * 2
        local scroll = self.list.scroll

        if (scroll:IsVisible()) then
            contentMarginLeft = contentMarginLeft + scroll:GetWide() + select(1, scroll:GetDockMargin())
        end

        panel:DockPadding(toolbarPadding, toolbarPadding, contentMarginLeft, toolbarPadding)
        panel:DockMargin(0, 0, 0, elementSpace)
    end

    self.search = self.toolbar:Add('onyx.TextEntry')
    self.search:SetPlaceholderText(onyx.lang:Get('scoreboard_search'))
    self.search:SetPlaceholderIcon('onyx_scoreboard/loop.png', 'smooth mips')
    self.search:SetUpdateOnType(true)
    self.search:Dock(LEFT)
    self.search:SetWide(onyx.ScaleWide(175))
    self.search:SetCursor('beam')
    self.search.OnValueChange = function(panel, value)
        processSearch(value, self.list)
    end

    self.search.textEntry:SetTabbingDisabled(true)
    self.search.textEntry:SetMouseInputEnabled(false) -- this one is required to get access to parent, which triggers SetKeyboardInputEnabled on parent
    self.search.OnMousePressed = function(panel)
        onyx.scoreboard.Frame:SetKeyboardInputEnabled(true)
        onyx.scoreboard.Frame:ShowCloseButton(true)
        onyx.scoreboard.Frame.closeDisabled = true

        panel.textEntry:SetMouseInputEnabled(true)
        panel.textEntry:RequestFocus()
    end

    self.columns = self.toolbar:Add('onyx.Scoreboard.ColumnsRow')
    self.columns:Dock(FILL)
    self.columns:DockMargin(toolbarPadding, 0, 0, 0)
    self.columns:SetFont((LD and LD.font and LD.font.cap) or onyx.Font('Comfortaa Bold@16'))
    self.columns:SetHeader(true)
    self.columns:InitColumns()

    self:AddSorting(self.columns)

    self.list = self:Add('onyx.ScrollPanel')
    self.list:SetSpace(onyx.ScaleTall(1))
    self.list.canvas:On('OnContainerTallUpdated', function()
        self.toolbar:InvalidateLayout()
    end)

    self.players = {}
    self:LoadPlayers()
end

function PANEL:PerformLayout(w, h)
    self.toolbar:Dock(TOP)
    self.toolbar:SetTall(onyx.ScaleTall(35))

    self.list:Dock(FILL)
end

do
    function PANEL:FetchCategory(ply)
        if (DarkRP and onyx.scoreboard:GetOptionValue('group_teams')) then
            local jobData = RPExtraTeams[ply:Team()]
            if (jobData) then
                return jobData.category
            end
        end

        if (onyx.scoreboard.IsTTT()) then
            local _, name, color = onyx.scoreboard.GetTeamTTT(ply)
            return name, color
        end

        return team.GetName(ply:Team()), team.GetColor(ply:Team())
    end
end

function PANEL:LoadPlayers()
    local categories = {}
    local players = {}

    -- add players
    for _, ply in ipairs(player.GetAll()) do
        local bShouldHide = hook.Run('onyx.scoreboard.ShouldHidePlayer', ply) -- for possible custom integrations
        if (bShouldHide ~= true) then
            table.insert(players, ply)
        end
    end

    -- default sorting
    table.sort(players, function(a, b)
        return a:Team() < b:Team()
    end)

    for _, ply in ipairs(players) do
        local catName, catColor = self:FetchCategory(ply)
        local foundIndex

        for index, category in ipairs(categories) do
            if (category.name == catName) then
                foundIndex = index
                break
            end
        end

        if (not foundIndex) then
            local panel = self:AddCategory(onyx.utf8.upper(catName), catColor) -- utf-8 support

            foundIndex = table.insert(categories, {
                panel = panel,
                name = catName,
                color = catColor, -- might be nil
                players = {}
            })
        end

        table.insert(categories[foundIndex].players, ply)
    end

    self.queue = {}
    for _, category in ipairs(categories) do
        for _, ply in ipairs(category.players) do
            table.insert(self.queue, {
                category = category.panel,
                ply = ply
            })
        end
    end
end

function PANEL:Think()
    local queue = self.queue
    if (queue) then
        local object = queue[1]
        if (object) then
            local ply = object.ply
            local cat = object.category

            table.remove(queue, 1)

            if (IsValid(ply)) then
                self:AddPlayer(ply, cat)
                cat:Update()
            end
        end
    end
end

function PANEL:AddSorting(panel)
    for index, column in ipairs(panel.columns) do
        panel:SetClickFunc(index, function()
            self:SortByColumn(index, column)
        end)

        column.arrowAngle = 0
        column.PaintOver = function(panel, w, h)
            if (not panel.active) then return end

            local text = panel:GetText()
            local xOffset = -ScreenScale(3)
            local size = math.min(h, onyx.ScaleTall(12))
            local xPosOverride

            if (text ~= '') then
                local textW = panel:GetContentSize()
                if (panel.TextLeft) then
                    xPosOverride = textW + size * .5 - xOffset
                else
                    xOffset = xOffset - textW * .5
                end
            else
                xOffset = xOffset - size * .5
            end

            local targetAngle = panel.ascending and 90 or -90
            column.arrowAngle = Lerp(FrameTime() * 16, column.arrowAngle, targetAngle)

            DisableClipping(true)
                WIMG_ARROW:DrawRotated(xPosOverride or (w * .5 + xOffset - size * .5), h * .5, size, size, column.arrowAngle)
            DisableClipping(false)
        end
    end
end

function PANEL:SortByColumn(index, column)
    local oldColumn = self.currentColumn
    local data = column.data
    local resorted = {}

    if (IsValid(oldColumn)) then
        oldColumn:SetTextColor(COLOR_GRAY)
        oldColumn.hoverBlocked = false
        oldColumn.active = false
    end

    column.hoverBlocked = true
    column.ascending = not column.ascending
    column.active = true
    column:SetTextColor(COLOR_ACCENT)

    self.currentColumn = column

    -- sort
    table.sort(self.players, function(aPlayer, bPlayer)
        local aColumn = aPlayer.content.columns[index]
        local bColumn = bPlayer.content.columns[index]

        local aValue = aColumn.Value
        local bValue = bColumn.Value

        if (column.ascending) then
            return aValue > bValue
        else
            return aValue < bValue
        end
    end)

    -- rearrange elements
    for index, playerLine in ipairs(self.players) do
        local parent = playerLine.category
        local parentCategory = parent:GetParent():GetParent()

        parent:SetZPos(index)

        if (not resorted[parentCategory]) then
            parentCategory:SetZPos(index)
            parentCategory:SetAlpha(0)
            parentCategory:AlphaTo(255, .1)

            resorted[parentCategory] = index
        end
    end

    self.list:InvalidateLayout()
end

function PANEL:AddPlayer(ply, parentCategory)
    if (not IsValid(ply)) then return end

    -- create fake category
    local cat = parentCategory:Add('onyx.Category')
    cat:SetCategoryHeight(self.playerLineHeight)
    cat:SetTall(cat:GetCategoryHeight())
    cat:SetInset(onyx.ScaleTall(10))
    cat:SetSpace(0)
    cat:DockMargin(0, 0, 0, onyx.ScaleTall(2.5))
    cat:Dock(TOP)

    -- keep size up to date
    cat:InjectEventHandler('PerformLayout')
    cat:On('PerformLayout', function(panel)
        if (panel.onyxAnims and panel.onyxAnims[1]) then -- fixes unpleasant view glitch
            parentCategory:Update()
        end
    end)

    -- reset inside
    cat.button:Clear()
    cat.button.Paint = nil
    cat.button:DockPadding(0, 0, 0, 0)

    cat.canvas:SetTall(0)
    cat.canvas.Paint = function(panel, w, h)
        -- Expanded inspector: flat inset under the row (no second heavy card)
        if (C) then
            surface.SetDrawColor(C.void)
            surface.DrawRect(0, 0, w, h)
            surface.SetDrawColor(C.border)
            surface.DrawRect(0, 0, w, 1)
        else
            draw.RoundedBoxEx(6, 0, 0, w, h, onyx.LerpColor(.025, COLOR_PRIMARY, color_black), false, false, true, true)
        end
    end

    local profile = cat:Add('onyx.scoreboard.PlayerInspector')
    profile:Dock(TOP)
    profile:SetupPlayer(ply)

    -- create actual playerLine
    local playerLine = cat.button:Add('onyx.Scoreboard.PlayerLine')

    -- Layout / category links BEFORE SetupPlayer (Paint/PerformLayout can run early)
    playerLine.firstElementWidth = self.search:GetWide()
    playerLine.paddingX = self.toolbarPadding
    playerLine.padding = self.playerLinePadding
    playerLine.category = cat
    playerLine.list = self.list

    playerLine:SetupPlayer(ply)
    playerLine:Dock(FILL)
    playerLine:Import('click')
    playerLine.DoClick = function()
        cat.button:DoClick()
    end
    playerLine.DoRightClick = function(panel)
        -- Quick actions only when the row is collapsed
        if (cat:GetExpanded()) then return end

        local target = panel:GetPlayer()
        if (IsValid(target)) then
            onyx.scoreboard.OpenQuickActions(target, panel)
        end
    end

    -- for search
    playerLine.parsedName = parseString(ply:Name())
    playerLine.steamID32 = parseString(ply:SteamID())
    playerLine.isLocalPlayer = LocalPlayer() == ply

    table.insert(self.players, playerLine)
end

function PANEL:AddCategory(name, color)
    local cat = self.list:Add('onyx.Category')
    cat:Dock(TOP)
    cat:SetTitle(onyx.utf8.upper(name))
    cat:SetSpace(onyx.ScaleTall(4))
    cat:SetInset(0)
    cat:SetTextMargin(self.toolbarPadding + 2)
    cat:DockMargin(0, 0, 0, onyx.ScaleTall(6))
    cat:SetCategoryHeight(onyx.ScaleTall(28))

    cat:SetExpanded(true)
    cat:UpdateInTick()

    -- LD category chip: bevel + optional dept stripe (job category color)
    if (C and LDUI and IsValid(cat.button)) then
        local stripe = color
        cat.button.Paint = function(p, w, h)
            local cut = (LD and LD.S and LD.S(5)) or 5
            if (onyx.scoreboard.PaintLDBevelAll) then
                onyx.scoreboard.PaintLDBevelAll(0, 0, w, h, cut, C.inset, C.border)
            else
                LDUI.PaintBevel(0, 0, w, h, cut, C.inset, C.border)
            end

            if (stripe) then
                surface.SetDrawColor(stripe.r, stripe.g, stripe.b, 255)
                surface.DrawRect(0, cut, (LD and LD.S and LD.S(3)) or 3, math.max(0, h - cut * 2))
            end

            local font = (LD and LD.font and LD.font.cap) or onyx.Font('Comfortaa Bold@16')
            local pad = (LD and LD.S and LD.S(12)) or 12
            local textX = pad + (stripe and ((LD and LD.S and LD.S(4)) or 4) or 0)
            draw.SimpleText(cat:GetTitle(), font, textX, h * .5, C.text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)

            local sz = math.floor(h * .33)
            surface.SetDrawColor(C.text)
            surface.SetMaterial(MAT_CAT_ARROW)
            surface.DrawTexturedRectRotated(w - h * .5, h * .5, sz, sz, cat.m_iArrowAngle or 90)
        end
        cat.button.PaintOver = nil
    elseif (color) then
        cat.button.PaintOver = function(panel, w, h)
            local x, y = panel:LocalToScreen(0, 0)
            local lineWidth = 2

            render.SetScissorRect(x, y, x + lineWidth, y + h, true)
                draw.RoundedBox(8, 0, 0, w, h, color)
            render.SetScissorRect(0, 0, 0, 0, false)
        end
    end

    return cat
end

onyx.gui.Register('onyx.Scoreboard.PlayerList', PANEL)

--[[------------------------------
--//ANCHOR onyx.scoreboard.PlayerInspector
--------------------------------]]
local COLOR_GOLD = C and Color(C.gold.r, C.gold.g, C.gold.b) or Color(255, 224, 101)
local COLOR_FRIEND = C and Color(C.ok.r, C.ok.g, C.ok.b) or Color(134, 249, 124)
local wimgCopy = onyx.wimg.Simple('onyx_scoreboard/copy.png', 'smooth mips')

local function setTextColor(label, color)
    label.colorIdle = color
    label:SetTextColor(color)
end

local PANEL = {}

AccessorFunc(PANEL, 'm_ePlayer', 'Player')

function PANEL:Init()
    self.buttonHeight = onyx.ScaleTall(20)

    local avatarOutline = 2
    local avatarRoundness = 16

    self._avatar = self:Add('Panel')
    self._avatar.PerformLayout = function(panel, w, h)
        local size = math.min(h, self._avatar:GetWide()) - avatarOutline * 2

        self.avatar:SetSize(size, size)
        self.avatar:Center()

        local x, y = self.avatar:GetPos()

        panel.poly = onyx.CalculateRoundedBox(avatarRoundness, x, y, size, size)
    end
    self._avatar.Paint = function(panel, w, h)
        local x, y = self.avatar:GetPos()
        local size = self.avatar:GetWide() + avatarOutline * 2

        draw.RoundedBox(avatarRoundness, x - avatarOutline, y - avatarOutline, size, size, color_white)

        onyx.DrawWithPolyMask(panel.poly, function()
            self.avatar:PaintManual()
        end)
    end

    self.avatar = self._avatar:Add('AvatarImage')
    self.avatar:SetPaintedManually(true)

    self.buttons = self:Add('onyx.Grid')
    self.buttons:SetColumnCount(3)
    self.buttons:SetSpace(onyx.ScaleTall(5))

    self.info = self:Add('Panel')

    for _, buttonTable in ipairs(onyx.scoreboard.Buttons) do
        local getVisible = buttonTable.getVisible

        if (getVisible and getVisible(LocalPlayer()) == false) then continue end

        self:AddButton(onyx.lang:Get('scoreboard_btn_' .. buttonTable.name), function()
            local ply = self:GetPlayer()
            if (IsValid(ply)) then
                buttonTable.callback(ply)
            end
        end, buttonTable.icon)
    end

    self.labels = {}
    self:AddLabel('name', 'Name')
    self:AddLabel('rank', 'Rank')
    self:AddLabel('steamid32', 'SteamID32')
    self:AddLabel('steamid64', 'SteamID64')

    self:UpdateHeight()
end

function PANEL:UpdateHeight()
    local infoHeight = 0

    -- this one should be pairs
    for _, label in pairs(self.labels) do
        infoHeight = infoHeight + label:GetParent():GetTall()
    end

    self:SetTall(math.max(self.buttons:GetContentHeight(), infoHeight))
end

function PANEL:PerformLayout(w, h)
    self._avatar:Dock(LEFT)
    self._avatar:SetWide(h * .75)
    self._avatar:DockMargin(0, 0, onyx.ScaleTall(10), 0)

    self.buttons:SetWide(w * .5)
    self.buttons:Dock(RIGHT)

    self.info:Dock(FILL)
end

function PANEL:SetupPlayer(ply)
    local yourself = ply == LocalPlayer()
    local name = ply:Name()
    local formattedName = name

    self.avatar:SetPlayer(ply, 128)

    if (yourself) then
        formattedName = formattedName .. ' (' .. onyx.lang:Get('you') .. ')'
        setTextColor(self.labels.name, COLOR_GOLD)
    elseif (ply:GetFriendStatus() == 'friend') then
        formattedName = formattedName .. ' (' .. onyx.lang:Get('friend') .. ')'
        setTextColor(self.labels.name, COLOR_FRIEND)
    end

    self:SetPlayer(ply)

    self:SetLabelValue('name', formattedName, name)
    self:SetLabelValue('rank', ply:GetUserGroup())
    self:SetLabelValue('steamid32', ply:SteamID())
    self:SetLabelValue('steamid64', ply:SteamID64())
end

function PANEL:SetLabelValue(id, value, rawValue)
    self.labels[id]:SetText(value)
    self.labels[id]:SizeToContentsX()
    self.labels[id].Value = rawValue or value
end

function PANEL:AddLabel(id, title)
    local row = self.info:Add('Panel')
    row:SetTall(onyx.ScaleTall(20))
    row:Dock(TOP)
    row:DockMargin(0, 0, 0, 0)

    local lblTitle = row:Add('onyx.Label')
    lblTitle:SetText(title .. ': ')
    lblTitle:SetTextColor(COLOR_GRAY_LIGHT)
    lblTitle:Dock(LEFT)
    lblTitle:SizeToContentsX()
    lblTitle:SetContentAlignment(7)

    local lblValue = row:Add('onyx.Label')
    lblValue:SetText('Example')
    lblValue:SetContentAlignment(7)
    lblValue:Dock(LEFT)
    lblValue:Font('Comfortaa Bold@16')
    lblValue:SizeToContentsX()
    lblValue:Import('click')
    lblValue.Value = 'Example'
    setTextColor(lblValue, color_white)
    lblValue.Think = function(panel)
        panel:SetTextColor(panel:IsHovered() and COLOR_ACCENT or panel.colorIdle)
    end
    lblValue.Paint =function(panel, w, h)
        if (not panel:IsHovered()) then return end

        local size = h * .66
        local space = onyx.ScaleTall(5)
        DisableClipping(true)
            wimgCopy:Draw(w + space, h * .5 - size * .5, size, size, COLOR_ACCENT)
        DisableClipping(false)
    end
    lblValue.DoClick = function(panel)
        SetClipboardText(panel.Value)
        notification.AddLegacy(onyx.lang:Get('copied_clipboard'), 0, 5)
    end

    self.labels[id] = lblValue
end

--- Create an inspector action button (optional icon + hover scale).
-- @param text string Button label
-- @param func function Click callback
-- @param iconPath string|nil Material path for icon
-- @return Panel Button
function PANEL:AddButton(text, func, iconPath)
    local button = self.buttons:Add('onyx.Button')
    local font = (LD and LD.font and LD.font.body) or onyx.Font('Comfortaa SemiBold@16')
    local icon
    local r = 4

    if (iconPath) then
        icon = onyx.wimg.Simple(iconPath, 'smooth mips')
    end

    button:SetText('')
    button:SetTall(onyx.ScaleTall(25))
    button:SetColorIdle(COLOR_SECONDARY)
    button:SetColorHover(COLOR_TERTIARY)
    button:AddHoverSound()
    button:AddClickEffect()
    button.iconScale = 1
    button.Paint = function(panel, w, h)
        if (C and onyx.scoreboard.PaintLDBevelAll) then
            local cut = (LD and LD.S and LD.S(4)) or 4
            local border = panel:IsHovered() and C.borderHover or C.border
            onyx.scoreboard.PaintLDBevelAll(0, 0, w, h, cut, panel.backgroundColor, border)
        else
            draw.RoundedBox(r, 0, 0, w, h, panel.backgroundColor)
            if (C) then
                surface.SetDrawColor(panel:IsHovered() and C.borderHover or C.border)
                surface.DrawOutlinedRect(0, 0, w, h, 1)
            end
        end

        local textColor = panel:IsHovered() and (C and C.text or color_white) or COLOR_GRAY_LIGHT
        local iconSize = math.floor(h * .5)
        local space = onyx.ScaleWide(5)

        surface.SetFont(font)
        local textW = surface.GetTextSize(text)
        local totalW = textW
        if (icon) then
            totalW = totalW + iconSize + space
        end

        local x = w * .5 - totalW * .5
        if (icon) then
            local drawSize = iconSize * panel.iconScale
            icon:Draw(x + iconSize * .5 - drawSize * .5, h * .5 - drawSize * .5, drawSize, drawSize, textColor)
            x = x + iconSize + space
        end

        draw.SimpleText(text, font, x, h * .5, textColor, 0, 1)
    end
    button:On('OnCursorEntered', function(panel)
        onyx.anim.Create(panel, .12, {
            index = 50,
            target = { iconScale = 1.15 }
        })
    end)
    button:On('OnCursorExited', function(panel)
        onyx.anim.Create(panel, .12, {
            index = 50,
            target = { iconScale = 1 }
        })
    end)
    button.DoClick = func

    self.buttons:AddItem(button)
end

onyx.gui.Register('onyx.scoreboard.PlayerInspector', PANEL)

--[[------------------------------
// ANCHOR Debug
--------------------------------]]
-- onyx.gui.Test('onyx.Scoreboard.Frame', .6, .6, function(self)
--     onyx.scoreboard.Frame = self
--     self:Center()
--     self:MakePopup()
-- end)
