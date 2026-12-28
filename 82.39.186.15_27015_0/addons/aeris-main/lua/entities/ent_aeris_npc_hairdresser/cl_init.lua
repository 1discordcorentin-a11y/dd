-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_npc_hairdresser/cl_init.lua
include("shared.lua")

DEFINE_BASECLASS("ent_aeris_npc_base")

function ENT:Draw()
	if Aeris.Salon:PrepareWorker(self) then
		self:DrawModel()
	else
		BaseClass.Draw(self)
	end
end

