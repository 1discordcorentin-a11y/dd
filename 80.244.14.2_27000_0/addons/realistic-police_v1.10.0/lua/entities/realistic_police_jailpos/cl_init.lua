-- oink.industries
-- lua source: addons/realistic-police_v1.10.0/lua/entities/realistic_police_jailpos/cl_init.lua
/*
    Addon id: e7709ac2-cc0b-41b1-845d-7528015000ee
    Version: v1.10.0 (stable)
*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379523
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a86c3d368b12bbef9b48824761d383577c444b82e8b457534978b8a7d5605b48

include("shared.lua")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198308379523

function ENT:Draw()
    self:DrawModel()   
    self:SetColor(Realistic_Police.Colors["green"])
    self:SetRenderMode(RENDERMODE_TRANSALPHA)
    self:SetMaterial("models/wireframe")
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ff2e56c03ac0379f5ba20b0eee5c3c51932f105e418d3b3b22798ac714529f5b
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- ff2e56c03ac0379f5ba20b0eee5c3c51932f105e418d3b3b22798ac714529f5b

