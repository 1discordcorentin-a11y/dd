-- oink.industries
-- lua source: addons/slownls_atm/lua/slownls_atm/client/vgui/base/dframe.lua
--[[  
    Addon: ATM
    By: SlownLS
]]

local PANEL = {}

function PANEL:Init()
    self:InitTable(SlownLS.ATM)
    self.tblHeader = {}

    self:SetTitle('')
end

function PANEL:SetHeader(tbl)
    for k,v in pairs(tbl or {}) do
        self.tblHeader[k] = v
    end

    if tbl['hideClose'] then
        self:CreateClose(false)
    else
        self:CreateClose(true)
    end
end

function PANEL:CreateClose(bool)
    if IsValid(self.btnClose_) then self.btnClose_:Remove() end

    local tblHeader = self.tblHeader

    if !bool || ( !tblHeader || !tblHeader.h ) then   
        self:ShowCloseButton(true)
        return
    end 

    self:ShowCloseButton(false)

	local btnClose = vgui.Create("DButton",self)
        btnClose:SetSize(32,32)
        btnClose:SetPos(self:GetWide()-btnClose:GetWide()-5,tblHeader.h/2-btnClose:GetTall()/2)
	    btnClose:SetText('✕')
	    btnClose:SetTextColor(color_white)
	    btnClose:SetFont("SlownLS:ATM:24")
	    btnClose.Paint = nil
	    btnClose.DoClick = function()
            self:FadeOut(0.2)
        end

    self.btnClose_ = btnClose
end

function PANEL:FadeIn()
    int = int or 0.2
    self:SetAlpha(0)
    self:AlphaTo(255,int,0)
end

function PANEL:FadeOut()
    int = int or 0.2

    self:SetAlpha(255)
    self:AlphaTo(0,int,0,function()
        self:Remove()
    end)
end

function PANEL:PaintScrollbar(pnlList)
       local pnlBar = pnlList:GetVBar()
       pnlBar:SetHideButtons(true)
       pnlBar:SetWide(8)

       function pnlBar:Paint(w, h)
            SlownLS.ATM:DrawRect(5, 0, w, h, SlownLS.ATM:GetColor("primary"))
       end
       function pnlBar.btnGrip:Paint(w, h)
            SlownLS.ATM:DrawRect(5, 0, w, h, SlownLS.ATM:GetColor("blue"))
       end
end

function PANEL:Content_Player_Groups(pPlayer, tblInfos, tblGroups)
    local pnlContent = self.pnlContent

    local pnlList = vgui.Create("DScrollPanel", pnlContent)
        pnlList:SetSize(pnlContent:GetWide(), pnlContent:GetTall())
        pnlList:SetPos(0, 0)
        self:PaintScrollbar(pnlList)

    local intFirst = table.GetFirstKey(tblGroups or {})

    for k,v in pairs(tblGroups or {}) do
        local pnl = vgui.Create("DPanel", pnlList)
            pnl:SetSize(pnlList:GetWide(), 60)
            pnl:Dock(TOP)
            pnl:DockMargin(0, ( k == intFirst and 0 or 10), 0, 0)
            pnl.Paint = function(p, w, h)
                self:DrawRect(0, 0, w, h, self:GetColor("secondary"))
                draw.SimpleText(v.ownerName .. " - " .. v.steamid, "SlownLS:ATM:20", 10, h / 2 - 12, color_white, 0, 1)
                draw.SimpleText(SlownLS.ATM:GetLanguage("balance") .. " : " .. DarkRP.formatMoney(v.balance), "SlownLS:ATM:18", 10, h / 2 + 12, color_white, 0, 1)
            end

        if ( v.steamid == pPlayer:SteamID64() ) then continue end

        local btnKick = vgui.Create("SlownLS:ATM:DButton", pnl)
            btnKick:SetSize(100, 30)
            btnKick:SetPos(pnl:GetWide() - btnKick:GetWide() - 10, pnl:GetTall() / 2 - btnKick:GetTall() / 2)
            btnKick:SetText(SlownLS.ATM:GetLanguage("kick"))
            btnKick:SetBackgroundColor(self:GetColor("primary"))
            btnKick:SetBackgroundColorHover(self:GetColor("red"))          
            btnKick.DoClick = function()
                SlownLS.ATM.Net:Start("account_admin", {player = pPlayer, group = v.steamid, type = 3})
                pnl:Remove()
            end 
    end
end

function PANEL:Content_Player(pPlayer, tblInfos, tblGroups)
    local pnlContent = self.pnlContent

    pnlContent.Paint = function(p, w, h)
        draw.SimpleText(pPlayer:Nick() .. " - " .. pPlayer:SteamID64(), "SlownLS:ATM:32", w / 2, 95, color_white, 1)
        draw.SimpleText(SlownLS.ATM:GetLanguage("balance") .. " : " .. DarkRP.formatMoney(tblInfos.balance), "SlownLS:ATM:24", w / 2, 135, color_white, 1)

        self:DrawRect(0, 235, w, 1, self:GetColor("outline"))
    end 

    local pnlAvatar = vgui.Create("AvatarImage", pnlContent)
        pnlAvatar:SetSize(80, 80)
        pnlAvatar:SetPos(pnlContent:GetWide() / 2 - pnlAvatar:GetWide() / 2, 0)
        pnlAvatar:SetPlayer(pPlayer, 80)

    local tblBtns = {
        {
            name = SlownLS.ATM:GetLanguage("remove_money"),
            func = function()
                SlownLS.ATM:StringRequest(SlownLS.ATM:GetLanguage("how_much_remove"), "", function(str)
                    local intAmount = tonumber(str)

                    SlownLS.ATM.Net:Start("account_admin", {player = pPlayer, amount = intAmount, type = 2})
                    tblInfos.balance = tblInfos.balance - intAmount
                end)
            end,
        },
        {
            name = SlownLS.ATM:GetLanguage("add_money"),
            func = function()
                SlownLS.ATM:StringRequest(SlownLS.ATM:GetLanguage("how_much_add"), "", function(str)
                    local intAmount = tonumber(str)

                    SlownLS.ATM.Net:Start("account_admin", {player = pPlayer, amount = intAmount, type = 1})
                    tblInfos.balance = tblInfos.balance + intAmount
                end)
            end,
        },
        {
            name = SlownLS.ATM:GetLanguage("show_groups"),
            func = function()
                pnlContent:Clear()
                pnlContent.Paint = nil
                self:Content_Player_Groups(pPlayer, tblInfos, tblGroups)
            end,
        },
    }

    local intOffsetX = 0

    for i = 1, 3 do
        local tbl = tblBtns[i]

        if ( not tbl ) then continue end

        local w = pnlContent:GetWide() / 3.1

        local btn = vgui.Create("SlownLS:ATM:DButton", pnlContent)
            btn:SetSize(w, 45)
            btn:SetPos(intOffsetX, 175)
            btn:SetFont("SlownLS:ATM:20")
            btn:SetText(tbl.name)
            btn.DoClick = function()
                tbl.func()
            end     

        intOffsetX = intOffsetX + ( w + 10 )   
    end

    local pnlList = vgui.Create("DScrollPanel", pnlContent)
        pnlList:SetSize(pnlContent:GetWide(), pnlContent:GetTall() - 245)
        pnlList:SetPos(0, 245)
        self:PaintScrollbar(pnlList)

    local intFirst = table.GetFirstKey(tblInfos.logs or {})

    for k,v in pairs(tblInfos.logs or {}) do
        local pnl = vgui.Create("DPanel", pnlList)
            pnl:SetSize(pnlList:GetWide(), 39)
            pnl:Dock(TOP)
            pnl:DockMargin(0, ( k == intFirst and 0 or 10), 0, 0)
            pnl.Paint = function(p, w, h)
                self:DrawRect(0, 0, w, h, self:GetColor("secondary"))
                draw.SimpleText(v.text, "SlownLS:ATM:20", 10, h / 2, color_white, 0, 1)
                draw.SimpleText(os.date("%d/%m/%Y", v.time), "SlownLS:ATM:20", w - 10, h / 2, color_white, 2, 1)
            end
    end
end

function PANEL:Content_Players()
    local pnlContent = self.pnlContent

    local pnlList = vgui.Create("DScrollPanel", pnlContent)
        pnlList:SetSize(pnlContent:GetWide(), pnlContent:GetTall() - 40)
        pnlList:SetPos(0, 40)
        self:PaintScrollbar(pnlList)

    local tbl = player.GetAll()
    local intFirst = table.GetFirstKey(tbl or {})

    for k,v in pairs(tbl) do
        if ( v:IsBot() ) then continue end
        
        local p = vgui.Create("DButton", pnlList)
            p:SetSize(pnlList:GetWide(), 50)
            p:Dock(TOP)
            p:DockMargin(0, (k == intFirst and 0 or 10), 0, 0)
            p:SetText("")
            p.Paint = function(p, w, h)
                if ( not IsValid(v) ) then
                    p:Remove()
                    return
                end

                self:DrawRect(0, 0, w, h, self:GetColor("secondary"))
                
                p.intLerp = Lerp(FrameTime() * 4, p.intLerp or 0, p:IsHovered() and 255 or 0)
                local col = self:GetColor("outline")

                self:DrawRect(0, 0, w, h, Color(col.r, col.g, col.b,p.intLerp))

                draw.SimpleText(v:Nick(), "SlownLS:ATM:20", p:GetTall() + 10, h / 2 - 10, color_white, 0, 1)
                draw.SimpleText(v:GetUserGroup(), "SlownLS:ATM:18", p:GetTall() + 10, h / 2 + 10, color_white, 0, 1)
            end
            p.DoClick = function()
                pnlContent:Clear()

                SlownLS.ATM.Net:Start("account_getinfos", {player = v})
            end

            p.tblSearch = {
                v:Nick(),
                v:SteamID(),
                v:SteamID64(),
                v:SteamName(),
                v:GetUserGroup()
            }

        local pnlAvatar = vgui.Create("AvatarImage", p)
            pnlAvatar:SetSize(p:GetTall(), p:GetTall())
            pnlAvatar:SetPlayer(v, p:GetTall())
    end

    local pnlEntry = vgui.Create("DTextEntry", pnlContent)
        pnlEntry:SetSize(pnlContent:GetWide(), 30)
        pnlEntry:SetPlaceholderText(SlownLS.ATM:GetLanguage("enter_the_name"))
        pnlEntry:SetDrawLanguageID(false)
        pnlEntry:SetFont("SlownLS:ATM:18")
        pnlEntry.Paint = function(p, w, h)
            self:DrawRect(0, 0, w, h, self:GetColor('secondary'))

            surface.SetDrawColor(Color(200, 200, 200, 100))
            surface.DrawOutlinedRect(0, 0, w, h)

            p:DrawTextEntryText(color_white, color_white, color_white)
        end        
        function pnlEntry:OnChange(val)
            for _, pnl in pairs(pnlList:GetChildren()[1]:GetChildren()) do
                if ( not pnl.tblSearch ) then continue end

                local blnShow = false
                for _, strValue in pairs( pnl.tblSearch or {} ) do
                    if (strValue:lower()):find(self:GetText():lower(), 1, true) then
                        blnShow = true
                        break
                    end
                end
                pnl:SetVisible( blnShow )
            end

            pnlList:GetChildren()[1]:InvalidateLayout(true)
            pnlList:InvalidateLayout(true)
        end

end

function PANEL:Content_Settings()
    local pnlContent = self.pnlContent

    local btnSave = vgui.Create("SlownLS:ATM:DButton", pnlContent)
        btnSave:SetSize(pnlContent:GetWide(), 35)
        btnSave:SetText(SlownLS.ATM:GetLanguage("save_atms"))
        btnSave.DoClick = function()
            SlownLS.ATM.Net:Start("save_atms", {})
        end

    local btnRestore = vgui.Create("SlownLS:ATM:DButton", pnlContent)
        btnRestore:SetSize(pnlContent:GetWide(), 35)
        btnRestore:SetPos(0, 45)
        btnRestore:SetText(SlownLS.ATM:GetLanguage("restore_all_balances"))
        btnRestore.DoClick = function()
            SlownLS.ATM:StringRequest(SlownLS.ATM:GetLanguage("how_much_restore"), "", function(str)
                local intAmount = tonumber(str)

                SlownLS.ATM.Net:Start("account_admin", {player = LocalPlayer(), amount = intAmount, type = 4})
            end)
        end

    local btnCodeBlue = vgui.Create("SlownLS:ATM:DButton", pnlContent)
        btnCodeBlue:SetSize(pnlContent:GetWide(), 35)
        btnCodeBlue:SetPos(0, 90)
        btnCodeBlue:SetText(SlownLS.ATM:GetLanguage("import_data_batms"))
        btnCodeBlue.DoClick = function()
            LocalPlayer():ConCommand("slownls_atm_blue")
        end
end

function PANEL:Load()
    local intHovered = 1

    local btnsSidebar = {
        {
            name = SlownLS.ATM:GetLanguage("players"),
            func = function()
                self:Content_Players()
            end
        },
        {
            name = SlownLS.ATM:GetLanguage("settings"),
            func = function()
                self:Content_Settings()
            end
        },
    }

    local intOffsetY = 50

    local pnlContent = vgui.Create("DPanel", self)
        pnlContent:SetSize(self:GetWide() - 220, self:GetTall() - 70)
        pnlContent:SetPos(210, 60)
        pnlContent.Paint = nil

        self.pnlContent = pnlContent

    local pnlSidebar = vgui.Create("DPanel", self)
        pnlSidebar:SetSize(200, self:GetTall() - 50)
        pnlSidebar:SetPos(0, 50)
        pnlSidebar.Paint = function(p, w, h)
            self:DrawRect(0, 0, w, h, self:GetColor("secondary"))
        end

    for i = 1, #btnsSidebar do
        local tbl = btnsSidebar[i]

        if ( not tbl ) then continue end

        local btn = vgui.Create("SlownLS:ATM:DButton", self)
            btn:SetSize(200, 45)
            btn:SetPos(0, intOffsetY)
            btn:SetFont("SlownLS:ATM:20")
            btn:SetText(tbl.name)
            btn.lastHovered = btn.IsHovered
            function btn:IsHovered()
                if ( intHovered == i ) then return true end
                return self.Hovered
            end
            btn.DoClick = function()
                intHovered = i

                pnlContent.Paint = nil
                pnlContent:Clear()
                tbl.func()
            end
        
        intOffsetY = intOffsetY + 45
    end

    btnsSidebar[1].func()
end

function PANEL:Paint(w,h)
    local tblHeader = self.tblHeader

    self:DrawRect(0,0,w,h,self:GetColor("primary"))

    if tblHeader && tblHeader.h then
        tblHeader.font = tblHeader.font or "SlownLS:ATM:24"
        tblHeader.textColor = tblHeader.textColor or self:GetColor("text")
        tblHeader.x = tblHeader.x or 15

        self:DrawRect(0,0,w,tblHeader.h,self:GetColor("secondary"))
        draw.SimpleText(tblHeader.text,tblHeader.font,tblHeader.x,tblHeader.h/2,tblHeader.textColor,0,1)
    end
end

derma.DefineControl("SlownLS:ATM:DFrame","",PANEL,"DFrame")
