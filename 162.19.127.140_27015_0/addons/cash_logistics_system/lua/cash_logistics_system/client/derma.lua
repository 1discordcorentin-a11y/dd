-- oink.industries
-- lua source: addons/cash_logistics_system/lua/cash_logistics_system/client/derma.lua
local CONFIG = UBS_GLOBAL.Cfg
local LANG = UBS_GLOBAL.Lang

local VGUI = {ConveyorGUI = {}, MissionInfos = {}, Button = {},}

--| Mission
function VGUI.ConveyorGUI:Init()
    self.sCompany = string.upper(LANG["company"])
    self.sDistance = string.upper(LANG["distance"])
    self.sTransfert = string.upper(LANG["transfer"])
    self.sDelay = string.upper(LANG["delay"])
end

function VGUI.ConveyorGUI:DrawLine(l1, l2, x, y, alignL, alignR)
    local f = "UBS.18"
    local l = l1
    local c = CONFIG.Colors[3]
    for i = 1, 2 do
        if (i==2) && (l!=l2) then
            l = l2
            f = "UBS.32"
            y = (y + 24)
            c = CONFIG.Colors[1]
        else
            y = (y-24)
        end

        draw.SimpleText(l, f, x, y, c, alignL, alignR)
    end
end

function VGUI.ConveyorGUI:MissionName(str) self.mName = string.upper(str) end
function VGUI.ConveyorGUI:MissionDelay(int) self.mDelay = string.FormattedTime(int, "%02i:%02i") end
function VGUI.ConveyorGUI:MissionTransfer(int) self.mReward = DarkRP.formatMoney(int) end
function VGUI.ConveyorGUI:MissionDistance(int) self.mDistance = string.Comma(math.floor(int/60)).."m" end

function VGUI.ConveyorGUI:Paint(w, h)
    surface.SetDrawColor(ColorAlpha(CONFIG.Colors[1], 20))
    surface.DrawRect(0, 0, w, (h*.02))
    surface.DrawRect(0, (h*.98), w, (h*.02))

    if self.mName then self:DrawLine(self.sCompany, self.mName, (w*.5), (h*.33), 1, 1) end
    if self.mDistance then self:DrawLine(self.sDistance, self.mDistance, 0, (h*.8), 0, 1) end
    if self.mDelay then self:DrawLine(self.sDelay, self.mDelay, w, (h*.8), 2, 1) end
    if self.mReward then self:DrawLine(self.sTransfert, self.mReward, (w*.5), (h*.8), 1, 1) end
end

vgui.Register("UBS_Mission", VGUI.ConveyorGUI, "DPanel")

--| Mission infos

function VGUI.MissionInfos:Init()
    self.title = ""
end

function VGUI.MissionInfos:SetMissionTitle(str) self.title = str end

function VGUI.MissionInfos:Paint(w, h)
    surface.SetDrawColor(CONFIG.Colors[4])
    surface.DrawRect(0, 0, w, h)
    surface.DrawOutlinedRect(0, 0, w, (h*.09))

    surface.SetDrawColor(CONFIG.Colors[2])
    surface.DrawRect(0, 0, w, (h*.26))

    draw.SimpleText(self.title, "UBS.Big", (w*.5), (h*.12), CONFIG.Colors[1], 1, 1)
    draw.SimpleText(string.upper(LANG["timeLeft"]), "UBS.Small", (w*.5), (h*.45), CONFIG.Colors[1], 1, 4)
    draw.SimpleText(string.upper(LANG["transfer"]), "UBS.Small", (w*.5), (h*.8), CONFIG.Colors[1], 1, 4)
end                                                                                                                                                                                                                                                                                                             -- 76561198134892259

vgui.Register("UBS_MissionInfos", VGUI.MissionInfos, "DPanel")

--| Button

function VGUI.Button:Init()
    self:SetFont("UBS.24")
    self:SetTextColor(CONFIG.Colors[1])

    self.Col = self.Col || CONFIG.Colors[2]
    self.BgColor = self.BgColor || CONFIG.Colors[2]

    self.BgEnabled = true

    self.iconPath = nil

    self.iconCol = CONFIG.Colors[3]
    self.iconScale = .54
    self.lerpClick = 0
    self.hoverAlpha = 200

    self:SetContentAlignment(4)
end

function VGUI.Button:PerformLayout()
    if !self.iconPath then
        self:SetContentAlignment(5)
    else
        self:SetTextInset(self:GetTall()*1.25, 0)
    end
end

function VGUI.Button:ClickAnim()
    self.lerpClick = 180
end

function VGUI.Button:SetHoverAlpha(alpha) self.hoverAlpha = alpha end

function VGUI.Button:SetButtonIcon(material) self.iconPath = material end

function VGUI.Button:SetInvertedIcon(bool) self.invertedIcon = bool end
function VGUI.Button:SetLerp(bool) if bool then self.LerpCenter = 0 end end

function VGUI.Button:Paint(w, h)
    if self.Col && self.BgEnabled then
        self.Col = self.Hovered && self.BgColor || ColorAlpha(self.BgColor, self.hoverAlpha)


        if !self.LerpCenter then
            surface.SetDrawColor(self.Col)
            surface.DrawRect(0, 0, w, h)
        end
    end

    if self.LerpCenter then
        self.LerpCenter = (self.Hovered && Lerp(RealFrameTime()*16, self.LerpCenter, (w*.5))) || Lerp(RealFrameTime()*10, self.LerpCenter, 0)
        surface.SetDrawColor(self.BgColor)
        surface.DrawRect((w*.5), 0, -self.LerpCenter, h)
        surface.DrawRect((w*.5), 0, self.LerpCenter, h)
    end

    if self.iconPath then
        if self:IsDown() && self.Hovered then
            self.iconScale = .64
        else
            self.iconScale = .54
        end

        surface.SetMaterial(self.iconPath)

        if !self.icoX then
            self.icoX = string.len(self:GetText()) < 1 && (w*.5) || (h*.5)
        end

        self.rot = self.rot || 0

        if self.invertedIcon then
            self.rot = 180
        end

        if self.lerpClick > 1 then
            self.lerpClick = Lerp(RealFrameTime()*6, self.lerpClick, 0)

            surface.SetDrawColor(ColorAlpha(self.iconCol, (self.lerpClick*.5)))
            surface.DrawTexturedRectRotated(self.icoX, (h*.5), (h*self.lerpClick/140), (h*self.lerpClick/140), self.rot)
        end

        surface.SetDrawColor(self.iconCol)
        
        surface.DrawTexturedRectRotated(self.icoX, (h*.5), (h*self.iconScale), (h*self.iconScale), self.rot)

        if self.icoX == (h*.5) then
            surface.DrawLine(h, (h*.25), h, (h*.75))
        end
    end
end

vgui.Register("UBS_Button", VGUI.Button, "DButton")
