-- oink.industries
-- lua source: addons/kvn_mairie/lua/entities/kvn_mairie_sac_sol/cl_init.lua

include("shared.lua")

function ENT:Draw()
	local R = KvnMairie.RenduSac
	if R and R.DessinerAuSol then R.DessinerAuSol(self) else self:DrawModel() end
end

