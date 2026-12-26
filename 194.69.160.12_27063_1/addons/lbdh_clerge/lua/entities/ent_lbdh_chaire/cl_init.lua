-- oink.industries
-- lua source: addons/lbdh_clerge/lua/entities/ent_lbdh_chaire/cl_init.lua
include("shared.lua")

function ENT:Draw()
    self:DrawModel()
end

-- Pendant la messe, une petite lueur au-dessus du missel : l'autel est « actif ».
local lueur = Material("sprites/light_glow02_add")

function ENT:DrawTranslucent()
    if self:GetNW2String("lbdh_messe", "") == "" then return end

    local pos = self:WorldSpaceCenter() + Vector(0, 0, 6)
    local pulse = 18 + math.sin(CurTime() * 2) * 3
    render.SetMaterial(lueur)
    render.DrawSprite(pos, pulse, pulse, Color(255, 200, 110, 60))
end

