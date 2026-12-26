-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/vgui/context.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

local ipr_ContextMenu = {}

local function ipr_ContextMenuComplement(bool)
    if IsValid(ipr_ContextMenu.Comp) then
        ipr_ContextMenu.Comp:Remove()
    end

    ipr_ContextMenu.Comp = vgui.Create("DFrame")
    local ipr_DtextEntry = vgui.Create("DTextEntry", ipr_ContextMenu.Comp)
    local ipr_Validate = vgui.Create("DButton", ipr_ContextMenu.Comp)
    local ipr_Close = vgui.Create("DImageButton", ipr_ContextMenu.Comp)

    ipr_ContextMenu.Comp:SetSize(285, 150)
    ipr_ContextMenu.Comp:SetTitle("")
    ipr_ContextMenu.Comp:ShowCloseButton(false)
    ipr_ContextMenu.Comp:SetDraggable(true)
    ipr_ContextMenu.Comp:Center()
    ipr_ContextMenu.Comp:MakePopup()

    local ipr_TextComplement = (bool) and Improved_Admin_System:ReturnLang("contextmenu_givemoneytarget") or Improved_Admin_System:ReturnLang("contextmenu_dropmoneyground")

    ipr_ContextMenu.Comp.Paint = function(self, w, h)
        Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 170), 6)

        draw.RoundedBox(6, 0, 0, w, 26, Improved_Admin_System.ReturnColor("CmdGeneralColor"))
        draw.DrawText(Improved_Admin_System:ReturnLang("contextmenu_number"), "Admin_Sys_Font_T4", 142,35, color_white, TEXT_ALIGN_CENTER)
        draw.DrawText(ipr_TextComplement, "Admin_Sys_Font_T4", 140,3, color_white, TEXT_ALIGN_CENTER)
    end

    ipr_DtextEntry:SetPos(50, 68)
    ipr_DtextEntry:SetSize(185, 25)
    local ipr_TextAmount = Improved_Admin_System:ReturnLang("contextmenu_amount")
    ipr_DtextEntry:SetText(ipr_TextAmount)
    ipr_DtextEntry:SetFont("Admin_Sys_Font_T4")
    ipr_DtextEntry:SetDrawLanguageID(false)

    ipr_DtextEntry.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, Color(255, 255, 255, 100))
        draw.RoundedBox(2, 1, 1, w - 2, h - 2, Color(52, 73, 94))

        self:DrawTextEntryText(color_white, Color(255, 255, 0, 77), color_white)
    end
    ipr_DtextEntry.OnMousePressed = function(self, key)
        return (key == MOUSE_RIGHT)
    end
    ipr_DtextEntry.OnGetFocus = function(self)
        local ipr_Text = self:GetText()
        if (ipr_Text ~= ipr_TextAmount) then
            return
        end

        self:SetTextColor(Color(5, 5, 5))
        self:SetText("")
    end
    local ipr_MaxChar = 7
    ipr_DtextEntry.OnTextChanged = function(self)
        local ipr_Text = self:GetText()
        if not isnumber(tonumber(ipr_Text, 10)) then
            self:SetText("")
            return
        end

        local ipr_Len = string.len(ipr_Text)
        if (ipr_Len <= ipr_MaxChar) then
            self.StartText = ipr_Text
            return
        end
        self:SetText(self.StartText)
    end

    ipr_Validate:SetPos(93, 113)
    ipr_Validate:SetSize(100, 25)
    ipr_Validate:SetText("")
    ipr_Validate.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, Color(52, 73, 94))

        local ipr_Hovered = self:IsHovered()
        if (ipr_Hovered) then
            draw.RoundedBox(6, 0, 0, w, 1, Color(41, 185, 60))
        end

        draw.DrawText(Improved_Admin_System:ReturnLang("validate"), "Admin_Sys_Font_T4", w/2 + 2, 2, color_white, TEXT_ALIGN_CENTER)
    end
    ipr_Validate.DoClick = function()
        local ipr_Text = ipr_DtextEntry:GetText()
        if (ipr_Text == ipr_TextAmount) or (#ipr_Text <= 0) then
            chat.AddText(Color(255, 0, 0), "[", "Admin System", "] : ", color_white, "Veuillez inclure un nombre pour " ..ipr_TextComplement)
            return
        end
        if LocalPlayer():InVehicle() then
            chat.AddText(Color(255, 0, 0), "[", "Admin System", "] : ", color_white, "Veuillez sortir du véhicule !")
            return
        end

        local ipr_ConCommand = (bool) and "say /give" or "say /dropmoney"
        LocalPlayer():ConCommand(ipr_ConCommand.. " " ..ipr_Text)

        ipr_ContextMenu.Comp:Remove()
    end

    ipr_Close:SetPos(265, 6)
    ipr_Close:SetSize(16, 16)
    ipr_Close:SetImage("icon16/cross.png")
    ipr_Close.Paint = nil

    ipr_Close.DoClick = function()
        ipr_ContextMenu.Comp:Remove()
    end
end

local function ipr_CreateBCategory(tbl, panel)
    local ipr_Length = #ipr_ContextMenu.BCache
    for i = 1, ipr_Length do
        local ipr_CacheButton = ipr_ContextMenu.BCache[i]
        if not IsValid(ipr_CacheButton) then
            continue
        end

        ipr_CacheButton:Remove()
    end

    local ipr_ScrollBar = vgui.Create("DScrollPanel", panel)
    ipr_ScrollBar:SetSize(333, 130)
    ipr_ScrollBar:SetPos(15, 60)
    local ipr_Vbar = ipr_ScrollBar:GetVBar()
    ipr_Vbar:SetSize(7, 7)
    ipr_Vbar.Paint = function( self, w, h )
        draw.RoundedBox(6, 0, 0, w, h, ColorAlpha(color_white, 15))
    end
    ipr_Vbar.btnUp.Paint = function( self, w, h )
        draw.RoundedBox(6, 0, 0, w, h, Improved_Admin_System.ReturnColor("TicketScrollUp"))
    end
    ipr_Vbar.btnDown.Paint = function( self, w, h )
        draw.RoundedBox(6, 0, 0, w, h, Improved_Admin_System.ReturnColor("TicketScrollDown"))
    end
    ipr_Vbar.btnGrip.Paint = function( self, w, h )
        draw.RoundedBox(2, 0, 0, w, h, Improved_Admin_System.ReturnColor("TicketScrollBar"))
    end

    ipr_ContextMenu.BCache = {}
    
    local ipr_LocalPlayer = LocalPlayer()
    local ipr_UserGroup = ipr_LocalPlayer:GetUserGroup()
    if (tbl.Group) and not tbl.Group[ipr_UserGroup] then
        return
    end

    local ipr_ColorContextText = Improved_Admin_System.ReturnColor("ContextTextButton")
    local ipr_ColorContextBut = Improved_Admin_System.ReturnColor("ContextButton")

    local ipr_CountWideMax = 2
    local ipr_CountHeight = 0
    local ipr_CountWide = 0

    for i = 1 , #tbl do
        if tbl[i].CallbackFunc and not tbl[i].CallbackFunc(ipr_LocalPlayer) then
            continue
        end

        local ipr_CategoryButton = vgui.Create("DButton", ipr_ScrollBar)
        ipr_CategoryButton:SetImage(tbl[i].Icon)
        ipr_CategoryButton:SetText("")
        ipr_CategoryButton:SetPos(ipr_CountWide * 165 + 5, ipr_CountHeight * 45 + 1)
        ipr_CategoryButton:SetSize(150, 30)
        ipr_CategoryButton.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, ipr_ColorContextBut)

            local ipr_Hover = self:IsHovered()
            draw.DrawText(tbl[i].Name, "Admin_Sys_Font_T1", w / 2 + 9, 6, (ipr_Hover) and Improved_Admin_System.ReturnColor("StatsBackground_2") or color_white, TEXT_ALIGN_CENTER)
        end
        ipr_CategoryButton.DoClick = function()
            if (tbl[i].Func) then
                tbl[i].Func()
            elseif (tbl[i].Complement ~= nil) then
                ipr_ContextMenuComplement(tbl[i].Complement)
            else
                ipr_LocalPlayer:ConCommand(tbl[i].cmd)
            end
        end

        ipr_CountWide = ipr_CountWide + 1

        if (ipr_CountWide >= ipr_CountWideMax) then
            ipr_CountHeight = ipr_CountHeight + 1
            ipr_CountWide = 0
        end

        ipr_ContextMenu.BCache[#ipr_ContextMenu.BCache + 1] = ipr_CategoryButton
    end

    local ipr_ManagePos = false
    ipr_ScrollBar.PerformLayout = function()
        if not ipr_ManagePos and (ipr_Vbar.Enabled) then
            for k, v in pairs(ipr_ContextMenu.BCache) do
                if not IsValid(v) then
                   continue
                end

                v:SetX(v:GetX() - 5)
            end

            ipr_ManagePos = not ipr_ManagePos
        end
    end
end

local function ipr_ContextMenuOpen()
    local ipr_LocalPlayer = LocalPlayer()

    local ipr_Team = team.GetName(ipr_LocalPlayer:Team())
    if not ipr_LocalPlayer:Alive() or Improved_Admin_System.ContextMenuBlackList[ipr_Team] then
        return
    end
    
    local ipr_ActiveWeapon = ipr_LocalPlayer:GetActiveWeapon()
    if IsValid(ipr_ActiveWeapon) and Improved_Admin_System.ContextMenuWeaponsBlackList[ipr_ActiveWeapon:GetClass()] then
        return
    end

    if not Improved_Admin_System.ContextMenuLeftHide then
        if IsValid(ipr_ContextMenu.Left) then
            ipr_ContextMenu.Left:Remove()
        end

        ipr_ContextMenu.Left = vgui.Create("DFrame")
        ipr_ContextMenu.Left:SetSize(350, 200)

        local ipr_LWide = (Improved_Admin_System.ContextMenuLeftPos == "gauche")
        ipr_ContextMenu.Left:SetPos(ipr_LWide and 0 or Improved_Admin_System:ScreenWide() - ipr_ContextMenu.Left:GetWide(), Improved_Admin_System:ScreenHeight() - ipr_ContextMenu.Left:GetTall())
        
        ipr_ContextMenu.Left:SetTitle("")
        ipr_ContextMenu.Left:ShowCloseButton(false)
        ipr_ContextMenu.Left:SetDraggable(false)
        ipr_ContextMenu.Left:MakePopup()
        ipr_ContextMenu.Left.Think = function(self)
            self:MoveToFront()
        end

        local ipr_Money = (ipr_LocalPlayer.getDarkRPVar) and ipr_LocalPlayer:getDarkRPVar("money") and Improved_Admin_System:TextMaxChar(string.Comma(ipr_LocalPlayer:getDarkRPVar("money")), 15) ..Improved_Admin_System:ReturnLang("remb_moneysymb") or Improved_Admin_System:ReturnLang("hudunknown")
        local ipr_Nick = Improved_Admin_System:TextMaxChar(ipr_LocalPlayer:Nick(), 15)
        local ipr_ColorContextLeft = Improved_Admin_System.ReturnColor("ColorContextLeft")

        ipr_Team = Improved_Admin_System:TextMaxChar(ipr_Team, 15)
        ipr_ContextMenu.Left.Paint = function(self, w, h)
            Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 120), 3)

            draw.RoundedBoxEx(3, 0, 0, w, 20, ipr_ColorContextLeft, not ipr_LWide, ipr_LWide, false, false)
            draw.DrawText(Improved_Admin_System.ContextMenuTitleLeft, "Admin_Sys_Font_T1", w/2, 2, color_white, TEXT_ALIGN_CENTER)

            draw.DrawText(Improved_Admin_System:ReturnLang("zoneadmin_name") ..ipr_Nick, "Admin_Sys_Font_T1", 175, 35, color_white, TEXT_ALIGN_LEFT)
            draw.DrawText(Improved_Admin_System:ReturnLang("hudmoney") ..ipr_Money, "Admin_Sys_Font_T1", 175, 70, color_white, TEXT_ALIGN_LEFT)
            draw.DrawText(Improved_Admin_System:ReturnLang("contextmenu_job") ..ipr_Team, "Admin_Sys_Font_T1", 175, 105, color_white, TEXT_ALIGN_LEFT)

            for i = 1, 2 do
                draw.DrawText(Improved_Admin_System.ContextMenuCount[i].Name.. Improved_Admin_System:PlayerJobCount(Improved_Admin_System.ContextMenuCount[i].Group), "Admin_Sys_Font_T1", 175, 35 * (i - 1) + 140, color_white, TEXT_ALIGN_LEFT)
            end
        end

        local ipr_DModelPlayer = vgui.Create("DModelPanel", ipr_ContextMenu.Left)
        ipr_DModelPlayer:SetSize(140, 170)
        ipr_DModelPlayer:SetPos(10, 25)

        local ipr_Model = ipr_LocalPlayer:GetModel()
        ipr_DModelPlayer:SetModel(ipr_Model)
        ipr_DModelPlayer:SetMouseInputEnabled(false)

        function ipr_DModelPlayer:LayoutEntity(ent)
            local ipr_Bone = ent:LookupBone("ValveBiped.Bip01_Head1")

            if (ipr_Bone) then
                ent:SetSequence(ent:LookupSequence("idle_all_scared"))
                self:RunAnimation()

                local ipr_Vector, ipr_Angle = ent:GetBonePosition(ipr_Bone)
                self:SetLookAt(ipr_Vector)
                self:SetCamPos(ipr_Vector - Vector(-15, 0, 0))
                ent:SetEyeTarget(ipr_Vector - Vector(-12, 0, 0))
            end
        end
    end

    if not Improved_Admin_System.ContextRightHide then
        if IsValid(ipr_ContextMenu.Right) then
            ipr_ContextMenu.Right:Remove()
        end

        ipr_ContextMenu.Right = vgui.Create("DFrame")
        ipr_ContextMenu.Right:SetSize(350, 200)

        local ipr_RWide = (Improved_Admin_System.ContextRightPos == "gauche")
        ipr_ContextMenu.Right:SetPos(ipr_RWide and 0 or Improved_Admin_System:ScreenWide() - ipr_ContextMenu.Right:GetWide(), Improved_Admin_System:ScreenHeight() - ipr_ContextMenu.Right:GetTall())
        
        ipr_ContextMenu.Right:SetTitle("")
        ipr_ContextMenu.Right:ShowCloseButton(false)
        ipr_ContextMenu.Right:SetDraggable(false)
        ipr_ContextMenu.Right:MakePopup()

        ipr_ContextMenu.History = (ipr_ContextMenu.History) or 1
        ipr_ContextMenu.Right.Think = function(self)
            self:MoveToFront()
        end

        local ipr_ListButton = Improved_Admin_System.ContextMenu_TblFunc

        ipr_ContextMenu.Right.Paint = function(self, w, h)
            Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 120), 3)
            draw.RoundedBoxEx(3, 0, 0, w, 20, Improved_Admin_System.ReturnColor("ContextRight"), not ipr_LWide, ipr_LWide, false, false)
            draw.SimpleText(ipr_ListButton.Name_Menu, "Admin_Sys_Font_T1", w / 2, 10, Improved_Admin_System.ReturnColor("ContextTitleRight"), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

            local ipr_Length = #ipr_ContextMenu.BCache
            if (ipr_Length <= 0) then
                draw.SimpleText(Improved_Admin_System:ReturnLang("contextmenu_noadmin"), "Admin_Sys_Font_T1" , w / 2, 125, Color(255, 255, 0, 250), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
            end
        end

        local ipr_Count = 0
        for i = 1, #ipr_ListButton do
            local ipr_Category = vgui.Create("DButton", ipr_ContextMenu.Right)
            ipr_Category:SetText("")
            ipr_Category:SetPos(135 * (i - 1) + 45, 25)
            ipr_Category:SetSize(120, 23)
            ipr_Category.Paint = function(self, w, h)
                local ipr_History = (ipr_ContextMenu.History == i)

                draw.RoundedBoxEx(6, 0, 0, w, h, Improved_Admin_System.ReturnColor("ContextActionAdminButtonRight"), true, true, not ipr_History, not ipr_History)
                if (ipr_History) then
                    draw.RoundedBox(0, 0, h- 1, w, h, Improved_Admin_System.ReturnColor("StatsBackground_2"))
                end
               
                draw.DrawText(ipr_ListButton[i].Name, "Admin_Sys_Font_T1", w/2, 3, Improved_Admin_System.ReturnColor("ColorTextAdminRight"), TEXT_ALIGN_CENTER)
            end
            ipr_Category.DoClick = function()
                if (ipr_ContextMenu.History == i) then
                    return
                end

                ipr_ContextMenu.History = i
                ipr_CreateBCategory(ipr_ListButton[i], ipr_ContextMenu.Right)
            end
        end

        ipr_CreateBCategory(ipr_ListButton[ipr_ContextMenu.History], ipr_ContextMenu.Right)
    end

    timer.Simple(0.1,function()
        if IsValid(ipr_ContextMenu.Right) then
            ipr_ContextMenu.Right:SetKeyboardInputEnabled(false)
        end
        
        if IsValid(ipr_ContextMenu.Left) then
            ipr_ContextMenu.Left:SetKeyboardInputEnabled(false)
        end
    end)
end

hook.Add("ContextMenuOpen", "Improved_Admin_System:ContextMenuDefault", function()
    if (Improved_Admin_System.HideDefaultContext) then
        return (Improved_Admin_System.WhiteListDefaultContext[LocalPlayer():GetUserGroup()] ~= nil)
    end
end)

hook.Add("OnContextMenuClose", "Improved_Admin_System:ContextMenuClose", function()
    if IsValid(ipr_ContextMenu.Right) then
        ipr_ContextMenu.Right:Remove()
    end
    if IsValid(ipr_ContextMenu.Left) then
        ipr_ContextMenu.Left:Remove()
    end

    CloseDermaMenus()
end)

hook.Add("OnContextMenuOpen", "Improved_Admin_System:ContextMenuOpen", function()
    if not Improved_Admin_System.ContextMenu then 
        return 
    end
    if not ipr_ContextMenu.InitList then
        ipr_ContextMenu.Left = false
        ipr_ContextMenu.Right = false
        ipr_ContextMenu.Comp = false
        ipr_ContextMenu.InitList = true
        ipr_ContextMenu.History = false
        ipr_ContextMenu.BCache = {}
    end

    ipr_ContextMenuOpen()
end)
