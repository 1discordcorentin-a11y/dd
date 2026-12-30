-- oink.industries
-- lua source: addons/ark_dependance/lua/entities/ark_pharmacien/cl_init.lua
include("shared.lua")
function ENT:Draw()
    self:DrawModel()
    if ARK_LAB and ARK_LAB.DrawHint then ARK_LAB.DrawHint(self) end
end

