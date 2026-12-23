-- oink.industries
-- lua source: addons/realistic_fastfood/lua/entities/rfs_fryer/cl_init.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

function ENT:Draw()
    self:DrawModel()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 89cd627618f536a322974a7bcf9f0fee5ac9084d8980a0d929293250034fcf0e

    if RFS.GetNWVariables("rfs_fry_starting", self) then
        local pos = self:GetPos() + self:GetUp() * 10 + Vector(VectorRand().x, VectorRand().y, VectorRand().z)*5
            
        if not self.particle then
            self.particle = ParticleEmitter(pos)
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 50113cccd82a167cb7f186b131cc0bc7d5758f5bb65e5fb7882ac917b581fd1d
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768
        
        if self.particle then
            local particle = self.particle:Add("particle/smokesprites_0016", pos) 
            particle:SetColor(255, 187, 0) 
            particle:SetVelocity(Vector(VectorRand().x, VectorRand().y, VectorRand().z) * 1)
            particle:SetGravity(RFS.Constants["vector100"])
            particle:SetDieTime(0.5)           
            particle:SetLifeTime(0)
            particle:SetStartAlpha(70)
            particle:SetEndAlpha(0)
            particle:SetStartSize(2)
            particle:SetEndSize(5)
        end
    end
end

