-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/client/frame.lua
local PANEL = {}

function PANEL:Init()
    timer.Simple(0, function()
        if IsValid(self) and not self.NoSound then Aeris:PlaySound("common_open", 0.4) end
    end)
    timer.Simple(0.1,function()
        if not IsValid(self) then return end
        local oldClose = self.OnRemove
        self.OnRemove = function()
            if not self.NoSound then Aeris:PlaySound("common_close", 0.4) end
            if oldClose then oldClose(self) end
        end
    end)

    self.CloseCooldown = CurTime()+0.2
end

function PANEL:Think()

    if input.IsKeyDown(KEY_ESCAPE) and self.CloseCooldown < CurTime() then
        self:Remove()
        gui.HideGameUI()
        if IsValid(Aeris.Escape.vMainFrame) then
            Aeris.Escape.vMainFrame:Remove()
        end
    end

end

vgui.Register("Aeris:Frame",PANEL,"EditablePanel")
