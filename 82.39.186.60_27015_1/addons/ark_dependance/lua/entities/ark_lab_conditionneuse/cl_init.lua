-- oink.industries
-- lua source: addons/ark_dependance/lua/entities/ark_lab_conditionneuse/cl_init.lua
include("shared.lua")
function ENT:Draw()
    self:DrawModel()
    if ARK_LAB and ARK_LAB.DrawHint then ARK_LAB.DrawHint(self) end
end

function ENT:Think()
    if ARK_LAB and ARK_LAB.MachineFX then ARK_LAB.MachineFX(self) end
    self:SetNextClientThink(CurTime()+0.1);return true
end
function ENT:OnRemove()
    if ARK_LAB and ARK_LAB.StopMachineFX then ARK_LAB.StopMachineFX(self) end
end

