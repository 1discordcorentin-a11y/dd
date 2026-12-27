-- oink.industries
-- lua source: gamemodes/jailbreak/entities/entities/jb_poster/cl_init.lua
include("shared.lua")

function ENT:Draw() end

function ENT:DrawTranslucent()
    local RP = JailBreak.RulesPoster
    if not RP then return end
    local size = self:GetPosterSize()
    if self.BoundsFor ~= size then -- without this the poster vanishes when its center leaves the screen
        self.BoundsFor = size
        local r = RP:Width(size)
        self:SetRenderBounds(Vector(-r, -r, -r), Vector(r, r, r))
    end
    if EyePos():DistToSqr(self:GetPos()) > RP.DrawDistance ^ 2 then return end
    RP:Draw3D(self:GetPos(), self:GetAngles().y, size)
end

