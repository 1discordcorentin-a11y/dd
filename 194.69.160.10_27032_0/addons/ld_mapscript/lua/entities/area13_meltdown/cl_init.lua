-- oink.industries
-- lua source: addons/ld_mapscript/lua/entities/area13_meltdown/cl_init.lua
include("shared.lua")

ENT.Lats = 32

function ENT:Draw()
    local r = self:OBBMaxs().x
    self.Lats = (r / 400) + 12

    render.SuppressEngineLighting(true)
    render.OverrideDepthEnable(true, true)
        render.SetColorMaterial()

        --render.DrawWireframeSphere(self:GetPos(), r, self.Lats, self.Lats, Color(255,255,255), true)
        render.DrawSphere(self:GetPos(), r, self.Lats, self.Lats)
        render.OverrideDepthEnable(false, false)
    render.SuppressEngineLighting(false)
end

function ENT:Initialize()
    self.Sound = CreateSound(self, "d3_citadel.shield_loop")
    self.Sound:PlayEx(1,38)
end
