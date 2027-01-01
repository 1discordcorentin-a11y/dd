-- oink.industries
-- lua source: addons/avdrones/lua/avdrones/core/api/cl_init.lua
-- Author: Vyn
-- Created: 2020-02-10 03:06
-- Modified: 2020-03-07 12:43

-- [This is the client side API]

local isDroneActive = false
local linkedDrone = nil 
local droneDistance = 0 

-- Private API --

function AVDrones.SetDroneActive(value)
	isDroneActive = value
end

function AVDrones.LinkDrone(drone, data)
	linkedDrone = drone;
end

--[[function AVDrones.GetDroneDistance()
	return droneDistance
end

hook.Add("Think", "AVDrones.API_Think", function()
	if AVDrones.GetDrone() then
		droneDistance = AVDrones.GetDrone():GetPos():DistToSqr(LocalPlayer():GetPos())
	end
end)

-- Public API --

-- Get the drone signal if linked, otherwise returns 0
function AVDrones.GetDroneSignal()
	if AVDrones.GetDrone() then
		return (AVDrones.GetDrone():GetMaxRange() - AVDrones.GetDroneDistance()) / AVDrones.GetDrone():GetMaxRange()
	end
	return 0
end]]

-- Return 'true' if the drone is linked to your controller AND active
function AVDrones.IsDroneActive()
	if IsValid(linkedDrone) and isDroneActive then
		return true
	end
	return false
end

-- Get the linked drone Entity, otherwise returns 'nil'
function AVDrones.GetDrone()
	if IsValid(linkedDrone) then
		return linkedDrone
	end
	return nil
end

