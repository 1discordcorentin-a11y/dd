-- oink.industries
-- lua source: addons/avdrones/lua/entities/entity_drone_medic/cl_init.lua
-- Author: Vyn
-- Created: 2020-02-10 01:03
-- Modified: 2020-02-14 03:42

include('shared.lua')

DEFINE_BASECLASS("entity_drone_base")

function ENT:GetHudData()
	return {
		{AVDrones.Lang.HealingPower, self:GetHealingPower()}
	}
end
