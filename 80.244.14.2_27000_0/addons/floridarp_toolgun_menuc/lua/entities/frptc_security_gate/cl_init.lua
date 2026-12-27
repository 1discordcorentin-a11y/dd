-- oink.industries
-- lua source: addons/floridarp_toolgun_menuc/lua/entities/frptc_security_gate/cl_init.lua
include("shared.lua")
function ENT:Draw()
    if FRPToolContext and FRPToolContext.DrawGate then FRPToolContext.DrawGate(self) end
end
function ENT:Think()
    if FRPToolContext and FRPToolContext.Gates then FRPToolContext.Gates.PrepareCollision(self) end
    local w,h=self:GetGateWidth(),self:GetGateHeight()
    if w>0 and h>0 then self:SetRenderBounds(Vector(-5,-w/2,-h/2),Vector(5,w/2,h/2)) end
end

function ENT:OnRemove()
    if FRPToolContext and FRPToolContext.Gates then FRPToolContext.Gates.ReleaseCollision(self) end
end

