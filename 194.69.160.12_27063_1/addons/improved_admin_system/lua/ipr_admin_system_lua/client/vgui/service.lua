-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/vgui/service.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

local ipr_Service = {}

local function ipr_PlayerUpdate(parent)
    for k in pairs(ipr_Service.BCache) do
        if not IsValid(k) then
            continue
        end

        k:Remove()
    end
    ipr_Service.BCache = {}
    ipr_Service.Admins = {Count = 0, CountMax = 0}

    local ipr_Players = player.GetAll()
    local ipr_LocalPlayer = LocalPlayer()
    for i = 1, #ipr_Players do
        local ipr_Player = ipr_Players[i]
        if not IsValid(ipr_Player) then
            continue
        end
        if not Improved_Admin_System:Sys_Check(ipr_Player) then
            continue
        end

        local ipr_AdminsLabel = vgui.Create("DLabel", parent)
        ipr_AdminsLabel:SetSize(275, 50)
        ipr_AdminsLabel:SetPos(12, 60 * (ipr_Service.Admins.CountMax) + 1)
        ipr_AdminsLabel:SetText("")

        local ipr_StateAdminCheck = ipr_Player:AdminStatus()
        local ipr_StateIsConnected = Improved_Admin_System:TextMaxChar(ipr_Player:Nick().. " - " ..team.GetName(ipr_Player:Team()), 25)
        local ipr_Streamer = Improved_Admin_System:ReturnTargetNw(ipr_Player, "Streamer")
        local ipr_StreamerState = (ipr_Streamer) and "ON" or "OFF"

        ipr_AdminsLabel.Paint = function(self,w,h)
            draw.RoundedBox(1, 0, 0, w, h, Color(52,73,94) )

            surface.SetDrawColor(ColorAlpha(color_white, 50))
            surface.DrawOutlinedRect(0, 0, w, h)

            surface.SetDrawColor(ColorAlpha(color_white, 10))
            surface.DrawOutlinedRect(2, 2, w - 4, h - 4)

            draw.RoundedBox(1, 0, 1, 2, h - 2, (ipr_StateAdminCheck) and Color(0, 175, 0, 250) or Color(255, 0, 0, 250))
            draw.DrawText("Streamer " ..ipr_StreamerState, "Admin_Sys_Font_T1", w / 2, 32, (ipr_Streamer) and Color(0, 175, 0, 250) or Color(255, 0, 0, 250), TEXT_ALIGN_CENTER)

            draw.DrawText(ipr_StateIsConnected, "Admin_Sys_Font_T1", w / 2, 3, color_white, TEXT_ALIGN_CENTER)
            draw.DrawText((ipr_StateAdminCheck) and "En Service" or "Hors Service", "Admin_Sys_Font_T1", w/2, 18, (ipr_StateAdminCheck) and Color(0, 175, 0, 250) or Color(255, 0, 0, 250), TEXT_ALIGN_CENTER)
        end
        
        local ipr_Teleport = vgui.Create( "DButton", parent)
        ipr_Teleport:SetSize(21, 21)
        ipr_Teleport:SetPos(ipr_AdminsLabel:GetWide() - 10, 60 * (ipr_Service.Admins.CountMax) + 16)
        ipr_Teleport:SetText("")
        ipr_Teleport:SetIcon("icon16/shield.png")

        ipr_Teleport.Paint = function(self, w, h)
            local ipr_Hover = self:IsHovered()
            if (ipr_Hover) then
                draw.RoundedBox(2, 22, 0, w, h, Color(192, 57, 43, 255))
            end
        end
        ipr_Teleport.DoClick = function()
            if not IsValid(ipr_Player) then
                LocalPlayer():ChatPrint("Le joueur à déconnecté")
                return
            end
            local ipr_DermaMenu = DermaMenu()

            local ipr_TeleportTo = ipr_DermaMenu:AddOption("Téléporter vers " ..ipr_Player:Nick(), function()
                net.Start("admin_sys:teleportreset")
                net.WriteUInt( 3, 4 )
                net.WriteEntity(ipr_Player)
                net.SendToServer()
            end)
            ipr_TeleportTo:SetIcon("icon16/shield.png")

            Improved_Admin_System:OverrideDermaMenu(ipr_DermaMenu)
            ipr_DermaMenu:Open()
        end

        local ipr_PlayerAvater = vgui.Create("AvatarImage", parent)
        ipr_PlayerAvater:SetSize(35, 35)
        ipr_PlayerAvater:SetPos(20, 60 * (ipr_Service.Admins.CountMax) + 10)
        ipr_PlayerAvater:SetPlayer(ipr_Player, 64)

        ipr_Service.Admins.CountMax = ipr_Service.Admins.CountMax + 1
        
        if (ipr_StateAdminCheck) then
            ipr_Service.Admins.Count = ipr_Service.Admins.Count + 1
        end

        ipr_Service.BCache[ipr_AdminsLabel] = {}
        ipr_Service.BCache[ipr_Teleport] = {}
        ipr_Service.BCache[ipr_PlayerAvater] = {}
    end

    parent:PerformLayout()
end

local function ipr_ServiceFunc()
     if not ipr_Service.InitList then
         ipr_Service.Admins = {Count = 0, CountMax = 0}
         ipr_Service.BCache = {}
         ipr_Service.InitList = true
     end
     if IsValid(ipr_Service.FService) then 
         return 
     end
     
     ipr_Service.FService = vgui.Create("DFrame")
     local ipr_Scroll = vgui.Create("DScrollPanel", ipr_Service.FService)
     local ipr_Close = vgui.Create("DImageButton", ipr_Service.FService)

     ipr_Service.FService:SetTitle("")
     ipr_Service.FService:SetSize(300, 350)
     ipr_Service.FService:SetDraggable(true)
     ipr_Service.FService:ShowCloseButton(false)
     ipr_Service.FService:Center()
     ipr_Service.FService:MakePopup()

     local ipr_MatCog = Material("materials/icon16/cog.png")
     local ipr_CurrentDelay = 0
     local ipr_Delay = 5
     local ipr_ManagePos = false 

     ipr_Service.FService.Paint = function(self, w, h)
         Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 150), 8)
        
         draw.RoundedBox( 6, 0, 0, w, 26, Color(52, 73, 94))
         draw.DrawText("Administrateur en service (" ..ipr_Service.Admins.Count.. ")", "Admin_Sys_Font_T1", w / 2, 4, color_white, TEXT_ALIGN_CENTER)

         surface.SetMaterial(ipr_MatCog)
         surface.SetDrawColor(color_white)

         local ipr_CurTime = CurTime()
         local ipr_CurrentEnabled = false

         if (ipr_CurTime > ipr_CurrentDelay) then
            ipr_CurrentEnabled = true
         end

         surface.DrawTexturedRectRotated(w / 2 - 59, 41, 17, 17, (ipr_CurrentEnabled) and 0 or ipr_CurTime * 180)
         draw.DrawText((ipr_CurrentEnabled) and "Update in progress.." or "Refresh dans : " ..math.Round(ipr_CurrentDelay - ipr_CurTime, 1), "Admin_Sys_Font_T3", w / 2 - 45, 33, (ipr_CurrentEnabled) and Improved_Admin_System.ReturnColor("ContextActionPlayerHoverRight") or color_white, TEXT_ALIGN_LEFT)
         draw.DrawText((ipr_Service.Admins.CountMax == 0) and "Aucun Administrateur en ligne" or "", "Admin_Sys_Font_T1", w / 2, 150, color_white, TEXT_ALIGN_CENTER)
     end

     ipr_Scroll:SetSize(295, 270)
     ipr_Scroll:SetPos(1, 65)
 
     local ipr_ScrollVbar = ipr_Scroll:GetVBar()
     ipr_ScrollVbar:SetSize(7, 7)
     ipr_ScrollVbar.Paint = function(self, w, h)
         draw.RoundedBox(6, 0, 0, w, h, ColorAlpha(color_white, 15))
     end
     ipr_ScrollVbar.btnUp.Paint = function(self, w, h)
         draw.RoundedBox(6, 0, 0, w, h, Improved_Admin_System.ReturnColor("TicketScrollBar"))
     end
     ipr_ScrollVbar.btnDown.Paint = function(self, w, h)
         draw.RoundedBox(6, 0, 0, w, h, Improved_Admin_System.ReturnColor("TicketScrollBar"))
     end
     ipr_ScrollVbar.btnGrip.Paint = function(self, w, h)
         draw.RoundedBox(2, 0, 0, w, h, Improved_Admin_System.ReturnColor("TicketScrollBar"))
     end
     ipr_Scroll.Think = function()
        local ipr_CurTime = CurTime()

        if (ipr_CurTime > ipr_CurrentDelay + 1) then
           ipr_ManagePos = false
           ipr_PlayerUpdate(ipr_Scroll)

           ipr_CurrentDelay = ipr_CurTime + ipr_Delay
        end
     end
     ipr_Scroll.PerformLayout = function()
         if not ipr_ManagePos and (ipr_ScrollVbar.Enabled) then 
             for k in pairs(ipr_Service.BCache) do
                 if not IsValid(k) then
                     continue
                 end
 
                 k:SetX(k:GetX() - 5)
             end

             ipr_ManagePos = true
         end
     end
 
     ipr_Close:SetPos(280, 5)
     ipr_Close:SetSize(17, 17)
     ipr_Close:SetImage("icon16/cross.png")
     ipr_Close.Paint = nil

     ipr_Close.DoClick = function()
        if not IsValid(ipr_Service.FService) then
            return
        end
         
        ipr_Service.FService:Remove()
     end
 
     local ipr_StateHide = vgui.Create("DImageButton", ipr_Service.FService)
     ipr_StateHide:SetPos(7,5)
     ipr_StateHide:SetSize(17,17)
     ipr_StateHide:SetImage("icon16/layers.png")
     ipr_StateHide.Paint = nil

     ipr_StateHide.DoClick = function()
        Improved_Admin_System:HidePanel(ipr_StateHide, {ipr_Service.FService})
     end
end

Improved_Admin_System:AddVGui(2, ipr_ServiceFunc)
local ipr_SManage = {}

local function ipr_StateManage()
     if IsValid(ipr_SManage.StatePrimary) then
         return
     end
    
     ipr_SManage.StatePrimary = vgui.Create("DFrame")
     ipr_SManage.StateSecondary = vgui.Create("DFrame")

     local ipr_StateClose = vgui.Create("DImageButton", ipr_SManage.StatePrimary)
     local ipr_StateEnableAdmin = vgui.Create("DButton", ipr_SManage.StatePrimary)
     local ipr_StateEnableCloak = vgui.Create("DButton", ipr_SManage.StatePrimary)
     local ipr_StateEnableGodMod = vgui.Create("DButton", ipr_SManage.StatePrimary)
     local ipr_StateEnableNoClip = vgui.Create("DButton", ipr_SManage.StatePrimary)
     local ipr_StateEnableStreamer = vgui.Create("DButton", ipr_SManage.StatePrimary)
     local ipr_StateHide = vgui.Create("DImageButton", ipr_SManage.StatePrimary)

     ipr_SManage.StatePrimary:SetSize(350, 130)
     ipr_SManage.StatePrimary:SetTitle("")
     ipr_SManage.StatePrimary:ShowCloseButton(false)
     ipr_SManage.StatePrimary:SetDraggable(true)
     ipr_SManage.StatePrimary:Center()
     ipr_SManage.StatePrimary:MakePopup()
     ipr_SManage.StatePrimary.Paint = function(self, w, h)
         Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 150), 5)

         draw.RoundedBoxEx(5, 0, 0, w, 26, Color(52, 73, 94), true, true, false, false)
         draw.DrawText("Admin Configuration" ,"Admin_Sys_Font_T1",w/2 +5, 5, color_white,TEXT_ALIGN_CENTER)
     end
 
     ipr_SManage.StateSecondary:SetTitle("")
     ipr_SManage.StateSecondary:SetPos(0, 0)
     ipr_SManage.StateSecondary:SetSize(330, 25)
     ipr_SManage.StateSecondary:ShowCloseButton(false)
     ipr_SManage.StateSecondary:SetDraggable(false)
     ipr_SManage.StateSecondary:MakePopup()

     local ipr_LocalPlayer = LocalPlayer()
     ipr_SManage.StateSecondary.Paint = function(self, w, h)
         Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 150), 5)

         draw.RoundedBoxEx(5, 0, 0, w, 1, Color(255, 255, 255, 150), true, true, true, true)
         draw.DrawText("Status :" ,"Admin_Sys_Font_T1", 27, 5, color_white, TEXT_ALIGN_CENTER)

         local ipr_StateCloak = ipr_LocalPlayer:GetNoDraw() and (ipr_LocalPlayer:GetRenderMode() == RENDERMODE_TRANSALPHA) and (ipr_LocalPlayer:GetMaterial() == "Models/effects/vol_light001")
         local ipr_StateGod = ipr_LocalPlayer:IsFlagSet(FL_GODMODE)
         local ipr_StateNoClip = (ipr_LocalPlayer:GetMoveType() == MOVETYPE_NOCLIP)

         draw.DrawText(ipr_StateNoClip and "Noclip : ON ✔" or "Noclip : OFF ✘" ,"Admin_Sys_Font_T1",245, 5, ipr_StateNoClip and Color(236, 240, 241) or Color(231, 76, 60),TEXT_ALIGN_LEFT)
         draw.DrawText(ipr_StateCloak and "Cloak : ON ✔" or "Cloak : OFF ✘" ,"Admin_Sys_Font_T1",55, 5, ipr_LocalPlayer:GetNoDraw() and Color(236, 240, 241) or Color(231, 76, 60),TEXT_ALIGN_LEFT)
         draw.DrawText("- " ..((ipr_StateGod and "Godmod : ON ✔") or "Godmod : OFF ✘").. " -" ,"Admin_Sys_Font_T1",135, 5, ipr_StateGod and Color(236, 240, 241) or Color(231, 76, 60),TEXT_ALIGN_LEFT)
     end
     ipr_SManage.StateSecondary.Think = function()
        if not IsValid(ipr_SManage.StatePrimary) then
            return
        end

        local x, y = ipr_SManage.StatePrimary:GetPos()
        ipr_SManage.StateSecondary:SetPos(x + 10, y + 131)
     end

     ipr_StateHide:SetPos(7,4)
     ipr_StateHide:SetSize(17,17)
     ipr_StateHide:SetImage("icon16/layers.png")
     ipr_StateHide.Paint = nil

     ipr_StateHide.DoClick = function()
        Improved_Admin_System:HidePanel(ipr_StateHide, {ipr_SManage.StatePrimary, ipr_SManage.StateSecondary})
     end

     ipr_StateEnableAdmin:SetPos(75, 32)
     ipr_StateEnableAdmin:SetSize(215, 25)
     ipr_StateEnableAdmin:SetText("")
     ipr_StateEnableAdmin:SetIcon("icon16/status_online.png")

     ipr_StateEnableAdmin.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Improved_Admin_System.ReturnColor("ContextButton"))

        local ipr_Status = ipr_LocalPlayer:AdminStatus()
        draw.DrawText(ipr_Status and "Désactiver Mode Admin" or "Activer Mode Admin", "Admin_Sys_Font_T1", w/2, 4, self:IsHovered() and (Improved_Admin_System.ReturnColor("ContextActionPlayerHoverRight") or color_white) or (ipr_Status) and Color(255, 0, 0) or color_white, TEXT_ALIGN_CENTER)
     end
     ipr_StateEnableAdmin.DoClick = function()
         ipr_LocalPlayer:ConCommand(Improved_Admin_System.CommandsName("Mode_Cmd"))
     end

     ipr_StateEnableCloak:SetPos(10, 100)
     ipr_StateEnableCloak:SetSize(100, 25)
     ipr_StateEnableCloak:SetText("")
     ipr_StateEnableCloak:SetIcon("icon16/shape_group.png")

     ipr_StateEnableCloak.Paint = function( self, w, h )
        draw.RoundedBox(8, 0, 0, w, h, Improved_Admin_System.ReturnColor("ContextButton"))
        draw.DrawText("Cloak", "Admin_Sys_Font_T1", w/2 + 5, 4, self:IsHovered() and Improved_Admin_System.ReturnColor("ContextActionPlayerHoverRight") or color_white, TEXT_ALIGN_CENTER )
     end
     ipr_StateEnableCloak.DoClick = function()
        ipr_LocalPlayer:ConCommand(Improved_Admin_System.CommandsName("Mode_AddCmd_Cloak"))
     end
 
     ipr_StateEnableGodMod:SetPos(125, 100)
     ipr_StateEnableGodMod:SetSize(100, 25)
     ipr_StateEnableGodMod:SetText("")
     ipr_StateEnableGodMod:SetIcon("icon16/shield.png")

     ipr_StateEnableGodMod.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Improved_Admin_System.ReturnColor("ContextButton"))
        draw.DrawText("Godmod", "Admin_Sys_Font_T1", w/2 + 5, 4, self:IsHovered() and Improved_Admin_System.ReturnColor("ContextActionPlayerHoverRight") or color_white, TEXT_ALIGN_CENTER)
     end
     ipr_StateEnableGodMod.DoClick = function()
        ipr_LocalPlayer:ConCommand(Improved_Admin_System.CommandsName("Mode_AddCmd_GodMod"))
     end
 
     ipr_StateEnableNoClip:SetPos(240, 100)
     ipr_StateEnableNoClip:SetSize(100, 25)
     ipr_StateEnableNoClip:SetText("")
     ipr_StateEnableNoClip:SetIcon("icon16/brick.png")

     ipr_StateEnableNoClip.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Improved_Admin_System.ReturnColor("ContextButton"))
        draw.DrawText("Noclip", "Admin_Sys_Font_T1", w/2 + 5, 4, self:IsHovered() and Improved_Admin_System.ReturnColor("ContextActionPlayerHoverRight") or color_white, TEXT_ALIGN_CENTER)
     end
     ipr_StateEnableNoClip.DoClick = function()
        ipr_LocalPlayer:ConCommand(Improved_Admin_System.CommandsName("Mode_AddCmd_NoClip"))
     end

     ipr_StateEnableStreamer:SetPos(75, 62)
     ipr_StateEnableStreamer:SetSize(215, 25)
     ipr_StateEnableStreamer:SetText("")
     ipr_StateEnableStreamer:SetIcon("icon16/star.png")

     ipr_StateEnableStreamer.Paint = function(self, w, h)
        draw.RoundedBox(8, 0, 0, w, h, Improved_Admin_System.ReturnColor("ContextButton"))

        local ipr_StreamerState = Improved_Admin_System:ReturnTargetNw(ipr_LocalPlayer, "Streamer")
        draw.DrawText((ipr_StreamerState) and "Désactiver Streamer Mod" or "Activer Streamer Mod", "Admin_Sys_Font_T1", w/2, 4, self:IsHovered() and (Improved_Admin_System.ReturnColor("ContextActionPlayerHoverRight") or color_white) or (ipr_StreamerState) and Color(255, 0, 0) or color_white, TEXT_ALIGN_CENTER)
     end
     ipr_StateEnableStreamer.DoClick = function()
        ipr_LocalPlayer:ConCommand(Improved_Admin_System.CommandsName("StreamMod_Cmd"))
     end
 
     ipr_StateClose:SetPos(330, 5)
     ipr_StateClose:SetSize(17, 17)
     ipr_StateClose:SetImage("icon16/cross.png")
     ipr_StateClose.Paint = nil

     ipr_StateClose.DoClick = function()
         if IsValid(ipr_SManage.StatePrimary) then
             ipr_SManage.StatePrimary:Remove()
         end

         if IsValid(ipr_SManage.StateSecondary) then
             ipr_SManage.StateSecondary:Remove()
         end
     end
end

Improved_Admin_System:AddVGui(0, ipr_StateManage)
