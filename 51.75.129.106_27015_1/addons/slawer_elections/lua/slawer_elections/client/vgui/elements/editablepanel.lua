-- oink.industries
-- lua source: addons/slawer_elections/lua/slawer_elections/client/vgui/elements/editablepanel.lua
local PANEL = {}

function PANEL:Init()
    self:MakePopup()

    self:SetAlpha(0)
    self:AlphaTo(255, .2)

    self.sTitle = ""
    self.startTime = SysTime()

    self.dClose = vgui.Create("DButton", self)
    self.dClose:SetSize(30, 30)
    self.dClose:SetText("")
    function self.dClose:Paint(iW, iH)
        draw.SimpleText("✕", "Slawer.Elections:A:M25", iW * 0.5, iH * 0.5, color_white, 1, 1)
    end
    function self.dClose:DoClick()
        if IsValid(self:GetParent()) then
            self:GetParent():Delete()
        end
    end
end

function PANEL:Delete()
    self:AlphaTo(0, .2, 0, function()
        if IsValid(self) then
            self:Remove()
            gui.EnableScreenClicker(false)
        end
    end)
end

function PANEL:SetTitle(sTitle)
    self.sTitle = sTitle
end

function PANEL:SetTitleYOffset(iOffset)
    self.iTitleYOffset = iOffset

    self.dClose:SetPos(self:GetWide() - self.dClose:GetWide() - iOffset * 0.75, iOffset - self.dClose:GetTall() * .5)
end

function PANEL:Paint(iW, iH)
    Derma_DrawBackgroundBlur(self, self.startTime)
    Derma_DrawBackgroundBlur(self, self.startTime)

    draw.RoundedBox(8, 0, 0, iW, iH, Slawer.Elections.CFG.Colors.Primary)

    draw.SimpleText(self.sTitle, "Slawer.Elections:B35", iW * .5, self.iTitleYOffset, color_white, 1, 1)

    if self.Paint2 then
        self:Paint2(iW, iH)
    end
end

vgui.Register("Slawer.Elections:EditablePanel", PANEL, "EditablePanel")
