-- oink.industries
-- lua source: addons/aeris-main/lua/aeris/modules/core/client/button.lua
local PANEL = {}

function PANEL:Init()
    timer.Simple(0.1,function()
        if not IsValid(self) then return end
        local oldDoClick = self.DoClickInternal
        self.DoClickInternal = function()
            if self.ClickSound ~= false then Aeris:PlaySound(self.ClickSound or "common_decide", 0.4) end
            if oldDoClick then oldDoClick(self) end
        end
        local oldHover = self.OnCursorEntered
        self.OnCursorEntered = function()
            Aeris:PlaySound("common_select", 0.4)
            if oldHover then oldHover(self) end
        end
    end)
end

vgui.Register("Aeris:Button",PANEL,"DButton")

