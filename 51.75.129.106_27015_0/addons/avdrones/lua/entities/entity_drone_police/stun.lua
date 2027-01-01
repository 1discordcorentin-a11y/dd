-- oink.industries
-- lua source: addons/avdrones/lua/entities/entity_drone_police/stun.lua
-- Author: Vyn
-- Created: 2020-02-15 10:00
-- Modified: 2020-02-19 10:21

if SERVER then
    util.AddNetworkString("AVDrones.YouAreStun")
elseif CLIENT then

    AVDrones.IAmStun = false

    net.Receive("AVDrones.YouAreStun", function()
        AVDrones.IAmStun = net.ReadBool();
    end)
end

hook.Add("SetupMove","MySpeed", function(ply, mv)
    if SERVER and ply.isStunnedByDrone then
        mv:SetMaxClientSpeed(50)
    elseif CLIENT and AVDrones.IAmStun then
        mv:SetMaxClientSpeed(50)
    end
end )
