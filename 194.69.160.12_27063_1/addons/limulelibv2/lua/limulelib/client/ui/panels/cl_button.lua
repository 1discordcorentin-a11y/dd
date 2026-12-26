-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/panels/cl_button.lua
--[[ LimuleLib v2 — panel : bouton stylisé (LimuleButton, hérite DButton).
     Couleur de fond via btn.BackgroundColor / SetBackgroundColor. ]]

local PANEL = {}

function PANEL:Init()
    self:SetFont("LimuleLib_Font_Subtitle")
    self:SetTextColor(LimuleLib.UI.Colors.Text)
    self:SetHeight(40)

    self.BackgroundColor = LimuleLib.UI.Colors.Button
    self.HoverVal = 0
end

function PANEL:SetBackgroundColor(col)
    self.BackgroundColor = col
end

function PANEL:Paint(w, h)
    local targetCol = self:IsHovered() and LimuleLib.UI.Colors.ButtonHover or self.BackgroundColor
    if self:IsDown() then targetCol = LimuleLib.UI.Colors.Accent end

    self.curColor = self.curColor or self.BackgroundColor
    self.curColor = LimuleLib.UI.LerpColor(self.curColor, targetCol, 15)

    draw.RoundedBox(4, 0, 0, w, h, self.curColor)

    self.hoverAlpha = self.hoverAlpha or 0
    self.hoverAlpha = LimuleLib.UI.Lerp(self.hoverAlpha, self:IsHovered() and 255 or 0, 15)

    if self.hoverAlpha > 1 then
        local a = LimuleLib.UI.Colors.Accent
        surface.SetDrawColor(a.r, a.g, a.b, self.hoverAlpha)
        surface.DrawOutlinedRect(0, 0, w, h, 1)
    end
end

vgui.Register("LimuleButton", PANEL, "DButton")

