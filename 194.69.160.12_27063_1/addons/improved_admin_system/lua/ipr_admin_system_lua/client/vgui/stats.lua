-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/vgui/stats.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

local ipr_Stats = {}

local function ipr_VAddBut(tbl)
    for k, v in pairs(ipr_Stats.Var.BCache) do
        if not IsValid(k) then
            continue
        end

        k:Remove()
        if (ipr_Stats.Var.BCache[k]) then
            ipr_Stats.Var.BCache[k] = nil
        end
    end

    local ipr_RateScroll = vgui.Create("DScrollPanel", ipr_Stats.Frame.Rating)
    ipr_RateScroll:SetSize(350, 140)
    ipr_RateScroll:SetPos(0, 75)

    local ipr_VbarScroll = ipr_RateScroll:GetVBar()
    local ipr_ManagePos = false
    
    ipr_VbarScroll:SetWide(10)
    ipr_VbarScroll.Paint = nil

    function ipr_VbarScroll.btnUp:Paint(w, h)
        draw.RoundedBoxEx(5, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsHover_"), true, true, false, false)
    end
    function ipr_VbarScroll.btnDown:Paint(w, h)
        draw.RoundedBoxEx(5, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsHover_"), false, false, true, true)
    end
    function ipr_VbarScroll.btnGrip:Paint(w, h)
        draw.RoundedBox(1, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox"))
    end

    ipr_RateScroll.PerformLayout = function()
        if not ipr_ManagePos and (ipr_VbarScroll.Enabled) then 
            for k in pairs(ipr_Stats.Var.BCache) do
                if not IsValid(k) then
                    continue
                end

                if (k:GetName() == "DLabel") then
                    k:SetWide(330)
                    k:SetX(6)
                    continue
                end
                if (k.DCog) then
                    k:SetX(315)
                end
            end

            ipr_ManagePos = not ipr_ManagePos
        end
    end

    local ipr_TCount = 0
    for k, v in pairs(tbl) do
        if (type(v) ~= "table") then
            continue
        end

        ipr_TCount = ipr_TCount + 1

        local ipr_RateDLabel = vgui.Create("DLabel", ipr_RateScroll)
        local ipr_RateDImageCog = vgui.Create("DImageButton", ipr_RateScroll)
        local ipr_RateRichText = vgui.Create("RichText", ipr_RateScroll)

        ipr_RateDLabel:SetPos(6, 55 * (ipr_TCount - 1) + 1)
        ipr_RateDLabel:SetSize(340, 50)
        ipr_RateDLabel:SetText("")
        
        ipr_RateDLabel.Paint = function(self,w,h)
            draw.RoundedBox(5, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBackground"))

            draw.DrawText(Improved_Admin_System:ReturnLang("stats_ratecat") ..v.Rate.. "/5" or "-/5", "Admin_Sys_Font_T1", 7, 2, color_white, TEXT_ALIGN_LEFT)
            draw.DrawText(Improved_Admin_System:ReturnLang("stats_rateplycat") ..Improved_Admin_System:TextMaxChar(v.Name, 6), "Admin_Sys_Font_T1", 75, 2, color_white, TEXT_ALIGN_LEFT)

            draw.DrawText(Improved_Admin_System:TimeLine(string.NiceTime(os.time() - v.TimeLine)), "Admin_Sys_Font_T1", w - 6, 2, color_white, TEXT_ALIGN_RIGHT)
        end

        ipr_RateRichText:SetPos(15, 55 * (ipr_TCount - 1) + 20)
        ipr_RateRichText:SetSize(270, 27)
        ipr_RateRichText:InsertColorChange(255, 255, 255, 255)
        ipr_RateRichText:SetVerticalScrollbarEnabled(true)

        ipr_RateRichText:AppendText("Commentaire : " ..v.Comment)
    
        function ipr_RateRichText:PerformLayout()
            self:SetFontInternal("Admin_Sys_Font_T1")
        end

        if (v.Rate) then
            for i = 1, v.Rate do
                local ipr_RateDImage = vgui.Create("DImageButton", ipr_RateScroll)
                ipr_RateDImage:SetSize(8, 8)
                ipr_RateDImage:SetPos(175 + i * (1 + 13), 55 * (ipr_TCount - 1) + 7)
                ipr_RateDImage:SetImage("icon16/star.png")
                ipr_RateDImage:SetMouseInputEnabled(false)
                ipr_RateDImage.Paint = nil

                if not ipr_Stats.Var.BCache[ipr_RateDImage] then
                    ipr_Stats.Var.BCache[ipr_RateDImage] = {}
                end
            end
        end

        ipr_RateDImageCog:SetPos(325, 55 * (ipr_TCount - 1) + 30)
        ipr_RateDImageCog:SetSize(16, 16)
        ipr_RateDImageCog:SetImage("icon16/cog_add.png")
        ipr_RateDImageCog.DCog = true

        local ipr_VguiIconRate =  false
        ipr_RateDImageCog.Paint = function(self, w, h)
            local ipr_Hover = self:IsHovered()

            if (ipr_Hover) then
                if not ipr_VguiIconRate then
                ipr_RateDImageCog:SetImage("icon16/cog_edit.png")
                end
            else
                if ipr_VguiIconRate then
                ipr_RateDImageCog:SetImage("icon16/cog_add.png")
                end
            end
            ipr_VguiIconRate = (ipr_Hover)
        end

        local ipr_PLocal = LocalPlayer()
        ipr_RateDImageCog.DoClick = function()
            local ipr_DermaMenu = DermaMenu()

            local ipr_Derma_CopySteam = ipr_DermaMenu:AddOption("[Copier le SteamID64]", function()
                SetClipboardText(k)

                ipr_PLocal:PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("ticket_copysteam_t"))
            end)
            ipr_Derma_CopySteam:SetIcon("icon16/cut_red.png")

            local ipr_Derma_CopyTimeLine = ipr_DermaMenu:AddOption("[Copier la dernière connexion]", function()
                SetClipboardText(Improved_Admin_System:ReturnLang("stats_indiq_i").. Improved_Admin_System:TimeLine(string.NiceTime(os.time() - v.TimeLine)))

                ipr_PLocal:PrintMessage(HUD_PRINTTALK, "Dernière connexion copié !")
            end)
            ipr_Derma_CopyTimeLine:SetIcon("icon16/time.png")

            local ipr_Derma_CopyName = ipr_DermaMenu:AddOption(Improved_Admin_System:ReturnLang("ticket_copynom"), function()
                SetClipboardText(v.Name)

                ipr_PLocal:PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("ticket_copysteam_t"))
            end)
            ipr_Derma_CopyName:SetIcon("icon16/cut.png")

            local ipr_UserGrp = ipr_PLocal:GetUserGroup()
            if Improved_Admin_System.RatingDelete[ipr_UserGrp] then
                ipr_DermaMenu:AddSpacer()

                local Admin_SysPos_Optionc = ipr_DermaMenu:AddOption(Improved_Admin_System:ReturnLang("stats_deleterate").. " de " ..v.Name, function()
                    if not IsValid(ipr_Stats.Frame.Stats) or not IsValid(ipr_Stats.Frame.Rating) then
                        return
                    end
                    net.Start("admin_sys:pagemanage")

                    net.WriteUInt(7, 4)
                    net.WriteUInt(ipr_Stats.Var.Rate.SRTCurrent, 20)

                    net.WriteUInt64(k)
                    net.WriteUInt64(ipr_Stats.Var.Rate.SRTSteamID)

                    net.SendToServer()
                end)

                Admin_SysPos_Optionc:SetIcon("icon16/exclamation.png")
            end

            Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
            ipr_DermaMenu:Open()
        end

        if not ipr_Stats.Var.BCache[ipr_RateDLabel] then
            ipr_Stats.Var.BCache[ipr_RateDLabel] = {}
        end
        if not ipr_Stats.Var.BCache[ipr_RateDImageCog] then
            ipr_Stats.Var.BCache[ipr_RateDImageCog] = {}
        end
    end

    if not ipr_Stats.Var.BCache[ipr_RateScroll] then
        ipr_Stats.Var.BCache[ipr_RateScroll] = {}
    end
end

local function ipr_VRating(vguistats, tbl, steamid, tblmax, pagemax, pagecurrent)
    if not IsValid(vguistats) then
        return
    end

    ipr_Stats.Var.Rate.SRTMax = tblmax
    ipr_Stats.Var.Rate.SRTPMax = pagemax
    ipr_Stats.Var.Rate.SRTCurrent = pagecurrent
    ipr_Stats.Var.Rate.SRTCount = table.Count(tbl)
    ipr_Stats.Var.Rate.SRTSteamID = steamid

    if IsValid(ipr_Stats.Frame.Rating) then
        ipr_VAddBut(tbl)
        return
    end
    if IsValid(vguistats) then
        local x, y = vguistats:GetPos()
        vguistats:SetPos(x - 170, y)
    end

    ipr_Stats.Frame.Rating = vgui.Create("DFrame")
    local ipr_DButton_Close = vgui.Create("DImageButton", ipr_Stats.Frame.Rating)
    local ipr_DButton_PageNext = vgui.Create("DButton", ipr_Stats.Frame.Rating)
    local ipr_DButton_PagePreview = vgui.Create("DButton", ipr_Stats.Frame.Rating)

    ipr_Stats.Frame.Rating:SetTitle("")
    ipr_Stats.Frame.Rating:ShowCloseButton(false)
    ipr_Stats.Frame.Rating:SetSize(352, 260)
    ipr_Stats.Frame.Rating:SetPos(0, 0)
    ipr_Stats.Frame.Rating:MakePopup()

    ipr_Stats.Frame.Rating.Think = function()
        if not IsValid(vguistats) then
            return 
        end

        local x, y = vguistats:GetPos()
        ipr_Stats.Frame.Rating:SetPos(x + 380, y + 45)
    end

    local ipr_Blur = Improved_Admin_System.ReturnColor("StatsBlur")

    ipr_Stats.Frame.Rating.Paint = function(self, w, h)
        Improved_Admin_System:Gui_Blur(self, ipr_Blur, 8)

        draw.RoundedBox(6, 0, 0, w, 26, Improved_Admin_System.ReturnColor("StatsBox"))
        
        draw.DrawText(Improved_Admin_System:ReturnLang("stats_titlesp"), "Admin_Sys_Font_T1", w / 2, 5, color_white, TEXT_ALIGN_CENTER)

        local ipr_Name = ipr_Stats.Var["Name"][ipr_Stats.Var.Rate.SRTSteamID] or ""
        draw.DrawText(Improved_Admin_System:ReturnLang("stats_adminsp") ..Improved_Admin_System:TextMaxChar(ipr_Name, 20), "Admin_Sys_Font_T1", w / 2, 35, color_white, TEXT_ALIGN_CENTER)

        local ipr_Average = ipr_Stats.Var.Average[ipr_Stats.Var.Rate.SRTSteamID] or "-"
        draw.DrawText(Improved_Admin_System:ReturnLang("stats_moynsp") ..ipr_Average.. "/5", "Admin_Sys_Font_T1", w / 2, 50, color_white, TEXT_ALIGN_CENTER)
        
        local ipr_NoVar = (ipr_Stats.Var.Rate.SRTCurrent == 0) and Improved_Admin_System:ReturnLang("stats_noratesave") or ""
        draw.DrawText(ipr_NoVar, "Admin_Sys_Font_T4", w / 2, h/2, Improved_Admin_System.ReturnColor("StatsBackground_2"), TEXT_ALIGN_CENTER)

        draw.DrawText("Notes totales : " ..ipr_Stats.Var.Rate.SRTMax, "Admin_Sys_Font_T1", w / 2, h - 35, color_white, TEXT_ALIGN_CENTER)
        draw.DrawText("Page : " ..ipr_Stats.Var.Rate.SRTCurrent.. "/" ..ipr_Stats.Var.Rate.SRTPMax.. " (" ..ipr_Stats.Var.Rate.SRTCount.. ")", "Admin_Sys_Font_T1", w / 2, h - 20, color_white, TEXT_ALIGN_CENTER)
    end

    ipr_DButton_Close:SetPos(332, 5)
    ipr_DButton_Close:SetSize(17, 17)
    ipr_DButton_Close:SetImage("icon16/cross.png")
    ipr_DButton_Close.Paint = nil

    ipr_DButton_Close.DoClick = function()
        if IsValid(vguistats) then
           vguistats:Center()
        end
        if IsValid(ipr_Stats.Frame.Rating) then
            ipr_Stats.Frame.Rating:Remove()
        end

        ipr_Stats.Var.Rate = {}
        ipr_Stats.Var.BCache = {}
    end

    ipr_DButton_PageNext:SetPos(95, 230)
    ipr_DButton_PageNext:SetSize(25, 25)
    ipr_DButton_PageNext:SetText("")
    ipr_DButton_PageNext.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox"))
        
        local ipr_Hover = self:IsHovered()
        if (ipr_Hover) then
           draw.RoundedBox(6, 0, 0, w, 1, Improved_Admin_System.ReturnColor("StatsBackground_2"))
        end
        draw.DrawText("<<", "Admin_Sys_Font_T1", w / 2, 3, color_white, TEXT_ALIGN_CENTER)
    end
    ipr_DButton_PageNext.DoClick = function()
        net.Start("admin_sys:pagemanage")
        net.WriteUInt(5, 4)
        net.WriteUInt(ipr_Stats.Var.Rate.SRTCurrent, 20)
        net.WriteUInt64(ipr_Stats.Var.Rate.SRTSteamID)
        net.SendToServer()
    end

    ipr_DButton_PagePreview:SetPos(231, 230)
    ipr_DButton_PagePreview:SetSize(25, 25)
    ipr_DButton_PagePreview:SetText("")
    ipr_DButton_PagePreview.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox"))
        
        local ipr_Hover = self:IsHovered()
        if (ipr_Hover) then
           draw.RoundedBox(6, 0, 0, w, 1, Improved_Admin_System.ReturnColor("StatsBackground_2"))
        end
        draw.DrawText(">>", "Admin_Sys_Font_T1", w / 2, 3, color_white, TEXT_ALIGN_CENTER)
    end
    ipr_DButton_PagePreview.DoClick = function()
        net.Start("admin_sys:pagemanage")
        net.WriteUInt(6, 4)
        net.WriteUInt(ipr_Stats.Var.Rate.SRTCurrent, 20)
        net.WriteUInt64(ipr_Stats.Var.Rate.SRTSteamID)
        net.SendToServer()
    end

    ipr_VAddBut(tbl)
end

net.Receive("admin_sys:ratinglog", function()
    local ipr_TblCountRating = net.ReadUInt(8)

    local ipr_Tbl = {}
    for i = 1, ipr_TblCountRating do 
        local ipr_SteamID = net.ReadUInt64()
        local ipr_TblRate = net.ReadUInt(3)
        local ipr_TblName = net.ReadString()
        local ipr_TblComment = net.ReadString()
        local ipr_TblTimeLine = net.ReadUInt(32)

        if not ipr_Tbl[ipr_SteamID] then
            ipr_Tbl[ipr_SteamID] = {} 
        end
        ipr_Tbl[ipr_SteamID]["Comment"] = ipr_TblComment
        ipr_Tbl[ipr_SteamID]["Name"] = ipr_TblName
        ipr_Tbl[ipr_SteamID]["Rate"] = ipr_TblRate
        ipr_Tbl[ipr_SteamID]["TimeLine"] = ipr_TblTimeLine
    end
    local ipr_AdminSteamID = net.ReadUInt64()

    local ipr_TMax = net.ReadUInt(20)
    local ipr_PMax = net.ReadUInt(20)
    local ipr_PCurrent = net.ReadUInt(20)

    ipr_VRating(ipr_Stats.Frame.Stats, ipr_Tbl, ipr_AdminSteamID, ipr_TMax, ipr_PMax, ipr_PCurrent)
end)

local function ipr_OverrideVgui(tbl, vgui)
    local ipr_ColorDlist = {
        [1] = Color(255, 0, 0),
        [2] = Color(255, 165, 0),
        [3] = Color(255, 255, 0),
        [4] = Color(144, 238, 144),
        [5] =  Color(0, 255, 0),
    }
    local ipr_Color = color_white
    
    for k, v in pairs(tbl) do
        local ipr_Time = Improved_Admin_System:ReturnLang("stats_indiq_i").. Improved_Admin_System:TimeLine(string.NiceTime(os.time() - v.TimeLine))
        local ipr_AddLine = vgui:AddLine(v.Admin, ipr_Time, v.Average.. "/5", v.Ticket, v.Grp, k)

        ipr_Color = (type(v.Average) == "number") and ipr_ColorDlist[math.Round(v.Average)] or (type(v.Average) == "string") and color_white or ipr_ColorDlist[1]
        ipr_AddLine.SetNewColor = ipr_Color
    end

    local ipr_Line = vgui:GetLines()
    local Admin_SysMaxVal = 7

    for i = #ipr_Line, Admin_SysMaxVal - 1 do
       vgui:AddLine("⁃","⁃","⁃","⁃","⁃")
    end
    
    for i = 1, #ipr_Line do
        local ipr_Columns = ipr_Line[i].Columns
        local ipr_CColor = ipr_Line[i].SetNewColor
        
        for v = 1, #ipr_Columns do
            ipr_Columns[v]:SetTextColor((v == 3) and ipr_CColor or color_white)
            ipr_Columns[v]:SetFont("Admin_Sys_Font_T1")
        end
    end
end

local function ipr_VStats(tbl, TblMax, PageMax, PageCurrent)
    if IsValid(ipr_Stats.Frame.Stats) then
        return
    end
    if IsValid(ipr_Stats.Frame.Loader) then
        ipr_Stats.Frame.Loader:Remove()
    end

    ipr_Stats.Frame.Stats = vgui.Create("DFrame")
    ipr_Stats.Frame.DListView = vgui.Create("DListView", ipr_Stats.Frame.Stats)

    local ipr_Dtext = vgui.Create("DTextEntry", ipr_Stats.Frame.Stats)
    local ipr_DButton_Close = vgui.Create("DImageButton", ipr_Stats.Frame.Stats)
    local ipr_DButton_DeleteAll = vgui.Create("DImageButton", ipr_Stats.Frame.Stats)
    local ipr_DButton_HideVgui = vgui.Create("DImageButton", ipr_Stats.Frame.Stats)

    local ipr_DButton_SearchID = vgui.Create("DButton", ipr_Stats.Frame.Stats)
    local ipr_DButton_GlobalStats = vgui.Create("DButton", ipr_Stats.Frame.Stats)
    local ipr_DButton_PageNext = vgui.Create("DButton", ipr_Stats.Frame.Stats)
    local ipr_DButton_PagePreview = vgui.Create("DButton", ipr_Stats.Frame.Stats)

    ipr_Stats.Frame.Stats:SetTitle("")
    ipr_Stats.Frame.Stats:SetSize(370, 350)
    ipr_Stats.Frame.Stats:ShowCloseButton(false)
    ipr_Stats.Frame.Stats:SetDraggable(true)
    ipr_Stats.Frame.Stats:Center()
    ipr_Stats.Frame.Stats:MakePopup()

    local ipr_TblCount = ipr_Stats.Var.SRTCount
    local ipr_PLocal = LocalPlayer()

    ipr_Stats.Var.SRTMax = TblMax
    ipr_Stats.Var.SRTPMax = PageMax
    ipr_Stats.Var.SRTCurrent = PageCurrent
    ipr_Stats.Var.SRTCount = table.Count(tbl)

    local ipr_Blur = Improved_Admin_System.ReturnColor("StatsBlur")

    ipr_Stats.Frame.Stats.Paint = function(self, w, h)
        Improved_Admin_System:Gui_Blur(self, ipr_Blur, 8)

        draw.RoundedBox(6, 0, 0, w, 26, Improved_Admin_System.ReturnColor("StatsBox"))

        draw.DrawText("Statistiques de Improved Admin System", "Admin_Sys_Font_T1", w / 2, 5, color_white, TEXT_ALIGN_CENTER)
        draw.DrawText(Improved_Admin_System:ReturnLang("stats_indiq"), "Admin_Sys_Font_T1", w / 2, 35, color_white, TEXT_ALIGN_CENTER)
        draw.DrawText(Improved_Admin_System:ReturnLang("stats_allratevw"), "Admin_Sys_Font_T1", w / 2, 140, color_white, TEXT_ALIGN_CENTER)

        draw.DrawText("Logs totaux : " ..ipr_Stats.Var.SRTMax, "Admin_Sys_Font_T1", w / 2, h - 35, color_white, TEXT_ALIGN_CENTER)
        draw.DrawText("Page : " ..ipr_Stats.Var.SRTCurrent.. "/" ..ipr_Stats.Var.SRTPMax.. " (" ..ipr_Stats.Var.SRTCount.. ")", "Admin_Sys_Font_T1", w / 2, h - 20, color_white, TEXT_ALIGN_CENTER)
    end

    ipr_Dtext:SetPos(60, 65)
    ipr_Dtext:SetSize(250, 25)
    ipr_Dtext:SetFont("Admin_Sys_Font_T1")
    local ipr_TextWeaps = Improved_Admin_System:ReturnLang("stats_indiq_text")
    ipr_Dtext:SetText(ipr_TextWeaps)
    ipr_Dtext:SetTextColor(Improved_Admin_System.ReturnColor("StatsBox"))
    ipr_Dtext:SetDrawLanguageID(false)

    ipr_Dtext.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, Improved_Admin_System.ReturnColor("DTextEntry_2"))
        draw.RoundedBox(2, 1, 1, w - 2, h - 2, Improved_Admin_System.ReturnColor("StatsBox"))

        self:DrawTextEntryText(color_white, Improved_Admin_System.ReturnColor("DTextEntry_1"), color_white)
    end
    ipr_Dtext.OnMousePressed = function(self, key)
        return (key == MOUSE_RIGHT)
    end
    ipr_Dtext.OnGetFocus = function(self)
        local ipr_Text = self:GetText()
        if (ipr_Text ~= ipr_TextWeaps) then
            return
        end
        
        self:SetTextColor(Improved_Admin_System.ReturnColor("DTextStats"))
        self:SetText("")
    end
    ipr_Dtext.OnTextChanged = function(self)
        local ipr_Text = self:GetText()
        local ipr_Len = string.len(ipr_Text)

        if (ipr_Len < 50) then
            self.StartText = ipr_Text
            return
        end
        self:SetText(self.StartText)
        self:SetValue(self.StartText)
    end

    ipr_Stats.Frame.DListView:Clear()

    ipr_Stats.Frame.DListView:SetPos(3, 163)
    ipr_Stats.Frame.DListView:SetSize(363, 145)
    ipr_Stats.Frame.DListView:AddColumn("Admin(s)"):SetWidth(70)
    ipr_Stats.Frame.DListView:AddColumn("Connexion(s)"):SetWidth(90)
    ipr_Stats.Frame.DListView:AddColumn("Moyenne"):SetWidth(60)
    ipr_Stats.Frame.DListView:AddColumn("Ticket(s)")
    ipr_Stats.Frame.DListView:AddColumn("Groupe"):SetWidth(60)
    ipr_Stats.Frame.DListView:AddColumn("SteamID64")
    ipr_Stats.Frame.DListView:SetMultiSelect(false)

    ipr_Stats.Frame.DListView.Paint = function(w, h)
        draw.RoundedBox(6, 0, 3, w, h, color_white)
    end

    local ipr_UserGrp = LocalPlayer():GetUserGroup()
    ipr_Stats.Frame.DListView.OnRowSelected = function( panel, rowIndex, row )
        if (row:GetValue(1) =="⁃") then
            return
        end
        local ipr_DermaMenu = DermaMenu()
        local ipr_Name = row:GetValue(1)
        local ipr_SteamId = row:GetValue(6)

        local ipr_Derma_CopySteam = ipr_DermaMenu:AddOption(Improved_Admin_System:ReturnLang("ticket_copysteam"), function()
            SetClipboardText(ipr_SteamId)
            ipr_PLocal:PrintMessage( HUD_PRINTTALK, Improved_Admin_System:ReturnLang("ticket_copysteam_t") )
        end)

        ipr_Derma_CopySteam:SetIcon("icon16/cut_red.png")

        local ipr_Derma_CopyName = ipr_DermaMenu:AddOption(Improved_Admin_System:ReturnLang("ticket_copynom"), function()
            SetClipboardText(ipr_Name)
            ipr_PLocal:PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("ticket_copysteam_t"))
        end)

        ipr_Derma_CopyName:SetIcon("icon16/cut.png")

        if (Improved_Admin_System.StatsDelete[ipr_UserGrp]) then
            ipr_DermaMenu:AddSpacer()

            local Admin_Sys_AddOption_Sub_1, Admin_Sys_AddOption_Parent_ = ipr_DermaMenu:AddSubMenu("Réinitialiser le nombre de tickets")
            Admin_Sys_AddOption_Parent_:SetIcon("icon16/table.png")

            local Admin_Sys_AddOption_Choice_1_ = Admin_Sys_AddOption_Sub_1:AddOption("Réinitialiser à zéro", function()
                net.Start("admin_sys:pagemanage")
                net.WriteUInt(9, 4)
                net.WriteUInt(ipr_Stats.Var.SRTCurrent, 20)
                net.WriteUInt64(ipr_SteamId)
                net.SendToServer()
            end)
            Admin_Sys_AddOption_Choice_1_:SetIcon("icon16/table_delete.png")

            local Admin_Sys_AddOption_Sub, Admin_Sys_AddOption_Parent = ipr_DermaMenu:AddSubMenu("Supprimer les données de (" ..row:GetValue(1)..")")
            Admin_Sys_AddOption_Parent:SetIcon("icon16/database.png")

            local Admin_Sys_AddOption_Sub_2, Admin_Sys_AddOption_Parent_2 = Admin_Sys_AddOption_Sub:AddSubMenu("Supprimer les statistiques/commentaires")
            Admin_Sys_AddOption_Parent_2:SetIcon("icon16/report.png")

            local Admin_Sys_AddOption_Choice_1 = Admin_Sys_AddOption_Sub_2:AddOption("Tout supprimer (irréversible)", function() 
                net.Start("admin_sys:pagemanage")
                net.WriteUInt(8, 4)
                net.WriteUInt(2, 2)
                net.WriteUInt64(ipr_SteamId)
                net.SendToServer()
            end)
            Admin_Sys_AddOption_Choice_1:SetIcon("icon16/database_delete.png")

            local Admin_Sys_AddOption_Sub_3, Admin_Sys_AddOption_Parent_3 = Admin_Sys_AddOption_Sub:AddSubMenu("Supprimer seulement les commentaires")
            Admin_Sys_AddOption_Parent_3:SetIcon("icon16/user_comment.png")
            
            local Admin_Sys_AddOption_Choice_3 = Admin_Sys_AddOption_Sub_3:AddOption("Tout supprimer (irréversible)", function() 
                net.Start("admin_sys:pagemanage")
                net.WriteUInt(8, 4)
                net.WriteUInt(1, 2)
                net.WriteUInt64(ipr_SteamId)
                net.SendToServer()
            end)
            Admin_Sys_AddOption_Choice_3:SetIcon("icon16/database_delete.png")

            ipr_DermaMenu:AddSpacer()
        end
        
        local Admin_SysPos_Optionc = ipr_DermaMenu:AddOption("Consulter les notes et commentaires", function()
            net.Start("admin_sys:pagemanage")
            net.WriteUInt(4, 4)
            net.WriteUInt64(ipr_SteamId)
            net.SendToServer()
        end)
        Admin_SysPos_Optionc:SetIcon("icon16/comments.png")

        Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
        ipr_DermaMenu:Open()
    end

    ipr_DButton_HideVgui:SetPos(7, 4)
    ipr_DButton_HideVgui:SetSize(17, 17)
    ipr_DButton_HideVgui:SetImage("icon16/layers.png")
    ipr_DButton_HideVgui.Paint = nil

    ipr_DButton_HideVgui.DoClick = function()
        Improved_Admin_System:HidePanel(ipr_DButton_HideVgui, {ipr_Stats.Frame.Stats, ipr_Stats.Frame.Rating})
    end

    if (Improved_Admin_System.StatsDelete[ipr_UserGrp]) then
        ipr_DButton_DeleteAll:SetPos(35, 5)
        ipr_DButton_DeleteAll:SetSize(17, 17)
        ipr_DButton_DeleteAll:SetText("")
        ipr_DButton_DeleteAll:SetIcon("icon16/database_gear.png")
    
        ipr_DButton_DeleteAll.Paint = function( self, w, h ) end
        ipr_DButton_DeleteAll.DoClick = function()
            local ipr_DermaMenu = DermaMenu()
    
            ipr_DermaMenu:AddSpacer()
    
            local ipr_DeleteAll_Sub, ipr_DeleteAll_Parent = ipr_DermaMenu:AddSubMenu("Supprimer toutes les données des statistiques/commentaires")
            ipr_DeleteAll_Parent:SetIcon("icon16/error.png")
    
            local ipr_DeleteAll_Option = ipr_DeleteAll_Sub:AddOption("Tout supprimer (irréversible)", function() 
                net.Start("admin_sys:pagemanage")
                net.WriteUInt(8, 4)
                net.WriteUInt(3, 2)
                net.SendToServer()
            end)
            ipr_DeleteAll_Option:SetIcon("icon16/database_delete.png")
    
            Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
            ipr_DermaMenu:Open()
        end
    end

    ipr_DButton_SearchID:SetPos(55, 105)
    ipr_DButton_SearchID:SetSize(125, 25)
    ipr_DButton_SearchID:SetText("")
    ipr_DButton_SearchID:SetIcon("icon16/zoom_in.png")

    ipr_DButton_SearchID.Paint = function( self, w, h )
        draw.RoundedBox(3, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox"))

        local ipr_Hover = self:IsHovered()
        if (ipr_Hover) then
           draw.RoundedBox(6, 0, 0, w, 1, Improved_Admin_System.ReturnColor("StatsBackground_2"))
        end
        draw.DrawText(Improved_Admin_System:ReturnLang("stats_scan"), "Admin_Sys_Font_T1", w /2 + 8, 3, color_white, TEXT_ALIGN_CENTER)
    end

    ipr_DButton_SearchID.DoClick = function()
        local Admin_Sys_Value = ipr_Dtext:GetValue()
        local ipr_Len = string.len(Admin_Sys_Value)
        
        if (string.sub(Admin_Sys_Value, 1, 5) ~= "STEAM") and (ipr_Len > 20 or ipr_Len < 6) then
            LocalPlayer():ChatPrint("Veuillez indiquer un SteamID !")
            print("Veuillez indiquer un SteamID !")
            return
        end

        net.Start("admin_sys:pagemanage")
        net.WriteUInt(2, 4)
        net.WriteString(Admin_Sys_Value)
        net.SendToServer()

        if IsValid(ipr_Dtext) then
            ipr_Dtext:SetText(Improved_Admin_System:ReturnLang("stats_indiq_text"))
        end
    end

    ipr_DButton_GlobalStats:SetPos(195, 105)
    ipr_DButton_GlobalStats:SetSize(120, 25)
    ipr_DButton_GlobalStats:SetText("")
    ipr_DButton_GlobalStats:SetIcon("icon16/database_connect.png")
    ipr_DButton_GlobalStats.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox"))
        
        local ipr_Hover = self:IsHovered()
        if (ipr_Hover) then
           draw.RoundedBox(6, 0, 0, w, 1, Improved_Admin_System.ReturnColor("StatsBackground_2"))
        end
        draw.DrawText("Rafraichir Data", "Admin_Sys_Font_T1", w / 2 + 8, 3, color_white, TEXT_ALIGN_CENTER)
    end
    ipr_DButton_GlobalStats.DoClick = function()
        net.Start("admin_sys:pagemanage")
        net.WriteUInt(3, 4)
        net.SendToServer()

        LocalPlayer():ChatPrint("Les données ont été actualisées !")
    end

    ipr_DButton_PageNext:SetPos(240, 320)
    ipr_DButton_PageNext:SetSize(25, 25)
    ipr_DButton_PageNext:SetText("")
    ipr_DButton_PageNext.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox"))
        
        local ipr_Hover = self:IsHovered()
        if (ipr_Hover) then
           draw.RoundedBox(6, 0, 0, w, 1, Improved_Admin_System.ReturnColor("StatsBackground_2"))
        end
        draw.DrawText(">>", "Admin_Sys_Font_T1", w / 2, 3, color_white, TEXT_ALIGN_CENTER)
    end
    ipr_DButton_PageNext.DoClick = function()
        net.Start("admin_sys:pagemanage")
        net.WriteUInt(1, 4)
        net.WriteUInt(ipr_Stats.Var.SRTCurrent, 20)
        net.SendToServer()
    end

    ipr_DButton_PagePreview:SetPos(105, 320)
    ipr_DButton_PagePreview:SetSize(25, 25)
    ipr_DButton_PagePreview:SetText("")
    ipr_DButton_PagePreview.Paint = function(self, w, h)
        draw.RoundedBox(3, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox"))
        
        local ipr_Hover = self:IsHovered()
        if (ipr_Hover) then
           draw.RoundedBox(6, 0, 0, w, 1, Improved_Admin_System.ReturnColor("StatsBackground_2"))
        end
        draw.DrawText("<<", "Admin_Sys_Font_T1", w / 2, 3, color_white, TEXT_ALIGN_CENTER)
    end
    ipr_DButton_PagePreview.DoClick = function()
        net.Start("admin_sys:pagemanage")
        net.WriteUInt(0, 4)
        net.WriteUInt(ipr_Stats.Var.SRTCurrent, 20)
        net.SendToServer()
    end

    ipr_DButton_Close:SetPos(350, 5)
    ipr_DButton_Close:SetSize(17, 17)
    ipr_DButton_Close:SetImage("icon16/cross.png")
    ipr_DButton_Close.Paint = nil
 
    ipr_DButton_Close.DoClick = function()
        if IsValid(ipr_Stats.Frame.Rating) then
            ipr_Stats.Frame.Rating:Remove()
        end
        if IsValid(ipr_Stats.Frame.Stats) then
            ipr_Stats.Frame.Stats:Remove()
        end

        ipr_Stats.Frame.Rating = {}
        ipr_Stats.Frame.Stats = {}
    end
    ipr_OverrideVgui(tbl, ipr_Stats.Frame.DListView)

    for k, v in pairs(ipr_Stats.Frame.DListView.Columns) do
        ipr_Stats.Frame.DListView.Columns[k].Header:SetTextColor(color_white)
        ipr_Stats.Frame.DListView.Columns[k].Header:SetFont("Admin_Sys_Font_T1")
        ipr_Stats.Frame.DListView.Columns[k].Header.Paint = function(self, w, h) draw.RoundedBox(6, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox")) end
    end

    ipr_Stats.Frame.DListView:GetChildren()[8].btnGrip.Paint = function(self, w, h) draw.RoundedBox(3, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox")) end
    ipr_Stats.Frame.DListView:GetChildren()[8].btnUp.Paint = function(self, w, h) draw.RoundedBox(5, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox")) end
    ipr_Stats.Frame.DListView:GetChildren()[8].btnDown.Paint = function(self, w, h) draw.RoundedBox(5, 0, 0, w, h, Improved_Admin_System.ReturnColor("StatsBox")) end
    ipr_Stats.Frame.DListView:GetChildren()[8].Paint = function() end
    ipr_Stats.Frame.DListView:GetChildren()[8]:SetHideButtons(true)

    ipr_Stats.Frame.DListView.Paint = function() end
end

local function ipr_VLoader()
    if not ipr_Stats.InitList then
        ipr_Stats.Var = {}
        ipr_Stats.Var.Average = {}
        ipr_Stats.Var.Rate = {}
        ipr_Stats.Var.BCache = {}

        ipr_Stats.Frame = {}
        ipr_Stats.Frame.DListView = false
        ipr_Stats.Frame.Rating = false
        ipr_Stats.Frame.Loader = false
        ipr_Stats.Frame.Stats = false
        
        ipr_Stats.InitList = true
    end

    if IsValid(ipr_Stats.Frame.Loader) then
        return
    end
    if not ipr_Stats.Var["Name"] then
        ipr_Stats.Var["Name"] = {}
    end
    if not ipr_Stats.Var.Average then
        ipr_Stats.Var.Average = {}
    end

    local ipr_TCount = net.ReadUInt(8)
    local ipr_Tbl = {}
    
    for i = 1, ipr_TCount do 
        local ipr_steamid = net.ReadUInt64()
        local ipr_strAdmin = net.ReadString()
        local ipr_strUserGrp = net.ReadString()
        local ipr_IntTime = net.ReadUInt(32)
        local ipr_IntTicket = net.ReadUInt(20)
        local ipr_Average = net.ReadFloat()
        
        ipr_Average = math.Round(ipr_Average, 2)
        ipr_Average = (ipr_Average == -1) and "-" or ipr_Average
        
        ipr_Stats.Var.Average[ipr_steamid] = ipr_Average
        ipr_Stats.Var["Name"][ipr_steamid] = ipr_strAdmin

        ipr_Tbl[ipr_steamid] = {}
        ipr_Tbl[ipr_steamid]["Admin"] = ipr_strAdmin
        ipr_Tbl[ipr_steamid]["Grp"] = ipr_strUserGrp
        ipr_Tbl[ipr_steamid]["TimeLine"] = ipr_IntTime
        ipr_Tbl[ipr_steamid]["Ticket"] = ipr_IntTicket
        ipr_Tbl[ipr_steamid]["Average"] = ipr_Average
    end

    local ipr_TMax = net.ReadUInt(20)
    local ipr_PMax = net.ReadUInt(20)
    local ipr_PCurrent = net.ReadUInt(20)

    if IsValid(ipr_Stats.Frame.Stats) then
        ipr_Stats.Frame.DListView:Clear()

        ipr_Stats.Var.SRTMax = ipr_TMax
        ipr_Stats.Var.SRTPMax = ipr_PMax
        ipr_Stats.Var.SRTCurrent = ipr_PCurrent
        ipr_Stats.Var.SRTCount = ipr_TCount

        ipr_OverrideVgui(ipr_Tbl, ipr_Stats.Frame.DListView)
        return
    end

    ipr_Stats.Frame.Loader = vgui.Create("DFrame")
    local ipr_DButton_Close = vgui.Create("DButton", ipr_Stats.Frame.Loader)

    ipr_Stats.Frame.Loader:SetTitle("")
    ipr_Stats.Frame.Loader:SetSize(300, 115)
    ipr_Stats.Frame.Loader:ShowCloseButton(false)
    ipr_Stats.Frame.Loader:SetDraggable(true)
    ipr_Stats.Frame.Loader:Center()
    ipr_Stats.Frame.Loader:MakePopup()

    local ipr_DynamicText = ""
    local ipr_Cur = math.floor(CurTime())
    local ipr_CurEnd = ipr_Cur + 3
    local ipr_SPanel = ipr_CurEnd + 1
    local ipr_MatLoading = Material("materials/icon16/arrow_refresh.png")
    local ipr_TLoading = {
        [ipr_Cur] = "Préparation des logs..",
        [ipr_Cur + 1] = "Chargement des données..",
        [ipr_Cur + 2] = "Données trouvées : (" ..ipr_TMax.. ")",
        [ipr_CurEnd] = "Chargement du panel en cours..",
    }

    local ipr_Blur = Improved_Admin_System.ReturnColor("StatsBlur")

    ipr_Stats.Frame.Loader.Paint = function(self, w, h)
        Improved_Admin_System:Gui_Blur(self, ipr_Blur, 6)

        draw.RoundedBoxEx(5, 0, 0, w, 25, Improved_Admin_System.ReturnColor("StatsBox"), true, true, false, false)
        
        local ipr_TCur = math.floor(CurTime())
        local ipr_Percent = ((ipr_TCur - ipr_Cur) / (ipr_CurEnd - ipr_Cur)) * 100
        ipr_Percent = math.min(math.Round(ipr_Percent), 100)

        draw.RoundedBox(5, 10, 35, w - 20, h / 2 + 15, Improved_Admin_System.ReturnColor("StatsBackground"))
        draw.RoundedBox(1, 1, 25, w, 1, (ipr_TCur >= ipr_CurEnd) and Improved_Admin_System.ReturnColor("StatsBackground_2") or Improved_Admin_System.ReturnColor("StatsBackground_3"))

        local ipr_TblText = ipr_TLoading[ipr_TCur]
        if (ipr_TblText) then
            ipr_DynamicText = ipr_TblText
        end

        draw.DrawText("Status : ", "Admin_Sys_Font_T1", w / 2, 40, color_white, TEXT_ALIGN_CENTER)
        draw.DrawText("Chargement (Veuillez patientez..)", "Admin_Sys_Font_T1", w / 2, 4, color_white, TEXT_ALIGN_CENTER)
        draw.DrawText(ipr_DynamicText, "Admin_Sys_Font_T1", w / 2, h / 2 + 5, color_white, TEXT_ALIGN_CENTER)
        draw.DrawText("(" ..ipr_Percent.. "%)", "Admin_Sys_Font_T1", w / 2, h / 2 + 25, color_white, TEXT_ALIGN_CENTER)

        surface.SetMaterial(ipr_MatLoading)
        surface.SetDrawColor(color_white)
        surface.DrawTexturedRectRotated(13, 12, 16, 16, (ipr_CurEnd > ipr_TCur) and (CurTime() * -180) or 0)
        
        if (ipr_TCur >= ipr_SPanel) then
            if not IsValid(ipr_Stats.Frame.Loader) then
                return 
            end

            ipr_VStats(ipr_Tbl, ipr_TMax, ipr_PMax, ipr_PCurrent)
        end
    end

    ipr_DButton_Close:SetPos(279, 3)
    ipr_DButton_Close:SetSize(19, 19)
    ipr_DButton_Close:SetImage("icon16/cross.png")
    ipr_DButton_Close.Paint = nil

    ipr_DButton_Close.DoClick = function()
        if IsValid(ipr_Stats.Frame.Loader) then
            ipr_Stats.Frame.Loader:Remove()
        end

        ipr_Stats.Frame.Stats = {}
    end
end

net.Receive("admin_sys:statslog", ipr_VLoader)
