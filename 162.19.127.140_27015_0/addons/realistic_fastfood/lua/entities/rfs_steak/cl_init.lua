-- oink.industries
-- lua source: addons/realistic_fastfood/lua/entities/rfs_steak/cl_init.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914761

function ENT:Draw()
    self:DrawModel()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c9a805924a46ae1154afa8b19c76d81231fb7cef48d56d7343db2b5d651cf863

    local pos = self:GetPos() + self:GetUp() * 5 + Vector(VectorRand().x, VectorRand().y, VectorRand().z)*5
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- fc8734d7d6358c223e895cd3b6b9e3a5035b158bef12a0f5b23fec85d0b77ce8
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 89cd627618f536a322974a7bcf9f0fee5ac9084d8980a0d929293250034fcf0e
        
    if not self.particle then
        self.particle = ParticleEmitter(pos)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 89cd627618f536a322974a7bcf9f0fee5ac9084d8980a0d929293250034fcf0e
    
    if self.particle && IsValid(self:GetParent()) then
        local particle = self.particle:Add("particle/smokesprites_0016", pos)

        if self.RFS["carbonised"] then
            particle:SetColor(0, 0, 0) 
            particle:SetStartAlpha(50)
        else
            particle:SetColor(255, 255, 255)
            particle:SetStartAlpha(5)
        end

        particle:SetGravity(RFS.Constants["vector75"])
        particle:SetDieTime(0.5)           
        particle:SetLifeTime(0)
        particle:SetEndAlpha(0)
        particle:SetStartSize(3)
        particle:SetEndSize(2)
    end
end

function ENT:Initialize()
    self.RFS = self.RFS or {}
    self.RFS["pourcent"] = 0
end

