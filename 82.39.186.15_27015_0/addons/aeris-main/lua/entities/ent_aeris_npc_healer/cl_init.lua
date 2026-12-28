-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_npc_healer/cl_init.lua
include("shared.lua")

DEFINE_BASECLASS("ent_aeris_npc_base")

function ENT:Draw()
	if self.bHealScene then return end

	BaseClass.Draw(self)
end

