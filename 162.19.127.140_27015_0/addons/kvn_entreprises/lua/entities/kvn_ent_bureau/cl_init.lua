-- oink.industries
-- lua source: addons/kvn_entreprises/lua/entities/kvn_ent_bureau/cl_init.lua


include("shared.lua")

function ENT:Draw()
	local R = KvnEntreprises and KvnEntreprises.BureauRendu
	if R then R.Dessiner(self) else self:DrawModel() end
end

function ENT:DrawTranslucent()
	local R = KvnEntreprises and KvnEntreprises.BureauRendu
	if R then R.DessinerTranslucide(self) end
end

function ENT:OnRemove()
	local R = KvnEntreprises and KvnEntreprises.BureauRendu
	if R then R.Retirer(self) end
end

