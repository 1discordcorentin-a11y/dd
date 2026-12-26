-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/vgui/ticket_gen.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

if not Improved_Admin_System.Ticket then
    return
end

local ipr_GTicket = {}

local function ipr_ComplementVgui(Admin_Sys_StringTitle)
    if IsValid(ipr_GTicket.CompTicket) then
        return
    end

    ipr_GTicket.CompTicket = vgui.Create("DFrame")
    local ipr_TextComplement = vgui.Create("DTextEntry", ipr_GTicket.CompTicket)
    local ipr_SendTicket = vgui.Create("DButton", ipr_GTicket.CompTicket)
    local ipr_Close = vgui.Create("DImageButton", ipr_GTicket.CompTicket)
    local ipr_Back = vgui.Create("DImageButton", ipr_GTicket.CompTicket)
    
    ipr_GTicket.CompTicket:SetTitle("")
    ipr_GTicket.CompTicket:SetSize(280, 185)
    ipr_GTicket.CompTicket:ShowCloseButton(false)
    ipr_GTicket.CompTicket:SetDraggable(true)
    ipr_GTicket.CompTicket:Center()
    ipr_GTicket.CompTicket:MakePopup()
    
    local ipr_TextComplaint = Improved_Admin_System:ReturnLang("complaint")

    ipr_GTicket.CompTicket.Paint = function(self, w, h)
        Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 140), 6)
        surface.SetDrawColor(Improved_Admin_System.ReturnColor("CreatetickColorCtr").r, Improved_Admin_System.ReturnColor("CreatetickColorCtr").g, Improved_Admin_System.ReturnColor("CreatetickColorCtr").b)
        surface.DrawOutlinedRect(0, 0, w, h, 5)
        
        draw.RoundedBox(1, 5,  4, w - 9, 26, Color(192, 57, 43))
        draw.RoundedBox(1, 4, 4, w - 8, 25, Improved_Admin_System.ReturnColor("CreatetickColorComp")) 
        draw.DrawText(Improved_Admin_System:ReturnLang("title") ..Admin_Sys_StringTitle,"Admin_Sys_Font_T4", w / 2, 6, Improved_Admin_System.ReturnColor("CreatetickColorCompTitle"), TEXT_ALIGN_CENTER)
        draw.DrawText(Improved_Admin_System:ReturnLang("reason"), "Admin_Sys_Font_T4", w / 2, 45, Improved_Admin_System.ReturnColor("CreatetickColorCompTitle"), TEXT_ALIGN_CENTER)

        local ipr_DText = (ipr_TextComplement:GetText() == ipr_TextComplaint) and Improved_Admin_System.TicketCharMax or Improved_Admin_System.TicketCharMax - #ipr_TextComplement:GetText()
        draw.DrawText(Improved_Admin_System:ReturnLang("character") ..ipr_DText, "Admin_Sys_Font_T4", w / 2, 115, (ipr_DText > 15) and color_white or Improved_Admin_System.ReturnColor("CreatetickColorCompTextChar"), TEXT_ALIGN_CENTER)
    end

    ipr_TextComplement:SetPos(17, 80)
    ipr_TextComplement:SetSize(250, 25)
    ipr_TextComplement:SetText(ipr_TextComplaint)
    ipr_TextComplement:SetFont("Admin_Sys_Font_T4")
    ipr_TextComplement:SetDrawLanguageID(false)

    ipr_TextComplement.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, Color(255, 255, 255, 100))
        draw.RoundedBox(2, 1, 1, w - 2, h - 2, Color(52, 73, 94))

        self:DrawTextEntryText(color_white, Color(255, 255, 0, 77), color_white)
    end
    ipr_TextComplement.OnMousePressed = function(self, key)
        return (key == MOUSE_RIGHT)
    end
    ipr_TextComplement.OnGetFocus = function(self)
        local ipr_Text = self:GetText()
        if (ipr_Text ~= ipr_TextComplaint) then
            return
        end

        self:SetTextColor(Color(5, 5, 5))
        self:SetText("")
    end
    local ipr_MaxChar = Improved_Admin_System.TicketCharMax
    ipr_TextComplement.OnTextChanged = function(self)
        local ipr_Text = self:GetText()
        local ipr_Len = string.len(ipr_Text)

        if (ipr_Len <= ipr_MaxChar) then
            self.StartText = ipr_Text
            return
        end
        self:SetText(self.StartText)
        self:SetValue(self.StartText)
    end

    ipr_SendTicket:SetPos(90, 150)
    ipr_SendTicket:SetSize(100, 25)
    ipr_SendTicket:SetText("")
    ipr_SendTicket.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, Color(52, 73, 94))

        local ipr_Hovered = self:IsHovered()
        if (ipr_Hovered) then
            draw.RoundedBox(6, 0, 0, w, 1, Color(41, 185, 60))
        end
        draw.DrawText(Improved_Admin_System:ReturnLang("validate"), "Admin_Sys_Font_T4", w / 2, 2, Improved_Admin_System.ReturnColor("CreatetickColorCompText"), TEXT_ALIGN_CENTER)
    end
    ipr_SendTicket.DoClick = function()
        local ipr_Text = ipr_TextComplement:GetText()
        if (ipr_Text == "") then
            return
        end
        if (#ipr_Text >= Improved_Admin_System.TicketCharMax) then
            return
        end
        if IsValid(ipr_GTicket.CompTicket) then
            ipr_GTicket.CompTicket:Remove()
        end

        net.Start("admin_sys:ticketworkflow")
        net.WriteString(Admin_Sys_StringTitle)
        net.WriteString(ipr_Text)
        net.SendToServer()
        
        ipr_GTicket.Count = ipr_GTicket.Count + 1
    end

    ipr_Close:SetPos(258, 9)
    ipr_Close:SetSize(13, 13)
    ipr_Close:SetImage("icon16/cross.png")
    ipr_Close.Paint = nil

    ipr_Close.DoClick = function()
        if not IsValid(ipr_GTicket.CompTicket) then
            return 
        end

        ipr_GTicket.CompTicket:Remove()
    end

    ipr_Back:SetPos(10, 7)
    ipr_Back:SetSize(16, 16)
    ipr_Back:SetImage("icon16/arrow_left.png")
    ipr_Back.Paint = nil

    ipr_Back.DoClick = function()
        if IsValid(ipr_GTicket.CompTicket) then
            ipr_GTicket.CompTicket:Remove()
        end

        LocalPlayer():ConCommand(Improved_Admin_System.CommandsName("Ticket_Cmd"))
    end
end

local function ipr_CreateTicket()
    if not ipr_GTicket.InitList then
        ipr_GTicket.CompTicket = false
        ipr_GTicket.Count = 0
        ipr_GTicket.InitList = true
    end
    if IsValid(ipr_GTicket.CreateTicket) then
        return
    end

    ipr_GTicket.CreateTicket = vgui.Create("DFrame")
    local ipr_Scroll = vgui.Create("DScrollPanel", ipr_GTicket.CreateTicket)
    local ipr_Close = vgui.Create("DImageButton", ipr_GTicket.CreateTicket)
    local ipr_ArrowBottom = vgui.Create("DImageButton", ipr_GTicket.CreateTicket)
    local ipr_ArrowUp = vgui.Create("DImageButton", ipr_GTicket.CreateTicket)

    ipr_GTicket.CreateTicket:SetTitle("")
    ipr_GTicket.CreateTicket:ShowCloseButton(false)
    ipr_GTicket.CreateTicket:SetSize(300, 420)
    ipr_GTicket.CreateTicket:MakePopup()
    ipr_GTicket.CreateTicket:Center()

    ipr_GTicket.CreateTicket.Paint = function(self, w, h)
        Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 140), 6)

        surface.SetDrawColor(Improved_Admin_System.ReturnColor("CreatetickColorCtr").r, Improved_Admin_System.ReturnColor("CreatetickColorCtr").g, Improved_Admin_System.ReturnColor("CreatetickColorCtr").b)
        surface.DrawOutlinedRect(0, 0, w, h, 5)

        draw.RoundedBox(1, 4,  4, w - 8, 33, Improved_Admin_System.ReturnColor("CreatetickColorInfos"))
        draw.RoundedBox(1, 4, 4, w - 8, 25, Improved_Admin_System.ReturnColor("CreatetickColor"))
        draw.RoundedBox(1, 5, 37, w - 10, h - 41, Improved_Admin_System.ReturnColor("CreatetickColorBackground"))
       
        draw.RoundedBox(6, 70, 45, w - 140, 25, Improved_Admin_System.ReturnColor("CreatetickColorInfos"))
        draw.RoundedBox(6, 70, h - 40, w - 140, 25, Improved_Admin_System.ReturnColor("CreatetickColorInfos"))

        draw.DrawText(Improved_Admin_System:ReturnLang("creation"), "Admin_Sys_Font_T4", w / 2, 5, Improved_Admin_System.ReturnColor("CreatetickColorTitle"), TEXT_ALIGN_CENTER)
        draw.DrawText("Ticket(s) envoyé(s) : " ..ipr_GTicket.Count, "Admin_Sys_Font_T6", w / 2, 50, color_white, TEXT_ALIGN_CENTER)

        local ipr_Players = player.GetHumans()
        draw.DrawText("Joueur(s) en ligne : " ..#ipr_Players,"Admin_Sys_Font_T6",w / 2, h - 35, color_white, TEXT_ALIGN_CENTER)
    end

    ipr_Scroll:SetSize(210, 280)
    ipr_Scroll:SetPos(45, 90)

    local ipr_Vbar = ipr_Scroll:GetVBar()
    ipr_Vbar:SetSize(0, 0)

    function ipr_Vbar.btnUp:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, Improved_Admin_System.ReturnColor("CreatetickScrollBar_Up"))
    end
    function ipr_Vbar.btnDown:Paint(w, h)
        draw.RoundedBox(0, 0, 0, w, h, Improved_Admin_System.ReturnColor("CreatetickScrollBar_Down"))
    end
    function ipr_Vbar.btnGrip:Paint(w, h)
        draw.RoundedBox(8, 0, 0, w, h, Improved_Admin_System.ReturnColor("CreatetickScrollBar"))
    end

    ipr_Close:SetPos(275, 8)
    ipr_Close:SetSize(17, 17)
    ipr_Close:SetImage("icon16/cross.png")
    ipr_Close.Paint = nil

    ipr_Close.DoClick = function()
        if not IsValid(ipr_GTicket.CreateTicket) then
            return 
        end

        ipr_GTicket.CreateTicket:Remove()
    end

    ipr_ArrowBottom:SetPos(265, 355)
    ipr_ArrowBottom:SetSize(20, 20)
    function ipr_ArrowBottom:Paint(w, h)
        local ipr_arrow_up = {
            { x = w / 2 - w / 2, y = h / 2 - w / 4 },
            { x = w / 2 + w / 2, y = h / 2 - w / 4 },
            { x = w / 2, y = h / 2 + w / 4 }
        }
        
        surface.SetDrawColor(color_white)
        draw.NoTexture()
        surface.DrawPoly(ipr_arrow_up)
    end
    ipr_ArrowBottom.DoClick = function()
        if not IsValid(ipr_Scroll) then
            return
        end

        local ipr_VScroll = ipr_Scroll.VBar:GetScroll()
        ipr_Scroll.VBar:SetScroll(ipr_VScroll +  40)
    end

    ipr_ArrowUp:SetPos(265, 75)
    ipr_ArrowUp:SetSize(20, 20)
    function ipr_ArrowUp:Paint(w, h)
        local ipr_arrow_bot = {
         { x = w / 2 - w / 2, y = h / 2 + w / 4 },
         { x = w / 2, y = h / 2 - w / 4 },
         { x = w / 2 + w / 2, y = h / 2 + w / 4 }
        }
  
       surface.SetDrawColor(color_white)
       draw.NoTexture()
       surface.DrawPoly(ipr_arrow_bot)
    end
    ipr_ArrowUp.DoClick = function()
        if not IsValid(ipr_Scroll) then
            return
        end

        local ipr_VScroll = ipr_Scroll.VBar:GetScroll()
        ipr_Scroll.VBar:SetScroll(ipr_VScroll - 40)
    end

    local ipr_GradStart = Color(52, 73, 94)
    local ipr_GradEnd = Color(44, 50, 80)

    local ipr_ManageFunc = {
        [0] = function(tbl)
            ipr_ComplementVgui(tbl.NameButton)
        end,
        [1] = function(tbl)
            gui.OpenURL(tbl.WebLink)
        end,
        [2] = function(tbl)
            net.Start("admin_sys:ticketworkflow")
            net.WriteString(tbl.NameButton)
            net.WriteString("")
            net.SendToServer()

            ipr_GTicket.Count = ipr_GTicket.Count + 1
        end,
    }
    
    local ipr_ReturnGenTicket = Improved_Admin_System:Tickets()
    local ipr_Font = "Admin_Sys_Font_T4"

    for i = 1, #ipr_ReturnGenTicket do
        local ipr_ButtonTicket = vgui.Create("DButton", ipr_Scroll)

        ipr_ButtonTicket:SetSize(210, 25)
        ipr_ButtonTicket:SetPos(1, 35 * (i - 1) + 1)
        ipr_ButtonTicket:SetText("")
        
        ipr_ButtonTicket.Paint = function(self, w, h)
            local ipr_gradient_h = h / 2

            for i = 0, ipr_gradient_h do
                local ipr_grad = i / h
                local ipr_r = Lerp(ipr_grad, ipr_GradStart.r, ipr_GradEnd.r)
                local ipr_g = Lerp(ipr_grad, ipr_GradStart.g, ipr_GradEnd.g)
                local ipr_b = Lerp(ipr_grad, ipr_GradStart.b, ipr_GradEnd.b)

                draw.RoundedBox(6, 0, i, w, ipr_gradient_h, Color(ipr_r, ipr_g, ipr_b, 230))
            end

            surface.SetFont(ipr_Font)
            local ipr_TextLenghtW, ipr_TextLenghtH = surface.GetTextSize(ipr_ReturnGenTicket[i].NameButton)

            draw.DrawText(ipr_ReturnGenTicket[i].NameButton, ipr_Font, w / 2, h / 2 - ipr_TextLenghtH / 2, self:IsHovered() and Improved_Admin_System.ReturnColor("ContextActionPlayerHoverRight") or Improved_Admin_System.ReturnColor("CreatetickColorText"), TEXT_ALIGN_CENTER)
        end
        
        ipr_ButtonTicket.DoClick = function()
            local ipr_GetPlayers = player.GetAll()
            local ipr_AdminNotAvailaible = false

            for i = 1, #ipr_GetPlayers do
                local ipr_Player = ipr_GetPlayers[i]
                if not IsValid(ipr_Player) then
                    continue
                end

                if (Improved_Admin_System:Sys_Check(ipr_Player)) then
                    ipr_AdminNotAvailaible = true
                    break
                end 
            end

            if IsValid(ipr_GTicket.CreateTicket) then
                ipr_GTicket.CreateTicket:Remove()
            end
            if not ipr_AdminNotAvailaible then
                chat.AddText(Color(255, 0, 0), Improved_Admin_System.TicketStaff)
                return
            end
            ipr_ManageFunc[ipr_ReturnGenTicket[i].Manage](ipr_ReturnGenTicket[i])
        end
    end
end

Improved_Admin_System:AddVGui(3, ipr_CreateTicket)
