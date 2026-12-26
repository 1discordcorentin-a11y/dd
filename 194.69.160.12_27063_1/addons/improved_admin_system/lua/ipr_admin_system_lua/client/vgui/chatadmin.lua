-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/vgui/chatadmin.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

local ipr_AChat = {}

local function ipr_SendingMsg(msg, vgui, ply)
    if (msg == "") then
        return
    end
    if (#msg <= 1) then
        ply:PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("chat_toosh"))
        return
    end

    net.Start("admin_sys:chatadmin")
    net.WriteString(msg)
    net.SendToServer()
end

local function ipr_GotoText(vgui)
    timer.Simple(0.1, function()
        if not IsValid(vgui) then
            return
        end

        vgui:GotoTextEnd()
    end)
end

local function ipr_History(vgui, insertcolor)
    if not ipr_AChat.History then
        return
    end

    for i = 1, #ipr_AChat.History do
        vgui:InsertColorChange(20, 189, 14, 255)
        vgui:AppendText(Improved_Admin_System:ReturnLang("chat_bck").. " " ..ipr_AChat.History[i].Nom)
        vgui:InsertColorChange(255, 217, 0, 255)
        vgui:AppendText("["..ipr_AChat.History[i].Grp.. "] ")
        vgui:InsertColorChange(192, 57, 43, 255)
        vgui:AppendText(Improved_Admin_System:TimeLine(ipr_AChat.History[i].Heure).. " :\n")
        vgui:InsertColorChange(255, 255, 255, 255)
        vgui:AppendText(ipr_AChat.History[i].Msg)
    end

    ipr_GotoText(vgui)
end

local function ipr_AddToChat(vgui, name, grp, msg, timeline)
    local ipr_TimeDate = os.date("%X")

    vgui:InsertColorChange(255, 255, 255, 255)
    vgui:AppendText("\n" ..name.. "["..grp.. "] " ..Improved_Admin_System:TimeLine(timeline)..  " :\n" ..msg)

    ipr_GotoText(vgui)
end

local function Admin_Syst_ChatFunc()
     if IsValid(ipr_AChat.Chat) then
         return 
     end
     ipr_AChat.Chat = vgui.Create("DFrame")
     ipr_AChat.RText = vgui.Create("RichText", ipr_AChat.Chat)

     local ipr_DTextEntry = vgui.Create("DTextEntry", ipr_AChat.Chat)
     
     local ipr_ChatManage = vgui.Create("DImageButton", ipr_AChat.Chat)
     local ipr_Options = vgui.Create("DImageButton", ipr_AChat.Chat)
     local ipr_Close = vgui.Create("DImageButton", ipr_AChat.Chat)
     local ipr_HideVgui = vgui.Create("DImageButton", ipr_AChat.Chat)
     local ipr_SendMsg = vgui.Create("DButton", ipr_AChat.Chat)

     local ipr_StatsBox = Improved_Admin_System.ReturnColor("StatsBox")
     local ipr_StatsBackground = Improved_Admin_System.ReturnColor("StatsBackground_2")
     local ipr_ChatBackground = Improved_Admin_System.ReturnColor("ChatBackground")
 
     ipr_AChat.Chat:SetSize(350, 190)
     ipr_AChat.Chat:SetTitle("")
     ipr_AChat.Chat:ShowCloseButton(false)
     ipr_AChat.Chat:Center()
     ipr_AChat.Chat:MakePopup()

     ipr_AChat.Chat:SetSizable(true)
     ipr_AChat.Chat:SetMinWidth(200)
     ipr_AChat.Chat:SetMinHeight(100)

     local ipr_Time, ipr_CountAdmins = 0
     ipr_AChat.Title = Improved_Admin_System:ReturnLang("chat_title")

     ipr_AChat.Chat.Paint = function(self, w, h)
         Improved_Admin_System:Gui_Blur(self, ipr_ChatBackground, 8)
         draw.RoundedBox(6, 0, 0, w, 26, ipr_StatsBox)

         local ipr_CurTime = CurTime()
         if (ipr_CurTime > ipr_Time) then
             local ipr_Players = player.GetHumans()
             ipr_CountAdmins = 0

             for i = 1, #ipr_Players do
                 local ipr_Player = ipr_Players[i]
                 if not IsValid(ipr_Player) then
                    continue
                 end
                 if not Improved_Admin_System:Sys_Check(ipr_Player) then
                   continue
                 end

                 ipr_CountAdmins = ipr_CountAdmins + 1
             end

             ipr_Time = ipr_CurTime + 3
         end
         draw.DrawText(ipr_AChat.Title.. " - En ligne : " ..ipr_CountAdmins, "Admin_Sys_Font_T1", w / 2, 5, color_white, TEXT_ALIGN_CENTER)
     end

     ipr_AChat.Chat.OnSizeChanged = function(self, w, h)
        if IsValid(ipr_ChatManage) then
            ipr_ChatManage:SetX(w - 45)
        end
        if IsValid(ipr_AChat.RText) then
            ipr_AChat.RText:SetSize(w -10, h - 65)
        end
        if IsValid(ipr_Close) then
            ipr_Close:SetX(w - 20)
        end
        if IsValid(ipr_SendMsg) then
            ipr_SendMsg:SetPos(w - 100, h - 30)
        end
        if IsValid(ipr_DTextEntry) then
            ipr_DTextEntry:SetWide(w - 120)
            ipr_DTextEntry:SetY(h - 31)
        end
     end
 
     ipr_AChat.RText:SetPos(5, 30)
     ipr_AChat.RText:SetSize(345, 120)
     ipr_AChat.RText:SetVerticalScrollbarEnabled(true)

     ipr_AChat.RText.PerformLayout = function(self, w, h)
        self:SetFontInternal("Admin_Sys_Font_T1")
     end
 
     ipr_DTextEntry:SetSize(235, 25)
     ipr_DTextEntry:SetPos(5, 158)

     local ipr_TextWeaps = ipr_AChat.Title.. " : " ..Improved_Admin_System:ReturnLang("chat_dentry")
     ipr_DTextEntry:SetFont("Admin_Sys_Font_T2")
     ipr_DTextEntry:SetText(ipr_TextWeaps)
     ipr_DTextEntry:SetTextColor(Improved_Admin_System.ReturnColor("ChatTextWeaps"))
     ipr_DTextEntry:SetDrawLanguageID(false)

     local ipr_DtextEntry2 = Improved_Admin_System.ReturnColor("DTextEntry_2")
     local ipr_ChatUnderline = Improved_Admin_System.ReturnColor("ChatUnderline")
 
     ipr_DTextEntry.Paint = function(self, w, h)
         draw.RoundedBox(3, 0, 0, w, h, ipr_DtextEntry2)
         draw.RoundedBox(2, 1, 1, w - 2, h - 2, ipr_StatsBox)
 
         self:DrawTextEntryText(color_white, ipr_ChatUnderline, color_white)
     end
     ipr_DTextEntry.OnMousePressed = function(self, key)
         return (key == MOUSE_RIGHT)
     end
     ipr_DTextEntry.OnGetFocus = function(self)
         local ipr_Text = self:GetText()
         if (ipr_Text ~= ipr_TextWeaps) then
             return
         end
 
         self:SetTextColor(Improved_Admin_System.ReturnColor("DTextStats"))
         self:SetText("")
     end
     ipr_DTextEntry.OnTextChanged = function(self)
         local ipr_Text = self:GetText()
         local ipr_Len = string.len(ipr_Text)
 
         if (ipr_Len < 150) then
             self.StartText = ipr_Text
             return
         end
         self:SetText(self.StartText)
         self:SetValue(self.StartText)
     end
   
     ipr_ChatManage:SetPos(305, 5)
     ipr_ChatManage:SetSize(17, 17)
     ipr_ChatManage:SetImage("icon16/comments.png")
     ipr_ChatManage.Paint = nil

     local ipr_CmdsChat = "Commande Chat (!admin ect..)"
     ipr_ChatManage.DoClick = function()
         local ipr_Derma = DermaMenu()

         local ipr_MChat = ipr_Derma:AddOption(Improved_Admin_System:ReturnLang("chat_title"), function()
             ipr_AChat.Title = Improved_Admin_System:ReturnLang("chat_title")
         end)
         ipr_MChat:SetIcon("icon16/lock.png")

         local ipr_CChat = ipr_Derma:AddOption(ipr_CmdsChat, function()
             ipr_AChat.Title = ipr_CmdsChat
         end)
         ipr_CChat:SetIcon("icon16/application_xp_terminal.png")

         Improved_Admin_System:OverrideDermaMenu(ipr_Derma)
         ipr_Derma:Open()
     end

     ipr_SendMsg:SetPos(250, 160)
     ipr_SendMsg:SetSize(95, 22)
     ipr_SendMsg:SetText("")
     ipr_SendMsg:SetIcon("icon16/tick.png")

     function ipr_SendMsg:Paint(w, h)
        draw.RoundedBox(3, 0, 0, w, h, ipr_StatsBox)
        
        local ipr_Hover = self:IsHovered()
        if (ipr_Hover) then
           draw.RoundedBox(6, 0, 0, w, 1, ipr_StatsBackground)
        end

        draw.DrawText(Improved_Admin_System:ReturnLang("chat_send"), "Admin_Sys_Font_T1", w/2 + 5, 2, color_white, TEXT_ALIGN_CENTER)
     end

     ipr_SendMsg.DoClick = function(self)
        if not IsValid(ipr_AChat.RText) then
            return
        end
        local ipr_GetText = ipr_DTextEntry:GetText()
        if (ipr_GetText == ipr_TextWeaps) or (ipr_GetText == "") then
           return
        end

        ipr_DTextEntry:SetText(ipr_TextWeaps)
 
        local ipr_LocalPlayer = LocalPlayer()

        if (ipr_AChat.Title == ipr_CmdsChat) then
           local ipr_Name = "Commande chat : " ..ipr_LocalPlayer:Nick().. " "
           local ipr_Grp = ipr_LocalPlayer:GetUserGroup()
           local ipr_CountHistory = #ipr_AChat.History + 1
           local ipr_TimeDate = os.date("%X")

           ipr_AChat.History[ipr_CountHistory] = {}
           ipr_AChat.History[ipr_CountHistory]["Nom"] = ipr_Name
           ipr_AChat.History[ipr_CountHistory]["Heure"] = ipr_TimeDate
           ipr_AChat.History[ipr_CountHistory]["Grp"] = ipr_Grp
           ipr_AChat.History[ipr_CountHistory]["Msg"] = ipr_GetText
    
           ipr_LocalPlayer:ConCommand(ipr_GetText)
           ipr_AddToChat(ipr_AChat.RText, ipr_Name, ipr_Grp, ipr_GetText, ipr_TimeDate)
           return
        end
         
        ipr_SendingMsg(ipr_GetText, ipr_AChat.RText, ipr_LocalPlayer)
     end
     ipr_DTextEntry.OnEnter = ipr_SendMsg.DoClick
 
     ipr_Options:SetPos(33, 5)
     ipr_Options:SetSize(17, 17)
     ipr_Options:SetImage("icon16/cog.png")
     ipr_Options.Paint = nil

     ipr_Options.DoClick = function()
         local ipr_Derma = DermaMenu()

         local ipr_ClearChat = ipr_Derma:AddOption("Clear Chat", function()
             ipr_AChat.History = {}

             ipr_AChat.RText:InsertColorChange(255, 255, 255, 255)
             ipr_AChat.RText:SetText("")
             ipr_AChat.RText:InsertColorChange(255, 255, 255, 255)
             ipr_AChat.RText:AppendText(Improved_Admin_System:ReturnLang("chat_welc"))
         end)
         ipr_ClearChat:SetIcon("icon16/cog.png")
         
         Improved_Admin_System:OverrideDermaMenu(ipr_Derma)
         ipr_Derma:Open()
     end
 
     ipr_Close:SetPos(330, 4)
     ipr_Close:SetSize(17, 17)
     ipr_Close:SetImage("icon16/cross.png")
     ipr_Close.Paint = nil

     ipr_Close.DoClick = function()
         if not IsValid(ipr_AChat.Chat) then
            return
         end

         ipr_AChat.Chat:Remove()
     end
 
     ipr_HideVgui:SetPos(7, 5)
     ipr_HideVgui:SetSize(17, 17)
     ipr_HideVgui:SetImage("icon16/layers.png")
     
     ipr_HideVgui.DoClick = function()
        Improved_Admin_System:HidePanel(ipr_HideVgui, {ipr_AChat.Chat})
     end
end

local function ipr_ChatAdminFunc()
    local ipr_IncludeText = net.ReadUInt(1)

    if not ipr_AChat.InitList then
        ipr_AChat.History = {}
        ipr_AChat.Chat = false
        ipr_AChat.Title = false
        ipr_AChat.RText = false
        ipr_AChat.InitList = true
    end
    if (ipr_IncludeText == 0) then
        if IsValid(ipr_AChat.RText) then
            return 
        end
        Admin_Syst_ChatFunc() 

        ipr_AChat.RText:InsertColorChange(255, 255, 255, 255)
        ipr_AChat.RText:AppendText(Improved_Admin_System:ReturnLang("chat_welc"))
        
        ipr_History(ipr_AChat.RText)
        return
    end
    
    local ipr_Name = net.ReadString()
    local ipr_Grp = net.ReadString()
    local ipr_Msg = net.ReadString()

    local ipr_MexHistory = (Improved_Admin_System.ChatHistory > 200) and 100 or Improved_Admin_System.ChatHistory
    if (#ipr_AChat.History >= ipr_MexHistory) then
        table.remove(ipr_AChat.History, 1)
    end
    
    local ipr_TimeDate = os.date("%X")
    local ipr_CountHistory = #ipr_AChat.History + 1
    ipr_AChat.History[ipr_CountHistory] = {}
    ipr_AChat.History[ipr_CountHistory]["Nom"] = ipr_Name
    ipr_AChat.History[ipr_CountHistory]["Heure"] = ipr_TimeDate
    ipr_AChat.History[ipr_CountHistory]["Grp"] = ipr_Grp
    ipr_AChat.History[ipr_CountHistory]["Msg"] = ipr_Msg

    if IsValid(ipr_AChat.RText) then
        ipr_AddToChat(ipr_AChat.RText, ipr_Name, ipr_Grp, ipr_Msg, ipr_TimeDate)
    else
        local ipr_CurTime = CurTime()
        local ipr_Notif = not ipr_AChat.NameNotif or (ipr_AChat.NameNotif == ipr_Name)

        if (ipr_Notif) and (ipr_CurTime > (ipr_AChat.NextNotif or 0)) then
            ipr_AChat.NextNotif = ipr_CurTime + 10
            ipr_AChat.NameNotif = ipr_Name

            Improved_Admin_System:Notification("[Chat Admin] 1 nouveau message : " ..ipr_Name)
        end
    end
end

net.Receive("admin_sys:chatadmin", ipr_ChatAdminFunc)
