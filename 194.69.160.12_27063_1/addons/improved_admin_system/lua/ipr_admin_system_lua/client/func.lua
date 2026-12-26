-- oink.industries
-- lua source: addons/improved_admin_system/lua/ipr_admin_system_lua/client/func.lua
// SCRIPT BY Inj3
// https://steamcommunity.com/id/Inj3/

function Improved_Admin_System:HidePanel(parent, tbl)
    parent:SetImage("icon16/monitor.png")

    for i = 1, #tbl do
        local ipr_Frame = tbl[i]
        if not IsValid(ipr_Frame) then
            continue
        end

        ipr_Frame:SetAlpha(50)
        ipr_Frame:SetMouseInputEnabled(false)
        ipr_Frame:SetKeyboardInputEnabled(false)
    end
    gui.EnableScreenClicker(false)

    timer.Simple(1, function()
        if not IsValid(parent) then
            return
        end

        for i = 1, #tbl do
            local ipr_Frame_ = tbl[i]
            if not IsValid(ipr_Frame_) then
                continue
            end

            local ipr_HideFrame = vgui.Create("DFrame")
            ipr_HideFrame:SetSize(ipr_Frame_:GetWide(), ipr_Frame_:GetTall())
            ipr_HideFrame:SetPos(ipr_Frame_:GetX(), ipr_Frame_:GetY())
            ipr_HideFrame:SetTitle("")
            ipr_HideFrame:SetMouseInputEnabled(true)
            ipr_HideFrame:ShowCloseButton(false)
            ipr_HideFrame.Paint = function(self, w, h) end

            ipr_HideFrame.Think = function()
                local ipr_Hover = ipr_HideFrame:IsHovered()
                if (ipr_Hover) then
                    if IsValid(parent) then
                        parent:SetImage("icon16/layers.png")

                        for i = 1, #tbl do
                            local ipr_FrameThink = tbl[i]
                            if not IsValid(ipr_FrameThink) then
                                continue
                            end

                            ipr_FrameThink:SetAlpha(255)
                            ipr_FrameThink:SetMouseInputEnabled(true)
                            ipr_FrameThink:SetKeyboardInputEnabled(true)
                        end

                        gui.EnableScreenClicker(true)
                    end

                    if IsValid(ipr_HideFrame) then
                    ipr_HideFrame:Remove()
                    end
                end
            end
        end
    end)
end

local ipr_OverrideDermaMenu_Mat = Material("icon16/resultset_next.png", "noclamp smooth")

function Improved_Admin_System:OverrideDermaMenu(panel)
    if not IsValid(panel) then
        return
    end

    local ipr_Doption = panel:GetCanvas()
    if not ipr_Doption then
        return
    end

    ipr_Doption = ipr_Doption:GetChildren()
    for i = 1, #ipr_Doption do
        local ipr_NameSubOption = ipr_Doption[i]:GetName()
        if (ipr_NameSubOption ~= "DMenuOption") then
            continue
        end
        ipr_Doption[i].IsOverrideDerma = true

        ipr_Doption[i].Paint = function(self, w, h)
            local ipr_Hover = self:IsHovered()
            self:SetTextColor((ipr_Hover) and Improved_Admin_System.ReturnColor("StatsBackground_2") or color_white)
            
            draw.RoundedBox(1, 0, 0, w, h, Improved_Admin_System.ReturnColor("ContextButton"))
        end
        ipr_Doption[i]:SetFont("Admin_Sys_Font_T1")

        if IsValid(ipr_Doption[i].SubMenuArrow) then
            ipr_Doption[i].SubMenuArrow.Paint = function(self, w, h)
                surface.SetMaterial(ipr_OverrideDermaMenu_Mat)
                surface.SetDrawColor(color_white)
                surface.DrawTexturedRect(w - 12, 1, 14, 14)
            end
        end

        local ipr_DoptionSub = ipr_Doption[i]:GetChildren()
        for i = 1, #ipr_DoptionSub do
            local ipr_Name = ipr_DoptionSub[i]:GetName()
            if (ipr_Name ~= "DMenu") then
                continue
            end

            Improved_Admin_System:OverrideDermaMenu(ipr_DoptionSub[i])
        end
    end
end

function Improved_Admin_System:TextMaxChar(text, max)
    return (#text > max) and text:sub(1, max).. ".." or text
end

function Improved_Admin_System:DrawTextOutlined(text, font, x, y, colour, xalign, outlinewidth, outlinecolour)
    local ipr_Seq = 2
    for i = 1, ipr_Seq do
        local ipr_width = (i == 1) and outlinewidth or -outlinewidth
        draw.DrawText(text, font, x + ipr_width, y, outlinecolour, xalign)
    end
    for i = 1, ipr_Seq do
        local ipr_Height = (i == 1) and outlinewidth or -outlinewidth
        draw.DrawText(text, font, x, y + ipr_Height, outlinecolour, xalign)
    end

	return draw.DrawText(text, font, x, y, colour, xalign)
end

function Improved_Admin_System:PlayerJobCount(grp)
    local ipr_Players = player.GetAll()
    local ipr_PlayersCount = 0

    for i = 1, #ipr_Players do
        local ipr_Player = ipr_Players[i]

        local ipr_Team = team.GetName(ipr_Player:Team())
        if (grp[ipr_Team]) then
            ipr_PlayersCount = ipr_PlayersCount + 1
        end
    end

    return ipr_PlayersCount
end

function Improved_Admin_System:TimeLine(time)
    local ipr_Lang = (Improved_Admin_System.Mode_Lang ~= "FR")
    if (ipr_Lang) then
        return time
    end

    local ipr_TimeStamp = {}
    ipr_TimeStamp["day"] = "jour"
    ipr_TimeStamp["year"] = "année"
    ipr_TimeStamp["week"] = "semaine"
    ipr_TimeStamp["hour"] = "heure"
    ipr_TimeStamp["second"] = "seconde"

    for en, fr in pairs(ipr_TimeStamp) do
        if (string.find(time, en)) then
            return string.Replace(time, en, fr)
        end
    end

    return time
end

local ipr_Dot = {}
ipr_Dot.SpeedMax = 1
ipr_Dot.MaxDot = 3
ipr_Dot.String = "."

function Improved_Admin_System:CreateDot(parent)
    if not parent.Dot then
        parent.Dot = {SMax = 0, SCur = 0}
    end

    local ipr_CurTime = CurTime()
    if (ipr_CurTime > parent.Dot.SCur) then
        parent.Dot.SMax = (parent.Dot.SMax >= ipr_Dot.MaxDot) and 0 or parent.Dot.SMax + 1
        parent.Dot.SCur = ipr_CurTime + math.random(ipr_Dot.SpeedMax / 2, ipr_Dot.SpeedMax)
    end

    local ipr_TDot = ""
    for i = 1, parent.Dot.SMax do
        ipr_TDot = ipr_TDot.. ipr_Dot.String
    end

    return ipr_TDot
end

local ipr_Blur = Material("pp/blurscreen")

function Improved_Admin_System:Gui_Blur(frame, colors, border)
    surface.SetDrawColor(color_white)
    surface.SetMaterial(ipr_Blur)

    local ipr_Posx, ipr_Posy = frame:LocalToScreen(0, 0)
    ipr_Blur:SetFloat("$blur", 1.5)
    ipr_Blur:Recompute()

    render.UpdateScreenEffectTexture()
    surface.DrawTexturedRect(ipr_Posx * -1, ipr_Posy * -1, Improved_Admin_System:ScreenWide(), Improved_Admin_System:ScreenHeight())

    local ipr_VguiWide = frame:GetWide()
    local ipr_VguiHeight = frame:GetTall()

    draw.RoundedBoxEx(border, 0, 0, ipr_VguiWide, ipr_VguiHeight, colors, true, true, true, true)
end

local ipr_BaseScreen = {}
ipr_BaseScreen.Wide = 1920
ipr_BaseScreen.Height = 1080

function ipr_BaseW(w)
    return Improved_Admin_System:ScreenWide() / (ipr_BaseScreen.Wide / w)
end
  
function ipr_BaseH(h)
    return Improved_Admin_System:ScreenHeight() / (ipr_BaseScreen.Height / h)
end

local function ipr_CreateFont()
    local ipr_FontList = {
        {Name = "Admin_Sys_Font_T1", Font = "Rajdhani Bold", Size = 18, Weight = 300}, 
        {Name = "Admin_Sys_Font_T2", Font = "Rajdhani Bold", Size = 15, Weight = 300}, 
        {Name = "Admin_Sys_Font_T3", Font = "Rajdhani Bold", Size = 17, Weight = 100}, 
        {Name = "Admin_Sys_Font_T4", Font = "Rajdhani Medium", Size = 22, Weight = 1}, 
        {Name = "Admin_Sys_Font_T6", Font = "Rajdhani Medium", Size = 18, Weight = 1},
    }

    for i = 1, #ipr_FontList do
        local ipr_Font = ipr_FontList[i]

        surface.CreateFont(ipr_Font.Name, {
            font = ipr_Font.Font,
            size = ipr_Font.Size,
            weight = ipr_Font.Weight,
            antialias = true
        })
    end
end

ipr_CreateFont()
