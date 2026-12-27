-- oink.industries
-- lua source: addons/aradio/lua/aradio/code/panels/cl_skeleton.lua
local PANEL = {}

function PANEL:Init()
    local main = self
    self.isRadioContainer = true
    self:SetSize(640, 256)
    self:SetPaintedManually(true)

    local blueBar = vgui.Create("DPanel", self)
    blueBar:Dock(BOTTOM)
    blueBar:SetTall(self:GetTall()*0.024)

    local cpyBlue = aradio.Colors.Blue
    function blueBar:Paint(w, h)
        surface.SetDrawColor(cpyBlue)
        surface.DrawRect(0, 0, w, h)
    end

    local lp = LocalPlayer()
    if aradio.Config.RadioGroups[lp.aradioChannelID] and aradio.Config.RadioGroups[lp.aradioChannelID].clr and type(aradio.Config.RadioGroups[lp.aradioChannelID].clr) == "Color" then
        cpyBlue = aradio.Config.RadioGroups[lp.aradioChannelID].clr
    end

    local container = vgui.Create("DPanel", self)
    container:SetPaintBackground(false)
    container:Dock(FILL)
    self.main = container

    local back = vgui.Create("DButton", self)
    back:SetPaintBackground(false)
    back:SetText("9")
    back:SetFont("aradio_SVG_30")
    back:Dock(LEFT)
    back:SetVisible(false)
    back:SetPaintBackground(false)
    back:aradio_AlphaHover()

    function back:DoClick()
        main:MoveTo(main:GetWide(), 0, 0.75, 0, 0.5, function()
            main:Remove()
        end)
    end

    self:aradio_RemoveCursor()
    self.back = back
end

local clrBg = aradio.Colors.Bg

function PANEL:Paint(w, h)
    surface.SetDrawColor(clrBg)
    surface.DrawRect(0, 0, w, h)

    if aradio.noSignal then
        draw.DrawText("s", "aradio_SVG_30", w*0.05, h*0.8, Color(255, 0, 0, math.abs(math.sin(CurTime()*1.5))*200), 1, 1)
    end
end

function PANEL:ToggleBack(b)
    self.back:SetWide(b and self:GetWide()*0.1 or 0)
    self.back:SetVisible(b)
end

local clrBg2 = aradio.Colors.Blue
function PANEL:aradio_Alert(str)
    if !str then
        print("[ARadio] Invalid language : " .. str)
        return
    end

    if self.alarmPanel and IsValid(self.alarmPanel) then return end

    local lp = LocalPlayer()

    self.alarmPanel = vgui.Create("aradioAlert", self)
    self.alarmPanel:SetText(aradio.Lang[str] and aradio.L(str) or str )

    local clr = (aradio.Config.RadioGroups[lp.aradioChannelID] and aradio.Config.RadioGroups[lp.aradioChannelID].clr and 
        type(aradio.Config.RadioGroups[lp.aradioChannelID].clr) == "Color") and aradio.Config.RadioGroups[lp.aradioChannelID].clr or clrBg2

    function self.alarmPanel:Paint(w, h)
        surface.SetDrawColor(clr)
        surface.DrawRect(0, 0, w, h)
    end
end

vgui.Register("aradioSkeleton", PANEL, "DPanel")
