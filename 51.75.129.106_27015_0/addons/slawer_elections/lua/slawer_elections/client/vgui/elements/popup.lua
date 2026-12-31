-- oink.industries
-- lua source: addons/slawer_elections/lua/slawer_elections/client/vgui/elements/popup.lua
local xIcon = Material("materials/slawer/elections/elections.png", "noclamp smooth")

local PANEL = {}

function PANEL:Init()
    local iW, iH = ScrH() * 0.05, ScrH() * 0.05

    self:SetText("")

    self:SetSize(iW, iH)
    self:SetPos(ScrW() * 0.5 - iW * 0.5, -iH)
    if LPMaire then
        self:SetVisible(false) -- Position et visibilite gerees par le bandeau municipal.
    else
        self:MoveTo(ScrW() * 0.5 - iW * 0.5, iH * 1.1, 0.25)
    end

    timer.Create("Slawer.Elections:CheckPopupValidity", 3, 0, function()
        if not IsValid(self) then
            timer.Remove("Slawer.Elections:CheckPopupValidity")
        end
        
        if GetGlobalInt("Slawer.Elections:CurrentState") == 0 then
            return Slawer.Elections:ClosePopup()
        end
    end)
end

function PANEL:Paint(iW, iH)
    draw.RoundedBox(16, 0, 0, iW, iH, Slawer.Elections.CFG.Colors.Primary)
    draw.RoundedBox(16, 2, 2, iW - 4, iH - 4, Slawer.Elections.CFG.Colors.Secondary)

    surface.SetDrawColor(color_white)
    surface.SetMaterial(xIcon)
    surface.DrawTexturedRect(iW * 0.5 - iH * 0.3, iH * 0.5 - iH * 0.3, iH * 0.6, iH * 0.6)
end

function PANEL:DoClick()
    Slawer.Elections:NetStart("open_from_menu")
end

vgui.Register("Slawer.Elections:Popup", PANEL, "DButton")

