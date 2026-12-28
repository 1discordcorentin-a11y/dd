-- oink.industries
-- lua source: addons/aeris-main/lua/entities/inu_link/cl_init.lua
include("shared.lua")

function ENT:Initialize()
    self.particle = CreateParticleSystem(self, "[1]_thunderbolt_cast_link", PATTACH_ABSORIGIN_FOLLOW)
    if IsValid(self.particle) then
        self.particle:StartEmission()
        self.particle:SetShouldDraw(true)
    end
end

function ENT:Think()
    self:NextThink(CurTime() + 0.01)
    return true
end


function ENT:Draw()
    return false
end

function ENT:OnRemove()
    if IsValid(self.particle) then
        self.particle:StopEmission()
    end
end
