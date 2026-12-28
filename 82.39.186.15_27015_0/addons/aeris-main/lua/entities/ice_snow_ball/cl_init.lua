-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ice_snow_ball/cl_init.lua
include("shared.lua")

function ENT:Initialize()
    self.particle = CreateParticleSystem(self, "[11]_snow_ball", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
    if IsValid(self.particle) then
        self.particle:StartEmission()
    end
end

function ENT:OnRemove()
    if IsValid(self.particle) then
        self.particle:StopEmission()
    end
end

function ENT:Draw()
    if IsValid(self.particle) then
        self.particle:Render()
    end
end

