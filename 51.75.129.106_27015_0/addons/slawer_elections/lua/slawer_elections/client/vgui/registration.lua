-- oink.industries
-- lua source: addons/slawer_elections/lua/slawer_elections/client/vgui/registration.lua
local PANEL = {}

function PANEL:Init()
    local iW, iH = ScrH() * 0.35, ScrH() * 0.4

    self:SetSize(iW, iH)
    self:Center()
    
    self:SetTitleYOffset(self:GetTall() * 0.07)
    self:SetTitle(Slawer.Elections:L("registration"))

    self.dGroupLabel = Label("Political Group", self)
    self.dGroupLabel:SetPos(iW * 0.05, iH * 0.17)
    self.dGroupLabel:SetSize(iW * 0.9, iH * 0.04)
    self.dGroupLabel:SetFont("Slawer.Elections:B22")
    self.dGroupLabel:SetTextColor(color_white)

    self.dGroup = vgui.Create("Slawer.Elections:DComboBox", self)
    self.dGroup:SetPos(iW * 0.05, iH * 0.23)
    self.dGroup:SetSize(iW * 0.9, iH * 0.09)
    self.dGroup:SetSortItems(false)
    for k, v in ipairs(Slawer.Elections.CFG.PoliticalGroups) do
        self.dGroup:AddChoice(v.name, k, k == 1)
    end
    
    self.dProgramLabel = Label("Complete program", self)
    self.dProgramLabel:SetPos(iW * 0.05, iH * 0.37)
    self.dProgramLabel:SetSize(iW * 0.9, iH * 0.04)
    self.dProgramLabel:SetFont("Slawer.Elections:B22")
    self.dProgramLabel:SetTextColor(color_white)

    self.dProgram = vgui.Create("DTextEntry", self)
    self.dProgram:SetPos(iW * 0.05, iH * 0.43)
    self.dProgram:SetSize(iW * 0.9, iH * 0.37)
    self.dProgram:SetMultiline(true)
    self.dProgram:SetFont("Slawer.Elections:M22")
    self.dProgram:SetDrawLanguageID(false)
    self.dProgram:SetTextColor(color_white)
    self.dProgram:SetUpdateOnType(true)
    self.dProgram.MaxChars = 300
    function self.dProgram:OnChange()
        local txt = self:GetText()
        local amt = string.len(txt)
        
        if amt > (self.MaxChars) then
            self:SetText(self.OldText or "")
            self:SetValue(self.OldText or "")
        else
            self.OldText = txt
        end
    end
    function self.dProgram:Paint(iW, iH)
        draw.RoundedBox(0, 0, 0, iW, iH, Slawer.Elections.CFG.Colors.Secondary)
        
        self:DrawTextEntryText(self:GetTextColor(), Slawer.Elections.CFG.Colors.Blue, self:GetTextColor())
    end

    self.dRegister = vgui.Create("Slawer.Elections:DButton", self)
    self.dRegister:SetPos(iW * 0.05, iH * 0.85)
    self.dRegister:SetSize(iW * 0.9, iH * 0.1)
    self.dRegister:SetText((Slawer.Elections:L("register") .. " (%s)"):format(DarkRP.formatMoney(Slawer.Elections.PriceToRegister)))
    function self.dRegister:DoClick()
        Slawer.Elections:NetStart("register", {
            iPoliticalGroup = self:GetParent().dGroup:GetOptionData(self:GetParent().dGroup:GetSelectedID()),
            sProgram = self:GetParent().dProgram:GetText()
        })
        
        self:GetParent():Delete()
    end
end

function PANEL:Think()
    if GetGlobalInt("Slawer.Elections:CurrentState") > 1 then return self:Delete() end
end

vgui.Register("Slawer.Elections:Registration", PANEL, "Slawer.Elections:EditablePanel")
