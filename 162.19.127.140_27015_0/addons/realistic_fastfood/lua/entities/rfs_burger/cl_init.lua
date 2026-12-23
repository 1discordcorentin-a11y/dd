-- oink.industries
-- lua source: addons/realistic_fastfood/lua/entities/rfs_burger/cl_init.lua
/*
    Addon id: f837e53b-2de7-43c1-b931-9d2ce02bcf47
    Version: v2.0.2 (stable)
*/

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- c9a805924a46ae1154afa8b19c76d81231fb7cef48d56d7343db2b5d651cf863

function ENT:Draw()
    RFS.BurgerCreated = RFS.BurgerCreated or {}
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 50113cccd82a167cb7f186b131cc0bc7d5758f5bb65e5fb7882ac917b581fd1d
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561199048914768
    
    local burgerTable = RFS.BurgerCreated[self:EntIndex()]
    if not istable(burgerTable) then return end
    
    for k, v in ipairs(burgerTable) do
        if not IsValid(v) or not isvector(v.localPos) then continue end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 50113cccd82a167cb7f186b131cc0bc7d5758f5bb65e5fb7882ac917b581fd1d
    
        v:SetPos(self:LocalToWorld(v.localPos))
        v:SetAngles(self:LocalToWorldAngles(RFS.Constants["angle090"]))
    end
end

