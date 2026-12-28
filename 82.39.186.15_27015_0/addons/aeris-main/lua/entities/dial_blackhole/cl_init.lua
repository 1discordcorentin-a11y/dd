-- oink.industries
-- lua source: addons/aeris-main/lua/entities/dial_blackhole/cl_init.lua
include("shared.lua")

function ENT:Initialize()
    self.fx = CreateParticleSystem(self, "[11]_dial_blackhole", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0,0,0))
    if IsValid(self.fx) then self.fx:StartEmission() end
end

function ENT:OnRemove()
    if IsValid(self.fx) then self.fx:StopEmission() end
end

function ENT:Draw()
    if IsValid(self.fx) then self.fx:Render() end
end


