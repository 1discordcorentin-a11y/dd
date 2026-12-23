-- oink.industries
-- lua source: addons/kvn_mairie/lua/entities/kvn_mairie_ordinateur/cl_init.lua


include("shared.lua")

function ENT:Draw()
	local O = KvnMairie.Objets
	if not (O and O.Ordinateur) then self:DrawModel() return end
	if not self.kvnBornes then self.kvnBornes = true self:SetRenderBounds(O.Ordinateur.RenderMin, O.Ordinateur.RenderMax) end
	O.Ordinateur.Dessiner(self)
end

function ENT:DrawTranslucent()
	local O = KvnMairie.Objets
	if O and O.Ordinateur then O.Ordinateur.DessinerTranslucide(self) end
end

