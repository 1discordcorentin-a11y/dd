-- oink.industries
-- lua source: addons/avdrones/lua/entities/entity_drone_base/cl_init.lua
-- Author: Vyn
-- Created: 2020-02-10 01:03
-- Modified: 2020-02-20 09:48

include('shared.lua')

include("cl_hud.lua")

function ENT:Draw()
	--if AVDrones.IsDroneActive() and AVDrones.GetDrone() == self then return end
    self:DrawModel()
end

function ENT:Think()
	
end

hook.Add("RenderScreenspaceEffects", "AVDrones.RenderScreenspaceEffects", function()
	if AVDrones.IsDroneActive() and AVDrones.GetDrone():GetSignal() < 0.1 then
		DrawMaterialOverlay("effects/tvscreen_noise002a", 1)
	end
end)

function ENT:DrawHelp()
	local w = ScrW() / 2
	local h = ScrH() / 2
	draw.RoundedBox(4, ScrW() / 2 - w / 2, ScrH() / 2 - h / 2, w, h, Color(0, 0, 0, 200))
	draw.DrawText(self.Help, "AVDrones.SmallFont", ScrW() / 2, ScrH() / 2 - h / 2 + 10, Color(255, 255, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
end

function ENT:GetHudData()
	return {}
end
