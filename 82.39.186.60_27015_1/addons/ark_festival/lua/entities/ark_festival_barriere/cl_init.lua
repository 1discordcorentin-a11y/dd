-- oink.industries
-- lua source: addons/ark_festival/lua/entities/ark_festival_barriere/cl_init.lua
include("shared.lua")

-- Le rendu est dans ark_festival/cl_dessin.lua. Rien ici ne tourne tant que l'entrée n'est pas à l'écran.

local F = ARK_FESTIVAL

function ENT:Initialize()
    local l = math.max(self:GetLargeur(), 64)
    self:SetRenderBounds(Vector(-l / 2 - 110, -l / 2 - 110, -8), Vector(l / 2 + 110, l / 2 + 110, 205))
end

function ENT:GetRenderMesh()
    return F.Dessin.Maille
end

function ENT:Draw()
    if self:GetLargeur() <= 0 then return end
    F.Dessin.Entree(self)
end

function ENT:OnRemove()
    F.Dessin.Oublier(self)
end

