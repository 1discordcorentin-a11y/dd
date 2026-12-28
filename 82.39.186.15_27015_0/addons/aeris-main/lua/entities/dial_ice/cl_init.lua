-- oink.industries
-- lua source: addons/aeris-main/lua/entities/dial_ice/cl_init.lua
include("shared.lua")

function ENT:Initialize()
    local forwardOffset = self:GetForward() * -85
    self.fx = CreateParticleSystem(self, "[11]_dial_ice", PATTACH_ABSORIGIN_FOLLOW, 0, forwardOffset)
    if IsValid(self.fx) then self.fx:StartEmission() end
end

function ENT:OnRemove()
    if IsValid(self.fx) then self.fx:StopEmission() end
end

function ENT:Draw()
    self:DrawModel()
    if IsValid(self.fx) then self.fx:Render() end
end

function ENT:Think()
    if IsValid(self.fx) then
        local ang = self:GetAngles()
        local pos = self:GetPos()
        local forwardOffset = self:GetForward() * -85
        
        self.fx:SetControlPoint(0, pos + forwardOffset)
        self.fx:SetControlPoint(1, pos + forwardOffset + ang:Forward() * 250)
        self.fx:SetControlPointOrientation(0, ang)
        self.fx:SetControlPointOrientation(1, ang)
    end
end


