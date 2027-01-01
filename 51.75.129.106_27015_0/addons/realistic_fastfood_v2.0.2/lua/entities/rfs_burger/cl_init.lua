-- oink.industries
-- lua source: addons/realistic_fastfood_v2.0.2/lua/entities/rfs_burger/cl_init.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a75323028d9a9ffd76231d11f8cdcefcbb6b748843763dc365a5a59d167687f2

function ENT:Draw()
    RFS.BurgerCreated = RFS.BurgerCreated or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7e0f5b034e759b8348ed67ed5df1761ff849e1caea79d1de3401282661ce2f0f
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464
    
    local burgerTable = RFS.BurgerCreated[self:EntIndex()]
    if not istable(burgerTable) then return end
    
    for k, v in ipairs(burgerTable) do
        if not IsValid(v) or not isvector(v.localPos) then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 7e0f5b034e759b8348ed67ed5df1761ff849e1caea79d1de3401282661ce2f0f
    
        v:SetPos(self:LocalToWorld(v.localPos))
        v:SetAngles(self:LocalToWorldAngles(RFS.Constants["angle090"]))
    end
end

