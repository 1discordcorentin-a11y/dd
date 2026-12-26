-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/vgui/zone.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

local ipr_Zone = {}

local function ipr_ZoneAdminAdd(scroll, tbl)
    for k in pairs(ipr_Zone.BCache) do
        if not IsValid(k) then
            continue
        end

        k:Remove()
    end

    local ipr_CountZone = #tbl
    for i = 1, ipr_CountZone do
        local ipr_LabelZone = vgui.Create("DLabel", scroll)
        local ipr_DeleteZoneData = vgui.Create("DImageButton", scroll)

        ipr_Zone.BCache[ipr_DeleteZoneData] = {}
        ipr_Zone.BCache[ipr_LabelZone] = {}

        ipr_LabelZone:SetPos(4, 35 * (i - 1) + 1)
        ipr_LabelZone:SetSize(270, 27)
        ipr_LabelZone:SetText("")
        ipr_LabelZone.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, Color(52, 73, 94, 240))

            draw.DrawText(Improved_Admin_System:ReturnLang("zoneadmin_name") ..tbl[i].Zone.. " (" ..i.. "/" ..ipr_CountZone.. ")", "Admin_Sys_Font_T1", 5, 4, color_white, TEXT_ALIGN_LEFT)
        end

        ipr_DeleteZoneData:SetPos(255, 35 * (i - 1) + 7)
        ipr_DeleteZoneData:SetSize(17, 17)
        ipr_DeleteZoneData:SetImage("icon16/cog_add.png")

        local ipr_VectorToString = tostring(tbl[i].Pos)
        ipr_DeleteZoneData:SetTooltip("Nom : " ..tbl[i].Zone.. ", " ..Improved_Admin_System:ReturnLang("zoneadmin_pos") ..ipr_VectorToString)
        ipr_DeleteZoneData.Paint = function(self, w, h) end

        ipr_DeleteZoneData.DoClick = function()
            local ipr_Derma = DermaMenu()
            local ipr_DeleteZone = ipr_Derma:AddOption("Supprimer la zone administrateur : " ..tbl[i].Zone, function()

            net.Start("admin_sys:zonemanage")
            net.WriteUInt(2, 3)
            net.WriteString(tbl[i].Zone)
            net.SendToServer()

            LocalPlayer():PrintMessage(HUD_PRINTTALK, "La zone administrateur a été supprimée !")
            end)
            ipr_DeleteZone:SetIcon("icon16/exclamation.png")

            Improved_Admin_System:OverrideDermaMenu(ipr_Derma)
            ipr_Derma:Open()
        end
    end

    local ipr_Vbar = scroll:GetVBar()
    local ipr_ManagePos = false 

    scroll.PerformLayout = function()
        if not ipr_ManagePos and (ipr_Vbar.Enabled) then 
            for k in pairs(ipr_Zone.BCache) do
                if not IsValid(k) then
                    continue
                end

                if (k:GetName() == "DLabel") then
                    k:SetWide(260)
                    continue
                end
                k:SetX(245)
            end

            ipr_ManagePos = not ipr_ManagePos
        end
    end
end

local function ipr_RenderZoneAdmin()
    for i = 1, #ipr_Zone.Save do
        render.DrawWireframeBox(ipr_Zone.Save[i].Pos, Angle(0, 0, 0), Vector(-Improved_Admin_System.ZoneAdminSize, -Improved_Admin_System.ZoneAdminSize, 0), Vector(Improved_Admin_System.ZoneAdminSize, Improved_Admin_System.ZoneAdminSize, Improved_Admin_System.ZoneAdminSize), Color(192, 57, 43), true)
    end
end

local function ipr_HUDZoneAdmin()
    local ipr_Pos = LocalPlayer():GetPos()
    local ipr_CountZone = #ipr_Zone.Save

    for i = 1, ipr_CountZone do
        local ipr_PlayerPos = ipr_Zone.Save[i].Pos
        local ipr_ToScreen = ipr_PlayerPos:ToScreen()

        draw.SimpleTextOutlined("(" ..i.. "/" ..ipr_CountZone.. ")", "Admin_Sys_Font_T1",  ipr_ToScreen.x, ipr_ToScreen.y, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
        draw.SimpleTextOutlined("Zone Admin : " ..ipr_Zone.Save[i].Zone, "Admin_Sys_Font_T1",  ipr_ToScreen.x, ipr_ToScreen.y - 20, color_white, TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER, 1, color_black)
    end
end

local function ipr_ZoneAdminVgui(tbl)
     if IsValid(ipr_Zone.Frame) then
         if not IsValid(ipr_Zone.Scroll) then
            return
         end

         ipr_Zone.Max = #tbl
         ipr_ZoneAdminAdd(ipr_Zone.Scroll, tbl)
         return
     end

     ipr_Zone.Frame = vgui.Create("DFrame")
     ipr_Zone.Scroll = vgui.Create("DScrollPanel", ipr_Zone.Frame)
     ipr_Zone.Max = #tbl
     
     local ipr_DTextEntry = vgui.Create("DTextEntry", ipr_Zone.Frame)
     local ipr_ZoneAdd = vgui.Create("DButton", ipr_Zone.Frame)
     local ipr_ViewZone = vgui.Create("DButton", ipr_Zone.Frame)
     local ipr_DeleteAll = vgui.Create("DImageButton", ipr_Zone.Frame)
     local ipr_Close = vgui.Create("DImageButton", ipr_Zone.Frame)
     local ipr_HideVgui = vgui.Create("DImageButton", ipr_Zone.Frame)
 
     ipr_Zone.Frame:SetTitle( "" )
     ipr_Zone.Frame:SetSize(280, 340)
     ipr_Zone.Frame:ShowCloseButton(false)
     ipr_Zone.Frame:SetDraggable(true)
     ipr_Zone.Frame:Center()
     ipr_Zone.Frame:MakePopup()

     local ipr_MaxChar = 20
     local ipr_TextZone = Improved_Admin_System:ReturnLang("zoneadmin_namezoneind")

     ipr_Zone.Frame.Paint = function(self, w, h)
         Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 170), 8)

         draw.RoundedBox(6, 0, 0, w, 26, Color(52, 73, 94))

         draw.DrawText("Gestion des zones admins", "Admin_Sys_Font_T1", w / 2, 4, color_white, TEXT_ALIGN_CENTER)
         draw.DrawText(Improved_Admin_System:ReturnLang("zoneadmin_namedtext"), "Admin_Sys_Font_T1", w / 2, 65, color_white, TEXT_ALIGN_CENTER)
         draw.DrawText((ipr_Zone.Max < 1) and Improved_Admin_System:ReturnLang("zoneadmin_noposesave") or "", "Admin_Sys_Font_T4", 140, 250, Color(46, 161, 35), TEXT_ALIGN_CENTER)

         draw.DrawText("Zone(s) sauvegardée(s) (" ..ipr_Zone.Max.. ") :", "Admin_Sys_Font_T1", 140, 185, color_white, TEXT_ALIGN_CENTER)
         
         local ipr_TextEntry = (ipr_DTextEntry:GetText() ~= ipr_TextZone) and ipr_DTextEntry:GetText() or ""
         ipr_TextEntry = ipr_MaxChar - #ipr_TextEntry
         ipr_TextEntry = math.Clamp(ipr_TextEntry, 0, ipr_MaxChar)

         draw.DrawText(Improved_Admin_System:ReturnLang("zoneadmin_remainingcharacter") ..ipr_TextEntry, "Admin_Sys_Font_T1", w / 2, 125, color_white, TEXT_ALIGN_CENTER)
     end
 
     ipr_DTextEntry:SetPos(17, 90)
     ipr_DTextEntry:SetSize(250, 25)
     ipr_DTextEntry:SetFont("Admin_Sys_Font_T1")

     ipr_DTextEntry:SetText(ipr_TextZone)
     ipr_DTextEntry:SetTextColor(Color(255, 0, 0, 250))
     ipr_DTextEntry:SetDrawLanguageID(false)
     
     ipr_DTextEntry.Paint = function(self, w, h)
          draw.RoundedBox(3, 0, 0, w, h, Color(255, 255, 255, 100))
          draw.RoundedBox(2, 1, 1, w - 2, h - 2, Color(52, 73, 94))
  
          self:DrawTextEntryText(color_white, Color(255, 255, 0, 77), color_white)
     end
     ipr_DTextEntry.OnMousePressed = function(self, key)
         return (key == MOUSE_RIGHT)
     end
     ipr_DTextEntry.OnGetFocus = function(self)
         local ipr_Text = self:GetText()
         if (ipr_Text ~= ipr_TextZone) then
             return
         end
  
         self:SetTextColor(Color(5, 5, 5))
         self:SetText("")
     end
     ipr_DTextEntry.OnTextChanged = function(self)
         local ipr_Text = self:GetText()
         local ipr_Len = string.len(ipr_Text)
  
         if (ipr_Len <= ipr_MaxChar) then
             self.StartText = ipr_Text
             return
         end
         self:SetText(self.StartText)
         self:SetValue(self.StartText)
     end
 
     ipr_Zone.Scroll:SetPos(1, 210)
     ipr_Zone.Scroll:SetSize(275, 115)
     local ipr_ScrollVbar = ipr_Zone.Scroll:GetVBar()
     ipr_ScrollVbar:SetSize(8, 0)
    
     ipr_ScrollVbar.Paint = function(self, w, h)
         draw.RoundedBox(6, 0, 0, w, h, ColorAlpha(color_white, 15))
     end
     ipr_ScrollVbar.btnUp.Paint = function(self, w, h)
         draw.RoundedBox(6, 0, 0, w, h, ColorAlpha(color_white, 100))
     end
     ipr_ScrollVbar.btnDown.Paint = function(self, w, h)
         draw.RoundedBox(6, 0, 0, w, h, ColorAlpha(color_white, 100))
     end
     ipr_ScrollVbar.btnGrip.Paint = function(self, w, h)
         draw.RoundedBox(2, 0, 0, w, h, Color(52, 73, 94))
     end
 
     ipr_ZoneAdd:SetPos(65, 150)
     ipr_ZoneAdd:SetSize(150, 20)
     ipr_ZoneAdd:SetText("")
     ipr_ZoneAdd:SetIcon("icon16/add.png")

     ipr_ZoneAdd.Paint = function(self, w, h)
         draw.RoundedBox(3, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox"))
         
         local ipr_Hover = self:IsHovered()
         if (ipr_Hover) then
            draw.RoundedBox(6, 0, 0, w, 1, Improved_Admin_System.ReturnColor("StatsBackground_2"))
         end
         
         draw.DrawText(Improved_Admin_System:ReturnLang("zoneadmin_addnwpos"), "Admin_Sys_Font_T1", w / 2 + 7, 1, color_white, TEXT_ALIGN_CENTER)
     end

     local ipr_ExcludeText = {
        [""] = true,
        [" "] = true,
        [Improved_Admin_System:ReturnLang("zoneadmin_namezoneind")] = true,
     }

     ipr_ZoneAdd.DoClick = function()
         if not IsValid(ipr_DTextEntry) then
            return
         end
         local Admin_Sys_Val = ipr_DTextEntry:GetText()
         if ipr_ExcludeText[Admin_Sys_Val] then
             chat.AddText(Color(255, 0, 0), "Veuillez indiquer un nom de zone admin")
             return
         end

         local ipr_Derma = DermaMenu()
         local ipr_AddPos = ipr_Derma:AddOption(Improved_Admin_System:ReturnLang("zoneadmin_addnmpos"), function()
             net.Start("admin_sys:zonemanage")
             net.WriteUInt(1, 3)
             net.WriteString(Admin_Sys_Val)
             net.SendToServer()
         end)
         ipr_AddPos:SetIcon("icon16/user_red.png")

         Improved_Admin_System:OverrideDermaMenu(ipr_Derma)
         ipr_Derma:Open()
     end

     ipr_ViewZone:SetPos(50, 35)
     ipr_ViewZone:SetSize(175, 20)
     ipr_ViewZone:SetText("")

     ipr_ViewZone.ChangeIcon = function(self)
        local ipr_Box = (ipr_Zone.CheckBox) and "icon16/bullet_delete.png" or "icon16/bullet_green.png"
        self:SetIcon(ipr_Box)
     end
     ipr_ViewZone.Paint = function(self, w, h)
         draw.RoundedBox(3, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox"))
         
         local ipr_Hover = self:IsHovered()
         if (ipr_Hover) then
            draw.RoundedBox(6, 0, 0, w, 1, Improved_Admin_System.ReturnColor("StatsBackground_2"))
         end

         draw.DrawText(ipr_Zone.CheckBox and "Cacher les zones admins" or "Afficher les zones admins", "Admin_Sys_Font_T1", w/2 + 7, 1, color_white, TEXT_ALIGN_CENTER)
     end
     ipr_ViewZone.DoClick = function()
        if not ipr_Zone.CheckBox then
            hook.Add("PostDrawOpaqueRenderables", "Improved_Admin_System:RenderZoneAdmin", ipr_RenderZoneAdmin)
            hook.Add("HUDPaint", "Improved_Admin_System:HUDZoneAdmin", ipr_HUDZoneAdmin)
        else
            hook.Remove("PostDrawOpaqueRenderables", "Improved_Admin_System:RenderZoneAdmin")
            hook.Remove("HUDPaint", "Improved_Admin_System:HUDZoneAdmin")
        end

        ipr_Zone.CheckBox = not ipr_Zone.CheckBox
        ipr_ViewZone:ChangeIcon()
     end

     ipr_DeleteAll:SetPos(30, 5)
     ipr_DeleteAll:SetSize(17, 17)
     ipr_DeleteAll:SetIcon("icon16/database_gear.png")
     ipr_DeleteAll.Paint = function(self, w, h) end

     ipr_DeleteAll.DoClick = function()
         local ipr_Derma = DermaMenu()

         ipr_Derma:AddSpacer()

         local ipr_DeletePos = ipr_Derma:AddOption("Supprimer toutes les zones admins", function()
             net.Start("admin_sys:zonemanage")
             net.WriteUInt(4, 3)
             net.SendToServer()
         end)
         ipr_DeletePos:SetIcon("icon16/error.png")

         Improved_Admin_System:OverrideDermaMenu(ipr_Derma)
         ipr_Derma:Open()
     end

     ipr_HideVgui:SetPos(5, 4)
     ipr_HideVgui:SetSize(17, 17)
     ipr_HideVgui:SetImage("icon16/layers.png")
     ipr_HideVgui.Paint = nil

     ipr_HideVgui.DoClick = function()
        Improved_Admin_System:HidePanel(ipr_HideVgui, {ipr_Zone.Frame})
     end

     ipr_Close:SetPos(260, 5)
     ipr_Close:SetSize(17, 17)
     ipr_Close:SetImage("icon16/cross.png")
     ipr_Close.Paint = nil

     ipr_Close.DoClick = function()
         if not IsValid(ipr_Zone.Frame) then
            return
         end

         ipr_Zone.Frame:Remove()
     end

     ipr_ViewZone:ChangeIcon()
     ipr_ZoneAdminAdd(ipr_Zone.Scroll, tbl)
end

local function ipr_ZoneFunc()
    if not ipr_Zone.InitList then
        ipr_Zone.BCache = {}
        ipr_Zone.Scroll = false
        ipr_Zone.Frame = false
        ipr_Zone.CheckBox = false
        ipr_Zone.Max = 0
        ipr_Zone.InitList = true
    end

    local Admin_Sys_Int = net.ReadUInt(8)
    ipr_Zone.Save = {}

    for i = 1, Admin_Sys_Int do
        if not ipr_Zone.Save[i] then
            ipr_Zone.Save[i] = {}
        end

        ipr_Zone.Save[i]["Zone"] = net.ReadString()
        ipr_Zone.Save[i]["Pos"] = net.ReadVector()
    end

    ipr_ZoneAdminVgui(ipr_Zone.Save)
end

net.Receive("admin_sys:zonemanage", ipr_ZoneFunc)
