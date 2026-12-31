-- oink.industries
-- lua source: addons/avdrones/lua/avdrones/core/net/cl_init.lua
-- Author: Vyn
-- Created: 2020-02-10 01:03
-- Modified: 2020-02-21 03:10

net.Receive("AVDrones.ActivateDrone", function()
	local value = net.ReadBool()
    AVDrones.SetDroneActive(value)
end)

net.Receive("AVDrones.LinkDrone", function()
	local drone = net.ReadEntity()
    AVDrones.LinkDrone(drone)
end)
