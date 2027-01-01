-- oink.industries
-- lua source: addons/realistic_fastfood_v2.0.2/lua/entities/rfs_fryer/cl_init.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

function ENT:Draw()
    self:DrawModel()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3e94f21a7e032025b4b0210696501c634e23a14bc6a0ba6214c2019bdf909f29

    if RFS.GetNWVariables("rfs_fry_starting", self) then
        local pos = self:GetPos() + self:GetUp() * 10 + Vector(VectorRand().x, VectorRand().y, VectorRand().z)*5
            
        if not self.particle then
            self.particle = ParticleEmitter(pos)
        end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7e0f5b034e759b8348ed67ed5df1761ff849e1caea79d1de3401282661ce2f0f
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464
        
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

