-- oink.industries
-- lua source: addons/realistic_fastfood_v2.0.2/lua/entities/rfs_steak/cl_init.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513441

function ENT:Draw()
    self:DrawModel()
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a75323028d9a9ffd76231d11f8cdcefcbb6b748843763dc365a5a59d167687f2

    local pos = self:GetPos() + self:GetUp() * 5 + Vector(VectorRand().x, VectorRand().y, VectorRand().z)*5
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 685a24e35be46d8654ac305a8cc6822828a7fd16dcc9dc63319f451ea241621b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3e94f21a7e032025b4b0210696501c634e23a14bc6a0ba6214c2019bdf909f29
        
    if not self.particle then
        self.particle = ParticleEmitter(pos)
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3e94f21a7e032025b4b0210696501c634e23a14bc6a0ba6214c2019bdf909f29
    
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

