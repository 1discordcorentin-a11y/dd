-- oink.industries
-- lua source: addons/kvn_mairie/lua/entities/kvn_mairie_guichet/cl_init.lua

include("shared.lua")

function ENT:Draw()
	local O = KvnMairie.Objets
	if not (O and O.Guichet) then self:DrawModel() return end
	if not self.kvnBornes then self.kvnBornes = true self:SetRenderBounds(Vector(-30, -30, 0), Vector(30, 30, 100)) end
	O.Guichet.Dessiner(self)
end

function ENT:DrawTranslucent() self:Draw() end

function ENT:OnRemove()
	if IsValid(self.kvnBanquier) then self.kvnBanquier:Remove() end
end

