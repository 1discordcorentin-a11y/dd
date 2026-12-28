-- oink.industries
-- lua source: addons/aeris-main/lua/entities/climatact_fireball/cl_init.lua
include("shared.lua")

function ENT:Initialize()
    self.particle = CreateParticleSystem(self, "[2]_climatact_fireball", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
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
    --self:DrawModel()

    if IsValid(self.particle) then
        self.particle:Render()
    end
end
