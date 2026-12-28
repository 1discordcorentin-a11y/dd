-- oink.industries
-- lua source: addons/aeris-main/lua/entities/climatact_firezone/cl_init.lua
include("shared.lua")

function ENT:Initialize()
    self.particle = CreateParticleSystem(self, "[2]_climatact_fireball_expl", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
    self.particle2 = CreateParticleSystem(self, "[2]_climatact_fireball_crack", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
    if IsValid(self.particle) then
        self.particle:StartEmission()
    end
    if IsValid(self.particle2) then
        self.particle2:StartEmission()
    end
end

function ENT:OnRemove()
    if IsValid(self.particle) then
        self.particle:StopEmission()
    end
    if IsValid(self.particle2) then
        self.particle2:StopEmission()
    end
end

function ENT:Draw()
    --self:DrawModel()

    if IsValid(self.particle) then
        self.particle:Render()
    end
    if IsValid(self.particle2) then
        self.particle2:Render()
    end
end
