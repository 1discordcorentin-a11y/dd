-- oink.industries
-- lua source: addons/limulelibv2/lua/limulelib/client/ui/panels/cl_scrollpanel.lua
--[[ LimuleLib v2 — panel : scroll lissé (LimuleScrollPanel, hérite DScrollPanel).
     Barre de défilement redessinée + scroll molette interpolé. ]]

local PANEL = {}

function PANEL:Init()
    local vbar = self:GetVBar()

    vbar.btnUp:SetVisible(false)
    vbar.btnDown:SetVisible(false)

    vbar.PerformLayout = function(s)
        local Wide = s:GetWide()
        local Scroll = s:GetScroll() / s.CanvasSize
        local BarSize = math.max(s:BarScale() * s:GetTall(), LimuleLib.UI.ScaleH(10))
        local Track = s:GetTall() - BarSize + 1

        Scroll = Scroll * Track

        s.btnGrip:SetPos(0, Scroll)
        s.btnGrip:SetSize(Wide, BarSize)

        s.btnUp:SetSize(0, 0)
        s.btnDown:SetSize(0, 0)
    end

    vbar:DockMargin(0, LimuleLib.UI.ScaleH(5), 0, LimuleLib.UI.ScaleH(5))

    vbar.Paint = function() end

    vbar.btnGrip.Paint = function(s, w, h)
        local targetColor = s:IsHovered() and LimuleLib.UI.Colors.Accent or LimuleLib.UI.Colors.Panel
        s.curColor = s.curColor or LimuleLib.UI.Colors.Panel
        s.curColor = LimuleLib.UI.LerpColor(s.curColor, targetColor, 10)

        draw.RoundedBox(LimuleLib.UI.ScaleH(4), LimuleLib.UI.ScaleW(4), 0, w - LimuleLib.UI.ScaleW(8), h, s.curColor)
    end
end

function PANEL:OnMouseWheeled(delta)
    if not self.TargetScroll then self.TargetScroll = self:GetVBar():GetScroll() end
    self.TargetScroll = math.Clamp(self.TargetScroll + delta * -100, 0, self:GetCanvas():GetTall() - self:GetTall())
    return true
end

function PANEL:Think()
    local vbar = self:GetVBar()

    if vbar.btnGrip.Depressed then
        self.TargetScroll = vbar:GetScroll()
    elseif self.TargetScroll then
        local cur = vbar:GetScroll()
        if math.abs(cur - self.TargetScroll) < 0.1 then
            vbar:SetScroll(self.TargetScroll)
        else
            vbar:SetScroll(LimuleLib.UI.Lerp(cur, self.TargetScroll, 10))
        end
    end
end

function PANEL:Paint(w, h)
end

vgui.Register("LimuleScrollPanel", PANEL, "DScrollPanel")

