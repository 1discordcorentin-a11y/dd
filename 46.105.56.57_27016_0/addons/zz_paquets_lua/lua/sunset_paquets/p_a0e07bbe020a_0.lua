-- oink.industries
-- lua source: addons/zz_paquets_lua/lua/sunset_paquets/p_a0e07bbe020a.lua
local A = SunsetPaquets and SunsetPaquets.Ajouter if not A then return end
A("addons/gms_ashop/lua/","ashop/code/ui/panels_actions/cl_currency.lua",[=[
//ashop.registerUserParameter
local normalColor = ashop.GetColor('Grad1_1')
local white = ashop.GetColor('White')
local sOn = ashop.GetColor('StateOn')
local w50 = ashop.GetColor('White25')

local function drawInterior(editor, key, value, parent)
    local buttonH = ashop.GetSize(50)
    local marginVertical = ashop.GetSize(20)

    local p = vgui.Create('EditablePanel', editor)
    p:SetSize(ashop.GetSize(350), buttonH*3 + marginVertical*2)

    local exchangeType = vgui.Create('EditablePanel', p)
    exchangeType:Dock(TOP)
    exchangeType:SetTall(buttonH)

    local lbl = vgui.Create('DLabel', exchangeType)
    lbl:Dock(FILL)
    lbl:SetFont('ashop_16')
    lbl:DockMargin(marginVertical/2, 0, 0, 0)
    lbl:SetTextColor(white)
    lbl:SetText(parent:GetText())

    local firstCurrency = value.currencyName
    local secondCurrency = value.toPremium and ashop.L('ACoinsPremium') or ashop.L('ACoinsClassic')

    if !value.toCoins then
        local temp = secondCurrency
        secondCurrency = firstCurrency
        firstCurrency = temp
    end
    
    function exchangeType:Paint(w, h)
        draw.RoundedBox(ashop.Config.round, 0, 0, w, h, normalColor)
        DisableClipping(true)
        draw.SimpleText(ashop.L('ExchangeType'), "ashop_14", marginVertical/2, 0, w50, 0, 1)
        DisableClipping(false)
    end

    local amounts = vgui.Create('EditablePanel', p)
    amounts:Dock(TOP)
    amounts:SetTall(buttonH)
    amounts:DockMargin(0, marginVertical, 0, marginVertical)

    local tradeTo = vgui.Create('EditablePanel', amounts)
    tradeTo:Dock(RIGHT)
    tradeTo:SetTall(buttonH)
    tradeTo:SetWide(p:GetWide()/5*2)

    local tradeToAmount = vgui.Create('DLabel', tradeTo)
    tradeToAmount:Dock(FILL)
    tradeToAmount:SetFont('ashop_16')
    tradeToAmount:DockMargin(marginVertical/2, 0, 0, 0)
    tradeToAmount:SetTextColor(white)
    tradeToAmount:SetText(0)
    
    function tradeTo:Paint(w, h)
        draw.RoundedBox(ashop.Config.round, 0, 0, w, h, normalColor)
        DisableClipping(true)
        draw.SimpleText(secondCurrency, "ashop_14", marginVertical/2, 0, w50, 0, 1)
        DisableClipping(false)
    end

    local tradeFrom = vgui.Create('EditablePanel', amounts)
    tradeFrom:Dock(LEFT)
    tradeFrom:SetTall(buttonH)
    tradeFrom:SetWide(p:GetWide()/5*2)

    local tradeFromAmount = vgui.Create('DTextEntry', tradeFrom)
    tradeFromAmount:Dock(FILL)
    tradeFromAmount:SetFont('ashop_16')
    tradeFromAmount:DockMargin(marginVertical/2, 0, 0, 0)
    tradeFromAmount:SetTextColor(white)
    tradeFromAmount:SetText(0)
    tradeFromAmount:SetNumeric(true)
    tradeFromAmount:SetPaintBackground(false)
    tradeFromAmount:SetDrawLanguageID(false)
    tradeFromAmount:SetDrawLanguageIDAtLeft(false)

    function tradeFromAmount:OnChange()
        local n = tonumber(tradeFromAmount:GetText())

        if n then
            tradeToAmount:SetText(n * value.convertRate)
        end
    end
    
    function tradeFrom:Paint(w, h)
        draw.RoundedBox(ashop.Config.round, 0, 0, w, h, normalColor)
        DisableClipping(true)
        draw.SimpleText(firstCurrency, "ashop_14", marginVertical/2, 0, w50, 0, 1)
        DisableClipping(false)
    end

    local tradeIcon = vgui.Create('DLabel', amounts)
    tradeIcon:Dock(FILL)
    tradeIcon:SetFont('ashop_icon_20')
    tradeIcon:SetText('\'')
    tradeIcon:SetTextColor(white)
    tradeIcon:SetContentAlignment(5)

    local trade = vgui.Create('DButton', p)
    trade:Dock(TOP)
    trade:SetTall(buttonH)
    trade:SetFont('ashop_18')
    trade:SetTextColor(white)
    trade:SetText(ashop.L('Trade'))

    function trade:Paint(w, h)
        draw.RoundedBox(ashop.Config.round, 0, 0, w, h, sOn)
    end

    local lp = LocalPlayer()
    function trade:DoClick()
        local amt = tonumber(tradeFromAmount:GetText())

        if !amt or amt <= 0 or amt > 2^32 or amt * value.convertRate > 2^32 then return end

        local currency = ashop.currencies.list[value.currencyName]

        if value.toCoins then
            if currency.getMoney(lp) < amt then
                ashop.DermaNotify(ashop.L('NotEnoughMoney'), NOTIFY_ERROR, 3)
                return
            end
        elseif !lp:ashopMoneyAfford(amt, isPremium) then
            ashop.DermaNotify(ashop.L('NotEnoughMoney'), NOTIFY_ERROR, 3)
            return
        end

        net.Start('ashop_ExecuteTrade')
            net.WriteUInt(key, 10)
            net.WriteUInt(amt, 32)
        net.SendToServer()
    end

    p:Center()
end

ashop.registerUserParameter(ashop.L('Currencies'), drawInterior, function()
    local o = {}

    for k, v in pairs(ashop.currencies.trades) do
        // Changer le nom
        local name
        local currencyName = v.currencyName

        if v.toCoins then
            name = currencyName .. " > " .. "Coins"
        else
            name = "Coins" .. " > " .. currencyName
        end

        table.insert(o, {name, k, v})
    end

    return o
end, interior)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_actions/cl_logs.lua",[=[
local defaultAvatarMat = Material("vgui/avatar_default")

local function drawInterior(editor, key, value, parent)
    local marginVertical = ashop.GetSize(20)
    local tH = draw.GetFontHeight('ashop_16')
    local stateOn = ashop.GetColor('stateOn')
    local clrSeparator = ashop.GetColor('Separator')
    local sep = ashop.GetColor('Separator', 125)
    local round = ashop.Config.round
    local m = ashop.GetSize(16)
    local logHeaderBg = ashop.GetColor('StateOff')
    local logContainerBgR, logContainerBgG, logContainerBgB = ashop.GetColor('Grad2_0'):Unpack()
    local logRowBgR, logRowBgG, logRowBgB = ashop.GetColor('Grad1_1'):Unpack()
    local currentPage, pageCount = 0
    local white = ashop.GetColor('White')

    local txtEntryContainer = vgui.Create('DPanel', editor)
    txtEntryContainer:Dock(TOP)
    txtEntryContainer:SetTall(tH * 2)
    txtEntryContainer:DockPadding(0, tH*0.25, m, tH*0.25)

    function txtEntryContainer:Paint(w, h)  end

    local search = vgui.Create('DButton', txtEntryContainer)
    search:Dock(RIGHT)
    search:SetText(ashop.L('Search'))
    search:SetFont('ashop_16')
    search:SetWide(search:GetContentSize() + marginVertical)
    search:SetTextColor(white)
    search:DockMargin(tH*0.25, 0, 0, 0)

    function search:Paint(w, h)
        draw.RoundedBox(round/2, 0, h/4, w, h/4*2, self:IsHovered() and stateOn or clrSeparator)
    end

    local p = vgui.Create('EditablePanel', editor)
    p:Dock(TOP)
    p:SetTall(1)

    local sepR, sepG, sepB = sep:Unpack()
    function p:Paint(w, h)
        surface.SetDrawColor(sepR, sepG, sepB)
        surface.DrawLine(m/2, 0, w - m/2, 0)
    end

    local idContainer = vgui.Create('AShop_Entry', txtEntryContainer)
    idContainer:Dock(TOP)
    idContainer:SetTall(0)

    idContainer:SetInput('SteamID64', TYPE_STRING, '76561198261775705', {
        hideSave = true
    })

    local typeSearch = vgui.Create('AShop_Entry', editor)
    typeSearch:Dock(TOP)
    typeSearch:SetTall(0)

    function idContainer:Paint() end

    local a = {
        {"Nothing", 0}
    }

    for k, v in pairs(ashop.Logs.IDs) do
        table.insert(a, {ashop.L('Log_' .. v), v})
    end

    typeSearch:SetInput('Type', 'SELECT', nil, {
        selects = a,
        hideSave = true,
        default = 0
    })

    txtEntryContainer:SizeToChildren(false, true)
    function typeSearch:Paint() end

    function search:DoClick()
        currentPage = 0

        net.Start('ashop_logs')
            net.WriteUInt(currentPage, 16)

            net.WriteBool(idContainer.currentValue)
            if idContainer.currentValue then
                net.WriteString(idContainer.currentValue)
            end

            local val = typeSearch.currentValue != 0 and typeSearch.currentValue or nil
            net.WriteBool(val)
            if val then
                net.WriteUInt(val, 7)
            end
        net.SendToServer()
    end

    local logContainer = vgui.Create('EditablePanel', editor)
    logContainer:Dock(FILL)
    logContainer:DockMargin(m/2 + tH*0.25, 0, m/2, 0)

    // Header
    local logHeader = vgui.Create('EditablePanel', logContainer)
    logHeader:Dock(TOP)
    logHeader:SetTall(tH * 2)
    logHeader:DockPadding(m, 0, m, 0)

    function logHeader:Paint(w, h)
        draw.RoundedBoxEx(ashop.Config.round, 0, 0, w, h, logHeaderBg, true, true, false, false)
    end

    surface.SetFont('ashop_16')

    local logHeaderDate = vgui.Create('DLabel', logHeader)
    logHeaderDate:SetText(ashop.L('Date'))
    logHeaderDate:Dock(RIGHT)
    logHeaderDate:SetFont('ashop_16')
    logHeaderDate:SetWide(surface.GetTextSize("99:99:99 - 99/99/9999"))
    logHeaderDate:SetTextColor(color_white)

    local logHeaderDataLog = vgui.Create('DLabel', logHeader)
    logHeaderDataLog:SetText(ashop.L('Logs'))
    logHeaderDataLog:Dock(FILL)
    logHeaderDataLog:SetFont('ashop_16')
    logHeaderDataLog:SetTextColor(color_white)

    local logPages = vgui.Create('EditablePanel', logContainer)
    logPages:Dock(BOTTOM)
    logPages:SetTall(logHeader:GetTall())

    function logPages:Paint(w, h)
        draw.RoundedBoxEx(ashop.Config.round, 0, 0, w, h, logHeaderBg, false, false, true, true)
    end

    function logPages:Refresh(n)
        logPages:Clear()
        local nbOfPages = math.floor(n / ashop.Logs.CountPerPage)

        local p = vgui.Create('EditablePanel', logPages)
        p:SetWide(0)

        local function subSearch()
            net.Start('ashop_logs')
                net.WriteUInt(currentPage, 16)

                net.WriteBool(idContainer.currentValue)
                if idContainer.currentValue then
                    net.WriteString(idContainer.currentValue)
                end

                local val = typeSearch.currentValue != 0 and typeSearch.currentValue or nil
                net.WriteBool(val)
                if val then
                    net.WriteUInt(val, 7)
                end
            net.SendToServer()
        end

        if (currentPage - 2) > 0 then
            local but = vgui.Create('DButton', p)
            but:Dock(LEFT)
            but:SetText("0")
            but:SetFont('ashop_16')
            but:SetWide(logPages:GetTall())
            but:SetTextColor(color_white)
            but:SetPaintBackground(false)
            p:SetWide(but:GetWide() + p:GetWide())

            function but:DoClick()
                currentPage = 0
                subSearch()
            end

            if (currentPage - 3) > 0 then
                local sep = vgui.Create('DButton', p)
                sep:SetTextColor(color_white)
                sep:Dock(LEFT)
                sep:SetText("...")
                sep:SetFont("ashop_16")
                sep:SetWide(sep:GetContentSize())
                sep:SetPaintBackground(false)
                p:SetWide(sep:GetWide() + p:GetWide())

                function sep:DoClick()
                    currentPage = math.floor(currentPage / 2)
                    subSearch()
                end
            end
        end

        for i=-2 + currentPage, 2 + currentPage do
            if i < 0 or i > nbOfPages then continue end

            local but = vgui.Create('DButton', p)
            but:Dock(LEFT)
            but:SetText(i)
            but:SetFont('ashop_16')
            but:SetWide(logPages:GetTall())
            but:SetTextColor(color_white)
            but:SetPaintBackground(false)
            p:SetWide(but:GetWide() + p:GetWide())

            function but:DoClick()
                currentPage = i
                subSearch()
            end
        end

        if 2 + currentPage < nbOfPages then
            if 3 + currentPage < nbOfPages then
                local sep = vgui.Create('DButton', p)
                sep:SetTextColor(color_white)
                sep:Dock(LEFT)
                sep:SetText("...")
                sep:SetFont("ashop_16")
                sep:SetWide(sep:GetContentSize())
                sep:SetPaintBackground(false)
                p:SetWide(sep:GetWide() + p:GetWide())

                function sep:DoClick()
                    currentPage = math.floor((nbOfPages - currentPage) / 2) + currentPage
                    subSearch()
                end
            end

            local but = vgui.Create('DButton', p)
            but:Dock(LEFT)
            but:SetText(nbOfPages)
            but:SetFont('ashop_16')
            but:SetWide(logPages:GetTall())
            but:SetTextColor(color_white)
            but:SetPaintBackground(false)
            p:SetWide(but:GetWide() + p:GetWide())

            function but:DoClick()
                currentPage = nbOfPages
                subSearch()
            end
        end

        p:Center()
    end

    local logChild = vgui.Create('EditablePanel', logContainer)
    logChild:Dock(FILL)

    function logChild:Paint(w, h)
        surface.SetDrawColor(logContainerBgR, logContainerBgG, logContainerBgB)
        surface.DrawRect(0, 0, w, h)
    end

    net.Receive('ashop_logs', function()
        logChild:Clear()

        if net.ReadBool() then
            // Page is 0
            currentPage = 0
            pageCount = net.ReadUInt(32)
        end
        logPages:Refresh(pageCount)

        local pageLoop = net.ReadUInt(5)

        for i = 1, pageLoop do
            local t2 = {
                date = net.ReadUInt(32),
                log_id = net.ReadUInt(7),
                textdata = {}
            }
    
            for j = 1, net.ReadUInt(4) do
                if net.ReadBool() then
                    t2.textdata[j] = {
                        steamid = net.ReadString(),
                        rank = net.ReadString(),
                        oldname = net.ReadString()
                    }
                elseif net.ReadBool() then
                    t2.textdata[j] = net.ReadInt(32)
                else
                    t2.textdata[j] = net.ReadString()
                end
            end
    
            local p = vgui.Create('DPanel', logChild)
            p:Dock(TOP)
            p:SetTall(logHeader:GetTall())
            p:DockPadding(logHeader:GetDockPadding())

            function p:Paint(w, h)
                if i % 2 == 1 then
                    surface.SetDrawColor(logRowBgR, logRowBgG, logRowBgB)
                    surface.DrawRect(0, 0, w, h)
                end
            end

            local lineSize = 500 - m * 2 - 4
            local spaceLeft = 0

            local date = vgui.Create('DLabel', p)
            date:Dock(RIGHT)
            date:SetWide(logHeaderDate:GetWide())
            date:SetFont('ashop_16')
            date:SetTextColor(color_white)
            date:SetText(os.date("%H:%M:%S - %d/%m/%Y", t2.date))

            local firstAdd = true
            function p:addElement(elem)
                local line = self.line
                
                if elem:GetWide() > spaceLeft then
                    line = vgui.Create("DPanel", self)
                    line:Dock(TOP)
                    line:SetTall(tH)
                    line:DockMargin(tH/2, firstAdd and tH/2 or 0, tH/2, 0)
                    line:SetPaintBackground(false)

                    self.line = line
                    spaceLeft = lineSize
                    firstAdd = false
                end

                line.spaceleft = lineSize - elem:GetWide()
                elem:SetParent(self.line)
                elem:Dock(LEFT)

                elem:SetWide(elem:GetContentSize())
            end

            local formattedText = string.Explode( "{%d}", ashop.L('Log_' .. t2.log_id), true )
            surface.SetFont("ashop_16")

            for k, params in pairs(formattedText) do
                formattedText[k] = formattedText[k]

                local text = formattedText[k]

                local willRemain = spaceLeft
                local stack = ""

                text:gsub("(%s?[%S]+)", function(word)
                    local txtSize = surface.GetTextSize(word)

                    if willRemain - txtSize > 0 then
                        stack = stack .. word
                        return
                    end

                    for _, z in pairs({stack, word}) do
                        local lbl = vgui.Create("DLabel")
                        lbl:SetFont("ashop_16")
                        lbl:SetText(z)
                        lbl:SetTextColor(ColorAlpha(color_white, 100))

                        p:addElement(lbl)
                    end

                    stack = ""
                    willRemain = spaceLeft
                end)

                if t2.textdata[k] and !istable(t2.textdata[k]) then
                    stack = stack .. " " .. t2.textdata[k]
                end

                if stack != "" then
                    local lbl = vgui.Create("DLabel")
                    lbl:SetFont("ashop_16")
                    lbl:SetText(stack)
                    lbl:SetTextColor(ColorAlpha(color_white, 100))

                    p:addElement(lbl)
                end

                if t2.textdata[k] and istable(t2.textdata[k]) then
                    local lbl = vgui.Create("DButton")
                    lbl:SetFont("ashop_16")
                    lbl:SetText(stack == "" and t2.textdata[k].oldname or ( " " .. t2.textdata[k].oldname))
                    lbl:SetTextColor(color_white)
                    lbl:SetPaintBackground(false)
                    lbl.avatar = t2.textdata[k].steamid

                    function lbl:DoClick()
                        SetClipboardText(lbl.avatar)
                        ashop.DermaNotify(ashop.L('SteamIDInClipboard'), NOTIFY_HINT, 3)
                    end

                    surface.SetFont("ashop_16")
                    local wtxt, htxt = surface.GetTextSize(lbl.avatar)
                    local wtxt2 = surface.GetTextSize(lbl:GetText())

                    local tooltip = vgui.Create("DPanel")
                    tooltip:SetSize(math.max(wtxt, wtxt2) + htxt*2 + 8 + 2, htxt * 2 + 4)
                    tooltip:DockPadding(2, 2, 2, 2)

                    function tooltip:Paint(w, h) end

                    local avatarMat = defaultAvatarMat

                    ashop.getAvatarMaterial(lbl.avatar, function(mat)
                        avatarMat = mat
                    end)

                    local avatar = vgui.Create("EditablePanel", tooltip)
                    avatar:Dock(LEFT)
                    avatar:SetWide(htxt*2)
                    avatar:DockMargin(0, 0, 4, 0)

                    local r1

                    function avatar:Paint(w, h)
                        if !r1 then
                            r1 = ashop.ui.RoundedBox(4, 0, 0, w, h)
                        end

                        ashop.StartStencil()
                            surface.SetDrawColor(1, 1, 1, 1)
                            draw.NoTexture()
                            surface.DrawPoly(r1)
                        ashop.ReplaceStencil(1)
                            surface.SetDrawColor(255, 255, 255)
                            surface.SetMaterial(avatarMat)
                            surface.DrawTexturedRect(0, 0, w, h)
                        ashop.EndStencil()
                    end

                    local title = vgui.Create("DLabel", tooltip)
                    title:Dock(TOP)
                    title:SetText(t2.textdata[k].oldname)
                    title:SetFont("ashop_16")
                    title:SetTextColor(color_white)
                    title:SetTall(htxt)

                    local desc = vgui.Create("DLabel", tooltip)
                    desc:Dock(TOP)
                    desc:SetText(t2.textdata[k].steamid)
                    desc:SetFont("ashop_16")
                    desc:SetTextColor(ColorAlpha(color_white, 220))
                    desc:SetTall(htxt)

                    lbl:SetTooltipPanel(tooltip)
                    lbl:SetTooltipPanelOverride("ashop_TooltipAvatar")

                    function lbl:OnRemove()
                        tooltip:Remove()
                    end

                    p:addElement(lbl)
                end
            end
        end
    end)
end

ashop.registerUserParameter(ashop.L('Logs'), drawInterior)

ashop.PermissionCreate("ashop_logs", "admin", "Who can see the logs")]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_actions/cl_tradescreate.lua",[=[
ashop.tradesList = ashop.tradesList or {}

gameevent.Listen( "player_disconnect" )
hook.Add( "player_disconnect", "ashop_removependingtrades", function( data )
	local ply = Player(data.userid)

    if IsValid(ply) then
        table.RemoveByValue(ashop.tradesList, ply)
    end
end )

local function drawInterior(editor, tradingPly, _, parent)
    ashop.ui.popAskbox(ashop.L('SendTradeInvitation', tradingPly:Nick()), ashop.L('NeedsToAcceptAfterward'), function()
        net.Start('ashop_trades')
            net.WriteUInt(0, 3)
            net.WriteEntity(tradingPly)
        net.SendToServer()

        ashop.DermaNotify(ashop.L('TradeSent', tradingPly:Nick()), NOTIFY_HINT, 5)
    end)
end

ashop.registerUserParameter(ashop.L('TradeCreate'), drawInterior, function()
    local o = {}
    local t = {}

    for k, v in ipairs(ashop.tradesList) do
        if !IsValid(v) then
            table.remove(ashop.tradesList, v)
            continue
        end

        t[v] = true
    end

    local lply = LocalPlayer()
    for k, v in ipairs(player.GetHumans()) do
        if t[v] or v == lply then continue end
        local name = v:Nick()
        table.insert(o, {name, v, v})
    end

    return o
end, interior)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_actions/cl_tradesoffers.lua",[=[
ashop.tradesList = ashop.tradesList or {}

local p, tradingWith, twoAreReady, tradeDelay
local r = ashop.Config.round
local c1R, c1G, c1B = ashop.GetColor('Grad1_0'):Unpack()
local c2R, c2G, c2B = ashop.GetColor('Grad1_1'):Unpack()
local grad = Material('akulla/gradient-d')
local clrBox = ashop.GetColor('Grad1_1')
local greenClr = ashop.GetColor('Good')
local stateOff = ashop.GetColor('StateOff')

local function applyFunctions(part, scroll, layout, boxWidth, boxHeight, rowCount, columnCount, callback)
    local emptyPanels = {}
    local panelByID = {}

    local function clearEmpty(add)
        // Clear
        local childs = layout:ChildCount()
        for k, v in ipairs(emptyPanels) do
            v:Remove()
            childs = childs - 1
        end
        emptyPanels = {}


        // Now, add
        local fillScreen = childs < (rowCount * columnCount)

        local count = (fillScreen and (rowCount * columnCount - childs) or rowCount - (childs % rowCount))

        for i = 1, count do
            local p = vgui.Create('EditablePanel', layout)
            p:SetSize(boxWidth, boxHeight)

            function p:Paint(w, h)
                draw.RoundedBox(r, 0, 0, w, h, clrBox)
            end

            table.insert(emptyPanels, p)
        end

        layout:InvalidateLayout(childs == (rowCount * columnCount + 1))
        scroll:InvalidateLayout(false)
    end

    function part:PanelIDExists(id)
        return panelByID[id]
    end

    function part:AddItem(plyItem, notClear)
        local p = vgui.Create("AShop_ShopItem", layout)
        p:SetSize(boxWidth, boxHeight)

        function p:Paint()
            p:SetItem(plyItem, plyItem.item_id)
        end

        panelByID[plyItem.id] = p

        function p:DoClick()
            callback(plyItem.id)
        end

        if !notClear then
            clearEmpty()
        end
    end

    function part:RemoveItem(item_id)
        if IsValid(panelByID[item_id]) then
            panelByID[item_id]:Remove()
            panelByID[item_id] = nil
        end

        local p = vgui.Create('EditablePanel', layout)
        p:SetSize(boxWidth, boxHeight)
        function p:Paint(w, h) draw.RoundedBox(r, 0, 0, w, h, clrBox) end
        table.insert(emptyPanels, p)
    end

    return clearEmpty
end

net.Receive('ashop_trades', function()
    local uid = net.ReadUInt(3)

    if uid == 0 then
        local e = net.ReadEntity()
        if !IsValid(e) then return end
        table.insert(ashop.tradesList, e)
    elseif uid == 1 then
        if IsValid(p) then
            p:Remove()
            tradingWith = nil
            twoAreReady = nil 
            tradeDelay = nil
        end
        // Open the menu
        local boxHeight = ashop.GetSize(140)
        local boxWidth = ashop.GetSize(120)
        local sideMargin = ashop.GetSize(64)
        local numOfItems = 8
        local pnlsMargin = ashop.GetSize(5)
        local rightPartVerticalMargin = ashop.GetSize(20)
        local numOfItemsBottomH = 2
        local numOfItemsTopH = 3
        local numofItemsH = numOfItemsBottomH + numOfItemsTopH
        local fontHeight = ashop.GetFontHeight('ashop_20_600')
        local lp = LocalPlayer()

        tradingWith = net.ReadEntity()

        p = vgui.Create('EditablePanel')
        p:SetSize(boxWidth * (numOfItems + 1) + pnlsMargin * (numOfItems) + sideMargin*2, boxHeight*numofItemsH + sideMargin*2.75 + pnlsMargin*numofItemsH + fontHeight*4)
        p:MakePopup()
        p:Center()
        p:DockPadding(sideMargin, sideMargin, sideMargin, sideMargin)

        function p:OnRemove()
            net.Start('ashop_trades')
                net.WriteUInt(3, 3)
                net.WriteEntity(tradingWith)
            net.SendToServer()
        end

        function p:Paint(w, h)
            self.boxPoly = self.boxPoly or ashop.ui.RoundedBox(r, 0, 0, w, h)

            ashop.StartStencil()
                draw.NoTexture()
                surface.SetDrawColor(c1R, c1G, c1B)
                surface.DrawPoly(self.boxPoly)
            ashop.ReplaceStencil(1)
                surface.SetDrawColor(c2R, c2G, c2B)
                surface.SetMaterial(grad)
                surface.DrawTexturedRect(0, 0, w, h)
            ashop.EndStencil()
        end

        local topPart = vgui.Create('EditablePanel', p)
        topPart:Dock(TOP)
        topPart:SetTall(boxHeight*numOfItemsTopH + pnlsMargin*numOfItemsTopH + fontHeight*4 + sideMargin*0.25)
        topPart:DockMargin(0, 0, 0, sideMargin/2)

        for i = 1, 2 do
            local part = vgui.Create('EditablePanel', topPart)
            part:Dock(i == 1 and LEFT or RIGHT)
            part:SetWide(boxWidth * numOfItems/2 + 5*(numOfItems/2-1))

            local headerPart = vgui.Create('EditablePanel', part)
            headerPart:Dock(TOP)
            headerPart:SetTall(fontHeight*1.5)
            headerPart:DockMargin(0, 0, 0, fontHeight*0.5)

            local plyName = vgui.Create('DLabel', headerPart)
            plyName:Dock(LEFT)
            plyName:SetText(i == 1 and lp:Nick() or tradingWith:Nick())
            plyName:SetFont("ashop_20_600")
            plyName:SetTextColor(color_white)

            local headerSpaceLeft = part:GetWide() - pnlsMargin
            if i == 2 then
                local close = vgui.Create('DButton', headerPart)
                close:Dock(RIGHT)
                close:SetText(ashop.L('CloseMenu'))
                close:SetFont("ashop_18")
                close:SetTextColor(color_white)
                close:DockMargin(pnlsMargin, 0, 0, 0)
                close:SetWide(close:GetContentSize() + ashop.GetSize(20))

                function close:Paint(w, h)
                    draw.RoundedBox(4, 0, 0, w, h, clrBox)
                end

                function close:DoClick()
                    p:Remove()
                end
            end

            local isReady = vgui.Create('DButton', headerPart)
            isReady:Dock(RIGHT)
            isReady:SetFont("ashop_18")
            isReady:SetText(ashop.L('Ready'))
            isReady:SetTextColor(color_white)
            isReady:SetWide(isReady:GetContentSize() + ashop.GetSize(20))
            isReady:DockMargin(pnlsMargin, 0, 0, 0)

            function isReady:DoClick()
                if i == 2 then return end

                net.Start("ashop_trades")
                    net.WriteUInt(5, 3)
                    net.WriteEntity(tradingWith)
                net.SendToServer()
            end

            function isReady:Paint(w, h)
                draw.RoundedBox(4, 0, 0, w, h, clrBox)
            end

            // Money Part
            local moneyContainer = vgui.Create('EditablePanel', part)
            moneyContainer:Dock(TOP)
            moneyContainer:SetTall(fontHeight*1.5)
            moneyContainer:DockMargin(0, 0, 0, fontHeight*0.5)

            for j=1, 2 do
                local premiumMoneyContainer = vgui.Create('DPanel', moneyContainer)
                premiumMoneyContainer:Dock(j==1 and RIGHT or LEFT)
                premiumMoneyContainer:SetWide(headerSpaceLeft/2)
                premiumMoneyContainer:DockPadding(rightPartVerticalMargin/2, 0, rightPartVerticalMargin/2, 0)

                surface.SetFont('ashop_18')
                local tW = surface.GetTextSize(2^32)

                surface.SetFont('ashop_icon_20')
                tW = tW + surface.GetTextSize("!")

                local premiumMoneyLogo = vgui.Create('DLabel', premiumMoneyContainer)
                premiumMoneyLogo:Dock(LEFT)
                premiumMoneyLogo:SetFont('ashop_icon_20')
                premiumMoneyLogo:SetText(j != 1 and "!" or "\"")
                premiumMoneyLogo:SetTextColor(ashop.GetColor('White25'))
                premiumMoneyLogo:SetWide(premiumMoneyLogo:GetContentSize())

                local premiumMoneyInput = vgui.Create('DTextEntry', premiumMoneyContainer)
                premiumMoneyInput:SetText('0')
                premiumMoneyInput:SetFont('ashop_18')
                premiumMoneyInput:SetTextColor(color_white)
                premiumMoneyInput:SetNumeric(true)
                premiumMoneyInput:DockMargin(rightPartVerticalMargin/2, 0, 0, 0)
                premiumMoneyInput:SetDrawLanguageID(false)
                premiumMoneyInput:SetDrawLanguageIDAtLeft(false)
                premiumMoneyInput:Dock(FILL)
                premiumMoneyInput:SetEditable(i == 1)
                premiumMoneyInput:SetCursorColor(color_white)

                function premiumMoneyContainer:Paint(w, h)
                    draw.RoundedBox(8, 0, 0, w, h, premiumMoneyInput:HasFocus() and stateOff or clrBox)
                end

                function premiumMoneyInput:Paint(w, h)
                    local panel = self

                    -- Hack on a hack, but this produces the most close appearance to what it will actually look if text was actually there
                    if ( panel.GetPlaceholderText && panel.GetPlaceholderColor && panel:GetPlaceholderText() && panel:GetPlaceholderText():Trim() != "" && panel:GetPlaceholderColor() && ( !panel:GetText() || panel:GetText() == "" ) ) then
                        local oldText = panel:GetText()
                        
                        local str = panel:GetPlaceholderText()
                        if ( str:StartWith( "#" ) ) then str = str:sub( 2 ) end
                        str = language.GetPhrase( str )
                        
                        panel:SetText( str )
                        panel:DrawTextEntryText( panel:GetPlaceholderColor(), panel:GetHighlightColor(), panel:GetCursorColor() )
                        panel:SetText( oldText )
                        
                        return
                    end
                    
                    panel:DrawTextEntryText( panel:GetTextColor(), panel:GetHighlightColor(), panel:GetCursorColor() )
                    return false
                end

                function premiumMoneyInput:OnEnter(val)
                    val = isnumber(tonumber(val)) and tonumber(val) or 0

                    net.Start("ashop_trades")
                        net.WriteUInt(6, 3)
                        net.WriteEntity(tradingWith)
                        // Add it to the trade
                        net.WriteUInt(val, 32)
                        net.WriteBool(j == 2)
                    net.SendToServer()
                end

                function premiumMoneyInput:OnLoseFocus(val)
                    self:OnEnter(self:GetText())
                end

                part[(j == 1 and "regular" or "premium") .. "money"] = premiumMoneyInput
            end
            //

            p[(i == 1 and "left" or "right") .. "part"] = part
            part.readyButton = isReady

            local partItem = vgui.Create('DScrollPanel', part)
            partItem:Dock(FILL)
            ashop.ui.SkinScrollPanel(partItem)

            local vbar = partItem:GetVBar()
            vbar:SetWide(0)
            function vbar.btnUp:Paint() end
            function vbar.btnDown:Paint() end
            function vbar:Paint(w, h) end

            function partItem:Paint(w, h)
                if partItem:GetTall() >= partItem.pnlCanvas:GetTall() then return end

                local _, y = vbar.btnGrip:GetPos()
                local h = vbar.btnGrip:GetTall()

                DisableClipping(true)
                draw.RoundedBox(2, w, y, 2, h, stateOff)
                DisableClipping(false)
            end
    
            local partItemLayout = vgui.Create('DIconLayout', partItem)
            partItemLayout:Dock(FILL)
            partItemLayout:SetSpaceX(pnlsMargin)
            partItemLayout:SetSpaceY(pnlsMargin)
            part.layout = partItemLayout

            applyFunctions(part, partItem, partItemLayout, boxWidth, boxHeight, numOfItems/2, numOfItemsTopH, function(plyItem)
                if i == 2 then return end
                net.Start("ashop_trades")
                    net.WriteUInt(4, 3)
                    net.WriteEntity(tradingWith)
                    // Add it to the trade
                    net.WriteBool(false)
                    net.WriteUInt(plyItem, ashop.Config.BitsPlyItemID)
                net.SendToServer()
            end)()
        end

        local middlePart = vgui.Create('DLabel', topPart)
        middlePart:Dock(FILL)
        middlePart:SetFont('ashop_icon_25')
        middlePart:SetText('\'')
        middlePart:SetContentAlignment(5)
        middlePart:SetTextColor(color_white)

        local ourItems = vgui.Create('DScrollPanel', p)
        ourItems:Dock(FILL)
        ashop.ui.SkinScrollPanel(ourItems)
        ourItems:GetVBar():SetWide(4)
        p.middlePart = ourItems

        local ourItemsLayout = vgui.Create('DIconLayout', ourItems)
        ourItemsLayout:Dock(FILL)
        ourItemsLayout:SetSpaceX(pnlsMargin)
        ourItemsLayout:SetSpaceY(pnlsMargin)

        local clearEmpty = applyFunctions(p, ourItems, ourItemsLayout, boxWidth-1, boxHeight, numOfItems+1, numOfItemsBottomH, function(plyItem)
            net.Start("ashop_trades")
                net.WriteUInt(4, 3)
                net.WriteEntity(tradingWith)
                // Add it to the trade
                net.WriteBool(true)
                net.WriteUInt(plyItem, ashop.Config.BitsPlyItemID)
            net.SendToServer()
        end)

        for k, v in pairs(lp.ashop_data.items) do
            p:AddItem(v, true)
        end

        clearEmpty()
    elseif uid == 2 then
        local e = net.ReadEntity()
        table.RemoveByValue(ashop.tradesList, e)

        if tradingWith == e then
            p:Remove()
        end

        p = nil
        tradingWith = nil
        twoAreReady = nil
    elseif uid == 3 then
        local isAdd = net.ReadBool()
        local itemID = net.ReadUInt(ashop.Config.BitsPlyItemID)
        local ourSide = net.ReadBool()

        if !ourSide and !net.ReadBool() then
            tradingWith.ashop_data = tradingWith.ashop_data or {}
            tradingWith.ashop_data.items = tradingWith.ashop_data.items or {}

            local plyItem = ashop.Network.R_PlyItem()

            tradingWith.ashop_data.items[plyItem.id] = plyItem
        end

        local playerPart = p[(ourSide and "left" or "right") .. "part"]
        local plyChanging = (ourSide and LocalPlayer() or tradingWith)

        if isAdd then
            if !playerPart:PanelIDExists(id) then
                p:RemoveItem(itemID)
                playerPart:AddItem(plyChanging.ashop_data.items[itemID])
            end
        else
            playerPart:RemoveItem(itemID)
            p:AddItem(plyChanging.ashop_data.items[itemID])
        end
    elseif uid == 4 then
        if !IsValid(tradingWith) then return end
        local ent = net.ReadEntity()
        local b = net.ReadBool()
        local ourSide = LocalPlayer() == ent
        local playerPart = p[(ourSide and "left" or "right") .. "part"]
        twoAreReady = net.ReadBool()
        tradeDelay = CurTime()

        if ourSide then
            playerPart.premiummoney:SetEditable(!b)
            playerPart.regularmoney:SetEditable(!b)
        end

        if b then
            playerPart.readyButton:SetTextColor(color_black)
            function playerPart.readyButton:Paint(w, h)
                draw.RoundedBox(4, 0, 0, w, h, greenClr)
            end

            local c2alt = Color(c2R -30, c2G-30, c2B-30, 220)

            if ourSide then
                function p.middlePart:PaintOver(w, h)
                    draw.RoundedBox(4, 0, 0, w, h, c2alt)
                    local cur2 = CurTime()

                    for i = -h + ((cur2/2)%1) * h / 2, w + h, h / 2 do
                        draw.NoTexture()
                        surface.SetDrawColor( c1R, c1G, c1B )
                        surface.DrawTexturedRectRotated( i, h / 2, h / 4, h * 2, 40 )
                    end

                    if twoAreReady then
                        draw.SimpleText(math.max(math.ceil(5 - (cur2 - tradeDelay)), 0), "ashop_60_600", w/2, h/2, color_white, 1, 1)
                    else
                        local _, tY = draw.SimpleText("-", "ashop_icon_50", w/2, h/2, color_white, 1, 1)
                        draw.SimpleText(ashop.L('TradeReady'), "ashop_20_600", w/2, h/2 + tY, color_white, 1, 1)
                    end
                end
            end

            if twoAreReady then
                timer.Create('ashop_startTradeTimer', 5, 1, function()
                    if !IsValid(p) then return end

                    //
                    net.Start('ashop_trades')
                        net.WriteUInt(2, 3)
                        net.WriteEntity(tradingWith)

                        for k, v in ipairs({p.leftpart, p.rightpart}) do
                            local t = {}
                            for _, itemPanel in ipairs(v.layout:GetChildren()) do
                                if !itemPanel.plyItem then break end
                                table.insert(t, itemPanel.plyItem.id)
                            end

                            net.WriteUInt(#t, 7)

                            for k, v in ipairs(t) do
                                net.WriteUInt(v, ashop.Config.BitsPlyItemID)
                            end

                            net.WriteUInt(tonumber(v.premiummoney:GetText()) or 0, 32)
                            net.WriteUInt(tonumber(v.regularmoney:GetText()) or 0, 32)
                        end
                    net.SendToServer()
                end)
            else
                timer.Remove('ashop_startTradeTimer')
            end
        else
            playerPart.readyButton:SetTextColor(color_white)

            function playerPart.readyButton:Paint(w, h)
                draw.RoundedBox(4, 0, 0, w, h, clrBox)
            end

            if ourSide then
                function p.middlePart:PaintOver() end
            end
            timer.Remove('ashop_startTradeTimer')
        end
    elseif uid == 5 then
        local ent = net.ReadEntity()
        local ourSide = LocalPlayer() == ent
        local playerPart = p[(ourSide and "left" or "right") .. "part"]

        local amt = net.ReadUInt(32)
        local premium = net.ReadBool()

        playerPart[(premium and "premium" or "regular") .. "money"]:SetText(amt)
    end
end)

gameevent.Listen( "player_disconnect" )
hook.Add( "player_disconnect", "ashop_removependingtrades", function( data )
	local ply = Player(data.userid)

    if IsValid(ply) then
        table.RemoveByValue(ashop.tradesList, ply)
    end

    if (IsValid(ply) and ply == tradingWith) or (tradingWith and !IsValid(tradingWith)) then
        p:Remove()
    end
end )

local function drawInterior(editor, tradingPly, _, parent)
    ashop.menu:Remove()

    net.Start('ashop_trades')
        net.WriteUInt(1, 3)
        net.WriteEntity(tradingPly)
        net.WriteBool(true)
    net.SendToServer()
end

ashop.registerUserParameter(ashop.L('TradeOffers'), drawInterior, function()
    local o = {}

    for k, v in ipairs(ashop.tradesList) do
        if !IsValid(v) then
            table.remove(ashop.tradesList, v)
            continue
        end

        local name = v:Nick()
        table.insert(o, {name, v, v})
    end

    return o
end, interior)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_actions/cl_useredit.lua",[=[
local function drawInterior(editor, key, value, parent)
    local marginVertical = ashop.GetSize(20)
    local tH = draw.GetFontHeight('ashop_16')
    local stateOn = ashop.GetColor('stateOn')
    local clrSeparator = ashop.GetColor('Separator')
    local sep = ashop.GetColor('Separator', 125)
    local round = ashop.Config.round

    local txtEntryContainer = vgui.Create('DPanel', editor)
    txtEntryContainer:Dock(TOP)
    txtEntryContainer:SetTall(tH * 2)
    txtEntryContainer:DockPadding(tH*0.25, tH*0.25, tH*0.25, tH*0.25)

    function txtEntryContainer:Paint(w, h)  end

    local search = vgui.Create('DButton', txtEntryContainer)
    search:Dock(RIGHT)
    search:SetText(ashop.L('Search'))
    search:SetFont('ashop_16')
    search:SetWide(search:GetContentSize() + marginVertical)
    search:SetTextColor(ashop.GetColor('White'))
    search:DockMargin(tH*0.25, 0, 0, 0)

    function search:Paint(w, h)
        draw.RoundedBox(round/2, 0, h/4, w, h/4*2, self:IsHovered() and stateOn or clrSeparator)
    end

    local idContainer = vgui.Create('AShop_Entry', txtEntryContainer)
    idContainer:Dock(TOP)
    idContainer:SetTall(0)
    idContainer:IsRequired(true)

    function idContainer:Paint() end

    idContainer:SetInput('SteamID64', TYPE_STRING, '76561198261775705', {
        hideSave = true,
        required = true
    })

    txtEntryContainer:SizeToChildren(false, true)

    local p = vgui.Create('EditablePanel', editor)
    p:Dock(TOP)
    p:SetTall(1)

    local m = ashop.GetSize(16)

    function p:Paint(w, h)
        surface.SetDrawColor(sep)
        surface.DrawLine(m/2, 0, w - m/2, 0)
    end

    function search:DoClick()
        local value = idContainer:GetValue()

        if !isnumber(tonumber(value)) then return end

        net.Start('ashop_Admin_ReceiveInventory')
            net.WriteString(value)
        net.SendToServer()
    end

    local invDisplayer = vgui.Create('EditablePanel', editor)
    invDisplayer:Dock(FILL)
    invDisplayer:DockMargin(m/2 + tH*0.25, 0, m/2, 0)

    local marginVertical = ashop.GetSize(20)
    local itemWidth = math.floor(((editor:GetWide() - m/2 - tH*0.25 - m/2) - marginVertical*6) / 7) - 5

    hook.Add('ashop_receivedPlayerInventory', 'getPlayerInventoryUI', function(s64, inv, premiumMoney, classicMoney)
        invDisplayer:Clear()

        local topBar = vgui.Create('EditablePanel', invDisplayer)
        topBar:SetTall(ashop.GetSize(80))
        topBar:Dock(TOP)
        topBar:DockMargin(0, m/4, 0, 0)

        local name = vgui.Create('DLabel', topBar)
        name:Dock(LEFT)
        name:SetFont('ashop_16')
        name:SetTextColor(ashop.GetColor('White'))
        
        local ply = player.GetBySteamID64(s64)
        if IsValid(ply) then
            name:SetText(ashop.L('Name', ply:Nick()))
        else
            name:SetText("SteamID: " .. s64)
        end
        name:SetWide(name:GetContentSize())

        local rightPartVerticalMargin = ashop.GetSize(20)
        local moneyTextHorizontalMargin = ashop.GetSize(12)
        local moneyTextInnerHorizontalMargin = ashop.GetSize(10)
    
        local roundValue = ashop.Config.round

        // Left
        local panels = {}
        for k, v in ipairs({
            {
                ashop.GetColor('pink'),
                ashop.GetColor('premiumMoneyLogo'),
                premiumMoney,
                "!",
            },
    
            {
                ashop.GetColor('normalMoneyBg'),
                ashop.GetColor('normalMoney'),
                classicMoney,
                "\"",
            }
        }) do
            surface.SetFont('ashop_16')
            local tW, tH = surface.GetTextSize(v[3])
            local font = 'ashop_icon_20'
    
            surface.SetFont(font)
            local iW, iH = surface.GetTextSize(v[4])
    
            local m = vgui.Create("DButton", topBar)
            m:Dock(RIGHT)
            m:SetText('')
            m:DockMargin(rightPartVerticalMargin, rightPartVerticalMargin, 0, rightPartVerticalMargin)
            m:DockPadding(moneyTextHorizontalMargin, 0, moneyTextHorizontalMargin, 0)
            m:SetWide(tW + iW + moneyTextHorizontalMargin*2 + moneyTextInnerHorizontalMargin)
    
            function m:Paint(w, h)
                draw.RoundedBox(roundValue, 0, 0, w, h, v[1])
            end
    
            local logo = vgui.Create("DLabel", m)
            logo:Dock(LEFT)
            logo:SetFont(font)
            logo:SetText(v[4])
            logo:SetTextColor(v[2])
            logo:SetWide(iW)
    
            local text = vgui.Create("DLabel", m)
            text:Dock(FILL)
            text:SetFont('ashop_16')
            text:SetText(v[3])
            text:SetTextColor(ashop.GetColor('White'))
            text:SetContentAlignment(6)

            table.insert(panels, {m, text})

            function m:ResizeWidth()
                self:SetWide(logo:GetWide() + text:GetContentSize() + moneyTextHorizontalMargin*2 + moneyTextInnerHorizontalMargin)
            end

            function m:DoClick()
                local a = vgui.Create('AShop_Form', ashop.menu)
                a:SetTitle(ashop.L('SetPlayerMoney'))
                a:CreateEntry(true, ashop.L('MoneyToSet'), "UInt32", {
                    required = true,
                }, tonumber(text:GetText()))
                a:Center()

                function a:OnSend(m)
                    net.Start('ashop_Admin_ReceiveInventoryMoney')
                        net.WriteString(s64)
                        net.WriteUInt(m, 32)
                        net.WriteBool(k == 1)
                    net.SendToServer()
                end
            end
        end

        // Add a new item
        surface.SetFont('ashop_16')
        local tW, tH = surface.GetTextSize(ashop.L('Add'))
        local font = 'ashop_icon_20'

        surface.SetFont(font)
        local iW, iH = surface.GetTextSize('+')

        local bAdd = vgui.Create("DButton", topBar)
        bAdd:Dock(RIGHT)
        bAdd:SetText('')
        bAdd:DockMargin(rightPartVerticalMargin, rightPartVerticalMargin, 0, rightPartVerticalMargin)
        bAdd:DockPadding(moneyTextHorizontalMargin, 0, moneyTextHorizontalMargin, 0)
        bAdd:SetWide(tW + iW + moneyTextHorizontalMargin*2 + moneyTextInnerHorizontalMargin)
    
        local grad2_0 = ashop.GetColor('Grad2_0')
        function bAdd:Paint(w, h)
            draw.RoundedBox(roundValue, 0, 0, w, h, grad2_0)
        end

        function bAdd:DoClick()
            local l = {}

            for k, v in pairs(ashop.items) do
                table.insert(l, {v.name, k})
            end

            local a = vgui.Create('AShop_Form', ashop.menu)
            a:SetTitle(ashop.L('GiveItemToPlayer'))
            a:CreateEntry(true, ashop.L('ItemToGive'), "SELECT", {
                required = true,
                selects = l
            })
            a:Center()

            function a:OnSend(m)
                net.Start('ashop_Admin_ReceiveInventoryItemData')
                    net.WriteString(s64)
                    net.WriteUInt(m, ashop.Config.BitsPlyItemID)
                    net.WriteUInt(2, 3)
                net.SendToServer()
            end
        end
    
        local logo = vgui.Create("DLabel", bAdd)
        logo:Dock(LEFT)
        logo:SetFont(font)
        logo:SetText('+')
        logo:SetTextColor(color_white)
        logo:SetWide(iW)
    
        local text = vgui.Create("DLabel", bAdd)
        text:Dock(FILL)
        text:SetFont('ashop_16')
        text:SetText(ashop.L('Add'))
        text:SetTextColor(color_white)
        text:SetContentAlignment(6)

        // 

        local scroll = vgui.Create('DScrollPanel', invDisplayer)
        scroll:Dock(FILL)
        scroll:InvalidateLayout(true)
        scroll:DockMargin(0, m, 0, 0)

        ashop.ui.SkinScrollPanel(scroll)

        local iconLayout = vgui.Create('DIconLayout', scroll)
        iconLayout:Dock(FILL)
        iconLayout:SetSpaceY(marginVertical)
        iconLayout:SetSpaceX(marginVertical)

        local tPanels = {}
        local function spawnItem(item_id)
            local v = inv[item_id]
            local p = vgui.Create("AShop_ShopItem", iconLayout)
            p:SetSize(itemWidth, ashop.GetSize(189))
            p.item_id = item_id
            
            function p:Paint()
                p:SetItem(v, ashop.items[v.item_id], true)
            end

            function p:DoRightClick()
                CloseDermaMenus()
                local menu = vgui.Create( "AShop_DMenu", p )
    
                menu:AddOption( ashop.L('Duplicate'), function()
                    net.Start('ashop_Admin_ReceiveInventoryItemData')
                        net.WriteString(s64)
                        net.WriteUInt(item_id, ashop.Config.BitsPlyItemID)
                        net.WriteUInt(0, 3)
                    net.SendToServer()
                end)

                menu:AddOption( ashop.L('Remove'), function()
                    net.Start('ashop_Admin_ReceiveInventoryItemData')
                        net.WriteString(s64)
                        net.WriteUInt(item_id, ashop.Config.BitsPlyItemID)
                        net.WriteUInt(1, 3)
                    net.SendToServer()
                end)
    
                menu:Open()
            end

            tPanels[item_id] = p
        end

        for k, v in pairs(inv or {}) do
            spawnItem(k)
        end

        hook.Add("ashop_receivedPlayerInventoryItemData", "refreshUI", function(id, itemID, d)
            if id == 0 then
                inv[d] = inv[itemID]
                spawnItem(d)
            elseif id == 1 then
                if IsValid(tPanels[itemID]) then
                    tPanels[itemID]:Remove()
                    tPanels[itemID] = nil
                end
            elseif id == 2 then
                inv[d] = {
                    metadata = {},
                    item_id = itemID,
                    id = d
                }
                spawnItem(d)
            end

            iconLayout:InvalidateLayout(true)
            scroll:InvalidateLayout(true)
        end)

        hook.Add('ashop_receivedPlayerInventoryMoney', 'refreshUI', function(amt, b)
            if t and IsValid(t[2]) then return end
            local t = panels[b and 1 or 2]
            t[2]:SetText(amt)
            t[1]:ResizeWidth()
        end)
    end)
end

ashop.registerUserParameter(ashop.L('PlayerInventory'), drawInterior)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/cl_carskins.lua",[=[
local function DrawInterior(editor, carClass, value, parent)
    local horizontalMargin = ashop.GetSize(64)
    local round = ashop.Config.round
    local veh = list.Get("Vehicles")[carClass]
    local marginVertical = ashop.GetSize(20)
    local clr = ashop.GetColor('Grad2_0')
    local clr2 = ashop.GetColor('Grad2_1')

    local tex, myMat = ashop.GetRT()

    local p = vgui.Create("DPanel", editor)
    p:Dock(TOP)
    p:SetTall(editor:GetTall()/2 - horizontalMargin/2)
    p:DockMargin(0, 0, 0, horizontalMargin)
    p:DockPadding(marginVertical, marginVertical, marginVertical, marginVertical)
    function p:Paint(w, h)
        local c = HSVToColor(CurTime()*100, 1, 1)
        render.PushRenderTarget( tex )
        cam.Start2D()
            surface.SetDrawColor( c )
            surface.DrawRect( 0, 0, 512, 512 )
        cam.End2D()
        render.PopRenderTarget()
    end

    local modelContainer = vgui.Create("DPanel", p)
    modelContainer:Dock(RIGHT)
    modelContainer:SetWide(p:GetTall() - marginVertical)
    modelContainer:DockMargin(marginVertical, 0, 0, 0)

    function modelContainer:Paint(w, h)
        draw.RoundedBox(round, 0, 0, w, h, clr2)
    end

    modelContainer:InvalidateLayout(true)

    local model = vgui.Create("DAdjustableModelPanel", modelContainer)
    model:Dock(FILL)
    model:SetModel(veh.Model)
    function model:LayoutEntity()
        self:RunAnimation()
    end

    local oldPress = model.OnMousePressed
    local oldOnMouseReleased = model.OnMouseReleased

    function model:OnMousePressed(mousecode)
        ashop.menu.noquit = true
        oldPress(self, mousecode)
    end

    function model:OnMouseReleased(mousecode)
        oldOnMouseReleased(self, mousecode)
        ashop.menu.noquit = false
    end

    local scroll = vgui.Create("DScrollPanel", p)
    scroll:Dock(FILL)
    ashop.ui.SkinScrollPanel(scroll)

    local r = ashop.Config.round

    for k, v in ipairs(model.Entity:GetMaterials()) do
        local c = vgui.Create('AShop_Entry', scroll)
        c:Dock(TOP)
        c:SetTall(0)
        c:DockMargin(0, marginVertical, 0, 0)
        c:SetInput(v .. "(ID: " .. (k-1) .. ")", TYPE_BOOL, value[k-1], {required = true})
        c.boxcolor = ashop.GetColor('entryColor')

        function c:OnValueChanged(b)
            model.Entity:SetSubMaterial(k-1, b and "!ashop_white" or "")
        end

        function c:Paint(w, h)
            draw.RoundedBox(r, 0, 0, w, h, self.boxcolor)
        end
        
        function c:OnSave(value)
            net.Start('ashop_CarMaterial_Edit')
                net.WriteString(carClass)
                net.WriteBool(value)
                net.WriteUInt(k-1, 8)
            net.SendToServer()
        end

        model.Entity:SetSubMaterial(k-1, value[k-1] and "!ashop_white" or "")
    end
end

ashop.registerParameter(ashop.L('CarSkins'), DrawInterior, function()
    local o = {}

    for k, v in pairs(ashop.carmaterials) do
        table.insert(o, {k, k, v})
    end

    return o
end, function()
    local a = vgui.Create('AShop_Form', ashop.menu)
    a:SetTitle(ashop.L('CarSkins_Create'))
    a:CreateEntry(true, 'Car Class', TYPE_STRING)

    function a:OnSend(wep, ...)
        if ashop.carmaterials[wep] then
            ashop.DermaNotify(ashop.L('CarSkins_AlreadyExist'), 1, 3)
            return
        end

        net.Start('ashop_CarMaterial_Create')
            net.WriteString(wep)
        net.SendToServer()
    end
    a:Center()
end, function(but, settingButton, objectTarget, completeObject)
    function but:DoRightClick()
        CloseDermaMenus()
        local menu = vgui.Create( "AShop_DMenu", but )
        menu:AddOption(ashop.L('Remove'), function()
            ashop.ui.popAskbox(ashop.L('DeleteCarClassSkin', completeObject[1]), ashop.L('CantUndoOperation'), function()
                net.Start('ashop_CarMaterial_Delete')
                    net.WriteString(completeObject[1])
                net.SendToServer()
            end)
        end)

        menu:Open()
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/cl_currencies.lua",[=[
local function DrawInterior(editor, key, value, parent)
    local selects = {}

    for k, v in pairs(ashop.currencies.list) do
        table.insert(selects, {k, k})
    end

    local scroll = vgui.Create("DScrollPanel", editor)
    scroll:Dock(FILL)

    local currencyType = vgui.Create('AShop_Entry', scroll)
    currencyType:Dock(TOP)
    currencyType:SetTall(0)
    currencyType:IsRequired(true)
    currencyType:SetInput(ashop.L('CurrencyType'), 'SELECT', value.currencyName, {selects = selects, required = true})
    currencyType.boxcolor = ashop.GetColor('Grad2_0')
    currencyType:AddSeparator()

    local toCoins = vgui.Create('AShop_Entry', scroll)
    toCoins:Dock(TOP)
    toCoins:SetTall(0)
    toCoins:IsRequired(true)
    toCoins:SetInput(ashop.L('OrderCurrencyCoins'), TYPE_BOOL, value.toCoins, {
        required = true
    })
    toCoins.boxcolor = ashop.GetColor('Grad2_0')
    toCoins:AddSeparator()

    local rate = vgui.Create('AShop_Entry', scroll)
    rate:Dock(TOP)
    rate:SetTall(0)
    rate:IsRequired(true)
    rate:SetInput(ashop.L('RatioCurrency'), "FLOAT", value.convertRate, {
        required = true
    })
    rate.boxcolor = ashop.GetColor('Grad2_0')
    rate:AddSeparator()

    local isPremium = vgui.Create('AShop_Entry', scroll)
    isPremium:Dock(TOP)
    isPremium:SetTall(0)
    isPremium:IsRequired(true)
    isPremium:SetInput(ashop.L('IsPremiumCoins'), TYPE_BOOL, value.toPremium, {
        required = true
    })
    isPremium.boxcolor = ashop.GetColor('Grad2_0')
    isPremium:AddSeparator()

    for k, v in ipairs({currencyType, toCoins, rate, isPremium}) do
        function v:OnSave(value)
            net.Start('ashop_Currency_Edit')
                net.WriteUInt(k-1, 3)
                net.WriteUInt(key, 10)

                if k == 3 then
                    // Not my fault
                    // For some reasons, gmod have issues with sending floats
                    net.WriteString(value)
                    //net.WriteFloat(value)
                elseif k == 1 then
                    net.WriteString(value)
                else
                    net.WriteBool(value)
                end
            net.SendToServer()
        end
    end
end

ashop.registerParameter(ashop.L('Currencies'), DrawInterior, function()
    local o = {}

    for k, v in pairs(ashop.currencies.trades) do
        // Changer le nom
        local name
        local currencyName = v.currencyName

        if v.toCoins then
            name = currencyName .. " > " .. "Coins"
        else
            name = "Coins" .. " > " .. currencyName
        end

        table.insert(o, {name, k, v})
    end

    return o
end, function()
    local selects = {}

    for k, v in pairs(ashop.currencies.list) do
        table.insert(selects, {k, k})
    end
    
    // Changer le nom
    local a = vgui.Create('AShop_Form', ashop.menu)
    a:SetTitle(ashop.L('CreateNewCurrencyType'))
    a:CreateEntry(true, ashop.L('CurrencyType'), 'SELECT', {selects = selects})
    a:CreateEntry(true, ashop.L('OrderCurrencyCoins'), TYPE_BOOL)
    a:CreateEntry(true, ashop.L('RatioCurrency'), "FLOAT")
    a:CreateEntry(true, ashop.L('IsPremiumCoins'), TYPE_BOOL)

    function a:OnSend(currencyName, toCoins, rate, premium_coins)
        net.Start('ashop_Currency_New')
            net.WriteString(currencyName)
            net.WriteBool(toCoins)
            //net.WriteFloat(rate or 1)
            net.WriteString(rate or 1)
            net.WriteBool(premium_coins)
        net.SendToServer()
    end
    a:Center()
end, function(but, settingButton, objectTarget)
    function but:DoRightClick()
        CloseDermaMenus()
        local menu = vgui.Create( "AShop_DMenu", but )
        menu:AddOption(ashop.L('Remove'), function()
            ashop.ui.popAskbox(ashop.L('SureToDeleteTrade'), "", function()
                net.Start('ashop_Currency_Delete')
                    net.WriteUInt(objectTarget.id, 8)
                net.SendToServer()
            end)
        end)

        menu:Open()
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/cl_giveaway.lua",[=[
ashop.registerParameter(ashop.L('Giveaway'), function()
    local a = vgui.Create('AShop_Form', ashop.menu)
    a:SetTitle(ashop.L('CreateGiveaway'))

    local l = {}

    for k, v in pairs(ashop.items) do
        table.insert(l, {v.name, k})
    end

    local o = {}

    for k, v in pairs(ashop.groupranks) do
        table.insert(o, {v.name, k})
    end

    a:CreateEntry(true, ashop.L('ItemToGive'), "SELECT", {
        required = true,
        selects = l
    })

    a:CreateEntry(false, ashop.L('GroupRestrained'), "SELECT", {
        selects = o,
        required = false
    })

    function a:OnSend(itemToGive, groupRestrained)
        net.Start('ashop_giveaway')
            net.WriteUInt(itemToGive, ashop.Config.BitsItemID)
            net.WriteBool(groupRestrained and groupRestrained != 0)

            if groupRestrained and groupRestrained != 0 then
                net.WriteUInt(groupRestrained, ashop.Config.BitsGroupRank)
            end
        net.SendToServer()
    end
    a:Center()
end)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/cl_object_types.lua",[=[
local r = ashop.Config.round
local c2 = ashop.GetColor('Grad1_1')
local grad = Material('akulla/gradient-d')

local function getFormatted(tabNum, t)
    local str = ""

    for k, v in pairs(t) do
        local s = nil
        if isvector(v) then
            s = string.format("Vector(%s, %s, %s)", v:Unpack())
        elseif isangle(v) then
            s = string.format("Angle(%s, %s, %s)", v:Unpack())
        elseif IsColor(v) then
            s = string.format("Color(%s, %s, %s)", v:Unpack())
        elseif isstring(v) then
            s = "'" .. v .. "'"
        elseif isnumber(v) then
            s = v
        elseif istable(v) then
            s = ""
            s = s .. "{" .. getFormatted(tabNum + 1, v) .. "\n" .. string.rep("    ", tabNum) .. "}"
        elseif isbool(v) then
            s = v and "true" or "false"
        end

        assert(s, 's is not initialized for "export as premade", type of v: ' .. type(v))

        if isstring(k) then
            str = str .. '\n' .. string.rep("    ", tabNum) .. k .. ' = ' .. s .. ","
        else
            str = str .. '\n' .. string.rep("    ", tabNum) .. '[' .. k .. '] = ' .. s .. ","
        end
    end

    return str
end

local function DrawInterior(editor, key, value, parent)
    local scroll = vgui.Create("DScrollPanel", editor)
    scroll:Dock(FILL)

    local stateOff = ashop.GetColor('StateOff')
    local vbar = scroll:GetVBar()
    vbar:SetWide(1)
    function vbar.btnUp:Paint() end
    function vbar.btnDown:Paint() end
    function vbar:Paint(w, h) end

    function vbar.btnGrip:Paint(w, h)
        DisableClipping(true)
        draw.RoundedBox(2, w + 4, 0, 2, h, stateOff)
        DisableClipping(false )
    end

    local nameContainer = vgui.Create('AShop_Entry', scroll)
    nameContainer:Dock(TOP)
    nameContainer:SetTall(0)
    nameContainer:IsRequired(true)
    nameContainer:SetInput(ashop.L('Name'), TYPE_STRING, parent:GetText(), {
        required = true,
        maxLength = 24
    })
    nameContainer:AddSeparator()

    function nameContainer:OnSave(value)
        if !self:ValidInput() then return end
        parent:SetText(value)

        net.Start('ashop_EditObjectType')
            net.WriteBool(value[1])
            net.WriteUInt(key, ashop.Config.BitsObjectType)

            if !value[1] then
                net.WriteUInt(value[4], ashop.Config.BitsSubObjectType)
            end

            net.WriteBool(false)
            net.WriteString(value)
        net.SendToServer()
    end

    local parentClass = vgui.Create('AShop_Entry', scroll)
    parentClass:Dock(TOP)
    parentClass:SetTall(0)
    //parentClass:DockMargin(0, ashop.GetSize(20), 0, 0)
    parentClass:IsRequired(true)
    parentClass:SetInput(ashop.L('ParentContainer'), TYPE_STRING, !value[1] and value[2].Name or "", {
        locked = true,
        required = true
    })
    parentClass.boxcolor = ashop.GetColor('Grad2_0')
    parentClass:AddSeparator()

    local parentClass = vgui.Create('AShop_Entry', scroll)
    parentClass:Dock(TOP)
    parentClass:SetTall(0)
    //parentClass:DockMargin(0, ashop.GetSize(20), 0, 0)
    parentClass:IsRequired(true)
    parentClass:SetInput(ashop.L('HowMuchItemAreEquipable'), "UInt8", !value[1] and value[3].slotSize or value[2].slotSize, {
        locked = !(value[2].SlotDefault and !value[2].BlockSlotEdit),
        required = true
    })
    parentClass.boxcolor = ashop.GetColor('Grad2_0')
    parentClass:AddSeparator()

    function parentClass:OnSave(val)
        local _, msg = self:ValidInput()
        if msg then
            ashop.DermaNotify(msg, 1, 5)
            return
        end

        net.Start('ashop_EditObjectType')
            net.WriteBool(value[1])
            net.WriteUInt(key, ashop.Config.BitsObjectType)

            if !value[1] then
                net.WriteUInt(value[4], ashop.Config.BitsSubObjectType)
            end

            net.WriteBool(true)
            net.WriteUInt(val, 8)
        net.SendToServer()
    end

    if value[2] and value[2].SubCategoriesParameters then
        for k, v in pairs(value[2].SubCategoriesParameters) do
            // get metadata from this sub_cat
            local objectType = vgui.Create('AShop_Entry', scroll)
            objectType:Dock(TOP)
            //objectType:DockMargin(0, ashop.GetSize(20), 0, 0)
            objectType:SetInput(v[1], v[2], value[3].metadata[k], {required = true})
            objectType:AddSeparator()
    
            function objectType:OnSave(valueSave)
                if !self:ValidInput() then return end
                net.Start('ashop_SubObjectType_Edit')
                    net.WriteUInt(key, ashop.Config.BitsObjectType)
                    net.WriteUInt(value[4], ashop.Config.BitsObjectType)
                    net.WriteUInt(k, 7)
        
                    ashop.Network.GetWriteFunction(v[2], valueSave, {
                        required = true
                    })
                net.SendToServer()
            end
            objectType.boxcolor = ashop.GetColor('Grad2_0')
        end
    end

    local marginVertical = ashop.GetSize(20)
    local bonusPanelName = vgui.Create("DLabel", scroll)
    local m = ashop.GetSize(16)
    bonusPanelName:Dock(TOP)
    bonusPanelName:DockMargin(m, m, m, m/2)
    bonusPanelName:SetText(ashop.L('ItemList'))
    bonusPanelName:SetFont("ashop_14_600")
    bonusPanelName:SetMouseInputEnabled(true)
    bonusPanelName:SetKeyboardInputEnabled(true)
    bonusPanelName:SetTextColor(color_white)

    local createItem = vgui.Create('DButton', bonusPanelName)
    createItem:Dock(RIGHT)
    createItem:SetContentAlignment(6)
    createItem:SetText(ashop.L('Create'))
    createItem:SetTextColor(ashop.GetColor('White'))
    createItem:SetFont('ashop_14')
    createItem:SetPaintBackground(false)
    createItem:SetWide(createItem:GetContentSize())

    function createItem:DoClick()
        local selects = {}

        for k, v in pairs(ashop.rarity) do
            table.insert(selects, {v.name, v.id})
        end

        local a = vgui.Create('AShop_Form', ashop.menu)
        a:SetTitle('Create a Item')
        a:CreateEntry(true, ashop.L('Name'), TYPE_STRING, {
            required = true,
            maxLength = 24
        })
        a:CreateEntry(true, ashop.L('Rarity'), 'SELECT', {
            selects = selects,
            required = true
        })
        a:CreateEntry(false, ashop.L('Price'), 'UInt32')
        a:CreateEntry(false, ashop.L('PremiumPrice'), 'UInt32')
        a:CreateEntry(false, ashop.L('DeleteOnDeathWhenEquipped'), TYPE_BOOL)
        a:CreateEntry(false, ashop.L('PromotionStart'), 'DATE')
        a:CreateEntry(false, ashop.L('PromotionEnd'), 'DATE')
        a:CreateEntry(false, ashop.L('PromotionAmount'), 'UInt7')
        a:CreateEntry(false, ashop.L('PictureLink'), TYPE_STRING)
        a:CreateEntry(false, ashop.L('GroupRestrained'), 'SELECT', {
            selects = ashop.GetGroupRestrictsAsSelect(),
            default = ""
        })

        for k, v in SortedPairs(value[2].ItemParameters or {}) do
            if v.userEditable then continue end
            local p = a:CreateEntry(v.options and v.options.required, v.name, v.type, v.options, v.defaultValue)
            p.itemParam = k
        end

        // Loop ItemParameters
        function a:OnSend(name, rarity, price, premium_price, deleteOnDeath, promotion_start, promotion_end, promotion_amount, picture_link, group_restrained, ...)
            local t = {...}

            net.Start('ashop_Item_New')
                net.WriteUInt(key, ashop.Config.BitsObjectType)

                net.WriteBool(!value[1])

                if !value[1] then
                    net.WriteUInt(value[4], ashop.Config.BitsObjectType)
                end

                net.WriteString(name)
                net.WriteUInt(rarity, ashop.Config.BitsRarity)

                net.WriteBool(price)
                if price then
                    net.WriteUInt(price, 32)
                end

                net.WriteBool(premium_price)
                if premium_price then
                    net.WriteUInt(premium_price, 32)
                end

                net.WriteBool(deleteOnDeath)

                net.WriteBool(promotion_start)
                if promotion_start then
                    net.WriteUInt(promotion_start, 32)
                end

                net.WriteBool(promotion_end)
                if promotion_end then
                    net.WriteUInt(promotion_end, 32)
                end

                net.WriteBool(promotion_amount)
                if promotion_amount then
                    net.WriteUInt(promotion_amount, 7)
                end

                net.WriteBool(picture_link)
                if picture_link then
                    net.WriteString(picture_link)
                end

                net.WriteBool(group_restrained != nil and group_restrained != "")
                if group_restrained != nil and group_restrained != "" then
                    net.WriteUInt(group_restrained, ashop.Config.BitsGroupRank)
                end

                net.WriteBool(expireTime != nil)
                if expireTime != nil then
                    net.WriteUInt(expireTime, 32)
                end

                local incr = 0
                for k, v in SortedPairs(ashop.object_types[key].ItemParameters) do
                    if v.userEditable then continue end
                    incr = incr + 1

                    if t[incr] == nil then
                        net.WriteBool(false)
                    else
                        net.WriteBool(true)
                        ashop.Network.GetWriteFunction(v.type, t[incr], v.options)
                    end
                end
            net.SendToServer()
        end
        a:Center()
    end

    local items = vgui.Create('DIconLayout', scroll)
    items:Dock(TOP)
    items:SetSpaceY(marginVertical)
    items:SetSpaceX(marginVertical)
    items:DockMargin(0, 0, 0, 0)

    local itemWidth = math.floor((editor:GetWide() - marginVertical * 6) / 7) - 1
    local itemsByIDs = {}

    local function createUIItem(k, v)
        if key != v.object_types or !((v.sub_types and v.sub_types == value[3].id) or (!v.sub_types and !value[3])) then return end

        // Derma
        local p = vgui.Create("AShop_ShopItem", items)
        p:SetSize(itemWidth, ashop.GetSize(189))
        itemsByIDs[k] = p

        function p:Paint()
            p:SetItem(nil, k, true)
        end

        function p:DoClick()
            local itemCopy = table.Copy(v)
            // Hack
            itemCopy.id = -itemCopy.id
            ashop.items[itemCopy.id] = itemCopy

            local selects = {}
        
            for k, v in pairs(ashop.rarity) do
                table.insert(selects, {v.name, v.id})
            end
        
            local a = vgui.Create('AShop_Form', ashop.menu)
            a:SetTitle(ashop.L('ModifyAItem'))
            a:CenterVertical(0.5)
            a:CrossClose()

            local displayEdit = vgui.Create('EditablePanel', ashop.menu)
            displayEdit:SetPaintedManually(true)
            displayEdit:SetSize(ScrW()*0.1, ScrH()/2)
            displayEdit:SetZPos(12)

            local itemDisplay = vgui.Create('AShop_ShopItem', displayEdit)
            itemDisplay:Dock(TOP)
            itemDisplay:SetTall(displayEdit:GetWide())
            itemDisplay:DockMargin(0, 0, 0, marginVertical)

            // Hack
            // SetItem will override this paint, so we use SetItem only 1 time
            function itemDisplay:Paint()
                self:SetItem(nil, itemCopy, true)
            end

            local modelPanel = vgui.Create('AShop_DModelPanel', displayEdit)
            modelPanel:Dock(FILL)
            modelPanel:SetLookAt( Vector( 0, 0, 0 ) )
            modelPanel:SetModel(LocalPlayer():GetModel())
            modelPanel:EquipWeapon()
            modelPanel:DoClick()
            modelPanel:SetFOV( 45 )
            modelPanel.Entity:SetSequence("idle_passive")
            function modelPanel:LayoutEntity( ent ) end
            modelPanel:BoneFocus('ValveBiped.Bip01_Spine2')
            local plyItemTemp = modelPanel:EquipItem(nil, nil, itemCopy.id)

            function modelPanel:OnRemove()
                ashop.items[itemCopy.id] = nil
            end

            local realCenterX = (ashop.menu:GetWide() - displayEdit:GetWide() - a:GetWide() - marginVertical) /2
            a:SetPos(realCenterX, a:GetY())
            displayEdit:SetPos(a:GetWide() + a:GetX() + marginVertical, a:GetY())

            local oldPaint = a.Paint

            function a:Paint(w, h)
                oldPaint(self, w, h)
                DisableClipping(true)
                displayEdit:PaintManual()
                DisableClipping(false)
            end

            local oldRemoveA = a.OnRemove

            function a:OnRemove()
                if oldRemoveA then
                    oldRemoveA(a)
                end

                displayEdit:Remove()
            end

            local entries = {}
            table.insert(entries, a:CreateEntry(true, ashop.L('Name'), TYPE_STRING, {
                required = true,
                hideSave = false,
                itemNameParam = "name",
                maxLength = 24
            }, v.name))
            table.insert(entries, a:CreateEntry(true, ashop.L('Rarity'), 'SELECT', {
                selects = selects,
                hideSave = false,
                itemNameParam = "rarity",
                required = true
            },  v.rarity))
            table.insert(entries, a:CreateEntry(false, ashop.L('Price'), 'UInt32', {hideSave = false, itemNameParam = "price"}, v.price or 0))
            table.insert(entries, a:CreateEntry(false, ashop.L('PremiumPrice'), 'UInt32', {hideSave = false, itemNameParam = "premium_price"}, v.premium_price or 0))
            table.insert(entries, a:CreateEntry(false, ashop.L('DeleteOnDeathWhenEquipped'), TYPE_BOOL, {hideSave = false, itemNameParam = "delete_death"}, v.delete_death))
            table.insert(entries, a:CreateEntry(false, ashop.L('PromotionStart'), 'DATE', {hideSave = false, itemNameParam = "promotion_start"}, v.promotion_start))
            table.insert(entries, a:CreateEntry(false, ashop.L('PromotionEnd'), 'DATE', {hideSave = false, itemNameParam = "promotion_end"}, v.promotion_end))
            table.insert(entries, a:CreateEntry(false, ashop.L('PromotionAmount'), 'UInt7', {hideSave = false, itemNameParam = "promotion_amount"}, v.promotion_amount))
            table.insert(entries, a:CreateEntry(false, ashop.L('PictureLink'), TYPE_STRING, {hideSave = false, itemNameParam = "picture_link"}, v.picture_link))
            table.insert(entries, a:CreateEntry(false, ashop.L('GroupRestrained'), 'SELECT', {selects = ashop.GetGroupRestrictsAsSelect() or {}, outputType = 'UInt10', hideSave = false, itemNameParam = "group_restrained"}, v.group_restrained))
            table.insert(entries, a:CreateEntry(false, ashop.L('ExpireTime'), 'UInt32', {hideSave = false, itemNameParam = "expireTime"}, v.expireTime))

            for inputID, entryPanel in ipairs(entries) do
                function entryPanel:OnValueChanged(value)
                    if !self:ValidInput() then return end
                    itemCopy[self.options.itemNameParam] = value
                    itemDisplay:SetItem(nil, itemCopy, true)
                end
    
                function entryPanel:OnSave(value)
                    if !self:ValidInput() then return end

                    net.Start('ashop_Item_Edit')
                        net.WriteUInt(inputID, 7)
                        net.WriteUInt(k, ashop.Config.BitsItemID)

                        if inputID == 2 then
                            net.WriteUInt(value, ashop.Config.BitsRarity)
                        elseif inputID == 5 then
                            net.WriteBool(value)
                        else
                            ashop.Network.GetWriteFunction(entryPanel.type, value, self.options)
                        end

                    net.SendToServer()
                end
            end
        
            for itemParamID, itemParam in SortedPairs(value[2].ItemParameters or {}) do
                if itemParam.userEditable then continue end
                local o = table.Copy(itemParam.options or {})
                o.hideSave = false

                local defaultValue = (v.metadata or {})[itemParamID]

                if itemParam.type == TYPE_COLOR and defaultValue and !IsColor(defaultValue) then
                    defaultValue = Color(defaultValue.r, defaultValue.g, defaultValue.b, defaultValue.a)
                end

                local pEntry = a:CreateEntry(itemParam.options and itemParam.options.required, itemParam.name, itemParam.type, o, defaultValue)
                pEntry.itemParam = itemParamID

                function pEntry:OnValueChanged(saveValue)
                    if !self:ValidInput() then return end
                    local old = itemCopy.metadata[itemParamID]
                    itemCopy.metadata[itemParamID] = saveValue
                    itemDisplay:SetItem(nil, itemCopy, true)

                    if value[2].OnMetadataUpdate then
                        value[2].OnMetadataUpdate(modelPanel.Entity, modelPanel.Entity.ashop_data.items[plyItemTemp], itemCopy, itemParamID, old, saveValue)
                    end

                    //ashop.EquipChange(modelPanel.Entity, plyItemTemp, nil, true)
                    //ashop.EquipChange(modelPanel.Entity, plyItemTemp, nil, false)
                end

                function pEntry:OnSave(value)
                    if !self:ValidInput() then return end

                    net.Start('ashop_Item_Edit')
                        net.WriteUInt(itemParamID+11, 7)
                        net.WriteUInt(k, ashop.Config.BitsItemID)
                        ashop.Network.GetWriteFunction(self.type, value, itemParam.options)
                    net.SendToServer()
                end
            end
        end

        function p:DoRightClick()
            // Menus
            CloseDermaMenus()
            local menu = vgui.Create( "AShop_DMenu", p )

            for refundID, txt in ipairs({{
                ashop.L('WarningDeleteItem'),
                ashop.L('WarningDeleteItem'),
                ashop.L('WarningDeleteItem2')
            }, {
                ashop.L('WarningDeleteItemRefund'),
                ashop.L('WarningDeleteItemRefund'),
                ashop.L('WarningDeleteItemRefund2')
            }}) do
                menu:AddOption(txt[1], function()
                    ashop.ui.popAskbox(txt[2], txt[3], function()
                        net.Start('ashop_Item_Delete')
                            net.WriteUInt(k, ashop.Config.BitsItemID)
                            net.WriteBool(refundID == 1)
                        net.SendToServer()
                    end)
                end)
            end

            menu:AddOption(ashop.L('Duplicate'), function()
                net.Start('ashop_Item_New')
                    net.WriteUInt(key, ashop.Config.BitsObjectType)
        
                    net.WriteBool(v.sub_types)
        
                    if v.sub_types then
                        net.WriteUInt(v.sub_types, ashop.Config.BitsObjectType)
                    end
        
                    net.WriteString(v.name)
                    net.WriteUInt(v.rarity, ashop.Config.BitsRarity)
        
                    net.WriteBool(v.price)
                    if v.price then
                        net.WriteUInt(v.price, 32)
                    end
        
                    net.WriteBool(v.premium_price)
                    if v.premium_price then
                        net.WriteUInt(v.premium_price, 32)
                    end

                    net.WriteBool(v.deleteOnDeath)

                    net.WriteBool(v.promotion_start)
                    if v.promotion_start then
                        net.WriteUInt(v.promotion_start, 32)
                    end

                    net.WriteBool(v.promotion_end)
                    if v.promotion_end then
                        net.WriteUInt(v.promotion_end, 32)
                    end

                    net.WriteBool(v.promotion_amount != nil)
                    if v.promotion_amount != nil then
                        net.WriteUInt(v.promotion_amount, 7)
                    end

                    net.WriteBool(v.picture_link)
                    if v.picture_link then
                        net.WriteString(v.picture_link)
                    end

                    net.WriteBool(v.group_restrained)
                    if v.group_restrained then
                        net.WriteUInt(v.group_restrained, ashop.Config.BitsGroupRank)
                    end

                    net.WriteBool(v.expireTime)
                    if v.expireTime then
                        net.WriteUInt(v.expireTime, 32)
                    end
    
                    for k, itemParam in SortedPairs(ashop.object_types[key].ItemParameters) do
                        if itemParam.userEditable then continue end

                        if v.metadata[k] == nil then
                            net.WriteBool(false)
                        else
                            net.WriteBool(true)
                            ashop.Network.GetWriteFunction(itemParam.type, v.metadata[k], itemParam.options)
                        end
                    end
                net.SendToServer()
            end)

            menu:AddOption(ashop.L('ExportAsPremade'), function()
                local str = "        {"
                str = str .. '\n            name = "' .. v.name .. '",'
                str = str .. '\n            rendering = INSERT,'

                if !v.metadata then
                    str = str .. '\n            metadata = {}'
                else
                    str = str .. getFormatted(3, {metadata = v.metadata})
                end
                str = str .. "\n        },"

                print(str)
                SetClipboardText(str)
            end)

            menu:Open()
        end
    end

    for k, v in pairs(ashop.items) do
        createUIItem(k, v)
    end
    items:SizeToChildren(false, true)

    hook.Add('ashop_itemedit', 'refreshUI', function(item)
        if !IsValid(itemsByIDs[item]) then return end
        itemsByIDs[item]:SetItem(nil, item, true)
    end)

    hook.Add('ashop_itemnew', 'refreshUI', function(itemID, item)
        createUIItem(itemID, item)
    end)

    hook.Add('ashop_itemdelete', 'refreshUI', function(item)
        if !IsValid(itemsByIDs[item]) then return end
        itemsByIDs[item]:Remove()

        items:InvalidateLayout()
    end)
end

ashop.registerParameter(ashop.L('ObjectType'), DrawInterior, function()
    local o = {}

    for k, v in pairs(ashop.object_types) do
        if v.sub_cat then 
            for sub_cat, j in pairs(v.sub_cat) do
                table.insert(o, {j.name, k, {false, v, j, sub_cat}})
            end
        else
            if v.SubCategoriesParameters then continue end
            table.insert(o, {v.Name, k, {true, v}})
        end
    end

    return o
end, function()
    local selects = {}

    for k, v in pairs(ashop.object_types) do
        if v.NoChild or !v.DefaultSubCategories then continue end
        table.insert(selects, {v.Name, k})
    end

    local a = vgui.Create('AShop_Form', ashop.menu)
    a:SetTitle(ashop.L('CreateAObjectCategory'))
    a:CreateEntry(true, 'Name', TYPE_STRING, {
        maxLength = 24
    }).avoid = true
    
    local parent = a:CreateEntry(true, ashop.L('Parent'), 'SELECT', {
        selects = selects,
        default = ashop.L('SelectAParentType')
    })

    parent.avoid = true

    parent.OnValueChanged = function(s, index, name)
        for k, v in pairs(a.entries) do
            if !v.avoid then
                v:Remove()
            end
        end

        s:InvalidateLayout()

        if ashop.object_types[index].SlotDefault and !ashop.object_types[index].BlockSlotEdit then
            a:CreateEntry(true, ashop.L('HowMuchItemsAreEquipable'), "UInt5")
        end

        for k, v in pairs(ashop.object_types[index].SubCategoriesParameters or {}) do
            a:CreateEntry(true, v[1], v[2])
        end
    end

    function a:OnSend(name, index, ...)
        local t = {...}

        net.Start('ashop_SubCat_New')
            net.WriteString(name)
            net.WriteUInt(index, ashop.Config.BitsObjectType)

            if ashop.object_types[index].SlotDefault and !ashop.object_types[index].BlockSlotEdit then
                net.WriteUInt(t[1] or ashop.object_types[index].SlotDefault, 6)

                // Remove the first value of t, so w_bulk works correctly
                table.remove(t, 1)
            end

            local incr = 1
            for k, v in pairs(ashop.object_types[index].SubCategoriesParameters) do
                ashop.Network.GetWriteFunction(v[2], t[incr])
                incr = incr + 1
            end
        net.SendToServer()
    end
    a:Center()
end, function(but, settingButton, objectTarget)
    function but:DoRightClick()
        if !objectTarget[2].sub_cat then return end
        CloseDermaMenus()
        local menu = vgui.Create( "AShop_DMenu", but )

        menu:AddOption(ashop.L('Remove'), function()
            for k, v in pairs(ashop.items) do
                if v.object_types == objectTarget[2].id and v.sub_types == objectTarget[3].id then
                    ashop.DermaNotify(ashop.L('NeedToBeEmpty'), NOTIFY_ERROR, 3)
                    return
                end
            end

            ashop.ui.popAskbox(ashop.L('DeleteThisSubCategory', objectTarget[3].name), "", function()
                net.Start('ashop_ObjectType_Delete')
                    net.WriteUInt(objectTarget[2].id, ashop.Config.BitsObjectType)
                    net.WriteUInt(objectTarget[3].id, ashop.Config.BitsObjectType)
                net.SendToServer()
            end)
        end)

        menu:Open()
    end
end)]=])
A("addons/gms_ashop/lua/","ashop/code/ui/panels_settings/cl_pac3edit.lua",[=[
local function DrawInterior(editor, key, value, parent)
    local scroll = vgui.Create("DScrollPanel", editor)
    scroll:Dock(FILL)

    local nameContainer = vgui.Create('AShop_Entry', scroll)
    nameContainer:Dock(TOP)
    nameContainer:SetTall(0)
    nameContainer:IsRequired(true)
    nameContainer:SetInput(ashop.L('Name'), TYPE_STRING, value.name, {
        required = true,
        maxLength = 32,
        minLength = 4
    })
    nameContainer.boxcolor = ashop.GetColor('Grad2_0')
    nameContainer:AddSeparator()

    function nameContainer:OnSave(value)
        parent:SetText(value)
        net.Start('ashop_Pac3_Edit')
            net.WriteUInt(1, 3)
            net.WriteUInt(key, ashop.Config.BitsPac3)
            net.WriteString(value)
        net.SendToServer()
    end

    local idContainer = vgui.Create('AShop_Entry', scroll)
    idContainer:Dock(TOP)
    idContainer:SetTall(0)
    idContainer:IsRequired(true)
    idContainer:AddSeparator()

    idContainer:SetInput(ashop.L('ID'), "UInt8", key, {
        locked = true,
        required = true
    })
    idContainer.boxcolor = ashop.GetColor('Grad2_0')

    local modelAttachContainer = vgui.Create('AShop_Entry', scroll)
    modelAttachContainer:Dock(TOP)
    modelAttachContainer:IsRequired(false)
    modelAttachContainer:SetInput(ashop.L('ModelAttached'), TYPE_BOOL, value.model_attach, {
        required = true
    })
    modelAttachContainer.boxcolor = ashop.GetColor('Grad2_0')
    modelAttachContainer:AddSeparator()

    function modelAttachContainer:OnSave(value)
        net.Start('ashop_Pac3_Edit')
            net.WriteUInt(2, 3)
            net.WriteUInt(key, ashop.Config.BitsPac3)
            net.WriteBool(value)
        net.SendToServer()
    end

    local pac3Container = vgui.Create('AShop_Entry', scroll)
    pac3Container:Dock(TOP)
    pac3Container:SetInput(ashop.L('Pac3Code'), TYPE_STRING, value.outfit_text, {
        lineMultiplySize = 20,
        required = true
    })
    pac3Container:AddSeparator()

    function pac3Container:OnSave(value)
        net.Start('ashop_Pac3_Edit')
            net.WriteUInt(0, 3)
            net.WriteUInt(key, ashop.Config.BitsPac3)
            ashop.Network.W_Compress(value)
        net.SendToServer()
    end

    pac3Container.boxcolor = ashop.GetColor('Grad2_0')
end

ashop.registerParameter('Pac3', DrawInterior, function()
    local o = {}

    for k, v in pairs(ashop.pac3) do
        table.insert(o, {v.name, k, v})
    end

    return o
end, function()
    local a = vgui.Create('AShop_Form', ashop.menu)
    a:SetTitle(ashop.L('CreateAPac3'))
    a:CreateEntry(true, ashop.L('Name'), TYPE_STRING, {
        maxLength = 32,
        minLength = 4,
        required = true
    })
    a:CreateEntry(false, ashop.L('ModelAttached'), TYPE_BOOL)
    a:CreateEntry(true, ashop.L('Pac3Code'), TYPE_STRING, {
        lineMultiplySize = 20
    })

    function a:OnSend(name, modelAttach, pac3Code)
        net.Start('ashop_Pac3_New')
            net.WriteString(name)
            net.WriteBool(modelAttach)
            ashop.Network.W_Compress(pac3Code)
        net.SendToServer()
    end
    a:Center()
end, function(but, settingButton, objectTarget, completeObject)
    function but:DoRightClick()
        CloseDermaMenus()
        local menu = vgui.Create( "AShop_DMenu", but )
        menu:AddOption(ashop.L("Remove"), function()
            ashop.ui.popAskbox(ashop.L('AreYouSureToDeleteThis'), ashop.L('CantUndoOperation'), function()
                net.Start('ashop_Pac3_Delete')
                    net.WriteUInt(completeObject[2], ashop.Config.BitsPac3)
                net.SendToServer()
            end)
        end)

        menu:Open()
    end
end)]=])

