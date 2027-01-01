-- oink.industries
-- lua source: addons/slawer_elections/lua/slawer_elections/client/vgui/elements/dbutton.lua
local PANEL = {}

AccessorFunc(PANEL, "cBackground", "BackgroundColor")
AccessorFunc(PANEL, "iRoundness", "Roundness")

function PANEL:Init()
    self:SetText("")
    self:SetFont("Slawer.Elections:B22")
    self:SetTextColor(color_white)

    self:SetBackgroundColor(Slawer.Elections.CFG.Colors.Blue)
    self:SetRoundness(8)

    self.sText = ""

    function self:SetText(sText)
        self.sText = sText
    end
end

function PANEL:Paint(iW, iH)
    draw.RoundedBox(self:GetRoundness(), 0, 0, iW, iH, self:GetBackgroundColor())

    draw.SimpleText(self.sText, self:GetFont(), iW * .5, iH * .5, self:GetTextColor(), 1, 1)
end

vgui.Register("Slawer.Elections:DButton", PANEL, "DButton")
