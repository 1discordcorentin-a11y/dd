-- oink.industries
-- lua source: addons/kvn_police/lua/entities/kvn_police_infirmier/cl_init.lua


include("shared.lua")

function ENT:Draw()
	local R = KvnPolice and KvnPolice.Rendu
	if not (R and R.PNJ) then self:DrawModel() return end
	if not self.kvnBornes then
		self.kvnBornes = true
		self:SetRenderBounds(R.PNJ.RenderMin, R.PNJ.RenderMax)
	end
	R.PNJ.Dessiner(self, "infirmier")
end


function ENT:DrawTranslucent()
	if self.RenderGroup == RENDERGROUP_TRANSLUCENT then self:Draw() end
end

function ENT:OnRemove()
	local R = KvnPolice and KvnPolice.Rendu
	if R and R.PNJ then R.PNJ.Retirer(self) end
end

