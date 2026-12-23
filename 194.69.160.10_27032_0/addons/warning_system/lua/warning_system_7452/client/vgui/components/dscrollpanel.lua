-- oink.industries
-- lua source: addons/warning_system/lua/warning_system_7452/client/vgui/components/dscrollpanel.lua
local PANEL = {}

function PANEL:Init()
    local dvBar = self.VBar

    dvBar:SetHideButtons(true)
    dvBar:SetWide(10)

    function dvBar:Paint()end
    function dvBar.btnGrip:Paint(iW, iH)
        -- draw.RoundedBox(3, 4, 0, 6, iH, color_white)
        draw.RoundedBox(3, 3, 0, iW - 3, iH, self:IsHovered() and WarningSystem7452em.CFG.theme.Main or WarningSystem7452em.CFG.theme.Secondary)
        -- draw.RoundedBox(3, 1, 1, iW - 2, iH - 2, WarningSystem7452em.CFG.theme.Tertiary)
    end

    
    /*
        Edited code from Gigabait
    */
    dvBar.LerpTarget = 0

    function dvBar:AddScroll(dlta)
        local OldScroll = self.LerpTarget or self:GetScroll()
        dlta = dlta * 75
        self.LerpTarget = math.Clamp(self.LerpTarget + dlta, -self.btnGrip:GetTall(), self.CanvasSize + self.btnGrip:GetTall())

        return OldScroll ~= self:GetScroll()
    end

    function dvBar:OnMousePressed(...)
	    local x, y = self:CursorPos()
        local PageSize = self.BarSize

        if ( y > self.btnGrip.y ) then
            self.LerpTarget = self:GetScroll() + PageSize
        else
            self.LerpTarget = self:GetScroll() - PageSize
        end
    end

    dvBar.Think = function(s)
        if s.Dragging then s.LerpTarget = s:GetScroll() return end
        
        local frac = FrameTime() * 5

        if (math.abs(s.LerpTarget - s:GetScroll()) <= (s.CanvasSize / 10)) then
            frac = FrameTime() * 2
        end

        local newpos = Lerp(frac, s:GetScroll(), s.LerpTarget)
        s:SetScroll(math.Clamp(newpos, 0, s.CanvasSize))

        if (s.LerpTarget < 0 and s:GetScroll() <= 0) then
            s.LerpTarget = 0
        elseif (s.LerpTarget > s.CanvasSize and s:GetScroll() >= s.CanvasSize) then
            s.LerpTarget = s.CanvasSize
        end
    end
end

vgui.Register("WarningSystem7452em:DScrollPanel", PANEL, "DScrollPanel")
