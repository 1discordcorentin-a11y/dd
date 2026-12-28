-- oink.industries
-- lua source: addons/aeris-main/lua/entities/heal_entity/cl_init.lua
include("shared.lua")

function ENT:Initialize()
    self.fx = CreateParticleSystem(self, self:GetParticle(), PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0,0,0))
    if IsValid(self.fx) then self.fx:StartEmission() end
    print(self:GetTimerRestart())
    if self:GetTimerRestart() > 0 then
        local entIndex = self:EntIndex()
        timer.Create("Kojin:HealEntity:Restart:" .. entIndex, self:GetTimerRestart(), 0, function()
            if not IsValid(self) then timer.Remove("Kojin:HealEntity:Restart:" .. entIndex) return end
            if IsValid(self.fx) then self.fx:StopEmission() end
            self.fx = CreateParticleSystem(self, self:GetParticle(), PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0,0,0))
            if IsValid(self.fx) then self.fx:StartEmission() end
        end)
    end
end

function ENT:OnRemove()
    if IsValid(self.fx) then
        self.fx:StopEmission()
    end
end

function ENT:Draw()
    if not IsValid(self) then return end
    if self:GetAnglesParticle() != self:GetAngles() then
        self:SetAngles(self:GetAnglesParticle())
    end
    if IsValid(self.fx) then
        self.fx:Render()
    end
end
