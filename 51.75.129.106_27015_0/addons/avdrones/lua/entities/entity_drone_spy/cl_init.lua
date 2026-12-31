-- oink.industries
-- lua source: addons/avdrones/lua/entities/entity_drone_spy/cl_init.lua
-- Author: Vyn
-- Created: 2020-02-10 01:03
-- Modified: 2020-02-14 03:41

include('shared.lua')

DEFINE_BASECLASS("entity_drone_base")

hook.Add("RenderScreenspaceEffects", "AVDrones.Spy_RenderScreenspaceEffects", function()
	if AVDrones.IsDroneActive() and AVDrones.GetDrone():GetClass() == "entity_drone_spy" and AVDrones.GetDrone():GetSkin() == 6 then
		DrawMaterialOverlay("models/props_c17/fisheyelens", 0.04)
	end
end)

function ENT:GetHudData()
	return {
		{AVDrones.Lang.Stealth, self:GetSkin() == 6 and AVDrones.Lang.Enabled or AVDrones.Lang.Disabled, self:GetSkin() == 6 and Color(0, 255, 0, 150) or Color(255, 0, 0, 150)}
	}
end
