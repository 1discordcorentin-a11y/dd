-- oink.industries
-- lua source: addons/ld_lasers/lua/entities/gmod_laser/cl_init.lua
include("shared.lua")

language.Add("gmod_laser", "Laser")
ENT.RenderGroup = RENDERGROUP_TRANSLUCENT

-- Étend les bounds pour que le faisceau reste visible hors du modèle.
function ENT:Think()
    local length = self:GetOn() and self:GetBeamLength() or 0
    if self.LastBeamBounds == length then return end
    self.LastBeamBounds = length
    local mins, maxs = self:GetModelBounds()
    local extent = Vector(length, length, length)
    self:SetRenderBounds(mins - extent, maxs + extent)
end

function ENT:DrawTranslucent()
    self:DrawModel()
    if not self:GetOn() then return end

    local trace, points = LaserLib.TraceBeam(self)
    local width = self:GetBeamWidth()
    local offset = 13 * CurTime()
    render.SetMaterial(Material(self:GetBeamMaterial()))

    for i = 2, #points do
        local start, finish = points[i - 1], points[i]
        render.DrawBeam(start, finish, width, offset, offset - start:Distance(finish) / 9, color_white)
    end

    if trace.Hit and not trace.HitSky and self:GetEndingEffect() and CurTime() >= (self.NextEffect or 0) then
        local effect = EffectData()
        effect:SetStart(trace.HitPos)
        effect:SetOrigin(trace.HitPos)
        effect:SetNormal(trace.HitNormal)
        effect:SetScale(1)
        util.Effect("AR2Impact", effect)
        self.NextEffect = CurTime() + 0.1
    end
end

