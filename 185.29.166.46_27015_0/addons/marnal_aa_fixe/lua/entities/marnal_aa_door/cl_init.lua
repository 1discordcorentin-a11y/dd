-- oink.industries
-- lua source: addons/marnal_aa_fixe/lua/entities/marnal_aa_door/cl_init.lua
include("shared.lua")
function ENT:Draw()
	-- Modèle très détaillé, sans version allégée : au-delà de 75 m il ne se voit plus, autant ne pas le dessiner.
	if LocalPlayer():GetPos():DistToSqr(self:GetPos()) > 4000 ^ 2 then return end
	self:DrawModel()
end

