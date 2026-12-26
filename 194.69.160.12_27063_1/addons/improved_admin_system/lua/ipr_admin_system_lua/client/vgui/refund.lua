-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/vgui/refund.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

local ipr_Refunds = {}

local function ipr_SearchWeapon(parent, tbl)
    if not IsValid(parent) then
        return
    end
    for k in pairs(ipr_Refunds.Var.WCache) do
        if not IsValid(k) then
            continue
        end
        
        k:Remove()
    end

    local ipr_Scroll = vgui.Create("DScrollPanel", parent)
    ipr_Refunds.Var.WCache[ipr_Scroll] = {}

    ipr_Scroll:SetSize(245, 100)
    ipr_Scroll:SetPos(1, 175)
    local ipr_ScrollVbar = ipr_Scroll:GetVBar()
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
    
    for i = 1, #tbl do
        local ipr_Weaps = tbl[i]
        local ipr_MaxChar = Improved_Admin_System:TextMaxChar(ipr_Weaps, 20)

        local ipr_SearchWeapons = vgui.Create("DButton", ipr_Scroll)
        local ipr_RefundWeapon = vgui.Create("DImageButton", ipr_Scroll)

        ipr_SearchWeapons:SetPos(5, 35 * (i - 1) + 1)
        ipr_SearchWeapons:SetSize(239, 25)
        ipr_SearchWeapons:SetText("")
        ipr_SearchWeapons:SetIcon("icon16/bullet_black.png")
        ipr_SearchWeapons:SetMouseInputEnabled(false)

        ipr_SearchWeapons.STbl = true
        ipr_Refunds.Var.WCache[ipr_SearchWeapons] = {}
        ipr_Refunds.Var.WCache[ipr_RefundWeapon] = {}
        
        ipr_SearchWeapons.Paint = function(self, w, h)
            draw.RoundedBox(3, 0, 0, w, h, Color(52,73,94))

            local ipr_Hovered = self:IsHovered()
            if (ipr_Hovered) then
               draw.RoundedBox(6, 2, 0, w, 1, Color(41, 185, 60))
            end

            draw.DrawText(ipr_MaxChar, "Admin_Sys_Font_T1", w/2 +7, 3, color_white, TEXT_ALIGN_CENTER)
        end

        ipr_RefundWeapon:SetPos(224, 35 * (i - 1) + 5)
        ipr_RefundWeapon:SetSize(16, 16)
        ipr_RefundWeapon:SetImage("icon16/cog_add.png")
        ipr_RefundWeapon.Paint = function(self, w, h) end
        ipr_RefundWeapon.CTbl = true

        local ipr_PLocal = LocalPlayer()
        ipr_RefundWeapon.DoClick = function()
            local ipr_DermaMenu = DermaMenu()

            ipr_DermaMenu:AddSpacer()

            local ipr_RefundWeaps = ipr_DermaMenu:AddOption("Rembourser l'arme " ..ipr_Weaps, function()
                net.Start("admin_sys:refund")
                net.WriteUInt(0, 1)
                net.WriteUInt(6, 3)
                net.WriteUInt64(ipr_Refunds.Var.Refund.steamid64)
                net.WriteString(ipr_Weaps)
                net.SendToServer()
            end)
            ipr_RefundWeaps:SetIcon("icon16/gun.png")
            
            Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
            ipr_DermaMenu:Open()
        end
    end

    local ipr_ManagePos = false 
    ipr_Scroll.PerformLayout = function()
        if not ipr_ManagePos and (ipr_ScrollVbar.Enabled) then 
            for k in pairs(ipr_Refunds.Var.WCache) do
                if not IsValid(k) then
                    continue
                end

                if (k.CTbl) then
                    k:SetX(210)
                elseif (k.STbl) then
                    k:SetWide(225)
                end
            end

            ipr_ManagePos = not ipr_ManagePos
        end
    end
end

local function ipr_VguiWeapons(tbl)
    ipr_Refunds.Var.WSearch = #tbl
    ipr_Refunds.Var["SearchWeapsTbl"] = tbl

    if IsValid(ipr_Refunds.Frame.Weapons) then
        ipr_SearchWeapon(ipr_Refunds.Frame.Weapons, tbl)
        return
    end

    ipr_Refunds.Frame.Weapons = vgui.Create("DFrame")
    ipr_Refunds.Frame.DTextEntry = vgui.Create("DTextEntry", ipr_Refunds.Frame.Weapons)
    
    local ipr_DButton_Close = vgui.Create("DImageButton", ipr_Refunds.Frame.Weapons)
    local ipr_DButton_Search = vgui.Create("DButton", ipr_Refunds.Frame.Weapons)
    local ipr_DButton_ShowAll = vgui.Create("DButton", ipr_Refunds.Frame.Weapons)
    local ipr_DButton_RefundAll = vgui.Create("DButton", ipr_Refunds.Frame.Weapons)

    ipr_Refunds.Frame.Weapons:SetPos(0, 0)
    ipr_Refunds.Frame.Weapons:SetSize(250, 285)
    ipr_Refunds.Frame.Weapons:SetTitle("")
    ipr_Refunds.Frame.Weapons:ShowCloseButton(false)
    ipr_Refunds.Frame.Weapons:SetDraggable(true)
    ipr_Refunds.Frame.Weapons:MakePopup()
    ipr_Refunds.Frame.Weapons.Think = function()
       if not IsValid(ipr_Refunds.Frame.PlayerRefund) then
           return
       end

       local x, y = ipr_Refunds.Frame.PlayerRefund:GetPos()
       ipr_Refunds.Frame.Weapons:SetPos(x + 260, y + 95)
    end

    ipr_Refunds.Frame.Weapons.Paint = function(self, w, h)
        Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 170), 8)
        draw.RoundedBox(6, 0, 0, w, 26, Color(52, 73, 94))

        local ipr_Data = (ipr_Refunds.Var.WSearch > 0)
        draw.DrawText((ipr_Data) and "" or "Aucune Data", "Admin_Sys_Font_T4", w / 2, h - 75, (ipr_Data) and color_white or Color(46, 161, 35), TEXT_ALIGN_CENTER)

        draw.DrawText("Remboursement des armes", "Admin_Sys_Font_T1", w / 2, 4, color_white, TEXT_ALIGN_CENTER)
        draw.DrawText("Rechercher une arme", "Admin_Sys_Font_T1", w / 2, 30, color_white, TEXT_ALIGN_CENTER)
        draw.DrawText("Selectionner une arme (" ..ipr_Refunds.Var.WSearch.. ")", "Admin_Sys_Font_T1", w / 2, 154, color_white, TEXT_ALIGN_CENTER)
    end

    ipr_Refunds.Frame.DTextEntry:SetPos(25, 52)
    ipr_Refunds.Frame.DTextEntry:SetSize(200, 25)
    ipr_Refunds.Frame.DTextEntry:SetFont("Admin_Sys_Font_T1")

    local ipr_TextWeaps = "Indiquer le nom de l'arme.."
    
    ipr_Refunds.Frame.DTextEntry:SetText(ipr_TextWeaps)
    ipr_Refunds.Frame.DTextEntry:SetTextColor(Color(95, 95, 95))
    ipr_Refunds.Frame.DTextEntry:SetDrawLanguageID(false)

    ipr_Refunds.Frame.DTextEntry.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, Color(255, 255, 255, 100))
        draw.RoundedBox(2, 1, 1, w - 2, h - 2, Color(52,73,94))

        self:DrawTextEntryText(color_white, Color(255, 255, 0, 77), color_white)
    end
    ipr_Refunds.Frame.DTextEntry.OnMousePressed = function(self, key)
        return (key == MOUSE_RIGHT)
    end
    ipr_Refunds.Frame.DTextEntry.OnGetFocus = function(self)
        local ipr_Text = self:GetText()
        if (ipr_Text ~= ipr_TextWeaps) then
            return
        end

        self:SetTextColor(Color(5, 5, 5))
        self:SetText("")
    end
    ipr_Refunds.Frame.DTextEntry.OnTextChanged = function(self)
        local ipr_Text = self:GetText()
        local ipr_Len = string.len(ipr_Text)

        if (ipr_Len < 50) then
            self.StartText = ipr_Text
            return
        end
        self:SetText(self.StartText)
        self:SetValue(self.StartText)
    end

    local ipr_StatsBox = Improved_Admin_System.ReturnColor("StatsBox")
    local ipr_StatsBackground = Improved_Admin_System.ReturnColor("StatsBackground_2")

    ipr_DButton_Search:SetPos(10, 85)
    ipr_DButton_Search:SetSize(105, 25)
    ipr_DButton_Search:SetText("")
    ipr_DButton_Search:SetIcon("icon16/zoom_in.png")

    local ipr_Search = "Rechercher"

    ipr_DButton_Search.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, ipr_StatsBox)
        
        local ipr_Hover = self:IsHovered()
        if (ipr_Hover) then
           draw.RoundedBox(6, 0, 0, w, 1, ipr_StatsBackground)
        end
        draw.DrawText(ipr_Search, "Admin_Sys_Font_T1", w / 2 + #ipr_Search, 3, color_white, TEXT_ALIGN_CENTER)
    end

    ipr_DButton_Search.DoClick = function()
       if not IsValid(ipr_Refunds.Frame.DTextEntry) then
          return
       end

       local ipr_Text = ipr_Refunds.Frame.DTextEntry:GetText()
       if (ipr_Text == ipr_TextWeaps) then
           return
       end

       local ipr_Tbl = {}
       local ipr_Seq = 0
       for i = 1, #tbl do
         local ipr_Find = string.find(tbl[i], ipr_Text)
         if not ipr_Find then
            continue 
         end

         ipr_Seq = ipr_Seq + 1
         ipr_Tbl[ipr_Seq] = tbl[i]
       end

       LocalPlayer():EmitSound(Improved_Admin_System.NotificationSound, 100, 100, 0.25, CHAN_AUTO)
       LocalPlayer():ChatPrint((ipr_Seq <= 0) and "Aucune arme trouvée !" or ipr_Seq.. " arme(s) trouvée(s) !")
       
       ipr_SearchWeapon(ipr_Refunds.Frame.Weapons, ipr_Tbl)
    end
    
    ipr_Refunds.Frame.DTextEntry.OnEnter = ipr_DButton_Search.DoClick

    ipr_DButton_RefundAll:SetPos(65, 118)
    ipr_DButton_RefundAll:SetSize(125, 25)
    ipr_DButton_RefundAll:SetText("")
    ipr_DButton_RefundAll:SetIcon("icon16/link_go.png")
    ipr_DButton_RefundAll.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, ipr_StatsBox)
        
        local ipr_Hover = self:IsHovered()
        if (ipr_Hover) then
           draw.RoundedBox(6, 0, 0, w, 1, ipr_StatsBackground)
        end
        draw.DrawText("Rembourser tout", "Admin_Sys_Font_T1", w / 2  + 10, 3, color_white, TEXT_ALIGN_CENTER)
    end
    ipr_DButton_RefundAll.DoClick = function()
        local ipr_DermaMenu = DermaMenu()
 
        ipr_DermaMenu:AddSpacer()
 
        local ipr_DeleteDataPlayers = ipr_DermaMenu:AddOption("Rembourser toutes les armes (" ..ipr_Refunds.Var.WSearch.. ") de " ..ipr_Refunds.Var.Refund.steamid64, function()
            if IsValid(ipr_Refunds.Frame.Weapons) then
                ipr_Refunds.Frame.Weapons:Remove()
            end

            net.Start("admin_sys:refund")
            net.WriteUInt(0, 1)
            net.WriteUInt(4, 3)
            net.WriteUInt64(ipr_Refunds.Var.Refund.steamid64)
            net.SendToServer()
        end)
        ipr_DeleteDataPlayers:SetIcon("icon16/error.png")
         
        Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
        ipr_DermaMenu:Open()
    end

    ipr_DButton_ShowAll:SetPos(130, 85)
    ipr_DButton_ShowAll:SetSize(110, 25)
    ipr_DButton_ShowAll:SetText("")
    ipr_DButton_ShowAll:SetIcon("icon16/arrow_rotate_anticlockwise.png")
    ipr_DButton_ShowAll.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, ipr_StatsBox)
        
        local ipr_Hover = self:IsHovered()
        if (ipr_Hover) then
           draw.RoundedBox(6, 0, 0, w, 1, ipr_StatsBackground)
        end
        draw.DrawText("Afficher tout", "Admin_Sys_Font_T1", w / 2  + 10, 3, color_white, TEXT_ALIGN_CENTER)
    end
    ipr_DButton_ShowAll.DoClick = function()
        if not IsValid(ipr_Refunds.Frame.Weapons) then
            return
        end
        
        ipr_SearchWeapon(ipr_Refunds.Frame.Weapons, ipr_Refunds.Var["SearchWeapsTbl"])
        LocalPlayer():EmitSound(Improved_Admin_System.NotificationSound, 100, 100, 0.25, CHAN_AUTO)

        if (IsValid(ipr_Refunds.Frame.DTextEntry)) then
            ipr_Refunds.Frame.DTextEntry:SetText(ipr_TextWeaps)
        end
    end

    ipr_DButton_Close:SetPos(230, 5)
    ipr_DButton_Close:SetSize(17, 17)
    ipr_DButton_Close:SetImage("icon16/cross.png")
    ipr_DButton_Close.Paint = nil

    ipr_DButton_Close.DoClick = function()
        if not IsValid(ipr_Refunds.Frame.Weapons) then
            return 
        end
        
        ipr_Refunds.Frame.Weapons:Remove()
    end

    ipr_SearchWeapon(ipr_Refunds.Frame.Weapons, tbl)
end

local function ipr_AddPlayerRefund(parent, tbl)
    if not IsValid(parent) then
        return
    end
    for k in pairs(ipr_Refunds.Var.PCache) do
        if not IsValid(k) then
            continue
        end

        k:Remove()
    end

    local ipr_DModelPlayer = vgui.Create("DModelPanel", ipr_Refunds.Frame.PlayerRefund)
    local ipr_RefundAll = vgui.Create("DButton", ipr_Refunds.Frame.PlayerRefund)

    ipr_Refunds.Var.PCache[ipr_DModelPlayer] = {}
    ipr_Refunds.Var.PCache[ipr_RefundAll] = {}

    ipr_DModelPlayer:SetPos(60, 30)
    ipr_DModelPlayer:SetSize(130, 115)

    local ipr_Model = (tbl.model ~= "0") and tbl.model or "models/gman_high.mdl"

    ipr_DModelPlayer:SetModel(ipr_Model)
    ipr_DModelPlayer:SetMouseInputEnabled(false)

    function ipr_DModelPlayer:LayoutEntity(ent)
    local ipr_Bone = ent:LookupBone("ValveBiped.Bip01_Head1")
        if (ipr_Bone) then
            ent:SetSequence(ent:LookupSequence("idle_all_scared"))
            self:RunAnimation()

            local ipr_Vector, ipr_Angle = ent:GetBonePosition(ipr_Bone)
            
            self:SetLookAt(ipr_Vector - Vector(2, 0, 0)) 
            self:SetCamPos(ipr_Vector - Vector(-18, 0, 0))
            ent:SetEyeTarget(ipr_Vector - Vector(-12, 0, 0))
       end
    end

    local ipr_TSteamID64 = tbl.steamid64
 
    ipr_RefundAll:SetPos(40, 225)
    ipr_RefundAll:SetSize(170, 25)
    ipr_RefundAll:SetText("")
    ipr_RefundAll:SetIcon("icon16/link.png")
    ipr_RefundAll.Paint = function( self, w, h )
        draw.RoundedBox( 3, 0, 0, w, h, Color(52, 73, 94))
        
        local ipr_Hovered = self:IsHovered()
        if (ipr_Hovered) then
           draw.RoundedBox(6, 2, 0, w, 1, Color(41, 185, 60))
        end

        draw.DrawText(Improved_Admin_System:ReturnLang("remb_allrestore"), "Admin_Sys_Font_T1", w / 2 + 7, 3, color_white, TEXT_ALIGN_CENTER)
    end
    ipr_RefundAll.DoClick = function()
        net.Start("admin_sys:refund")
        net.WriteUInt(0, 1)
        net.WriteUInt(5, 3)
        net.WriteUInt64(ipr_TSteamID64)
        net.SendToServer()
    end

     local ipr_Count = 0
     local ipr_Name = tbl.name
     local ipr_Weapons = tbl.weapon
     local ipr_BlackList = {
        ["timeline"] = true,
        ["name"] = true,
        ["steamid64"] = true,
     }
     local ipr_CheckChar = {
        ["0"] = true,
     }

     for k, v in pairs(tbl) do
         if (ipr_BlackList[k]) then
            continue
         end
         if (ipr_CheckChar[tostring(v)]) then
            continue 
         end
         ipr_Count = ipr_Count + 1

         local ipr_SelectRWeaps = vgui.Create("DButton", parent)
         ipr_Refunds.Var.PCache[ipr_SelectRWeaps] = {}

         ipr_SelectRWeaps:SetPos(50, 37 * (ipr_Count - 1) + 265)
         ipr_SelectRWeaps:SetSize(150, 25)
         ipr_SelectRWeaps:SetText("")
         ipr_SelectRWeaps:SetIcon("icon16/bullet_add.png")
         ipr_SelectRWeaps:SetTooltip((k == "job") and team.GetName(v) or v)

         ipr_SelectRWeaps.Paint = function(self, w, h)
             draw.RoundedBox(3, 0, 0, w, h, Color(52,73,94))

             local ipr_Hovered = self:IsHovered()
             if (ipr_Hovered) then
                draw.RoundedBox(6, 2, 0, w, 1, Color(41, 185, 60))
             end

             draw.DrawText(Improved_Admin_System:ReturnLang("remb_allweaprest_title").. k, "Admin_Sys_Font_T1", w/2 +7, 3, color_white, TEXT_ALIGN_CENTER)
         end

         local ipr_Include = {
            ["money"] = 0,
            ["health"] = 1,
            ["model"] = 2,
            ["job"] = 3,
         }
         
         ipr_SelectRWeaps.DoClick = function()
             local ipr_SteamID = player.GetBySteamID64(ipr_TSteamID64)
             if not ipr_SteamID then
                 LocalPlayer():ChatPrint("Le joueur " ..ipr_Name.. " " ..ipr_TSteamID64.. " à déconnecté")
                return
             end

             local ipr_Derma = DermaMenu()
             if (k == "weapon") then
                 local ipr_DermaRefundSelectedWeaps = ipr_Derma:AddOption("Accéder au menu de remboursement des armes", function()
                    if IsValid(ipr_Refunds.Frame.Weapons) then
                        return
                    end
                    
                    net.Start("admin_sys:refund")
                    net.WriteUInt(1, 1)
                    net.WriteUInt(2, 3)
                    net.WriteEntity(ipr_SteamID)
                    net.SendToServer()
                end)
                ipr_DermaRefundSelectedWeaps:SetIcon("icon16/bullet_go.png")
             else
                 local ipr_DermaRefund = ipr_Derma:AddOption(Improved_Admin_System:ReturnLang("remb_allweaprest_backup") ..k, function()
                    net.Start("admin_sys:refund")
                    net.WriteUInt(0, 1)
                    net.WriteUInt(ipr_Include[k], 3)
                    net.WriteUInt64(ipr_TSteamID64)
                    net.SendToServer()
                 end)
                 ipr_DermaRefund:SetIcon("icon16/add.png")
             end

             Improved_Admin_System:OverrideDermaMenu(ipr_Derma)
             ipr_Derma:Open()
         end
     end
end

local function ipr_VguiRefund(tbl)
     local ipr_Job = (tbl.job == 0) and "Métier remboursé" or team.GetName(tbl.job)
     ipr_Refunds.Var.Refund.steamid64 = tbl.steamid64
     ipr_Refunds.Var.Refund.job = ipr_Job
     ipr_Refunds.Var.Refund.money = tbl.money
     ipr_Refunds.Var.Refund.timeline = tbl.timeline

     if IsValid(ipr_Refunds.Frame.PlayerRefund) then
         ipr_AddPlayerRefund(ipr_Refunds.Frame.PlayerRefund, tbl)
         return
     end

     ipr_Refunds.Frame.PlayerRefund = vgui.Create("DFrame")
     local ipr_Close = vgui.Create("DImageButton", ipr_Refunds.Frame.PlayerRefund)
     local ipr_DataDDelete = vgui.Create("DImageButton", ipr_Refunds.Frame.PlayerRefund)
 
     ipr_Refunds.Frame.PlayerRefund:SetPos(0, 0)
     ipr_Refunds.Frame.PlayerRefund:SetSize(250, 455)
     ipr_Refunds.Frame.PlayerRefund:SetTitle("")
     ipr_Refunds.Frame.PlayerRefund:ShowCloseButton(false)
     ipr_Refunds.Frame.PlayerRefund:SetDraggable(true)
     ipr_Refunds.Frame.PlayerRefund:MakePopup()

     ipr_Refunds.Frame.PlayerRefund.Think = function()
        if not IsValid(ipr_Refunds.Frame.PlayersList) then
           return 
        end

        local x, y = ipr_Refunds.Frame.PlayersList:GetPos()
        ipr_Refunds.Frame.PlayerRefund:SetPos(x + 260, y - 50)
     end
     ipr_Refunds.Frame.PlayerRefund.OnRemove = function()
        if IsValid(ipr_Refunds.Frame.PlayersList) then
            local ipr_Wide_, ipr_Height_ = ipr_Refunds.Frame.PlayersList:GetPos()
            ipr_Refunds.Frame.PlayersList:SetX(ipr_Wide_ + ipr_Refunds.Frame.PlayerRefund:GetWide())
        end

        if IsValid(ipr_Refunds.Frame.Weapons) then
            ipr_Refunds.Frame.Weapons:Remove()
        end
     end

     if IsValid(ipr_Refunds.Frame.PlayersList) then
         local ipr_Wide, ipr_Height = ipr_Refunds.Frame.PlayersList:GetPos()
         ipr_Refunds.Frame.PlayersList:SetX(ipr_Wide - ipr_Refunds.Frame.PlayerRefund:GetWide())
     end

     ipr_Refunds.Frame.PlayerRefund.Paint = function(self, w, h)
         Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 170), 8)
         draw.RoundedBox(6, 0, 0, w, 26, Color(52, 73, 94))

         draw.DrawText(ipr_Refunds.Var.Refund.steamid64, "Admin_Sys_Font_T1", w / 2, 5, color_white, TEXT_ALIGN_CENTER)
         draw.DrawText(Improved_Admin_System:ReturnLang("remb_death") ..Improved_Admin_System:TimeLine(string.NiceTime(os.time() - ipr_Refunds.Var.Refund.timeline)), "Admin_Sys_Font_T1", w / 2, 155, color_white, TEXT_ALIGN_CENTER)
         draw.DrawText(ipr_Refunds.Var.Refund.job, "Admin_Sys_Font_T1", w / 2, 175, Color(255, 255, 0, 240), TEXT_ALIGN_CENTER)
         draw.DrawText(Improved_Admin_System:ReturnLang("remb_moneylost") ..ipr_Refunds.Var.Refund.money.. Improved_Admin_System:ReturnLang("remb_moneysymb") or "", "Admin_Sys_Font_T1", w / 2, 195, color_white, TEXT_ALIGN_CENTER)
     end
 
     ipr_Close:SetPos(230, 4)
     ipr_Close:SetSize(17, 17)
     ipr_Close:SetImage("icon16/cross.png")
     ipr_Close.Paint = nil

     ipr_Close.DoClick = function()
        if IsValid(ipr_Refunds.Frame.PlayerRefund) then
            ipr_Refunds.Frame.PlayerRefund:Remove()
        end

        if IsValid(ipr_Refunds.Frame.Weapons) then
            ipr_Refunds.Frame.Weapons:Remove()
        end
     end

     ipr_DataDDelete:SetPos(5, 4)
     ipr_DataDDelete:SetSize(16, 16)
     ipr_DataDDelete:SetImage("icon16/database_delete.png")
     ipr_DataDDelete.Paint = function(self, w, h) end
 
     local ipr_PLocal = LocalPlayer()
     ipr_DataDDelete.DoClick = function()
         local ipr_DermaMenu = DermaMenu()
 
         ipr_DermaMenu:AddSpacer()
 
         local ipr_DeleteDataPlayer = ipr_DermaMenu:AddOption("Supprimer les données de " ..ipr_Refunds.Var.Refund.steamid64, function()
            if IsValid(ipr_Refunds.Frame.PlayerRefund) then
                ipr_Refunds.Frame.PlayerRefund:Remove()
            end
            if IsValid(ipr_Refunds.Frame.Weapons) then
                ipr_Refunds.Frame.Weapons:Remove()
            end

         end)
         ipr_DeleteDataPlayer:SetIcon("icon16/exclamation.png")
         
         Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
         ipr_DermaMenu:Open()
     end

     ipr_AddPlayerRefund(ipr_Refunds.Frame.PlayerRefund, tbl)
end

local function ipr_AddButtonListFunc(parent, tbl)
    for k, v in pairs(ipr_Refunds.Var.LCache) do
        if not IsValid(k) then
            continue
        end

        k:Remove()
    end

     local ipr_Count = 0
     local ipr_VguiIconRate =  false

     for steamid, v in pairs(tbl) do
         local ipr_SteamID = player.GetBySteamID64(steamid) 
         if not IsValid(ipr_SteamID) then
            continue 
         end
         ipr_Count = ipr_Count + 1

         local ipr_ListPlayer = vgui.Create("DButton", parent)
         local ipr_VguiPlayer = vgui.Create("DImageButton", parent)

         ipr_ListPlayer:SetPos(5, 35 * (ipr_Count - 1) + 1)
         ipr_ListPlayer:SetSize(240, 25)
         ipr_ListPlayer:SetText("")
         ipr_ListPlayer:SetIcon("icon16/status_online.png")
         ipr_ListPlayer:SetMouseInputEnabled(false)

         local ipr_Nick = ipr_SteamID:Nick()
         local ipr_MaxChar = Improved_Admin_System:TextMaxChar(ipr_Nick, 17)

         ipr_ListPlayer.Paint = function(self, w, h)
            draw.RoundedBox(3, 0, 0, w, h, Color(52, 73, 94))
            draw.DrawText(not IsValid(ipr_SteamID) and "Disconnected " ..ipr_MaxChar or ipr_MaxChar.. " (" ..v.. " actions)", "Admin_Sys_Font_T1", w/2 + 7, 3, color_white, TEXT_ALIGN_CENTER)

            self:SetIcon((steamid == ipr_Refunds.Var.ID) and "icon16/zoom_in.png" or "icon16/status_online.png")
         end

        ipr_VguiPlayer:SetPos(ipr_ListPlayer:GetWide() - 15, 35 * (ipr_Count - 1) + 5)
        ipr_VguiPlayer:SetSize(17, 17)
        ipr_VguiPlayer:SetImage("icon16/cog_add.png")
        ipr_VguiPlayer:SetTooltip(ipr_Nick)
        ipr_VguiPlayer.CTbl = true
        ipr_VguiPlayer.Paint = function(self, w, h) end

        local ipr_PLocal = LocalPlayer()
        ipr_VguiPlayer.DoClick = function()
            local ipr_DermaMenu = DermaMenu()

            if IsValid(ipr_SteamID) then
                local ipr_VguiRefund_ = ipr_DermaMenu:AddOption("Accéder au remboursement de " ..ipr_Nick, function()
                    if (ipr_Refunds.Var.ID ~= steamid) and (IsValid(ipr_Refunds.Frame.Weapons)) then
                        ipr_Refunds.Frame.Weapons:Remove()
                    end
                
                    net.Start("admin_sys:refund")
                    net.WriteUInt(1, 1)
                    net.WriteUInt(1, 3)
                    net.WriteEntity(ipr_SteamID)
                    net.SendToServer()

                    ipr_Refunds.Var.ID = steamid
                end)
                ipr_VguiRefund_:SetIcon("icon16/folder_go.png")

                ipr_DermaMenu:AddSpacer()
            end

            local ipr_CopySteam = ipr_DermaMenu:AddOption("[Copier le nom]", function()
                SetClipboardText(ipr_Nick)
                ipr_PLocal:PrintMessage(HUD_PRINTTALK, "Vous avez copié le nom !")
            end)
            ipr_CopySteam:SetIcon("icon16/cut_red.png")

            local ipr_CopyTimeLine = ipr_DermaMenu:AddOption("[Copier le Steam ID]", function()
                SetClipboardText(steamid)
                ipr_PLocal:PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("ticket_copysteam_t"))
            end)
            ipr_CopyTimeLine:SetIcon("icon16/time.png")

            Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
            ipr_DermaMenu:Open()
        end

        ipr_Refunds.Var.LCache[ipr_ListPlayer] = {}
        ipr_Refunds.Var.LCache[ipr_VguiPlayer] = {}
    end

    local ipr_Vbar = parent:GetVBar()
    local ipr_ManagePos = false 

    parent.PerformLayout = function()
        if not ipr_ManagePos and (ipr_Vbar.Enabled) then 
            for k in pairs(ipr_Refunds.Var.LCache) do
                if not IsValid(k) then
                    continue
                end

                if (k.CTbl) then
                    k:SetX(k:GetX() - 15)
                    continue
                end

                k:SetWide(k:GetWide() - 10)
                k:SetX(k:GetX() - 3)
            end

            ipr_ManagePos = not ipr_ManagePos
        end
    end

    parent:PerformLayout()
end

local function ipr_VguiListPlayer(tbl, ipr_ReadInt)
     if IsValid(ipr_Refunds.Frame.PlayerRefund) and not tbl[ipr_Refunds.Var.Refund.steamid64] then
        ipr_Refunds.Frame.PlayerRefund:Remove()
     end
     if IsValid(ipr_Refunds.Frame.PlayersList) then
        ipr_Refunds.Var.Refund.PlayerOnline = ipr_ReadInt
        
        ipr_AddButtonListFunc(ipr_Refunds.Frame.ScrollList, tbl)
        return
     end

     ipr_Refunds.Frame.PlayersList = vgui.Create("DFrame")
     ipr_Refunds.Frame.ScrollList = vgui.Create("DScrollPanel", ipr_Refunds.Frame.PlayersList)
     local ipr_DButton_HideVgui = vgui.Create("DImageButton", ipr_Refunds.Frame.PlayersList)
     local ipr_Refresh = vgui.Create("DImageButton", ipr_Refunds.Frame.PlayersList)
     local ipr_Close = vgui.Create("DImageButton", ipr_Refunds.Frame.PlayersList)
 
     ipr_Refunds.Frame.PlayersList:SetTitle("")
     ipr_Refunds.Frame.PlayersList:SetSize(250, 350)
     ipr_Refunds.Frame.PlayersList:ShowCloseButton(false)
     ipr_Refunds.Frame.PlayersList:SetDraggable(true)
     ipr_Refunds.Frame.PlayersList:MakePopup()
     ipr_Refunds.Frame.PlayersList:Center()

     ipr_Refunds.Frame.PlayersList.Paint = function(self, w, h)
         Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 170), 8)
         draw.RoundedBox(6, 0, 0, w, 26, Color(52, 73, 94))
         draw.DrawText(Improved_Admin_System:ReturnLang("remb_menu_title"), "Admin_Sys_Font_T1", w / 2, 5, color_white, TEXT_ALIGN_CENTER)

         draw.DrawText(Improved_Admin_System:ReturnLang("remb_menu_listsave"), "Admin_Sys_Font_T1", w / 2, 65, color_white, TEXT_ALIGN_CENTER)
         draw.DrawText(Improved_Admin_System:ReturnLang("remb_menu_numberply") ..ipr_Refunds.Var.Refund.PlayerOnline, "Admin_Sys_Font_T1", w / 2, 35, color_white, TEXT_ALIGN_CENTER)
         draw.DrawText((ipr_Refunds.Var.Refund.PlayerOnline > 0) and "" or Improved_Admin_System:ReturnLang("remb_menu_noply"), "Admin_Sys_Font_T4", w / 2, h / 2 + 15, Color(46, 161, 35), TEXT_ALIGN_CENTER)
     end

     ipr_Refunds.Frame.PlayersList.OnRemove = function(self, w, h)
        if (IsValid(ipr_Refunds.Frame.PlayersList)) then
            ipr_Refunds.Var.ID = false

            if (ipr_Refunds.Var.LCache) then
                ipr_Refunds.Var.LCache = {}
            end
        end

        if (IsValid(ipr_Refunds.Frame.PlayerRefund)) then
            ipr_Refunds.Frame.PlayerRefund:Remove()
       
            if (ipr_Refunds.Var.PCache) then
                ipr_Refunds.Var.PCache = {}
            end
            if (ipr_Refunds.Var.Refund) then
                ipr_Refunds.Var.Refund = {}
            end
        end

        if (IsValid(ipr_Refunds.Frame.Weapons)) then
            ipr_Refunds.Frame.Weapons:Remove()

            if (ipr_Refunds.Var.WCache) then
                ipr_Refunds.Var.WCache = {}
            end
        end
     end

    ipr_DButton_HideVgui:SetPos(7, 4)
    ipr_DButton_HideVgui:SetSize(17, 17)
    ipr_DButton_HideVgui:SetImage("icon16/layers.png")
    ipr_DButton_HideVgui.Paint = nil

    ipr_DButton_HideVgui.DoClick = function()
        Improved_Admin_System:HidePanel(ipr_DButton_HideVgui, {ipr_Refunds.Frame.PlayersList, ipr_Refunds.Frame.PlayerRefund, ipr_Refunds.Frame.Weapons})
    end
 
     ipr_Close:SetPos(231, 5)
     ipr_Close:SetSize(17, 17)
     ipr_Close:SetImage("icon16/cross.png")
     ipr_Close.Paint = nil

     ipr_Close.DoClick = function()
        if IsValid(ipr_Refunds.Frame.PlayersList) then
           ipr_Refunds.Frame.PlayersList:Remove()
        end
     end
 
     ipr_Refresh:SetPos(208, 5)
     ipr_Refresh:SetSize(17, 17)
     ipr_Refresh:SetImage("icon16/arrow_rotate_anticlockwise.png")
     ipr_Refresh.Paint = nil

     ipr_Refresh.DoClick = function()
         if IsValid(ipr_Refunds.Frame.PlayerRefund) then
            ipr_Refunds.Frame.PlayerRefund:Remove()
         end
         if IsValid(ipr_Refunds.Frame.Weapons) then
            ipr_Refunds.Frame.Weapons:Remove()
         end

         net.Start("admin_sys:refund")
         net.WriteUInt(1, 1)
         net.WriteUInt(0, 3)
         net.SendToServer()

         ipr_Refunds.Var.ID = false
         LocalPlayer():EmitSound(Improved_Admin_System.NotificationSound, 100, 100, 0.25, CHAN_AUTO)
         LocalPlayer():ChatPrint("Les données ont été rafraîchies !")
     end
 
     ipr_Refunds.Frame.ScrollList:SetSize(245, 235)
     ipr_Refunds.Frame.ScrollList:SetPos(1, 95)
     local ipr_ScrollVbar = ipr_Refunds.Frame.ScrollList:GetVBar()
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

     ipr_Refunds.Var.Refund.PlayerOnline = ipr_ReadInt
     ipr_AddButtonListFunc(ipr_Refunds.Frame.ScrollList, tbl)
end

local ipr_Manage = {
    [0] =
    function()
        local ipr_ReadInt = net.ReadUInt(8)
        local Ipr_TblSteamID = {}

        for i = 1, ipr_ReadInt do
           local ipr_Int64 = net.ReadUInt64()
           local ipr_Int32 = net.ReadUInt(3)
           Ipr_TblSteamID[ipr_Int64] = ipr_Int32
        end

        ipr_VguiListPlayer(Ipr_TblSteamID, ipr_ReadInt)
    end,
    [1] =
    function()
        local Ipr_TblSteamID = {}
        Ipr_TblSteamID["steamid64"] = net.ReadUInt64()
        Ipr_TblSteamID["timeline"] = net.ReadUInt(32)
        Ipr_TblSteamID["job"] = net.ReadUInt(10)
        Ipr_TblSteamID["health"] = net.ReadUInt(32)
        Ipr_TblSteamID["model"] = net.ReadString()
        Ipr_TblSteamID["name"] = net.ReadString()
        Ipr_TblSteamID["money"] = net.ReadUInt(32)
        Ipr_TblSteamID["weapon"] = net.ReadUInt(10)

        ipr_VguiRefund(Ipr_TblSteamID)
    end,
    [2] =
    function()
        if not IsValid(ipr_Refunds.Frame.PlayerRefund) then
            return
        end
        
        local ipr_ReadInt = net.ReadUInt(8)
        local Ipr_TblSteamID = {}

        for i = 1, ipr_ReadInt do
            local ipr_WeapsClass = net.ReadString()
            Ipr_TblSteamID[i] = ipr_WeapsClass
        end

        ipr_VguiWeapons(Ipr_TblSteamID)
    end,
}

local function ipr_RefundRequest()
    if not ipr_Refunds.InitList then
        ipr_Refunds.Var = {}
        ipr_Refunds.Var.Refund = {}
        ipr_Refunds.Var.ID = false
        ipr_Refunds.Var.WSearch = 0
        ipr_Refunds.Var.WCache = {}
        ipr_Refunds.Var.PCache = {}
        ipr_Refunds.Var.LCache = {}

        ipr_Refunds.Frame = {}
        ipr_Refunds.Frame.DTextEntry = false
        ipr_Refunds.Frame.Weapons = false
        ipr_Refunds.Frame.PlayerRefund = false
        ipr_Refunds.Frame.PlayersList = false
        ipr_Refunds.Frame.ScrollList = false
        
        ipr_Refunds.InitList = true
    end

    local ipr_ReadManage = net.ReadUInt(2)
    ipr_Manage[ipr_ReadManage]()
end
net.Receive("admin_sys:refund", ipr_RefundRequest)
