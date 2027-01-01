-- oink.industries
-- lua source: addons/avdrones/lua/avdrones/core/view/shared.lua
-- Author: Vyn
-- Created: 2020-02-10 01:03
-- Modified: 2020-02-15 09:57

hook.Add("Move", "AVDrones.FinishMove", function(ply, mv)
	if SERVER then
		if ply.isUsingDrone then
			mv:SetVelocity(Vector(0, 0, 0))
			return true
		end
	end
	if CLIENT then
		if AVDrones.IsDroneActive() then
			mv:SetVelocity(Vector(0, 0, 0))
			return true
		end
	end
end) 

