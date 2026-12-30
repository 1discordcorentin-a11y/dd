-- oink.industries
-- lua source: addons/ark_festival/lua/entities/ark_festival_cible/cl_init.lua
include("shared.lua")

local LOIN2 = 1700 * 1700            -- au-delà, un médaillon de 20 u ne se voit plus

function ENT:Initialize()
    local r = self.RAYON
    self:SetRenderBounds(Vector(-r * 2.2, -r, -r * 2), Vector(r, r, r * 2.1))
end

--- Debout : 0. Couchée : elle part en arrière, derrière le comptoir ou contre le mur.
local function Angle_(ent)
    local bas = ent:GetCourte() and -68 or -160
    local k = math.Clamp((CurTime() - ent:GetDepuis()) / (ent:GetLeve() and 0.28 or 0.2), 0, 1)
    if ent:GetLeve() then                              -- elle dépasse un peu, puis se cale
        local s = k - 1
        return bas * (1 - (1 + 2.4 * s * s * s + 1.4 * s * s))
    end
    return bas * k * k
end

local ang = Angle()
function ENT:Draw()
    local o = self:GetPos()
    if o:DistToSqr(EyePos()) > LOIN2 then return end
    local a = self:GetAngles()
    ang:SetUnpacked(Angle_(self), a.y, 0)
    if self.Taille ~= self.TAILLE then self.Taille = self.TAILLE self:SetModelScale(self.TAILLE, 0) end
    self:SetRenderOrigin(o + ang:Up() * self.RAYON)
    self:SetRenderAngles(ang)
    self:SetupBones()
    self:DrawModel()
    self:SetRenderOrigin(nil)
    self:SetRenderAngles(nil)
end

