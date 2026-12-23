-- oink.industries
-- lua source: addons/kvn_mairie/lua/entities/kvn_mairie_coffre/cl_init.lua

include("shared.lua")

function ENT:Initialize()
	local O = KvnMairie.Objets
	if O and O.Coffre then self:SetRenderBounds(O.Coffre.RenderMin, O.Coffre.RenderMax) end
end

function ENT:Draw()
	local O = KvnMairie.Objets
	if not (O and O.Coffre) then self:DrawModel() return end
	if not self.kvnBornes then self.kvnBornes = true self:SetRenderBounds(O.Coffre.RenderMin, O.Coffre.RenderMax) end
	O.Coffre.Dessiner(self)
end

function ENT:DrawTranslucent()
	local O = KvnMairie.Objets
	if O and O.Coffre then O.Coffre.DessinerTranslucide(self) end
end

