-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/vgui/ticket.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

if not Improved_Admin_System.Ticket then 
    return 
end

local ipr_Tickets = {}
ipr_Tickets.TimeOut = 120
ipr_Tickets.Notif = false
ipr_Tickets.Flash = true
ipr_Tickets.Lists = {}

ipr_Tickets.ShowFrameSelected = function(ticket, hide)
    local ipr_Length = #ipr_Tickets.Lists

    for i = 1, ipr_Length do
        local ipr_Frame = ipr_Tickets.Lists[i]
        if not IsValid(ipr_Frame) then
            continue
        end
        if not hide and (ipr_Frame == ticket) then
            ipr_Frame:Show()
            continue
        end

        ipr_Frame:Hide()
    end
end

ipr_Tickets.AlignFrame = function()
    local ipr_Length = #ipr_Tickets.Lists

    for i = 1, ipr_Length do
        local ipr_Frame = ipr_Tickets.Lists[i]
        if not IsValid(ipr_Frame) then
            continue
        end

        ipr_Frame:SetVisible((i <= Improved_Admin_System.TicketMaxFrame))
        ipr_Frame:MoveTo(Improved_Admin_System.PosTicket["ticket"].w[Improved_Admin_System.TicketWide], 160 * (i - 1) + Improved_Admin_System.PosTicket["ticket"].h[Improved_Admin_System.TicketHeight], 0.3, 0)
    end
end

ipr_Tickets.NotificationPush = function()
    return IsValid(ipr_Tickets.Notif) and (ipr_Tickets.Notif.Manage) and (ipr_Tickets.Notif.Manage.Selected or not ipr_Tickets.Notif.Manage.ShowFrame)
end

local function ipr_GenerateNotification()
    if IsValid(ipr_Tickets.Notif) then
        return
    end
    
    ipr_Tickets.Notif = vgui.Create("DFrame")
    ipr_Tickets.Notif.Manage = {ShowFrame = false, Selected = false, Expand = false}

    local ipr_NotificationOpenFrame = vgui.Create("DImageButton", ipr_Tickets.Notif)
    local ipr_NotificationClose = vgui.Create("DImageButton", ipr_Tickets.Notif)

    ipr_Tickets.Notif:SetSize(200, 27)

    local ipr_MoveToHeight = Improved_Admin_System.PosTicket["ticket"].h[Improved_Admin_System.TicketHeight] - ipr_Tickets.Notif:GetTall() - 10
    ipr_Tickets.Notif:SetPos(Improved_Admin_System.PosTicket["ticket"].w[Improved_Admin_System.TicketWide], ipr_MoveToHeight)

    ipr_Tickets.Notif:SetTitle("")
    ipr_Tickets.Notif:SetDraggable(true)
    ipr_Tickets.Notif:ShowCloseButton(false)

    local ipr_WidthPosLeft = (Improved_Admin_System.TicketWide == "gauche")
    local ipr_NotificationWide = ipr_Tickets.Notif:GetWide()
    local ipr_Move = (ipr_WidthPosLeft) and -ipr_NotificationWide + 35 or ipr_NotificationWide + 65
    
    ipr_Move = Improved_Admin_System.PosTicket["ticket"].w[Improved_Admin_System.TicketWide] + ipr_Move
    ipr_Tickets.Notif.MoveStart = function(self)
        self.Manage.ShowFrame = false
        self.Manage.Selected = false
        self.Manage.Expand = false

        self:MoveTo(ipr_Move, ipr_MoveToHeight, 0.3, 0)
        self:MoveToFront()
        
        gui.EnableScreenClicker(false)
    end

    local ipr_PosAlign = 0
    ipr_Tickets.Notif.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, 26, Improved_Admin_System.ReturnColor("NotifTick"))

        local ipr_Flash = (ipr_Tickets.Flash) and math.abs(math.sin(CurTime() * 5) * 192) or 192
        local ipr_Color = Color(ipr_Flash, 57, 43)
        local ipr_Length = #ipr_Tickets.Lists

        draw.RoundedBox(4, (ipr_WidthPosLeft) and w - 8 or 1, 1, 7, 23, ipr_Color)

        local ipr_ManageExpand = self.Manage.Expand
        if (ipr_ManageExpand) then
            if (ipr_WidthPosLeft) then
                ipr_PosAlign = ipr_NotificationWide / 2 + 15
            else
                ipr_PosAlign = ipr_NotificationWide / 2 - 15
            end
        else
            if (ipr_WidthPosLeft) then
                ipr_PosAlign = ipr_NotificationWide - 20
            else
                ipr_PosAlign = 25
            end
        end
        
        draw.DrawText((ipr_ManageExpand) and Improved_Admin_System:ReturnLang("ticket_modeadmin_att").. "(" ..ipr_Length.. ") " or "+ " ..ipr_Length, "Admin_Sys_Font_T1", ipr_PosAlign, 4, Improved_Admin_System.ReturnColor("NotifTickText"), TEXT_ALIGN_CENTER)
   
        if (ipr_Length <= 0) then
            self:Remove()
        end
    end

    local ipr_MoveToWide = (ipr_WidthPosLeft) and ipr_Move + ipr_Tickets.Notif:GetWide() - 35 or ipr_Move - ipr_Tickets.Notif:GetWide() + 35
    ipr_Tickets.Notif.OnCursorEntered = function(self)
        if (self.Manage.Expand) then
            return
        end

        local ipr_Hover = self:IsHovered()
        if (ipr_Hover) then
            self:MoveTo(ipr_MoveToWide, ipr_MoveToHeight, 0.3, 0)
            self.Manage.Expand = true
        end
    end

    local ipr_PosOpenFrame = (ipr_WidthPosLeft) and 25 or ipr_NotificationWide - 40
    ipr_NotificationOpenFrame:SetPos(ipr_PosOpenFrame, 4)
    ipr_NotificationOpenFrame:SetSize(17, 17)
    ipr_NotificationOpenFrame:SetImage("icon16/add.png")
    ipr_NotificationOpenFrame.Paint = nil

    ipr_NotificationOpenFrame.DoClick = function()
        local ipr_DermaMenu = DermaMenu()

        local ipr_NotificationShow = ipr_DermaMenu:AddOption(Improved_Admin_System:ReturnLang("ticket_modeadmin_afftick"), function()
            if not IsValid(ipr_Tickets.Notif) then
                return
            end
            ipr_Tickets.Notif.Manage.ShowFrame = true
            ipr_Tickets.Notif.Manage.Selected = false

            ipr_Tickets.AlignFrame()
        end)
        ipr_NotificationShow:SetIcon("icon16/tag_blue_add.png")

        ipr_DermaMenu:AddSpacer()

        local ipr_NotificationHide = ipr_DermaMenu:AddOption(Improved_Admin_System:ReturnLang("ticket_modeadmin_cachtick"), function()
            if not IsValid(ipr_Tickets.Notif) then
                return
            end
            ipr_Tickets.Notif.Manage.ShowFrame = false
            ipr_Tickets.Notif.Manage.Selected = false

            ipr_Tickets.ShowFrameSelected(nil, true)
        end)
        ipr_NotificationHide:SetIcon("icon16/tag_blue_delete.png")

        ipr_DermaMenu:AddSpacer()

        local ipr_SubMenu, ipr_SubMenu_ = ipr_DermaMenu:AddSubMenu("Afficher seulement le ticket de :")
        local ipr_Selected = false
        ipr_SubMenu_:SetIcon("icon16/application_cascade.png")

        local ipr_Gtickets = ipr_Tickets.Lists
        for i = 1, #ipr_Gtickets do
            local ipr_Frame = ipr_Gtickets[i]
            if not IsValid(ipr_Frame) then
                continue
            end
            if (ipr_Tickets.Notif.Manage.Selected == ipr_Frame) then
                continue
            end

            local ipr_FrameSelected = ipr_SubMenu:AddOption("Ticket #" ..ipr_Frame.TicketOwner.Name, function()
                if not IsValid(ipr_Frame) then
                    return
                end
                ipr_Tickets.ShowFrameSelected(ipr_Frame)
                ipr_Frame:SetAlpha(0)

                timer.Simple(0.1, function()
                    if not IsValid(ipr_Frame) then
                        return
                    end
                    ipr_Frame:SetPos(Improved_Admin_System.PosTicket["ticket"].w[Improved_Admin_System.TicketWide], Improved_Admin_System.PosTicket["ticket"].h[Improved_Admin_System.TicketHeight])
                    ipr_Frame:SetAlpha(255)

                    ipr_Frame:SetHeight(0)
                    ipr_Frame:SizeTo(300, 145, 0.5, 0)
  
                    ipr_Tickets.Notif.Manage.ShowFrame = false
                    ipr_Tickets.Notif.Manage.Selected = ipr_Frame
                end)
            end)

            ipr_Selected = true
            ipr_FrameSelected:SetIcon("icon16/bullet_toggle_plus.png")

            ipr_SubMenu:AddSpacer()
        end
        if not ipr_Selected then
            local ipr_FrameSelected = ipr_SubMenu:AddOption("Aucun ticket !", nil)
        end

        ipr_DermaMenu:AddSpacer()

        local ipr_Flash = (ipr_Tickets.Flash) and "Désactiver" or "Activer"
        local ipr_NotificationFlashing_ = ipr_DermaMenu:AddOption(ipr_Flash.. " le clignotement de la notification", function()
            ipr_Tickets.Flash = not ipr_Tickets.Flash
        end)
        ipr_NotificationFlashing_:SetIcon("icon16/bullet_wrench.png")
          
        Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
        ipr_DermaMenu:Open()
    end

    local ipr_PosClose = (ipr_WidthPosLeft) and 5 or ipr_NotificationWide - 20
    ipr_NotificationClose:SetPos(ipr_PosClose, 4)
    ipr_NotificationClose:SetSize(17, 17)
    ipr_NotificationClose:SetImage("icon16/cross.png")
    ipr_NotificationClose.Paint = nil

    ipr_NotificationClose.DoClick = function()
        if not IsValid(ipr_Tickets.Notif) then
            return
        end

        ipr_Tickets.Notif:MoveStart()
    end

    ipr_Tickets.Notif:MoveStart()
end

ipr_Tickets.SimilarSteamID = function(steamid, message)
    local ipr_Length = #ipr_Tickets.Lists

    for i = 1, ipr_Length do
        local ipr_Frame = ipr_Tickets.Lists[i]
        if not IsValid(ipr_Frame) then
            continue
        end

        if (steamid == ipr_Frame.TicketOwner.Steam) then
            ipr_Frame:GetChildren()[6]:AppendText("\n".. message)
            ipr_Frame:GetChildren()[6]:GotoTextEnd()

            return true
        end
    end
end

ipr_Tickets.RestrictTickets = function()
    if not Improved_Admin_System.TicketRestrict then
        return true
    end
    local ipr_LocalPlayer = LocalPlayer()
    if ipr_LocalPlayer:AdminStatus() then
        return true
    end

    Improved_Admin_System:Notification("Le ticket ne peut être géré que si vous êtes en mode administrateur !", 5)
end

ipr_Tickets.CleanTickets = function(owner)
    net.Start("admin_sys:ticketcleanup")
    net.WriteEntity(owner)
    net.SendToServer()
end

ipr_Tickets.IsConnected = function(pticket)
    if IsValid(pticket.Player) then
        return true
    end

    local ipr_ClientTimeOut = "Le joueur " ..pticket.Steam.. " est actuellement déconnecté !"
    Improved_Admin_System:Notification(ipr_ClientTimeOut)
    print(ipr_ClientTimeOut)
end

local function ipr_GenerateTicket(Title, Message, PlayerOwner)
    local ipr_SteamID64 = PlayerOwner:SteamID64()

    local ipr_Similar = ipr_Tickets.SimilarSteamID(ipr_SteamID64, Message)
    if (ipr_Similar) then
        return
    end

    local ipr_Ticket = vgui.Create("DFrame")
    local ipr_Scroll = vgui.Create("DScrollPanel", ipr_Ticket)
    local ipr_RichText = vgui.Create("RichText", ipr_Ticket)
    local ipr_Close = vgui.Create("DImageButton", ipr_Ticket)
    local ipr_EnabledAdmin = vgui.Create("DImageButton", ipr_Ticket)
    local ipr_TakeTicket = vgui.Create("DButton", ipr_Ticket)

    ipr_Tickets.Lists[#ipr_Tickets.Lists + 1] = ipr_Ticket

    ipr_Ticket:SetTitle("")
    ipr_Ticket:SetPos(Improved_Admin_System.PosTicket["ticket"].w[Improved_Admin_System.TicketWide], 145 * (#ipr_Tickets.Lists - 1) + Improved_Admin_System.PosTicket["ticket"].h[Improved_Admin_System.TicketHeight])
    ipr_Ticket:ShowCloseButton(false)

    ipr_Ticket:SetHeight(0)
    ipr_Ticket:SizeTo(300, 145, 0.5, 0)

    ipr_Ticket:SetAlpha(0)
    ipr_Ticket:AlphaTo(255, 0.8, 0)

    local ipr_Color = {Black = ColorAlpha(color_black, 150), Blue = Improved_Admin_System.ReturnColor("TicketBorder")}
    ipr_Ticket.TicketOwner = {Steam = ipr_SteamID64, Name = PlayerOwner:Nick(), Player = PlayerOwner, AdminSteam = false, AutoClose = false, Teleport = false, CurrentDelay = CurTime() + Improved_Admin_System.TicketDelay}

    ipr_Ticket.Paint = function(self, w, h)
        Improved_Admin_System:Gui_Blur(self, ipr_Color.Black, 6)

        draw.RoundedBoxEx(5, 0, 0, w, h / 2 - 53, ipr_Color.Blue, true, true, false, false)
        draw.SimpleText(Improved_Admin_System:ReturnLang("ticket_tick") ..Improved_Admin_System:TextMaxChar(self.TicketOwner.Name, 20), "Admin_Sys_Font_T3", w / 2, 3, IsValid(self.TicketOwner.Player) and color_white or Color(255, 0, 0), TEXT_ALIGN_CENTER)

        local ipr_Player = Improved_Admin_System:ReturnLang("ticket_wait") ..Improved_Admin_System:CreateDot(self)
        local ipr_AutoClose = self.TicketOwner.AutoClose
        local ipr_ConnectAdmin = self.TicketOwner.AdminSteam and player.GetBySteamID64(self.TicketOwner.AdminSteam)
        local ipr_ConnectValid = IsValid(ipr_ConnectAdmin)

        if (ipr_ConnectValid) then
            local ipr_Nick = (Improved_Admin_System.TicketHideAdminOwner) and Improved_Admin_System.TicketHideNameAdminOwner or Improved_Admin_System:TextMaxChar(ipr_ConnectAdmin:Nick(), 20)
            ipr_Player = Improved_Admin_System:ReturnLang("ticket_notif_taking_charge").. " \n" ..ipr_Nick
        else
            if (self.TicketOwner.AdminSteam) then
                self.TicketOwner.AdminSteam = false
            end
        end

        Improved_Admin_System:DrawTextOutlined((ipr_AutoClose) and "Client disconnected ! \n Waiting for reconnect" ..Improved_Admin_System:CreateDot(self) or ipr_Player, "Admin_Sys_Font_T3", w / 2 - 60, (ipr_ConnectValid or ipr_AutoClose) and 82 or 90, color_white, TEXT_ALIGN_CENTER, 1, (ipr_ConnectValid) and Color(41, 128, 185) or Color(255, 0, 0))
        
        local ipr_CurTime = math.Round(self.TicketOwner.CurrentDelay - CurTime())
        ipr_CurTime = (ipr_CurTime <= 0) and 0 or ipr_CurTime

        draw.SimpleText("(" ..ipr_CurTime.. ")", "Admin_Sys_Font_T3", 5, 3, color_white, TEXT_ALIGN_LEFT)
    end
    ipr_Ticket.OnRemove = function(self)
        table.RemoveByValue(ipr_Tickets.Lists, self)
        
        if (self.TicketOwner.Teleport) and IsValid(self.TicketOwner.Player) then
            net.Start("admin_sys:teleportreset")
            net.WriteUInt(self.TicketOwner.Teleport, 4)
            net.WriteEntity(self.TicketOwner.Player)
            net.SendToServer()
        end
        if not self:IsVisible() or (self.Moved) then
            return 
        end
        local ipr_NotifPush = ipr_Tickets.NotificationPush()
        if (ipr_NotifPush) then
            return
        end

        ipr_Tickets.AlignFrame()
    end
    if not timer.Exists("ipr_TicketManagePlayers") then
        timer.Create("ipr_TicketManagePlayers", 1, 0, function()
            local ipr_Length = #ipr_Tickets.Lists
            if (ipr_Length <= 0) then
                timer.Remove("ipr_TicketManagePlayers")
                return
            end

            local ipr_CurTime = CurTime()
            local ipr_Align = false

            for i = 1, ipr_Length do
                local ipr_Frame = ipr_Tickets.Lists[i]
                if not IsValid(ipr_Frame) then
                    continue
                end
                local ipr_SteamID64 = player.GetBySteamID64(ipr_Frame.TicketOwner.Steam)

                if IsValid(ipr_SteamID64) and (ipr_Frame.TicketOwner.Player ~= ipr_SteamID64) then
                    ipr_Frame.TicketOwner.Player = ipr_SteamID64
                end

                if (ipr_Frame.TicketOwner.AutoClose) and IsValid(ipr_SteamID64) then
                    ipr_Frame.TicketOwner.CurrentDelay = ipr_CurTime + Improved_Admin_System.TicketDelay
                    ipr_Frame.TicketOwner.AutoClose = false
                elseif not ipr_Frame.TicketOwner.AutoClose and not IsValid(ipr_SteamID64) then
                    ipr_Frame.TicketOwner.CurrentDelay = ipr_CurTime + ipr_Tickets.TimeOut
                    ipr_Frame.TicketOwner.AutoClose = true
                    
                    Improved_Admin_System:Notification("Le joueur " ..ipr_Frame.TicketOwner.Name.. " à déconnecté, fermeture automatique du ticket !")
                elseif (ipr_CurTime > ipr_Frame.TicketOwner.CurrentDelay) then
                    ipr_Frame.Moved = true
                    ipr_Frame:Remove()

                    ipr_Align = true
                end
            end

            if not ipr_Align then
                return
            end
            timer.Simple(0.1, function()
                local ipr_Length = #ipr_Tickets.Lists
                if (ipr_Length <= 0) then
                    return
                end
                local ipr_NotifPush = ipr_Tickets.NotificationPush()
                if (ipr_NotifPush) then
                    return
                end
 
                ipr_Tickets.AlignFrame()
            end)
        end)
    end

    ipr_Scroll:SetPos(177, 26)
    ipr_Scroll:SetSize(120, 113)

    local Admin_Sys_Vbar = ipr_Scroll:GetVBar()
    Admin_Sys_Vbar:SetSize(7, 7)

    ipr_Color.White = ColorAlpha(color_white, 15)
    ipr_Color.Scroll = Improved_Admin_System.ReturnColor("TicketScrollUp")
    ipr_Color.ScrollBackG = Improved_Admin_System.ReturnColor("TicketScrollBar")

    Admin_Sys_Vbar.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, ipr_Color.White)
    end
    Admin_Sys_Vbar.btnUp.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, ipr_Color.Scroll)
    end
    Admin_Sys_Vbar.btnDown.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, ipr_Color.Scroll)
    end
    Admin_Sys_Vbar.btnGrip.Paint = function(self, w, h)
        draw.RoundedBox(2, 0, 0, w, h, ipr_Color.ScrollBackG)
    end

    ipr_RichText:SetPos(5, 26)
    ipr_RichText:SetSize(185, 47)
    ipr_RichText:InsertColorChange(255, 255, 255, 255)
    ipr_RichText:SetVerticalScrollbarEnabled(true)
    function ipr_RichText:PerformLayout()
        self:SetFontInternal("Admin_Sys_Font_T3")
    end
    ipr_RichText:AppendText(Message)

    local ipr_LPlayerSteamID = LocalPlayer():SteamID64()

    for i = 1, #Improved_Admin_System.TicketButton do
        local ipr_TicketButtons = vgui.Create("DButton", ipr_Scroll)

        ipr_TicketButtons:SetPos(15, 23 * (i - 1) + 1)
        ipr_TicketButtons:SetSize(95, 18)
        ipr_TicketButtons:SetText("")

        ipr_TicketButtons.Paint = function(self, w, h)
            draw.RoundedBox(3, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox"))
         
            local ipr_Hover = self:IsHovered()
            if (ipr_Hover) then
                draw.RoundedBox(6, 0, 0, w, 1, Improved_Admin_System.ReturnColor("StatsBackground_2"))
            end
            
            draw.DrawText(Improved_Admin_System.TicketButton[i].Name, "Admin_Sys_Font_T2", w/2, 2, Improved_Admin_System.ReturnColor("TicketButText"), TEXT_ALIGN_CENTER)
        end
        ipr_TicketButtons.DoClick = function(self)
            if not IsValid(ipr_Ticket) then
                return
            end
            if not ipr_Tickets.IsConnected(ipr_Ticket.TicketOwner) then
                return
            end

            local ipr_Restrict = ipr_Tickets.RestrictTickets()
            if not ipr_Restrict then
                return
            end

            if (ipr_Ticket.TicketOwner.AdminSteam ~= ipr_LPlayerSteamID) then
                Improved_Admin_System:Notification("Veuillez prendre en charge le ticket pour effectuer des actions !")
                return 
            end

            Improved_Admin_System.TicketButton[i].Func(ipr_Ticket.TicketOwner.Player)
            surface.PlaySound("buttons/button24.wav")
        end
    end

    ipr_TakeTicket:SetPos(38, 120)
    ipr_TakeTicket:SetSize(105, 18)
    ipr_TakeTicket:SetText("")
    ipr_TakeTicket:SetIcon("icon16/disconnect.png")

    local ipr_SetTicketImage = false
    ipr_TakeTicket.Think = function()
        if not IsValid(ipr_Ticket) then
            return 
        end
        local ipr_Status = (ipr_Ticket.TicketOwner.AdminSteam ~= ipr_LPlayerSteamID)
        if (ipr_Status == ipr_SetTicketImage) then
            return 
        end

        ipr_TakeTicket:SetImage(ipr_Status and "icon16/disconnect.png" or "icon16/page_go.png")
        ipr_SetTicketImage = ipr_Status
    end
    ipr_TakeTicket.Paint = function(self, w, h)
        local ipr_Hover = self:IsHovered()

        draw.RoundedBox(3, 0, 0, w, h, ipr_Hover and Color(255, 99, 71) or Color(0, 179, 0))
        draw.RoundedBox(1, 1, 1, w - 2, h - 2, Improved_Admin_System.ReturnColor("Ticket_ColPrdrTick"))

        if not IsValid(ipr_Ticket) then
            return
        end

        local ipr_TakeTicketStatus = (ipr_Ticket.TicketOwner.AdminSteam == ipr_LPlayerSteamID) and Improved_Admin_System:ReturnLang("ticket_reso") or Improved_Admin_System:ReturnLang("ticket_prd")
        draw.DrawText(ipr_TakeTicketStatus, "Admin_Sys_Font_T2", w / 2 + 5, 2, color_white, TEXT_ALIGN_CENTER)
    end
    ipr_TakeTicket.DoClick = function(self)
        if not IsValid(ipr_Ticket) then
            return
        end
        if not ipr_Tickets.IsConnected(ipr_Ticket.TicketOwner) then
            return
        end

        local ipr_Restrict = ipr_Tickets.RestrictTickets()
        if not ipr_Restrict then
            return
        end

        if (ipr_Ticket.TicketOwner.AdminSteam ~= ipr_LPlayerSteamID) then
            if (Improved_Admin_System.TicketSameTime) and (ipr_Ticket.TicketOwner.AdminSteam) then
                Improved_Admin_System:Notification(Improved_Admin_System:ReturnLang("ticket_tickdj"))
                return
            end
    
            net.Start("admin_sys:ticketdata")
            net.WriteEntity(ipr_Ticket.TicketOwner.Player)
            net.WriteUInt(1, 2)
            net.SendToServer()
        else
            local ipr_DermaMenu = DermaMenu()
            
            local ipr_TeleportResolveTicket = ipr_DermaMenu:AddOption(Improved_Admin_System:ReturnLang("ticket_resotp"), function()
                if not IsValid(ipr_Ticket) then
                    return
                end
                if not ipr_Tickets.IsConnected(ipr_Ticket.TicketOwner) then
                    return
                end

                ipr_Ticket.TicketOwner.Teleport = 2
                ipr_Tickets.CleanTickets(ipr_Ticket.TicketOwner.Player)
            end)
            ipr_TeleportResolveTicket:SetIcon("icon16/user_gray.png")

            local ipr_ResolveTicket = ipr_DermaMenu:AddOption(Improved_Admin_System:ReturnLang("ticket_resonotp"),function()
                if not IsValid(ipr_Ticket) then
                    return
                end
                if not ipr_Tickets.IsConnected(ipr_Ticket.TicketOwner) then
                    return
                end

                ipr_Ticket.TicketOwner.Teleport = 1
                ipr_Tickets.CleanTickets(ipr_Ticket.TicketOwner.Player)
            end)
            ipr_ResolveTicket:SetIcon("icon16/group.png")

            ipr_DermaMenu:AddSpacer()

            local ipr_TakeTicketPending = ipr_DermaMenu:AddOption("Annuler la prise en charge du ticket",function()
                if not IsValid(ipr_Ticket) then
                    return
                end
                if not ipr_Tickets.IsConnected(ipr_Ticket.TicketOwner) then
                    return
                end
                
                net.Start("admin_sys:ticketdata")
                net.WriteEntity(ipr_Ticket.TicketOwner.Player)
                net.WriteUInt(2, 2)
                net.SendToServer()
            end)
            ipr_TakeTicketPending:SetIcon("icon16/flag_red.png")

            Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
            ipr_DermaMenu:Open()
        end
    end

    ipr_EnabledAdmin:SetPos(260, 3)
    ipr_EnabledAdmin:SetSize(13, 13)
    ipr_EnabledAdmin:SetImage("icon16/shield_add.png")

    local ipr_SetImage = false
    ipr_EnabledAdmin.Think = function()
        local ipr_Status = LocalPlayer():AdminStatus()
        if (ipr_Status == ipr_SetImage) then
            return 
        end

        ipr_EnabledAdmin:SetImage(ipr_Status and "icon16/shield_delete.png" or "icon16/shield_add.png")
        ipr_SetImage = ipr_Status
    end
    ipr_EnabledAdmin.DoClick = function()
        local ipr_DermaMenu = DermaMenu()
        local ipr_LocalPlayer = LocalPlayer()
        local ipr_StatusAdmin = ipr_LocalPlayer:AdminStatus()

        if (ipr_StatusAdmin) then
            local ipr_StatusSelected = ipr_DermaMenu:AddOption(Improved_Admin_System:ReturnLang("ticket_choice"))
            ipr_StatusSelected:SetIcon("icon16/text_list_bullets.png")

            local ipr_StatusSub, ipr_StatusSub_ = ipr_StatusSelected:AddSubMenu(Improved_Admin_System:ReturnLang("ticket_addpos"))

            local ipr_StatusCloak = ipr_LocalPlayer:GetNoDraw() and (ipr_LocalPlayer:GetRenderMode() == RENDERMODE_TRANSALPHA) and (ipr_LocalPlayer:GetMaterial() == "Models/effects/vol_light001")
            local ipr_StatusGod = ipr_LocalPlayer:IsFlagSet(FL_GODMODE)

            local ipr_EnabledAdminNoClip = ipr_StatusSub:AddOption((ipr_LocalPlayer:GetMoveType() ~= MOVETYPE_NOCLIP) and Improved_Admin_System:ReturnLang("ticket_actnoclip") or Improved_Admin_System:ReturnLang("ticket_desactnoclip"), function()
                ipr_LocalPlayer:ConCommand(Improved_Admin_System.CommandsName("Mode_AddCmd_NoClip"))
            end)
            ipr_EnabledAdminNoClip:SetIcon("icon16/brick.png")

            ipr_StatusSub:AddSpacer()

            local ipr_EnabledAdminCloak = ipr_StatusSub:AddOption(not ipr_StatusCloak and Improved_Admin_System:ReturnLang("ticket_actcloak") or Improved_Admin_System:ReturnLang("ticket_desactcloak"), function()
                ipr_LocalPlayer:ConCommand(Improved_Admin_System.CommandsName("Mode_AddCmd_Cloak"))
            end)
            ipr_EnabledAdminCloak:SetIcon("icon16/shape_group.png")

            ipr_StatusSub:AddSpacer()

            local ipr_EnabledAdminGod = ipr_StatusSub:AddOption(not ipr_StatusGod and Improved_Admin_System:ReturnLang("ticket_actgodmode") or Improved_Admin_System:ReturnLang("ticket_desactgodmode"), function()
                ipr_LocalPlayer:ConCommand(Improved_Admin_System.CommandsName("Mode_AddCmd_GodMod"))
            end)
            ipr_EnabledAdminGod:SetIcon("icon16/shield.png")
        end

        ipr_DermaMenu:AddSpacer()

        local ipr_EnabledAdminState = ipr_DermaMenu:AddOption(ipr_StatusAdmin and Improved_Admin_System:ReturnLang("ticket_desactadmin") or Improved_Admin_System:ReturnLang("ticket_activadmin"), function()
            net.Start("admin_sys:statecontroller")
            net.SendToServer()
        end)
        ipr_EnabledAdminState:SetIcon("icon16/lightning.png")

        Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
        ipr_DermaMenu:Open()
    end

    ipr_Close:SetPos(282, 3)
    ipr_Close:SetSize(14, 14)
    ipr_Close:SetImage("icon16/cross.png")

    ipr_Close.DoClick = function()
        if not IsValid(ipr_Ticket) then
            return
        end
        if not ipr_Tickets.IsConnected(ipr_Ticket.TicketOwner) then
            return
        end

        local ipr_DermaMenu = DermaMenu()

        local ipr_CloseTicket = ipr_DermaMenu:AddOption(Improved_Admin_System:ReturnLang("ticket_frmtick"), function()
            if not IsValid(ipr_Ticket) then
                return
            end
            if not ipr_Tickets.IsConnected(ipr_Ticket.TicketOwner) then
                return
            end
            if (ipr_Ticket.TicketOwner.AdminSteam == ipr_LPlayerSteamID) then
                net.Start("admin_sys:ticketdata")
                net.WriteEntity(ipr_Ticket.TicketOwner.Player)
                net.WriteUInt(3, 2)
                net.SendToServer()

                Improved_Admin_System:Notification("La prise en charge du ticket à était abandonné automatiquement !")
            end
            net.Start("admin_sys:teleportreset")
            net.WriteUInt(2, 4)
            net.WriteEntity(ipr_Ticket.TicketOwner.Player)
            net.SendToServer()

            ipr_Ticket:Remove()
        end)
        ipr_CloseTicket:SetIcon("icon16/bullet_delete.png")

        Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
        ipr_DermaMenu:Open()
    end

    if (Improved_Admin_System.TicketPendingFrame) then
        ipr_GenerateNotification()
   
        if (Improved_Admin_System.TicketVisible) and not LocalPlayer():AdminStatus() then
            if IsValid(ipr_Tickets.Notif) and ipr_Tickets.Notif:IsVisible() then
                ipr_Tickets.Notif:Hide()
            end

            ipr_Tickets.ShowFrameSelected(nil, true)
            Improved_Admin_System:Notification("Un nouveau ticket est disponible !")
            return
        elseif not ipr_Tickets.Notif.Manage.Selected and not ipr_Tickets.Notif.Manage.ShowFrame then
            ipr_Tickets.ShowFrameSelected(nil, true)
        elseif (ipr_Tickets.Notif.Manage.Selected) then
            if IsValid(ipr_Tickets.Notif.Manage.Selected) then
                ipr_Tickets.ShowFrameSelected(ipr_Tickets.Notif.Manage.Selected)
            else
                ipr_Tickets.ShowFrameSelected(nil, true)
            end
        else
            ipr_Tickets.AlignFrame()
        end
    else
        ipr_Tickets.AlignFrame()
    end

    surface.PlaySound(Improved_Admin_System.TicketSound)
end

hook.Add("ipr_AdminStateEvent", "Improved_Admin_System:ManageTicket", function(bool)
    if not Improved_Admin_System.TicketVisible then
        return
    end

    if not bool then
        if IsValid(ipr_Tickets.Notif) then
            ipr_Tickets.Notif:MoveStart()
            ipr_Tickets.Notif:Hide()

            ipr_Tickets.ShowFrameSelected(nil, true)
        end
        
        local ipr_Length = #ipr_Tickets.Lists
        if (ipr_Length > 0) then
            Improved_Admin_System:Notification("Les tickets ont étaient cachés automatiquement !")
        end
    else
        if IsValid(ipr_Tickets.Notif) then
            ipr_Tickets.Notif:Show()
            return
        end

        ipr_Tickets.AlignFrame()
    end
end)

net.Receive("admin_sys:ticketdata",function()
    local ipr_TicketAdmin = net.ReadUInt64()
    local ipr_TicketOwnerSteam = net.ReadUInt64()
    local ipr_UInt = (net.ReadUInt(2) == 1)
    local ipr_Length = #ipr_Tickets.Lists

    for i = 1, ipr_Length do
        local ipr_Frame = ipr_Tickets.Lists[i]
        if not IsValid(ipr_Frame) then
            continue
        end

        if (ipr_Frame.TicketOwner.Steam == ipr_TicketOwnerSteam) then
            ipr_Frame.TicketOwner.AdminSteam = (ipr_UInt) and ipr_TicketAdmin
            break
        end
    end
end)

net.Receive("admin_sys:ticketcleanup",function()
    local ipr_SteamID64 = net.ReadUInt64()
    local ipr_Length = #ipr_Tickets.Lists

    for i = 1, ipr_Length do
        local ipr_Frame = ipr_Tickets.Lists[i]
        if not IsValid(ipr_Frame) then
            continue
        end

        if (ipr_Frame.TicketOwner.Steam == ipr_SteamID64) then
            ipr_Frame:Remove()
            break
        end
    end
end)

net.Receive("admin_sys:ticketworkflow", function()
    local ipr_Owner = net.ReadEntity()
    if not IsValid(ipr_Owner) then
        return
    end

    local ipr_Title = net.ReadString()
    local ipr_Msg = net.ReadString()

    Improved_Admin_System.TicketDelay = (Improved_Admin_System.TicketDelay < 150) and 150 or Improved_Admin_System.TicketDelay
    ipr_Msg = (ipr_Msg ~= "") and Improved_Admin_System:ReturnLang("net_ticket_title") ..ipr_Title.. "\n" ..ipr_Msg or Improved_Admin_System:ReturnLang("net_ticket_title") ..ipr_Title
    
    ipr_GenerateTicket(ipr_Title, ipr_Msg, ipr_Owner)
end)
