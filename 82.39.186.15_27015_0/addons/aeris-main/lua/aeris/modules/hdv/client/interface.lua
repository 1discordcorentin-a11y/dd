-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/hdv/client/interface.lua
local CFG = Aeris.HDV.Config
local cUI = CFG.UI
local tMat = CFG.Materials

local FRAME_H = 690
local GRID_COLS, GRID_GAP = 4, 10
local CARD_W, CARD_H = 195, 136
local ICON_SIZE = 46
local NAME_X, PRICE_X, TIME_X = 66, 0.48, 0.72

local TAB_MARKET, TAB_LISTINGS = 1, 2

local UI, COLORS

Aeris.HDV.AllListings    = Aeris.HDV.AllListings or {}
Aeris.HDV.MarketListings = Aeris.HDV.MarketListings or {}
Aeris.HDV.MyListings     = Aeris.HDV.MyListings or {}

net.Receive("Aeris:HDV:SyncListings", function()
    local bReset = net.ReadBool()
    local bLast = net.ReadBool()
    local tReplaced = {}
    local tReceived = {}

    for _ = 1, net.ReadUInt(16) do
        tReplaced[net.ReadUInt(32)] = true
    end

    for _ = 1, net.ReadUInt(16) do
        local id        = net.ReadUInt(32)
        local classname = net.ReadString()
        local count     = net.ReadUInt(16)
        local price     = net.ReadUInt(32)
        local steamid   = net.ReadString()
        local seller    = net.ReadString()
        local remaining = net.ReadUInt(32)

        tReplaced[id] = true
        tReceived[#tReceived + 1] = {
            id             = id,
            classname      = classname,
            count          = count,
            price          = price,
            seller         = seller,
            seller_steamid = steamid,
            timeEnd        = CurTime() + remaining,
        }
    end

    local tAll = {}
    if not bReset then
        for _, L in ipairs(Aeris.HDV.AllListings) do
            if not tReplaced[L.id] then tAll[#tAll + 1] = L end
        end
    end
    table.Add(tAll, tReceived)
    Aeris.HDV.AllListings = tAll

    if not bLast then return end

    local sSid = LocalPlayer():SteamID()
    local tMarket, tMine = {}, {}
    for _, L in ipairs(tAll) do
        if L.seller_steamid == sSid then
            tMine[#tMine + 1] = L
        else
            tMarket[#tMarket + 1] = L
        end
    end

    Aeris.HDV.MarketListings = tMarket
    Aeris.HDV.MyListings     = tMine

    if IsValid(Aeris.HDV.vInterface) then
        if Aeris.HDV.RefreshGrid then Aeris.HDV.RefreshGrid() end
        if Aeris.HDV.RefreshMyListings then Aeris.HDV:RefreshMyListings() end
    end
end)

function Aeris.HDV.SendAction(sNetName, fnWrite)
    local vFrame = Aeris.HDV.vInterface
    local eNPC   = IsValid(vFrame) and vFrame.eNPC
    if not IsValid(eNPC) then return end

    net.Start(sNetName)
    net.WriteEntity(eNPC)
    if fnWrite then fnWrite() end
    net.SendToServer()
end

local function FormatTime(iSeconds)
    if not iSeconds or iSeconds <= 0 then return "—" end
    local iH = math.floor(iSeconds / 3600)
    local iM = math.floor((iSeconds % 3600) / 60)
    local iS = iSeconds % 60
    return string.format("%02d:%02d:%02d", iH, iM, iS)
end

local function GetFilteredListings(sCategory, sSort, sSearch)
    local tAll = Aeris.HDV.MarketListings or {}
    local tFiltered = {}

    for _, tEntry in ipairs(tAll) do
        local tItem = Aeris.Items and Aeris.Items[tEntry.classname]
        local sName = (tItem and tItem.name or tEntry.classname):lower()
        local sCat  = tItem and tItem.category or "misc"

        if (sCategory == "all" or sCat == sCategory) and
           (sSearch == "" or sName:find(sSearch:lower(), 1, true)) then
            tFiltered[#tFiltered + 1] = tEntry
        end
    end

    if sSort == "price_asc" then
        table.sort(tFiltered, function(a, b) return a.price < b.price end)
    elseif sSort == "price_desc" then
        table.sort(tFiltered, function(a, b) return a.price > b.price end)
    end

    return tFiltered
end

local function CreateMarketCard(vGrid, tListing)
    local RNDX = Argon.RNDX
    local tItem = Aeris.Items and Aeris.Items[tListing.classname]
    local iW, iPad, iIcon = RY(CARD_W), RY(12), RY(ICON_SIZE)
    local iTextX = iPad + iIcon + RY(8)
    local iCount = tListing.count or 1
    local iPrice = (tListing.price or 0) * iCount
    local sNameFont, sSellerFont = Aeris:Font(20, "Bold"), Aeris:Font(18, "Medium")
    local sPriceFont = Aeris:Font(23, "Bold")
    local sName = UI.Fit(tItem and tItem.name or tListing.classname, sNameFont, iW - iTextX - iPad)
    local sSeller = UI.Fit(tListing.seller or "—", sSellerFont, iW - iTextX - iPad)

    local vCard = vGrid:Add("Aeris:Button")
    vCard:SetSize(iW, RY(CARD_H))
    vCard:SetText("")
    vCard.Paint = function(self, w, h)
        UI.DrawCard(self, w, h, self:IsHovered())
        if tItem and tItem.icon then
            RNDX.DrawMaterial(0, iPad, RY(16), iIcon, iIcon, color_white, Argon:Material(tItem.icon))
        end

        local iPriceY = h - RY(28)
        draw.SimpleText(sName, sNameFont, iTextX, RY(29), COLORS.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(sSeller, sSellerFont, iTextX, RY(50), COLORS.Soft, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        UI.DrawPrice(iPrice, iPad, iPriceY, sPriceFont, UI.GetPriceColor(iPrice), RY(22))
        draw.SimpleText("x" .. iCount, sNameFont, w - iPad, iPriceY, COLORS.Soft, TEXT_ALIGN_RIGHT, TEXT_ALIGN_CENTER)
    end

    vCard.DoClick = function()
        if not tListing.id then return end
        Aeris.HDV.SendAction("Aeris:HDV:BuyListing", function()
            net.WriteUInt(tListing.id, 32)
        end)
    end

    return vCard
end

local function CreateMyListingRow(vList, tListing, iRowW, iIndex)
    local tItem = Aeris.Items and Aeris.Items[tListing.classname]
    local iIcon = RY(ICON_SIZE)
    local sFont = Aeris:Font(23, "Bold")
    local sCount = " x" .. (tListing.count or 1)
    local iNameW = iRowW * PRICE_X - RY(NAME_X + 14) - Argon:GetTextWidth(sCount, sFont)
    local sName = UI.Fit(tItem and tItem.name or tListing.classname, sFont, iNameW) .. sCount

    local vRow = UI.CreateRow(vList, iIndex, function(_, h)
        if tItem and tItem.icon then
            Argon.RNDX.DrawMaterial(0, RY(8), (h - iIcon) / 2, iIcon, iIcon, color_white, Argon:Material(tItem.icon))
        end

        local iRemaining = tListing.timeEnd and math.max(0, math.floor(tListing.timeEnd - CurTime())) or 0
        draw.SimpleText(sName, sFont, RY(NAME_X), h / 2, COLORS.Text, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        UI.DrawPrice(tListing.price or 0, iRowW * PRICE_X, h / 2, sFont, COLORS.Text, RY(22))
        draw.SimpleText(FormatTime(iRemaining), Aeris:Font(20, "Medium"), iRowW * TIME_X, h / 2, COLORS.Soft,
            TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end)

    local vRemove = UI.CreateButton(vRow, {
        label = "Retirer",
        soft = true,
        run = function()
            if not tListing.id then return end
            Aeris.HDV.SendAction("Aeris:HDV:RemoveListing", function()
                net.WriteUInt(tListing.id, 32)
            end)
        end
    })
    vRemove.ClickSound = "common_remove"
    vRemove:SetSize(RY(104), RY(38))
    vRemove:SetPos(iRowW - RY(104), (vRow:GetTall() - RY(38)) / 2)
end

function Aeris.HDV.GetSellableItems()
    local tItems = {}
    local tInv = Aeris.Inventory and Aeris.Inventory.Client and Aeris.Inventory.Client.items or {}
    for sClass, iCount in pairs(tInv) do
        if iCount > 0 and Aeris.Inventory:CanLeaveInventory(sClass) then
            tItems[#tItems + 1] = { classname = sClass, count = iCount }
        end
    end
    table.sort(tItems, function(a, b)
        local nA = Aeris.Items and Aeris.Items[a.classname] and Aeris.Items[a.classname].name or a.classname
        local nB = Aeris.Items and Aeris.Items[b.classname] and Aeris.Items[b.classname].name or b.classname
        return nA < nB
    end)
    return tItems
end

local function CreateMarket(vFrame, iY, iH)
    local iW, iBarH = RY(UI.MAIN_W), RY(UI.BAR_H)
    local sCategory, sSort, sSearch = "all", "recent", ""

    local vMarket = vFrame:Add("DPanel")
    vMarket:SetPos(RY(UI.MAIN_X), iY)
    vMarket:SetSize(iW, iH)
    vMarket:SetPaintBackground(false)

    local tFiltered = {}
    local tState = {page = 1, perPage = cUI.per_page}
    function tState.CountItems()
        return #tFiltered
    end

    local vGrid
    function tState.RefreshGrid()
        if not IsValid(vGrid) then return end

        tFiltered = GetFilteredListings(sCategory, sSort, sSearch)
        UI.FillGrid(vGrid, tState, tFiltered, GRID_COLS, RY(GRID_GAP), "Aucun objet en vente.", CreateMarketCard)
    end
    Aeris.HDV.RefreshGrid = tState.RefreshGrid

    local function Refilter()
        tState.page = 1
        tState.RefreshGrid()
    end

    UI.CreateDropdown(vMarket, 0, 0, RY(190), iBarH, CFG.Categories, function(sId)
        sCategory = sId
        Refilter()
    end)
    UI.CreateDropdown(vMarket, RY(200), 0, RY(180), iBarH, CFG.SortOptions, function(sId)
        sSort = sId
        Refilter()
    end)
    UI.CreateSearch(vMarket, iW - RY(230 + 10) - iBarH, 0, RY(230), iBarH, "Rechercher...", function(sText)
        sSearch = sText
        Refilter()
    end)

    local vRefresh = vMarket:Add("Aeris:Button")
    vRefresh:SetPos(iW - iBarH, 0)
    vRefresh:SetSize(iBarH, iBarH)
    vRefresh:SetText("")
    vRefresh.ClickSound = "common_reset"
    vRefresh.Paint = function(self, w, h)
        local bHover = self:IsHovered()
        local iIcon = RY(18)
        Argon.RNDX.Draw(RY(12), 0, 0, w, h, bHover and COLORS.Brand or COLORS.Card)
        Argon.RNDX.DrawMaterial(0, (w - iIcon) / 2, (h - iIcon) / 2, iIcon, iIcon,
            bHover and color_white or COLORS.Brand, tMat.icon_refresh)
    end
    vRefresh.DoClick = function()
        Aeris.HDV.SendAction("Aeris:HDV:RequestListings")
    end

    vGrid = vMarket:Add("DPanel")
    vGrid:SetPos(0, iBarH + RY(12))
    vGrid:SetSize(iW, RY(CARD_H * 3 + GRID_GAP * 2))
    vGrid:SetPaintBackground(false)
    UI.CreatePagination(vMarket, tState, 0, iH - RY(UI.PAGE_BTN), iW)
    tState.RefreshGrid()
    UI.SlideIn(vMarket, vFrame, 0.08, 0, 0.6)

    return vMarket
end

local function CreateListings(vFrame, iY, iH)
    local iW = RY(UI.MAIN_W)
    local iFooterY = iH - RY(48)

    local vListings = vFrame:Add("DPanel")
    vListings:SetPos(RY(UI.MAIN_X), iY)
    vListings:SetSize(iW, iH)
    vListings:SetPaintBackground(false)
    vListings:SetVisible(false)

    local vList = UI.CreateScroll(vListings)
    vList:SetSize(iW, iFooterY - RY(12))

    local tRemoveAll = {label = "Tout retirer", soft = true}
    local function RemoveAll()
        Aeris.HDV.SendAction("Aeris:HDV:RemoveListing", function()
            net.WriteUInt(0, 32)
        end)
    end
    local vTotal = UI.CreateTotal(vListings, "Gain total", function()
        local iTotal = 0
        for _, tListing in ipairs(Aeris.HDV.MyListings) do
            iTotal = iTotal + (tListing.price or 0) * (tListing.count or 1)
        end

        return iTotal
    end, nil, function()
        tRemoveAll.run = #Aeris.HDV.MyListings > 0 and RemoveAll or nil

        return tRemoveAll
    end)
    vTotal:SetPos(0, iFooterY)

    function Aeris.HDV:RefreshMyListings()
        if not IsValid(vList) then return end

        vList:Clear()
        for iIndex, tListing in ipairs(self.MyListings) do
            CreateMyListingRow(vList, tListing, iW - RY(6 + 14), iIndex)
        end
        if #self.MyListings > 0 then return end

        local vEmpty = UI.CreateText(vList, "Vous n'avez aucun objet en vente.")
        vEmpty:Dock(TOP)
        vEmpty:DockMargin(0, RY(60), 0, 0)
        vEmpty:SetTall(RY(40))
    end
    Aeris.HDV:RefreshMyListings()
    UI.SlideIn(vListings, vFrame, 0.08, 0, 0.6)

    return vListings
end

function Aeris.HDV:OpenInterface(eNPC)
    UI = Aeris.NPC.UI
    COLORS = UI.Colors

    local iTab = TAB_MARKET
    local vFrame = UI.CreateFrame(self, FRAME_H, cUI.title)
    vFrame.eNPC = eNPC

    UI.CreateSidebar(vFrame, eNPC, cUI.npc_model, {label = "Mettre en vente", run = self.OpenSellDialog})

    local iContentY = RY(UI.CONTENT_Y + UI.BAR_H + 12)
    local iContentH = RY(FRAME_H - UI.PADDING) - iContentY
    local vMarket = CreateMarket(vFrame, iContentY, iContentH)
    local vListings = CreateListings(vFrame, iContentY, iContentH)

    UI.CreateTabBar(vFrame, {"Marché", function()
        return "Mes ventes " .. #self.MyListings .. "/" .. cUI.max_listings
    end}, function() return iTab end, function(iNewTab)
        if iNewTab == iTab then return end

        iTab = iNewTab
        vMarket:SetVisible(iTab == TAB_MARKET)
        vListings:SetVisible(iTab == TAB_LISTINGS)
        if iTab == TAB_MARKET then
            vMarket:PlaySlide()
            self.RefreshGrid()
        else
            vListings:PlaySlide()
            self:RefreshMyListings()
        end
    end)

    Aeris.Inventory:OnClientInventoryUpdated(function()
        if not IsValid(vFrame) or vFrame.bClosing then return end
        if iTab == TAB_LISTINGS then self:RefreshMyListings() end
    end)

    Aeris.HDV.SendAction("Aeris:HDV:RequestListings")
end

concommand.Add("aeris_hdv_menu", function()
    Aeris.HDV:OpenInterface()
end)

