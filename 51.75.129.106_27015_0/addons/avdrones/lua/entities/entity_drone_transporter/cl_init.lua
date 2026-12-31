-- oink.industries
-- lua source: addons/avdrones/lua/entities/entity_drone_transporter/cl_init.lua
-- Author: Vyn
-- Created: 2020-02-10 01:03
-- Modified: 2020-02-17 09:43

include('shared.lua')

DEFINE_BASECLASS("entity_drone_base")

function ENT:GetHudData()
	return {
		{AVDrones.Lang.Transporter, self:GetTransporterMode() and AVDrones.Lang.Enabled or AVDrones.Lang.Disabled, self:GetTransporterMode() and Color(0, 255, 0, 150) or Color(255, 0, 0, 150)}
	}
end
