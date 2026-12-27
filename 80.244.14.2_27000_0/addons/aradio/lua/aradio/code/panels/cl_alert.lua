-- oink.industries
-- lua source: addons/aradio/lua/aradio/code/panels/cl_alert.lua
local PANEL = {}

function PANEL:Init()
    local main = self

    local parent = self:GetParent()
    self:SetSize(parent:GetSize())
    self:SetPos(0, parent:GetTall())
    self:MoveTo(0, 0, 0.5, 0, 0.5)

    local alert_logo = vgui.Create("DLabel", self)
    alert_logo:SetText("\"")
    alert_logo:Dock(TOP)
    alert_logo:SetFont("aradio_SVG_70")
    alert_logo:DockMargin(0, parent:GetTall()*0.125, 0, 0)
    alert_logo:SetTall(select(2, alert_logo:GetTextSize()))
    alert_logo:SetContentAlignment(5)
    alert_logo:SetTextColor(color_white)

    local unauthText = vgui.Create("DLabel", self)
    unauthText:SetText(aradio.L("UnauthAction"))
    unauthText:Dock(TOP)
    unauthText:SetFont("aradio_Roboto_60")
    unauthText:SetTall(select(2, unauthText:GetTextSize()))
    unauthText:SetContentAlignment(5)
    unauthText:SetTextColor(color_white)

    local subText = vgui.Create("DLabel", self)
    subText:Dock(TOP)
    subText:SetFont("aradio_Roboto_30")
    subText:SetTall(select(2, subText:GetTextSize()))
    subText:SetContentAlignment(2)
    subText:SetTextColor(aradio.Colors.Text180)
    self.subtxt = subText

    local quit = vgui.Create("DButton", self)
    quit:SetText(aradio.L("Understood"))
    quit:Dock(BOTTOM)
    quit:SetFont("aradio_Roboto_30")
    quit:DockMargin(0, 0, 0, self:GetTall()*0.05)
    quit:aradio_AlphaHover()
    quit:SetTall(select(2, quit:GetTextSize()))
    quit:SetPaintBackground(false)

    function quit:DoClick()
        main:MoveTo(0, main:GetTall(), 0.5, 0, 0.5, function()
            main:Remove()
        end)
    end

    self:aradio_RemoveCursor()
end

function PANEL:Paint(w, h)
    surface.SetDrawColor(aradio.Colors.Blue)
    surface.DrawRect(0, 0, w, h)
end

function PANEL:SetText(str)
    self.subtxt:SetText(str)
end

vgui.Register("aradioAlert", PANEL, "DPanel")
