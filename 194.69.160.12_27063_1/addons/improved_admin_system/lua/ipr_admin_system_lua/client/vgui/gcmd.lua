-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/vgui/gcmd.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

local ipr_Commands = {}

local function Admin_Sys_General_Cmd()
    if not ipr_Commands.InitList then
        ipr_Commands.BCache = {}
        ipr_Commands.InitList = true
    end
    if IsValid(ipr_Commands.General) then
        return
    end
    for k in pairs(ipr_Commands.BCache) do
        if not IsValid(k) then
            continue
        end

        k:Remove()
    end

    ipr_Commands.General = vgui.Create("DFrame")
    ipr_Commands.BCache = {}
    
    local ipr_StateHide = vgui.Create("DImageButton", ipr_Commands.General)
    local ipr_Close = vgui.Create("DImageButton", ipr_Commands.General)

    ipr_Commands.General:SetTitle("")
    ipr_Commands.General:SetSize(430, 300)
    ipr_Commands.General:ShowCloseButton(false)
    ipr_Commands.General:Center()
    ipr_Commands.General:MakePopup()

    ipr_Commands.General:SetAlpha(0)
    ipr_Commands.General:AlphaTo(255, 0.5, 0)

    ipr_Commands.General.Paint = function(self, w, h)
        Improved_Admin_System:Gui_Blur(self, ColorAlpha(color_black, 170), 8)

        draw.RoundedBox(6, 0, 0, w, 26, Improved_Admin_System.ReturnColor("CmdGeneralColor"))
        draw.DrawText(Improved_Admin_System:ReturnLang("general_cmd"), "Admin_Sys_Font_T1", w/2, 5, Improved_Admin_System.ReturnColor("CmdGeneralColorTitle"), TEXT_ALIGN_CENTER)

        local Admin_Sys_Abs = math.abs(math.sin(CurTime() * 1.5) * 170)
        draw.DrawText("v" ..Improved_Admin_System.Version.. " by Nayte", "Admin_Sys_Font_T1", w-5,h - 18, Color(Admin_Sys_Abs, Admin_Sys_Abs, Admin_Sys_Abs, Admin_Sys_Abs), TEXT_ALIGN_RIGHT)
    end

    local ipr_ScrollBar = vgui.Create("DScrollPanel", ipr_Commands.General)
    ipr_ScrollBar:SetSize(423, 240)
    ipr_ScrollBar:SetPos(5, 35)
    local ipr_ScrollVbar = ipr_ScrollBar:GetVBar()
    ipr_ScrollVbar:SetSize(7, 7)
    ipr_ScrollVbar.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, ColorAlpha(color_white, 15))
    end
    ipr_ScrollVbar.btnUp.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Improved_Admin_System.ReturnColor("TicketScrollUp"))
    end
    ipr_ScrollVbar.btnDown.Paint = function(self, w, h)
        draw.RoundedBox(6, 0, 0, w, h, Improved_Admin_System.ReturnColor("TicketScrollDown"))
    end
    ipr_ScrollVbar.btnGrip.Paint = function(self, w, h)
        draw.RoundedBox(2, 0, 0, w, h, Improved_Admin_System.ReturnColor("TicketScrollBar"))
    end

    local function ipr_AnimQuad(fraction, beginning, change)
        return change * (fraction^2) + beginning
    end

    local ipr_CountWideMax = 3
    local ipr_CountHeight = 0
    local ipr_CountWide = 0
    local ipr_GenerateButton = Improved_Admin_System:CmdTbl()

    for i = 1, #ipr_GenerateButton do
        local ipr_ButtonCommand = vgui.Create("DButton", ipr_ScrollBar)

        ipr_ButtonCommand:SetSize(0, 0)
        ipr_ButtonCommand:SetText("")
        ipr_ButtonCommand:SetIcon(ipr_GenerateButton[i].Icon)

        ipr_ButtonCommand.Wide = (ipr_CountWide * 140) + 5
        ipr_ButtonCommand.Height = (ipr_CountHeight * 45) + 1

        local anim = Derma_Anim("ipr_ButtonAnimation", ipr_ButtonCommand, function(pnl, anim, delta, data)
            local ipr_Wide = pnl.Wide
            if (ipr_ScrollVbar.Enabled) then
                ipr_Wide = ipr_Wide - 5
            end

            pnl:SetPos(ipr_AnimQuad(delta, 0, ipr_Wide), ipr_AnimQuad(delta, 0, pnl.Height))
            pnl:SetSize(ipr_AnimQuad(delta, 0, 130), ipr_AnimQuad(delta, 0, 25))
        end)
        anim:Start(1)

        ipr_ButtonCommand.Think = function(self)
            if (anim:Active()) then
                anim:Run()
            end
        end

        local ipr_ColorText = Improved_Admin_System.ReturnColor("StatsBackground_2")
        ipr_ButtonCommand.Paint = function(self, w, h)
            draw.RoundedBox(6, 0, 0, w, h, Color(52, 73, 94))

            local ipr_Hover = self:IsHovered()
            if (ipr_Hover) then
                draw.RoundedBox(5, 1, 0, w - 2, 1, ipr_ColorText)
            end

            draw.DrawText(ipr_GenerateButton[i].Name, "Admin_Sys_Font_T3", w / 2 + 8, 5, (ipr_Hover) and ipr_ColorText or color_white, TEXT_ALIGN_CENTER )
        end

        local ipr_BlackListCmds = {
            ["none"] = true,
            ["wip"] = true,
        }

        ipr_ButtonCommand.DoClick = function()
            local ipr_Cmds = ipr_GenerateButton[i].Commands
            if (ipr_BlackListCmds[ipr_GenerateButton[i].Commands]) then
                LocalPlayer():PrintMessage(HUD_PRINTTALK, Improved_Admin_System:ReturnLang("general_cmd_available"))
                return
            end

            LocalPlayer():ConCommand(ipr_GenerateButton[i].Commands)
            ipr_Commands.General:Remove()
        end

        ipr_CountWide = ipr_CountWide + 1

        if (ipr_CountWide >= ipr_CountWideMax) then
            ipr_CountHeight = ipr_CountHeight + 1
            ipr_CountWide = 0
        end

        ipr_Commands.BCache[ipr_ButtonCommand] = {}
    end

    ipr_Close:SetPos(ipr_Commands.General:GetWide() - 20, 5)
    ipr_Close:SetSize(17,17)
    ipr_Close:SetImage("icon16/cross.png")
    ipr_Close.Paint = nil
    
    ipr_Close.DoClick = function()
        if not IsValid(ipr_Commands.General) then
            return
        end

        ipr_Commands.General:Remove()
    end

    ipr_StateHide:SetPos(7,5)
    ipr_StateHide:SetSize(17,17)
    ipr_StateHide:SetImage("icon16/layers.png")
    ipr_StateHide.Paint = nil
    
    ipr_StateHide.DoClick = function()
        Improved_Admin_System:HidePanel(ipr_StateHide, {ipr_Commands.General})
    end
end

Improved_Admin_System:AddVGui(1, Admin_Sys_General_Cmd)
