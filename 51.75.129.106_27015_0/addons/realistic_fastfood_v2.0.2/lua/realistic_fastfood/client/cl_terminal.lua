-- oink.industries
-- lua source: addons/realistic_fastfood_v2.0.2/lua/realistic_fastfood/client/cl_terminal.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/


RFS.Terminal = RFS.Terminal or {}

RFS.Terminal.Information = RFS.Terminal.Information or {
    ["selectedMenu"] = 0,
    ["tableToSend"] = {},
    ["terminal"] = nil,
}

RFS.Terminal.ParamsModules = {
    {
        ["moduleName"] = "users",
        ["title"] = "manageUserTitle",
        ["desc"] = "manageUserDesc",
        ["img"] = RFS.Materials["lock"],
        ["func"] = function(terminal, scroll)
            RFS.Terminal.ManageUsers(terminal, scroll)
        end,
        ["onClose"] = function(terminal, moduleName)
            RFS.Terminal.SaveSettings(terminal, moduleName)
        end,
    },
    {
        ["moduleName"] = "price",
        ["title"] = "managePriceTitle",
        ["desc"] = "managePriceDesc",
        ["img"] = RFS.Materials["reduction"],
        ["func"] = function(terminal, scroll)
            RFS.Terminal.ManagePrice(terminal, scroll)
        end,
        ["onClose"] = function(terminal, moduleName)
            RFS.Terminal.SaveSettings(terminal, moduleName)
        end,
    },
    {
        ["moduleName"] = "quantity",
        ["title"] = "manageQuantityTitle",
        ["desc"] = "manageQuantityDesc",
        ["img"] = RFS.Materials["boxes"],
        ["func"] = function(terminal, scroll)
            RFS.Terminal.ManageQuantity(terminal, scroll)
        end,
        ["onClose"] = function(terminal, moduleName)
            RFS.Terminal.SaveSettings(terminal, moduleName)
        end,
    },
}

--[[ Send settings table and save it serverSide ]]
function RFS.Terminal.SaveSettings(terminal, moduleName)
    net.Start("RFS:MainNet")
        net.WriteUInt(6, 5)
        net.WriteEntity(terminal)
        net.WriteUInt(table.Count(RFS.Terminal.Information["tableToSend"]), 16)
        for k, v in pairs(RFS.Terminal.Information["tableToSend"]) do
            local valueType = (IsColor(v) and "color" or type(v))
            
            net.WriteString(valueType)
            net.WriteString(k)
            
            net["Write"..RFS.TypeNet[valueType]](v, ((RFS.TypeNet[valueType] == "Int") and 32))
        end
        net.WriteString(moduleName)
    net.SendToServer()
end

--[[ Menu to manage use who can use the terminal ]]
function RFS.Terminal.ManageUsers(terminal, scroll)
    scroll:Clear()
    
    RFS.Terminal.Information["tableToSend"] = {}

    local terminalIndex = terminal:EntIndex()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 685a24e35be46d8654ac305a8cc6822828a7fd16dcc9dc63319f451ea241621b

    RFS.TerminalSettings = RFS.TerminalSettings or {}
    RFS.TerminalSettings[terminalIndex] = RFS.TerminalSettings[terminalIndex] or {}
    RFS.TerminalSettings[terminalIndex]["users"] = RFS.TerminalSettings[terminalIndex]["users"] or {}

    local playerNumber = 0
    for k, v in ipairs(player.GetAll()) do
        if v == RFS.LocalPlayer then continue end
        if not RFS.FastFoodJob[team.GetName(v:Team())] then continue end

        local cooker = vgui.Create("DPanel", scroll)
        cooker:Dock(TOP)
        cooker:DockMargin(0,0,0,6)
        cooker:SetSize(0, RFS.ScrH*0.09)
        cooker.Paint = function(self, w, h)
            if not IsValid(v) then self:Remove() return end

            draw.RoundedBox(4, 0, 0, w, h, RFS.Colors["black50"])
            draw.RoundedBox(4, -5, -5, w, h, RFS.Colors["white"])

            draw.DrawText(v:Name(), "RFS:Font:02", w*0.19, h*0.15, RFS.Colors["grey2"], TEXT_ALIGN_LEFT)
            draw.DrawText(RFS.GetSentence("permissionTerminal"), "RFS:Font:01", w*0.19, h*0.4, RFS.Colors["grey3"], TEXT_ALIGN_LEFT)
        end

        local avatarImage = vgui.Create("AvatarImage", cooker)
        avatarImage:SetSize(RFS.ScrH*0.068, RFS.ScrH*0.068)
        avatarImage:SetPos(RFS.ScrW*0.005, RFS.ScrW*0.005)
        avatarImage:SetPlayer(v, 64)

        local checkBox = vgui.Create("DImageButton", cooker)
        checkBox:SetSize(RFS.ScrH*0.05, RFS.ScrH*0.05)
        checkBox:SetPos(RFS.ScrW*0.235, RFS.ScrH*0.02)
        checkBox:SetText("")
        checkBox.isChecked = (RFS.TerminalSettings[terminalIndex]["users"][v:SteamID64()] and true or false)
        checkBox:SetMaterial(checkBox.isChecked and RFS.Materials["check"] or RFS.Materials["uncheck"])
        checkBox:SetColor(RFS.Colors["white255100"])
        checkBox.DoClick = function()
            checkBox.isChecked = !checkBox.isChecked
            checkBox:SetMaterial(checkBox.isChecked and RFS.Materials["check"] or RFS.Materials["uncheck"])

            RFS.Terminal.Information["tableToSend"][v:SteamID64()] = checkBox.isChecked
        end

        playerNumber = playerNumber + 1
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7e0f5b034e759b8348ed67ed5df1761ff849e1caea79d1de3401282661ce2f0f

    scroll.Paint = function(self, w, h)
        if playerNumber <= 0 then
            draw.DrawText(RFS.GetSentence("noManage"), "RFS:Font:03", w*0.5, h*0.45, RFS.Colors["grey3"], TEXT_ALIGN_CENTER)
        end
    end
end

--[[ Menu to manage price of ingredients, soda, fries ]]
function RFS.Terminal.ManagePrice(terminal, scroll)
    scroll:Clear()
    RFS.Terminal.Information["tableToSend"] = {}

    local terminalIndex = terminal:EntIndex()

    RFS.TerminalSettings = RFS.TerminalSettings or {}
    RFS.TerminalSettings[terminalIndex] = RFS.TerminalSettings[terminalIndex] or {}
    RFS.TerminalSettings[terminalIndex]["price"] = RFS.TerminalSettings[terminalIndex]["price"] or {}
    
    for k, v in ipairs(RFS.BurgerElements) do
        if not v.canModify then continue end
        local maxPrice = RFS.MaxPrice[v.uniqueName] or 100

        local elements = vgui.Create("DPanel", scroll)
        elements:Dock(TOP)
        elements:DockMargin(0,0,0,6)
        elements:SetSize(0, RFS.ScrH*0.09)
        elements.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, RFS.Colors["black50"])
            draw.RoundedBox(4, -5, -5, w, h, RFS.Colors["white"])

            draw.DrawText(RFS.GetSentence(v.uniqueName), "RFS:Font:02", w*0.19, h*0.15, RFS.Colors["grey2"], TEXT_ALIGN_LEFT)
            draw.DrawText(RFS.GetSentence("configurePrice"):format(RFS.formatMoney(maxPrice)), "RFS:Font:01", w*0.19, h*0.4, RFS.Colors["grey3"], TEXT_ALIGN_LEFT)
    
            surface.SetMaterial(v.mat)
            surface.SetDrawColor(RFS.Colors["white"])
            surface.DrawTexturedRect(w*0.025, h*0.5-RFS.ScrH*0.06/2, RFS.ScrH*0.06, RFS.ScrH*0.06)
        end

        local pricePanel = vgui.Create("DPanel", elements)
        pricePanel:SetSize(RFS.ScrH*0.08, RFS.ScrH*0.05)
        pricePanel:SetPos(RFS.ScrW*0.215, RFS.ScrH*0.017)
        pricePanel.Paint = function(self, w, h)
            draw.RoundedBox(8, 0, 0, w, h, RFS.Colors["black25"])
        end

        local price = vgui.Create("DTextEntry", pricePanel)
        price:Dock(FILL)
        price:DockMargin(RFS.ScrH*0.01, RFS.ScrH*0.01, RFS.ScrH*0.01, RFS.ScrH*0.01)
        price:SetFont("RFS:Font:01")
        price:SetContentAlignment(5)
        price:SetNumeric(true)
        price:SetDrawLanguageID(false)
        price.Paint = function(self, w, h)
            self:DrawTextEntryText(RFS.Colors["black200"], RFS.Colors["black200"], RFS.Colors["black200"], RFS.Colors["black200"])
        end
        
        local priceSettings = RFS.TerminalSettings[terminalIndex]["price"][v.uniqueName]
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a75323028d9a9ffd76231d11f8cdcefcbb6b748843763dc365a5a59d167687f2

        if priceSettings then
            price:SetValue(priceSettings)
        elseif RFS.MaxPrice[v.uniqueName] && not priceSettings then
            price:SetValue(RFS.MaxPrice[v.uniqueName])
        end

        price.OnChange = function(self)
            local value = tonumber(self:GetValue())
            if not isnumber(value) then return end

            RFS.Terminal.Information["tableToSend"][v.uniqueName] = math.Clamp(value, 0, maxPrice)
        end
    end
end

--[[ Menu to manage quantities of ingredients, soda, fries ]]
function RFS.Terminal.ManageQuantity(terminal, scroll)
    scroll:Clear()
    RFS.Terminal.Information["tableToSend"] = {}

    local terminalIndex = terminal:EntIndex()

    RFS.TerminalSettings = RFS.TerminalSettings or {}
    RFS.TerminalSettings[terminalIndex] = RFS.TerminalSettings[terminalIndex] or {}
    RFS.TerminalSettings[terminalIndex]["quantity"] = RFS.TerminalSettings[terminalIndex]["quantity"] or {}

    for k, v in ipairs(RFS.BurgerElements) do
        if not v.canModify then continue end
        local maxQuantity = RFS.MaxQuantity[v.uniqueName] or 1

        local elements = vgui.Create("DPanel", scroll)
        elements:Dock(TOP)
        elements:DockMargin(0,0,0,6)
        elements:SetSize(0, RFS.ScrH*0.09)
        elements.maxCount = 1
        elements.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, RFS.Colors["black50"])
            draw.RoundedBox(4, -5, -5, w, h, RFS.Colors["white"])

            draw.DrawText(RFS.GetSentence(v.uniqueName), "RFS:Font:02", w*0.19, h*0.15, RFS.Colors["grey2"], TEXT_ALIGN_LEFT)
            draw.DrawText(RFS.GetSentence("configureQuantity"):format(maxQuantity), "RFS:Font:01", w*0.19, h*0.4, RFS.Colors["grey3"], TEXT_ALIGN_LEFT)
            draw.DrawText(self.maxCount, "RFS:Font:03", w*0.87, h*0.33, RFS.Colors["grey3"], TEXT_ALIGN_CENTER)
    
            surface.SetMaterial(v.mat)
            surface.SetDrawColor(RFS.Colors["white"])
            surface.DrawTexturedRect(w*0.025, h*0.5-RFS.ScrH*0.06/2, RFS.ScrH*0.06, RFS.ScrH*0.06)
        end

        local leftArrow = vgui.Create("DImageButton", elements)
        leftArrow:SetSize(RFS.ScrH*0.03, RFS.ScrH*0.03)
        leftArrow:SetPos(RFS.ScrW*0.215, RFS.ScrH*0.028)
        leftArrow:SetText("")
        leftArrow:SetMaterial(RFS.Materials["leftArrow"])
        leftArrow:SetColor(RFS.Colors["grey"])
        leftArrow.DoClick = function(self)
            local newAmount = elements.maxCount - 1
            elements.maxCount = math.Clamp(newAmount, 1, maxQuantity)

            RFS.Terminal.Information["tableToSend"][v.uniqueName] = elements.maxCount
        end

        local rightArrow = vgui.Create("DImageButton", elements)
        rightArrow:SetSize(RFS.ScrH*0.03, RFS.ScrH*0.03)
        rightArrow:SetPos(RFS.ScrW*0.25, RFS.ScrH*0.028)
        rightArrow:SetText("")
        rightArrow:SetMaterial(RFS.Materials["rightArrow"])
        rightArrow:SetColor(RFS.Colors["grey"])
        rightArrow.DoClick = function(self)
            local newAmount = elements.maxCount + 1
            elements.maxCount = math.Clamp(newAmount, 1, maxQuantity)

            RFS.Terminal.Information["tableToSend"][v.uniqueName] = elements.maxCount
        end

        if RFS.TerminalSettings[terminalIndex]["quantity"][v.uniqueName] then
            elements.maxCount = math.Clamp(RFS.TerminalSettings[terminalIndex]["quantity"][v.uniqueName], 1, maxQuantity)
        end
    end
end

--[[ Modules selector ]]
function RFS.Terminal.MainMenu(terminal, scroll)
    scroll:Clear()
    RFS.Terminal.Information["selectedMenu"] = 0
    RFS.Terminal.Information["tableToSend"] = {}

    for k,v in ipairs(RFS.Terminal.ParamsModules) do
        if v.moduleName == "users" then
            if RFS.GetOwner(terminal) != RFS.LocalPlayer then continue end
        end

        local cat = vgui.Create("DPanel", scroll)
        cat:Dock(TOP)
        cat:DockMargin(0,0,0,6)
        cat:SetSize(0, RFS.ScrH*0.09)
        cat.Paint = function(self, w, h)
            draw.RoundedBox(4, 0, 0, w, h, RFS.Colors["black50"])
            draw.RoundedBox(4, -5, -5, w, h, RFS.Colors["white"])
            
            draw.DrawText(RFS.GetSentence(v.title), "RFS:Font:02", w*0.19, h*0.15, RFS.Colors["grey2"], TEXT_ALIGN_LEFT)
            draw.DrawText(RFS.GetSentence(v.desc), "RFS:Font:01", w*0.19, h*0.4, RFS.Colors["grey3"], TEXT_ALIGN_LEFT)
            
            surface.SetMaterial(v.img)
            surface.SetDrawColor(RFS.Colors["white"])
            surface.DrawTexturedRect(w*0.025, h*0.5-RFS.ScrH*0.06/2, RFS.ScrH*0.06, RFS.ScrH*0.06)
        end
        
        local button = vgui.Create("DImageButton", cat)
        button:SetSize(RFS.ScrH*0.05, RFS.ScrH*0.05)
        button:SetPos(RFS.ScrW*0.235, RFS.ScrH*0.017)
        button:SetText("")
        button:SetMaterial(RFS.Materials["settings"])
        button:SetColor(RFS.Colors["white255100"])
        button.DoClick = function()
            v.func(terminal, scroll)
            RFS.Terminal.Information["selectedMenu"] = k
        end
    end
end

--[[ Main menu, animations, titles and desc ]]
local settingsFrame, scroll
function RFS.Terminal.Settings(terminal)
    if IsValid(settingsFrame) then settingsFrame:Remove() end
    
    RFS.Terminal.Information["terminal"] = terminal

    settingsFrame = vgui.Create("DFrame")
    settingsFrame:SetSize(RFS.ScrW*0.3, RFS.ScrH*0.7)
    settingsFrame:SetPos(RFS.ScrW*0.5-RFS.ScrW*0.15, RFS.ScrW*1.5)
    settingsFrame:MoveTo(settingsFrame:GetX(), RFS.ScrH*0.2, 0.5, 0, 1)
    settingsFrame:ShowCloseButton(false)
    settingsFrame:SetDraggable(false)
    settingsFrame:SetTitle("")
    settingsFrame:MakePopup()
    settingsFrame.startTime = SysTime()
    settingsFrame.Paint = function(self, w, h)
        Derma_DrawBackgroundBlur(self, self.startTime)
        draw.RoundedBox(4, 0, 0, w, h, RFS.Colors["white246"])
                            
        draw.DrawText(RFS.GetSentence("configTerminalTitle"), "RFS:Font:04", w/2, h*0.027, RFS.Colors["grey2"], TEXT_ALIGN_CENTER)
        draw.DrawText(RFS.GetSentence("configTerminalDesc"), "RFS:Font:05", w/2, h*0.075, RFS.Colors["grey2"], TEXT_ALIGN_CENTER)
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

        draw.RoundedBox(8, w/2-w*0.4, h*0.12, w*0.8, 1, RFS.Colors["grey4"])
    end

    scroll = vgui.Create("DScrollPanel", settingsFrame)
    scroll:Dock(FILL)
    scroll:DockMargin(RFS.ScrW*0.01, RFS.ScrH*0.07, RFS.ScrW*0.008, RFS.ScrH*0.105)
    scroll:GetVBar():SetSize(0,0)
    
    RFS.Terminal.MainMenu(terminal, scroll)

    local lerpButton = 0
    local bottomButton = vgui.Create("DButton", settingsFrame)
    bottomButton:SetSize(RFS.ScrW*0.278, RFS.ScrH*0.06)
    bottomButton:SetPos(RFS.ScrW*0.15-RFS.ScrW*0.278/2, RFS.ScrH*0.615)
    bottomButton:SetFont("RFS:Font:04")
    bottomButton:SetText(RFS.GetSentence("closeMenu"))
    bottomButton:SetTextColor(RFS.Colors["white246"])
    bottomButton.Paint = function(self, w, h)
        lerpButton = Lerp(FrameTime()*5, lerpButton, (bottomButton:IsHovered() and 255 or 220))
        draw.RoundedBox(4, 0, 0, w, h, ColorAlpha(RFS.Colors["orange"], lerpButton))

        local selectedMenu = RFS.Terminal.Information["selectedMenu"]
        if selectedMenu == 0 then
            bottomButton:SetText(RFS.GetSentence("closeMenu"))
        else
            bottomButton:SetText(RFS.GetSentence("saveAndClose"))
        end
    end
    bottomButton.DoClick = function()
        local selectedMenu = RFS.Terminal.Information["selectedMenu"]
        if selectedMenu == 0 then
            settingsFrame:MoveTo(settingsFrame:GetX(), RFS.ScrH*1.5, 0.5, 0, 1, function()
                if IsValid(settingsFrame) then settingsFrame:Remove() end
            end)
        else 
            if RFS.Terminal.ParamsModules && RFS.Terminal.ParamsModules[selectedMenu] && isfunction(RFS.Terminal.ParamsModules[selectedMenu]["onClose"]) then
                RFS.Terminal.ParamsModules[selectedMenu]["onClose"](terminal, RFS.Terminal.ParamsModules[selectedMenu]["moduleName"])
            end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 685a24e35be46d8654ac305a8cc6822828a7fd16dcc9dc63319f451ea241621b

            RFS.Terminal.MainMenu(RFS.Terminal.Information["terminal"], scroll)
        end
    end
end

--[[ Get setting with key of a terminal ]]
function RFS.Terminal.GetTerminalSetting(terminal, key)
    local terminalIndex = terminal:EntIndex()

    RFS.TerminalSettings = RFS.TerminalSettings or {}
    RFS.TerminalSettings[terminalIndex] = RFS.TerminalSettings[terminalIndex] or {}

    return RFS.TerminalSettings[terminalIndex][key]
end

--[[ Receive all settings of the terminal ]]
net.Receive("RFS:TerminalSettings", function()
    local uInt = net.ReadUInt(5)

    if uInt == 1 then
        local entCount = net.ReadUInt(16)
        RFS.TerminalSettings = RFS.TerminalSettings or {}
        
        for i=1, entCount do
            local terminalIndex = net.ReadUInt(16)
            local moduleCount = net.ReadUInt(16)
            
            RFS.TerminalSettings[terminalIndex] = RFS.TerminalSettings[terminalIndex] or {}
            
            for i=1, moduleCount do
                local moduleName = net.ReadString()
                local tableCount = net.ReadUInt(16)
    
                RFS.TerminalSettings[terminalIndex][moduleName] = RFS.TerminalSettings[terminalIndex][moduleName] or {}
                
                for i=1, tableCount do
                    local valueType = net.ReadString()
                    local key = net.ReadString()
                    local value = net["Read"..RFS.TypeNet[valueType]](((RFS.TypeNet[valueType] == "Int") and 32))
                
                    RFS.TerminalSettings[terminalIndex][moduleName][key] = value
                end
            end
        end
    elseif uInt == 2 then
        if IsValid(scroll) then
            RFS.Terminal.MainMenu(RFS.Terminal.Information["terminal"], scroll)
        end
    end
end)

