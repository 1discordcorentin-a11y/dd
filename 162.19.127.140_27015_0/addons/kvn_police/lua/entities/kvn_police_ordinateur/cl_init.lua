-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_police_ordinateur/cl_init.lua



include("shared.lua")

function ENT:Draw()
	local R = KvnPolice and KvnPolice.Rendu
	if not (R and R.Ordinateur) then self:DrawModel() return end
	if not self.kvnBornes then
		self.kvnBornes = true
		self:SetRenderBounds(R.Ordinateur.RenderMin, R.Ordinateur.RenderMax)
	end
	R.Ordinateur.Dessiner(self)
end

function ENT:DrawTranslucent()
	local R = KvnPolice and KvnPolice.Rendu
	if R and R.Ordinateur then R.Ordinateur.DessinerTranslucide(self) end
end

