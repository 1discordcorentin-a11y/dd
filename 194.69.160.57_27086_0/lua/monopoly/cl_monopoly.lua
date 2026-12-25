-- oink.industries
-- lua source: lua/monopoly/cl_monopoly.lua
include("sh_config.lua")

local LocalState = {
    Players = {}, TurnOrder = {}, CurrentTurn = 1, Properties = {}, Houses = {}, Log = {}, StartTime = os.time(), HasRolled = false, Auction = nil
}

local BGColor = Color(18, 18, 18, 245)
local HeaderColor = Color(10, 10, 10, 255)
local CardBGColor = Color(28, 28, 28, 255)
local AccentColor = Color(46, 204, 113)
local TextColor = Color(230, 230, 230)

local TitleBGColor = Color(154, 58, 40)
local TitleTextColor = Color(231, 106, 48)

local CamEnabled = true 
local TargetYaw = 0
local TargetPitch = 90
local TargetHeight = 220 
local CamYaw = 0
local CamPitch = 90
local CamHeight = 220

local function GetValidIcon(iconPath)
    if iconPath and type(iconPath) == "string" and iconPath ~= "" then
        return iconPath
    end
    return nil
end

local function PlayClientSound(soundKey)
    if not soundKey or soundKey == "" then return end

    local sfxPath = soundKey
    if Monopoly and Monopoly.Config and Monopoly.Config.SFX and Monopoly.Config.SFX[soundKey] then
        sfxPath = Monopoly.Config.SFX[soundKey]
    end

    if not sfxPath or sfxPath == "" then return end

    local vol = (Monopoly and Monopoly.Config and Monopoly.Config.Volume) or 0.3
    vol = math.Clamp(tonumber(vol) or 0.3, 0, 1)

    -- sound.Play with Level 0 forces a 2D UI sound, enabling precise volume scaling
    sound.Play(sfxPath, LocalPlayer():GetPos(), 0, 100, vol)
end

local ActiveBanners = {}
net.Receive("Monopoly_NotifyBanner", function()
    local title = net.ReadString()
    local text = net.ReadString()
    local color = net.ReadColor()
    table.insert(ActiveBanners, { title = title, text = text, color = color, time = CurTime() })
    PlayClientSound("Notify")
end)

hook.Add("HUDPaint", "Monopoly_DrawBanners", function()
    if ActiveBanners[1] == nil then return end
    local yOffset = 50
    local scrW = ScrW()

    for i = #ActiveBanners, 1, -1 do
        local banner = ActiveBanners[i]
        local life = CurTime() - banner.time

        if life > 5 then
            table.remove(ActiveBanners, i)
        else
            local alpha = life < 0.5 and (life / 0.5) * 255 or (life > 4.5 and ((5 - life) / 0.5) * 255 or 255)
            local targetY = life < 0.5 and Lerp(life / 0.5, -100, yOffset) or yOffset
            
            surface.SetFont("DermaDefaultBold")
            local tW = surface.GetTextSize(banner.text)
            local titleW = surface.GetTextSize(banner.title)
            local boxW = math.max(300, tW + 40, titleW + 40)
            
            draw.RoundedBox(8, (scrW / 2) - (boxW / 2), targetY, boxW, 60, Color(25, 25, 25, alpha * 0.95))
            draw.RoundedBoxEx(8, (scrW / 2) - (boxW / 2), targetY, boxW, 25, Color(banner.color.r, banner.color.g, banner.color.b, alpha), true, true, false, false)
            
            draw.SimpleText(banner.title, "DermaDefaultBold", scrW / 2, targetY + 12, Color(255, 255, 255, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            draw.SimpleText(banner.text, "DermaDefaultBold", scrW / 2, targetY + 40, Color(200, 200, 200, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            yOffset = yOffset + 70
        end
    end
end)

net.Receive("Monopoly_EndGameStats", function()
    local stats = net.ReadTable()
    local StatsFrame = vgui.Create("DFrame")
    StatsFrame:SetSize(400, 320) StatsFrame:Center() StatsFrame:MakePopup() StatsFrame:SetTitle("")
    StatsFrame.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, BGColor)
        draw.RoundedBoxEx(8, 0, 0, w, 50, Color(241, 196, 15), true, true, false, false)
        draw.SimpleText("MATCH CONCLUDED", "DermaLarge", w/2, 25, Color(20, 20, 20), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("WINNER: " .. stats.name, "DermaLarge", w/2, 80, AccentColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText("Final Wealth: $" .. stats.money, "DermaDefaultBold", 20, 130, TextColor)
        draw.SimpleText("Properties Bought: " .. stats.properties, "DermaDefaultBold", 20, 160, TextColor)
        draw.SimpleText("Rent Paid: $" .. stats.rentPaid, "DermaDefaultBold", 20, 190, Color(231, 76, 60))
        draw.SimpleText("Rent Collected: $" .. stats.rentCollected, "DermaDefaultBold", 20, 220, Color(46, 204, 113))
        draw.SimpleText("Turns Played: " .. stats.turns, "DermaDefaultBold", 20, 250, TextColor)
    end
    local btnClose = vgui.Create("DButton", StatsFrame) btnClose:SetSize(200, 35) btnClose:SetPos(100, 275) btnClose:SetText("CLOSE")
    btnClose:SetTextColor(TextColor) btnClose.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(192, 57, 43)) end
    btnClose.DoClick = function() PlayClientSound("Click") StatsFrame:Close() end
end)

net.Receive("Monopoly_UpdateState", function()
    local boardEnt = net.ReadEntity()
    local state = net.ReadTable()
    if IsValid(boardEnt) then boardEnt.LocalState = state end

    if IsValid(LocalPlayer().MonopolyActiveBoard) and LocalPlayer().MonopolyActiveBoard == boardEnt then
        LocalState = state
        if IsValid(MonopolyFrame) and MonopolyFrame.RefreshData then MonopolyFrame:RefreshData() end
    end
end)

net.Receive("Monopoly_ShowCardPopup", function()
    local title = net.ReadString()
    local desc = net.ReadString()
    table.insert(ActiveBanners, { title = title, text = desc, color = Color(155, 89, 182), time = CurTime() })
    PlayClientSound("Card")
end)

net.Receive("Monopoly_JailWarning", function()
    Derma_Message("You have been sent to jail!\n\nYou must pay the $50 bail, use a card, or attempt rolling doubles (up to 3 turns) to escape.", "JAIL WARNING", "Understood")
end)

net.Receive("Monopoly_BankruptcyPopup", function()
    local boardEnt = net.ReadEntity()
    Derma_Query(
        "You are in DEBT! You must manage and sell your assets in the Assets tab to regain a positive balance. Alternatively, you can declare bankruptcy and surrender.",
        "BANKRUPTCY WARNING",
        "Manage Assets", function() PlayClientSound("Click") end,
        "Declare Bankruptcy (Quit)", function() PlayClientSound("Error") net.Start("Monopoly_Interact") net.WriteString("declare_bankruptcy") net.WriteEntity(boardEnt) net.SendToServer() end
    )
end)

local ActiveTradePanels = {}

local function LayoutTradePanels()
    local startY = 40
    for _, pnl in ipairs(ActiveTradePanels) do
        if IsValid(pnl) then
            pnl:SetPos(470, startY)
            startY = startY + pnl:GetTall() + 10
        end
    end
end

local function AddTradeOfferWindow(title, desc, boardEnt, responseAction)
    local pnl = vgui.Create("DFrame")
    pnl:SetSize(320, 95)
    pnl:SetPos(470, 40)
    pnl:SetTitle("")
    pnl:ShowCloseButton(false)
    pnl:MakePopup()
    pnl:SetKeyboardInputEnabled(false)

    pnl.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, BGColor)
        draw.RoundedBoxEx(8, 0, 0, w, 28, Color(41, 128, 185), true, true, false, false)
        draw.SimpleText(title, "DermaDefaultBold", 10, 14, Color(255, 255, 255), TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        draw.SimpleText(desc, "DermaDefault", 10, 36, TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    end

    local btnAccept = vgui.Create("DButton", pnl)
    btnAccept:SetPos(10, 62)
    btnAccept:SetSize(145, 26)
    btnAccept:SetText("ACCEPT")
    btnAccept:SetTextColor(TextColor)
    btnAccept:SetFont("DermaDefaultBold")
    btnAccept.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(39, 174, 96)) end
    btnAccept.DoClick = function()
        PlayClientSound("Click")
        net.Start("Monopoly_Interact")
        net.WriteString(responseAction)
        net.WriteEntity(boardEnt)
        net.WriteBool(true)
        net.SendToServer()
        pnl:Remove()
        table.RemoveByValue(ActiveTradePanels, pnl)
        LayoutTradePanels()
    end

    local btnDecline = vgui.Create("DButton", pnl)
    btnDecline:SetPos(165, 62)
    btnDecline:SetSize(145, 26)
    btnDecline:SetText("DECLINE")
    btnDecline:SetTextColor(TextColor)
    btnDecline:SetFont("DermaDefaultBold")
    btnDecline.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(192, 57, 43)) end
    btnDecline.DoClick = function()
        PlayClientSound("Click")
        net.Start("Monopoly_Interact")
        net.WriteString(responseAction)
        net.WriteEntity(boardEnt)
        net.WriteBool(false)
        net.SendToServer()
        pnl:Remove()
        table.RemoveByValue(ActiveTradePanels, pnl)
        LayoutTradePanels()
    end

    table.insert(ActiveTradePanels, pnl)
    LayoutTradePanels()
    PlayClientSound("Notify")
end

net.Receive("Monopoly_SaleOfferNotify", function()
    local sellerName = net.ReadString()
    local spaceName = net.ReadString()
    local price = net.ReadUInt(32)
    local boardEnt = net.ReadEntity()
    AddTradeOfferWindow("Property Trade Offer", string.format("%s offers %s for $%d.", sellerName, spaceName, price), boardEnt, "respond_sale")
end)

net.Receive("Monopoly_CardOfferNotify", function()
    local sellerName = net.ReadString()
    local cardTitle = net.ReadString()
    local price = net.ReadUInt(32)
    local boardEnt = net.ReadEntity()
    AddTradeOfferWindow("Card Trade Offer", string.format("%s offers '%s' for $%d.", sellerName, cardTitle, price), boardEnt, "respond_card_offer")
end)

local TokenMenuFrame = nil
local function OpenTokenSelectionMenu(boardEnt)
    if IsValid(TokenMenuFrame) then return end 
    TokenMenuFrame = vgui.Create("DFrame")
    TokenMenuFrame:SetSize(430, 320)
    TokenMenuFrame:Center()
    TokenMenuFrame:MakePopup()
    TokenMenuFrame:ShowCloseButton(false)
    TokenMenuFrame:SetTitle("")
    TokenMenuFrame.OnRemove = function() TokenMenuFrame = nil end

    TokenMenuFrame.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, BGColor)
        draw.RoundedBoxEx(8, 0, 0, w, 40, HeaderColor, true, true, false, false)
        draw.SimpleText("SELECT YOUR TOKEN", "DermaDefaultBold", 15, 20, TextColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
    end

    local closeBtn = vgui.Create("DButton", TokenMenuFrame)
    closeBtn:SetSize(30, 30) closeBtn:SetPos(390, 5) closeBtn:SetText("X") closeBtn:SetTextColor(Color(231, 76, 60))
    closeBtn.Paint = function() end 
    closeBtn.DoClick = function() 
        PlayClientSound("Click")
        TokenMenuFrame:Close() 
        LocalPlayer().MonopolyActiveBoard = nil 
    end

    local scroll = vgui.Create("DScrollPanel", TokenMenuFrame)
    scroll:Dock(FILL) scroll:DockMargin(15, 25, 15, 15)
    local list = vgui.Create("DIconLayout", scroll)
    list:Dock(FILL) list:SetSpaceX(15) list:SetSpaceY(15)

    local takenTokens = {}
    local boardState = boardEnt.LocalState or {}
    for _, pData in pairs(boardState.Players or {}) do
        if pData.tokenIndex then takenTokens[pData.tokenIndex] = true end
    end

    for idx, tokenData in ipairs(Monopoly.Tokens or {}) do
        local btn = list:Add("DButton")
        btn:SetSize(115, 115) btn:SetText("")
        local isTaken = takenTokens[idx]
        
        btn.Paint = function(s, w, h) draw.RoundedBox(6, 0, 0, w, h, isTaken and Color(60, 60, 60, 180) or (s:IsHovered() and AccentColor or CardBGColor)) end

        local icon = vgui.Create("DModelPanel", btn)
        icon:SetSize(75, 75) icon:SetPos(20, 5) icon:SetModel(tokenData.model) icon:SetMouseInputEnabled(false)
        if IsValid(icon.Entity) then
            local mn, mx = icon.Entity:GetRenderBounds()
            icon:SetCamPos(mn:Distance(mx) * Vector(1.3, 1.3, 1.3)) icon:SetLookAt((mn + mx) / 2)
        end

        local label = vgui.Create("DLabel", btn)
        label:SetPos(0, 88) label:SetSize(115, 20) label:SetText(isTaken and "[TAKEN]" or tokenData.name) label:SetContentAlignment(8)
        label:SetFont("DermaDefaultBold") label:SetTextColor(isTaken and Color(150, 150, 150) or TextColor)

        if not isTaken then
            btn.DoClick = function()
                PlayClientSound("Click")
                net.Start("Monopoly_SelectToken") net.WriteUInt(idx, 8) net.WriteEntity(boardEnt) net.SendToServer()
                TokenMenuFrame:Close()
            end
        end
    end
end

local function OpenRightHUD()
    if IsValid(MonopolyHUDFrame) then MonopolyHUDFrame:Remove() end
    MonopolyHUDFrame = vgui.Create("DFrame")
    MonopolyHUDFrame:SetSize(220, 260)
    MonopolyHUDFrame:SetPos(ScrW() - 240, ScrH() / 2 - 130)
    MonopolyHUDFrame:ShowCloseButton(false)
    MonopolyHUDFrame:SetTitle("")

    MonopolyHUDFrame.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, BGColor)
        draw.RoundedBoxEx(8, 0, 0, w, 35, HeaderColor, true, true, false, false)
        draw.SimpleText("GAME INFO", "DermaDefaultBold", 15, 17, AccentColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
        
        local elapsed = os.time() - (LocalState.StartTime or os.time())
        local mins, secs = math.floor(elapsed / 60), elapsed % 60
        draw.SimpleText(string.format("Time: %02d:%02d", mins, secs), "DermaDefaultBold", 15, 55, TextColor)
        draw.SimpleText("Active Players: " .. table.Count(LocalState.Players or {}), "DermaDefaultBold", 15, 75, TextColor)
        draw.SimpleText("CAMERA ROTATION & ZOOM", "DermaDefaultBold", 15, 105, Color(180, 180, 180))
    end
    
    local btnUp = vgui.Create("DButton", MonopolyHUDFrame)
    btnUp:SetPos(90, 130) btnUp:SetSize(40, 35) btnUp:SetText("▲") btnUp:SetTextColor(TextColor)
    btnUp.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, CardBGColor) end
    btnUp.DoClick = function() PlayClientSound("Click") TargetPitch = math.Clamp(TargetPitch - 10, 30, 90) end

    local btnDown = vgui.Create("DButton", MonopolyHUDFrame)
    btnDown:SetPos(90, 175) btnDown:SetSize(40, 35) btnDown:SetText("▼") btnDown:SetTextColor(TextColor)
    btnDown.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, CardBGColor) end
    btnDown.DoClick = function() PlayClientSound("Click") TargetPitch = math.Clamp(TargetPitch + 10, 30, 90) end

    local btnLeft = vgui.Create("DButton", MonopolyHUDFrame)
    btnLeft:SetPos(45, 175) btnLeft:SetSize(40, 35) btnLeft:SetText("◄") btnLeft:SetTextColor(TextColor)
    btnLeft.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, CardBGColor) end
    btnLeft.DoClick = function() PlayClientSound("Click") TargetYaw = TargetYaw + 20 end

    local btnRight = vgui.Create("DButton", MonopolyHUDFrame)
    btnRight:SetPos(135, 175) btnRight:SetSize(40, 35) btnRight:SetText("►") btnRight:SetTextColor(TextColor)
    btnRight.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, CardBGColor) end
    btnRight.DoClick = function() PlayClientSound("Click") TargetYaw = TargetYaw - 20 end

    local btnZoomIn = vgui.Create("DButton", MonopolyHUDFrame)
    btnZoomIn:SetPos(45, 130) btnZoomIn:SetSize(40, 35) btnZoomIn:SetText("+") btnZoomIn:SetTextColor(TextColor)
    btnZoomIn.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, CardBGColor) end
    btnZoomIn.DoClick = function() PlayClientSound("Click") TargetHeight = math.Clamp(TargetHeight - 25, 40, 700) end

    local btnZoomOut = vgui.Create("DButton", MonopolyHUDFrame)
    btnZoomOut:SetPos(135, 130) btnZoomOut:SetSize(40, 35) btnZoomOut:SetText("-") btnZoomOut:SetTextColor(TextColor)
    btnZoomOut.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, CardBGColor) end
    btnZoomOut.DoClick = function() PlayClientSound("Click") TargetHeight = math.Clamp(TargetHeight + 25, 40, 700) end

    local btnReset = vgui.Create("DButton", MonopolyHUDFrame)
    btnReset:SetPos(15, 220) btnReset:SetSize(190, 25) btnReset:SetText("RESET CAMERA") btnReset:SetTextColor(TextColor)
    btnReset.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(52, 73, 94)) end
    btnReset.DoClick = function() PlayClientSound("Click") TargetYaw = 0 TargetPitch = 90 TargetHeight = 220 end
end

net.Receive("Monopoly_OpenUI", function()
    local boardEnt = net.ReadEntity()
    local needsTokenChoice = net.ReadBool()
    if not IsValid(boardEnt) then return end
    LocalPlayer().MonopolyActiveBoard = boardEnt

    if needsTokenChoice then 
        OpenTokenSelectionMenu(boardEnt)
        return 
    end
    
    if IsValid(MonopolyFrame) then MonopolyFrame:Remove() end
    OpenRightHUD()

    MonopolyFrame = vgui.Create("DFrame")
    MonopolyFrame:SetSize(420, 750)
    MonopolyFrame:SetPos(40, ScrH() / 2 - 375)
    MonopolyFrame:MakePopup() 
    MonopolyFrame:SetKeyboardInputEnabled(false) 
    MonopolyFrame:ShowCloseButton(false)
    MonopolyFrame:SetTitle("")
    MonopolyFrame.OnRemove = function() 
        LocalPlayer().MonopolyActiveBoard = nil 
        if IsValid(MonopolyHUDFrame) then MonopolyHUDFrame:Remove() end
    end

    MonopolyFrame.Paint = function(s, w, h) draw.RoundedBox(8, 0, 0, w, h, BGColor) end

    local closeBtn = vgui.Create("DButton", MonopolyFrame)
    closeBtn:SetSize(30, 30) closeBtn:SetPos(380, 8) closeBtn:SetText("X") closeBtn:SetTextColor(Color(231, 76, 60))
    closeBtn.Paint = function() end 
    closeBtn.DoClick = function() PlayClientSound("Click") MonopolyFrame:Close() end

    -- [[ GAME TITLE BANNER ]]
    local titleBanner = vgui.Create("DPanel", MonopolyFrame)
    titleBanner:SetPos(12, 12)
    titleBanner:SetSize(396, 42)
    titleBanner.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, TitleBGColor)
        draw.SimpleText("gMonopoly", "DermaLarge", w / 2, h / 2, TitleTextColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    -- [[ BANK BALANCE BANNER ]]
    local moneyBanner = vgui.Create("DPanel", MonopolyFrame)
    moneyBanner:SetPos(12, 60)
    moneyBanner:SetSize(396, 68)
    moneyBanner.Paint = function(s, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Color(39, 174, 96, 60))
        draw.RoundedBox(6, 2, 2, w - 4, h - 4, Color(25, 25, 25, 255))
        local myData = LocalState.Players[LocalPlayer():SteamID()]
        local moneyStr = myData and string.format("$ %d", myData.money) or "$ 0"
        draw.SimpleText("YOUR BANK BALANCE", "DermaDefaultBold", w / 2, 18, Color(170, 170, 170), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
        draw.SimpleText(moneyStr, "DermaLarge", w / 2, 44, AccentColor, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    end

    local propertySheet = vgui.Create("DPropertySheet", MonopolyFrame)
    propertySheet:SetPos(12, 134) propertySheet:SetSize(396, 604)
    propertySheet.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, BGColor) end

    local tabDashboard = vgui.Create("DPanel", propertySheet)
    tabDashboard.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, BGColor) end

    local turnLabel = vgui.Create("DLabel", tabDashboard)
    turnLabel:SetPos(10, 8) turnLabel:SetSize(376, 20) turnLabel:SetFont("DermaDefaultBold") turnLabel:SetTextColor(AccentColor)

    local playersContainer = vgui.Create("DScrollPanel", tabDashboard)
    playersContainer:SetPos(10, 35) playersContainer:SetSize(376, 100)
    playersContainer.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, CardBGColor) end

    local logScroll = vgui.Create("DScrollPanel", tabDashboard)
    logScroll:SetPos(10, 145) logScroll:SetSize(376, 185)
    logScroll.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, CardBGColor) end

    local btnRoll = vgui.Create("DButton", tabDashboard)
    btnRoll:SetFont("DermaDefaultBold") btnRoll:SetTextColor(TextColor)
    
    local btnJail = vgui.Create("DButton", tabDashboard)
    btnJail:SetFont("DermaDefaultBold") btnJail:SetTextColor(TextColor) btnJail:SetText("PAY $50 BAIL")
    btnJail.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(211, 166, 15)) end
    btnJail.DoClick = function() 
        PlayClientSound("Click")
        net.Start("Monopoly_Interact") net.WriteString("pay_jail") net.WriteEntity(boardEnt) net.SendToServer() 
    end
    
    local btnBuy = vgui.Create("DButton", tabDashboard)
    btnBuy:SetFont("DermaDefaultBold") btnBuy:SetTextColor(TextColor) btnBuy:SetText("BUY / UPGRADE")
    btnBuy.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(41, 128, 185)) end
    btnBuy.DoClick = function() 
        PlayClientSound("Click")
        net.Start("Monopoly_Interact") net.WriteString("buy") net.WriteEntity(boardEnt) net.SendToServer() 
    end

    local btnAuction = vgui.Create("DButton", tabDashboard)
    btnAuction:SetFont("DermaDefaultBold") btnAuction:SetTextColor(TextColor) btnAuction:SetText("PASS & AUCTION")
    btnAuction.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(142, 68, 173)) end
    btnAuction.DoClick = function() 
        PlayClientSound("Click")
        net.Start("Monopoly_Interact") net.WriteString("auction_pass") net.WriteEntity(boardEnt) net.SendToServer() 
    end

    local auctionPanel = vgui.Create("DPanel", tabDashboard)
    auctionPanel:SetPos(10, 340) auctionPanel:SetSize(376, 95)
    auctionPanel:SetVisible(false)
    auctionPanel.Paint = function(s, w, h) 
        draw.RoundedBox(8, 0, 0, w, h, Color(142, 68, 173, 80)) 
        draw.RoundedBox(6, 2, 2, w-4, h-4, Color(30, 15, 35, 255)) 
    end
    
    local aucTitle = vgui.Create("DLabel", auctionPanel)
    aucTitle:SetPos(0, 8) aucTitle:SetSize(376, 20) aucTitle:SetFont("DermaDefaultBold") aucTitle:SetTextColor(Color(220, 180, 255)) aucTitle:SetContentAlignment(5)
    
    auctionPanel.Think = function(s)
        if LocalState.Auction then
            local tl = math.max(0, LocalState.Auction.endTime - os.time())
            aucTitle:SetText(string.format("AUCTION: %s | %ds left", Monopoly.Board[LocalState.Auction.space].name, tl))
        end
    end
    
    local aucInfo = vgui.Create("DLabel", auctionPanel)
    aucInfo:SetPos(0, 28) aucInfo:SetSize(376, 20) aucInfo:SetFont("DermaDefaultBold") aucInfo:SetTextColor(Color(255, 255, 255)) aucInfo:SetContentAlignment(5)

    local bidEntry = vgui.Create("DTextEntry", auctionPanel)
    bidEntry:SetPos(55, 55) bidEntry:SetSize(160, 32) bidEntry:SetNumeric(true) bidEntry:SetFont("DermaDefaultBold")
    bidEntry.OnGetFocus = function() MonopolyFrame:SetKeyboardInputEnabled(true) end
    bidEntry.OnLoseFocus = function() MonopolyFrame:SetKeyboardInputEnabled(false) end
    
    local btnSubmitBid = vgui.Create("DButton", auctionPanel)
    btnSubmitBid:SetPos(225, 55) btnSubmitBid:SetSize(100, 32) btnSubmitBid:SetText("PLACE BID") btnSubmitBid:SetTextColor(Color(255,255,255)) btnSubmitBid:SetFont("DermaDefaultBold")
    btnSubmitBid.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(142, 68, 173)) end
    btnSubmitBid.DoClick = function() 
        PlayClientSound("Click")
        local bAmount = tonumber(bidEntry:GetValue())
        if bAmount and bAmount > 0 then net.Start("Monopoly_Interact") net.WriteString("auction_bid") net.WriteEntity(boardEnt) net.WriteUInt(bAmount, 32) net.SendToServer() end
        bidEntry:SetText("")
    end

    local btnToggleCam = vgui.Create("DButton", tabDashboard)
    btnToggleCam:SetPos(10, 448) btnToggleCam:SetSize(376, 32) btnToggleCam:SetText("TOGGLE CHAIR CAMERA") btnToggleCam:SetTextColor(TextColor) btnToggleCam:SetFont("DermaDefaultBold")
    btnToggleCam.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(127, 140, 141)) end
    btnToggleCam.DoClick = function(s) PlayClientSound("Click") CamEnabled = not CamEnabled end

    local btnLeave = vgui.Create("DButton", tabDashboard)
    btnLeave:SetPos(10, 488) btnLeave:SetSize(376, 32) btnLeave:SetText("LEAVE GAME") btnLeave:SetTextColor(TextColor) btnLeave:SetFont("DermaDefaultBold")
    btnLeave.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(192, 57, 43)) end
    btnLeave.DoClick = function() 
        PlayClientSound("Error")
        net.Start("Monopoly_Interact") net.WriteString("leave") net.WriteEntity(boardEnt) net.SendToServer() 
        MonopolyFrame:Close() 
    end

    local tabIconDash = Monopoly.Config and Monopoly.Config.TabIcons and Monopoly.Config.TabIcons.Dashboard
    propertySheet:AddSheet("Dashboard", tabDashboard, GetValidIcon(tabIconDash))

    local tabProperties = vgui.Create("DPanel", propertySheet)
    tabProperties.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, BGColor) end
    local propScroll = vgui.Create("DScrollPanel", tabProperties)
    propScroll:SetPos(10, 10) propScroll:SetSize(376, 530)
    local tabIconAssets = Monopoly.Config and Monopoly.Config.TabIcons and Monopoly.Config.TabIcons.Assets
    propertySheet:AddSheet("Assets", tabProperties, GetValidIcon(tabIconAssets))

    local tabCards = vgui.Create("DPanel", propertySheet)
    tabCards.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, BGColor) end
    local cardInvLayout = vgui.Create("DIconLayout", tabCards) cardInvLayout:Dock(FILL) cardInvLayout:SetSpaceY(5) cardInvLayout:DockMargin(10, 10, 10, 10)
    local tabIconInv = Monopoly.Config and Monopoly.Config.TabIcons and Monopoly.Config.TabIcons.Inventory
    propertySheet:AddSheet("Inventory", tabCards, GetValidIcon(tabIconInv))

    local tabRules = vgui.Create("DPanel", propertySheet)
    tabRules.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, BGColor) end
    local ruleScroll = vgui.Create("DScrollPanel", tabRules) ruleScroll:Dock(FILL) ruleScroll:DockMargin(10, 10, 10, 10)
    
    local ruleText = [[
Welcome to gMonopoly!

1. HOW TO PLAY
Roll the dice and advance your token. You may buy properties you land on. If you decline, it goes to AUCTION where anyone can bid.

2. DOUBLES
Rolling identical numbers allows you to take an extra turn. Rolling doubles 3 times in a row sends you to JAIL.

3. BUILDING
You must own all properties of a color group to build houses. You must build evenly across the group.

4. JAIL
Pay $50 bail or try rolling doubles to escape.

5. BANKRUPTCY
If you owe money and have negative cash, you must sell assets back to the bank for 50% of their value or trade with players.
    ]]
    local ruleLbl = vgui.Create("DLabel", ruleScroll)
    ruleLbl:Dock(TOP)
    ruleLbl:SetWrap(true)
    ruleLbl:SetAutoStretchVertical(true)
    ruleLbl:SetText(ruleText)
    ruleLbl:SetFont("DermaDefaultBold")
    ruleLbl:SetTextColor(Color(200, 200, 200))
    local tabIconManual = Monopoly.Config and Monopoly.Config.TabIcons and Monopoly.Config.TabIcons.Manual
    propertySheet:AddSheet("Manual", tabRules, GetValidIcon(tabIconManual))

    function MonopolyFrame:RefreshData()
        local mySid = LocalPlayer():SteamID()
        local myData = LocalState.Players[mySid]
        local currentTurnSid = LocalState.TurnOrder[LocalState.CurrentTurn]
        local turnPlayer = LocalState.Players[currentTurnSid]
        local isMyTurn = (currentTurnSid == mySid)

        turnLabel:SetText(string.format("Turn: %s", turnPlayer and turnPlayer.name or "Waiting..."))

        btnRoll:SetVisible(false) btnBuy:SetVisible(false) btnAuction:SetVisible(false) btnJail:SetVisible(false) auctionPanel:SetVisible(false)

        if LocalState.Auction then
            auctionPanel:SetVisible(true)
            local curBid = LocalState.Auction.highestBid
            local bdr = LocalState.Auction.highestBidder and LocalState.Players[LocalState.Auction.highestBidder].name or "None"
            aucInfo:SetText(string.format("Highest Bid: $%d (%s)", curBid, bdr))
            
        elseif isMyTurn and myData then
            if myData.IsRolling then
                btnRoll:SetVisible(false)
                btnBuy:SetVisible(false)
                btnAuction:SetVisible(false)
                btnJail:SetVisible(false)
            elseif LocalState.HasRolled then
                local currentSpace = Monopoly.Board[myData.position]
                local isBuyableSpace = not myData.inJail and currentSpace and (currentSpace.type == "property" or currentSpace.type == "railroad" or currentSpace.type == "utility")
                local ownerSid = LocalState.Properties[myData.position]
                local canBuyOrUpgrade = isBuyableSpace and (not ownerSid or ownerSid == mySid)
                local canAuction = isBuyableSpace and not ownerSid

                btnBuy:SetVisible(canBuyOrUpgrade)
                btnAuction:SetVisible(canAuction)

                if myData.canRollAgain then
                    btnRoll:SetVisible(true)
                    btnRoll:SetText("ROLL AGAIN (DOUBLES)")
                    btnRoll.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(39, 174, 96)) end
                    btnRoll.DoClick = function()
                        PlayClientSound("Click")
                        btnRoll:SetVisible(false) btnBuy:SetVisible(false) btnAuction:SetVisible(false)
                        net.Start("Monopoly_Interact") net.WriteString("roll") net.WriteEntity(boardEnt) net.SendToServer()
                    end
                else
                    btnRoll:SetVisible(true)
                    btnRoll:SetText("PASS TURN")
                    btnRoll.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(230, 126, 34)) end
                    btnRoll.DoClick = function()
                        PlayClientSound("Pass")
                        btnRoll:SetVisible(false) btnBuy:SetVisible(false) btnAuction:SetVisible(false)
                        net.Start("Monopoly_Interact") net.WriteString("end") net.WriteEntity(boardEnt) net.SendToServer()
                    end
                end

                if canAuction then
                    btnRoll:SetPos(10, 340) btnRoll:SetSize(116, 48)
                    btnBuy:SetPos(132, 340) btnBuy:SetSize(122, 48)
                    btnAuction:SetPos(260, 340) btnAuction:SetSize(126, 48)
                elseif canBuyOrUpgrade then
                    btnRoll:SetPos(10, 340) btnRoll:SetSize(180, 48)
                    btnBuy:SetPos(200, 340) btnBuy:SetSize(186, 48)
                else
                    btnRoll:SetPos(10, 340) btnRoll:SetSize(376, 48)
                end
            else
                if myData.inJail then
                    btnJail:SetVisible(true) btnJail:SetPos(10, 340) btnJail:SetSize(180, 48)
                    btnRoll:SetVisible(true) btnRoll:SetPos(200, 340) btnRoll:SetSize(186, 48)
                    btnRoll:SetText("ROLL TO ESCAPE")
                    btnRoll.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(39, 174, 96)) end
                    
                    btnJail.DoClick = function()
                        PlayClientSound("Click")
                        net.Start("Monopoly_Interact") net.WriteString("pay_jail") net.WriteEntity(boardEnt) net.SendToServer()
                    end
                    btnRoll.DoClick = function()
                        PlayClientSound("Click")
                        btnRoll:SetVisible(false) btnJail:SetVisible(false)
                        net.Start("Monopoly_Interact") net.WriteString("roll") net.WriteEntity(boardEnt) net.SendToServer()
                    end
                else
                    btnRoll:SetVisible(true)
                    btnRoll:SetText("ROLL DICE")
                    btnRoll.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(39, 174, 96)) end
                    btnRoll:SetPos(10, 340) btnRoll:SetSize(376, 48)
                    btnRoll.DoClick = function() 
                        PlayClientSound("Click")
                        btnRoll:SetVisible(false)
                        net.Start("Monopoly_Interact") net.WriteString("roll") net.WriteEntity(boardEnt) net.SendToServer() 
                    end
                end
            end
        end

        playersContainer:Clear()
        local yOff = 6
        for sid, pData in pairs(LocalState.Players or {}) do
            local space = Monopoly.Board[pData.position]
            local lbl = vgui.Create("DLabel", playersContainer)
            lbl:SetPos(10, yOff) lbl:SetSize(356, 18)
            local balanceStr = (sid == mySid) and string.format("$%d", pData.money) or "[Private]"
            lbl:SetText(string.format("%s: %s | Space: %s%s", pData.name, balanceStr, space and space.name or "Go", pData.inJail and " [JAIL]" or ""))
            lbl:SetTextColor(pData.color and Color(pData.color.r, pData.color.g, pData.color.b) or TextColor)
            lbl:SetFont("DermaDefaultBold") yOff = yOff + 22
        end

        logScroll:Clear()
        for idx, entry in ipairs(LocalState.Log or {}) do
            local lLbl = vgui.Create("DLabel", logScroll)
            lLbl:Dock(TOP)
            lLbl:DockMargin(5, 5, 5, 0)
            lLbl:SetWrap(true)
            lLbl:SetAutoStretchVertical(true)
            lLbl:SetText("• " .. entry)
            lLbl:SetTextColor(Color(200, 200, 200))
        end

        propScroll:Clear()
        local pY = 5
        if myData then
            for spaceIdx, ownerSid in pairs(LocalState.Properties or {}) do
                local numIdx = tonumber(spaceIdx)
                if ownerSid == mySid and numIdx then
                    local space = Monopoly.Board[numIdx]
                    if space then
                        local hCount = LocalState.Houses[numIdx] or 0
                        local pPanel = vgui.Create("DPanel", propScroll)
                        pPanel:SetPos(5, pY) pPanel:SetSize(356, 48)
                        
                        local grpColor = (space.group and Monopoly.Config and Monopoly.Config.GroupColors and Monopoly.Config.GroupColors[space.group]) or CardBGColor
                        pPanel.Paint = function(s, w, h) 
                            draw.RoundedBox(4, 0, 0, w, h, CardBGColor) 
                            draw.RoundedBoxEx(4, 0, 0, 6, h, grpColor, true, false, true, false)
                        end

                        local hText = ""
                        if space.type == "property" and hCount > 0 then hText = (hCount >= 5) and " (Hotel)" or string.format(" (Houses: %d)", hCount) end
                        
                        local pTitle = vgui.Create("DLabel", pPanel)
                        pTitle:SetPos(15, 6) pTitle:SetSize(235, 18) pTitle:SetFont("DermaDefaultBold") pTitle:SetTextColor(TextColor)
                        pTitle:SetText(space.name .. hText)
                        
                        local pVal = vgui.Create("DLabel", pPanel)
                        pVal:SetPos(15, 26) pVal:SetSize(235, 15) pVal:SetFont("DermaDefault") pVal:SetTextColor(Color(180, 180, 180))
                        pVal:SetText(string.format("Value: $%d | Upgrades: $%d/ea", space.price or 0, space.houseCost or 0))
                        
                        local btnSell = vgui.Create("DButton", pPanel)
                        btnSell:SetPos(256, 11) btnSell:SetSize(90, 26) btnSell:SetText("SELL / TRADE") btnSell:SetTextColor(TextColor)
                        btnSell.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(192, 57, 43)) end
                        btnSell.DoClick = function()
                            PlayClientSound("Click")
                            local menu = DermaMenu()
                            menu:AddOption("Sell to Bank (50% Value)", function() net.Start("Monopoly_Interact") net.WriteString("sell_bank") net.WriteEntity(boardEnt) net.WriteUInt(numIdx, 8) net.SendToServer() end)
                            menu:AddSpacer()
                            for targetSid, targetData in pairs(LocalState.Players) do
                                if targetSid ~= mySid then
                                    menu:AddOption("Trade to " .. targetData.name, function()
                                        Derma_StringRequest("Trade Property", "Enter asking price for " .. space.name .. ":", "200", function(priceText)
                                            local priceNum = tonumber(priceText)
                                            if priceNum and priceNum > 0 then net.Start("Monopoly_Interact") net.WriteString("propose_sale") net.WriteEntity(boardEnt) net.WriteUInt(numIdx, 8) net.WriteString(targetSid) net.WriteUInt(priceNum, 32) net.SendToServer() end
                                        end)
                                    end)
                                end
                            end
                            menu:Open()
                        end
                        pY = pY + 56 
                    end
                end
            end
        end

        cardInvLayout:Clear()
        if myData and myData.cards then
            for idx, cardKey in ipairs(myData.cards) do
                local cardInfo = Monopoly.Cards[cardKey]
                if cardInfo then
                    local cPanel = cardInvLayout:Add("DPanel")
                    cPanel:SetSize(356, 58)
                    cPanel.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, CardBGColor) end

                    local cTitle = vgui.Create("DLabel", cPanel)
                    cTitle:SetPos(10, 6) cTitle:SetSize(220, 16) cTitle:SetFont("DermaDefaultBold") cTitle:SetTextColor(Color(241, 196, 15)) cTitle:SetText(cardInfo.title)
                    
                    local cDesc = vgui.Create("DLabel", cPanel)
                    cDesc:SetPos(10, 24) cDesc:SetSize(220, 28) cDesc:SetWrap(true) cDesc:SetText(cardInfo.description)

                    local tradeBtn = vgui.Create("DButton", cPanel)
                    tradeBtn:SetPos(235, 11) tradeBtn:SetSize(55, 36) tradeBtn:SetText("TRADE") tradeBtn:SetTextColor(TextColor)
                    tradeBtn.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(41, 128, 185)) end
                    tradeBtn.DoClick = function()
                        PlayClientSound("Click")
                        local menu = DermaMenu()
                        for targetSid, targetData in pairs(LocalState.Players) do
                            if targetSid ~= mySid then
                                menu:AddOption("Offer to " .. targetData.name, function()
                                    Derma_StringRequest("Trade Card", "Enter asking price for " .. cardInfo.title .. ":", "50", function(priceText)
                                        local priceNum = tonumber(priceText)
                                        if priceNum and priceNum >= 0 then
                                            net.Start("Monopoly_Interact")
                                            net.WriteString("trade_card")
                                            net.WriteEntity(boardEnt)
                                            net.WriteUInt(idx, 8)
                                            net.WriteString(targetSid)
                                            net.WriteUInt(priceNum, 32)
                                            net.SendToServer()
                                        end
                                    end)
                                end)
                            end
                        end
                        menu:Open()
                    end

                    local useBtn = vgui.Create("DButton", cPanel)
                    useBtn:SetPos(295, 11) useBtn:SetSize(51, 36) useBtn:SetText("USE") useBtn:SetTextColor(TextColor)
                    useBtn.Paint = function(s, w, h) draw.RoundedBox(4, 0, 0, w, h, Color(39, 174, 96)) end
                    useBtn.DoClick = function() PlayClientSound("Click") net.Start("Monopoly_Interact") net.WriteString("use_card") net.WriteEntity(boardEnt) net.WriteUInt(idx, 8) net.SendToServer() end
                end
            end
        end
    end
    MonopolyFrame:RefreshData()
end)

hook.Add("CalcView", "Monopoly_ForceTopDownView", function(ply, pos, angles, fov)
    if not CamEnabled then return end 
    local board = ply.MonopolyActiveBoard
    if IsValid(board) then
        CamYaw = LerpAngle(FrameTime() * 10, Angle(0, CamYaw, 0), Angle(0, TargetYaw, 0)).y
        CamPitch = LerpAngle(FrameTime() * 10, Angle(CamPitch, 0, 0), Angle(TargetPitch, 0, 0)).p
        CamHeight = Lerp(FrameTime() * 10, CamHeight, TargetHeight)
        return { origin = board:GetPos() + Vector(0, 0, 10) - (Angle(CamPitch, CamYaw + board:GetAngles().y, 0):Forward() * CamHeight), angles = Angle(CamPitch, CamYaw + board:GetAngles().y, 0), fov = 60, drawviewer = true }
    end
end)
