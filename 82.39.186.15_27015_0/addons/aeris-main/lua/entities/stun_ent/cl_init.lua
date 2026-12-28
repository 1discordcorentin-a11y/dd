-- oink.industries
-- lua source: addons/aeris-main/lua/entities/stun_ent/cl_init.lua
include("shared.lua")

function ENT:Initialize()
    self.particle = CreateParticleSystem(self, "[6]_stuun_effect_3s", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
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
        if self.particle:IsFinished() then
            self.particle:StopEmissionAndDestroyImmediately()
            self.particle = CreateParticleSystem(self, "[6]_stuun_effect_3s", PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
            self.particle:StartEmission()
        end
    end
end
