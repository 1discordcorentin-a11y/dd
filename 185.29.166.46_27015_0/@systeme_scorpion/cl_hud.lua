-- oink.industries
-- lua source: @systeme_scorpion/cl_hud.lua
local SCORPION = MarnalScorpion
local enabled = CreateClientConVar("marnal_scorpion_enabled", "1", true, false, "Afficher les contacts SCORPION du CAESAR", 0, 1)

net.Receive("MarnalScorpion.Situation", function()
local feed = {vehicle = net.ReadEntity(), linked = net.ReadBool(), origin = net.ReadVector(), range = net.ReadUInt(16), time = RealTime(), contacts = {}}
for _ = 1, net.ReadUInt(6) do
feed.contacts[#feed.contacts + 1] = {id = net.ReadUInt(16), position = net.ReadVector(), kind = net.ReadUInt(3), remaining = net.ReadFloat()}
end
local player = LocalPlayer()
if IsValid(player) and player.lvsGetVehicle and player:lvsGetVehicle() == feed.vehicle and SCORPION.CanReceive(player, feed.vehicle) then
SCORPION.Feed = feed
end
end)

function SCORPION.GetFeed(vehicle)
local feed = SCORPION.Feed
if not enabled:GetBool() or not feed or feed.vehicle ~= vehicle or RealTime() - feed.time >= 3 then return end
if SCORPION.CanReceive(LocalPlayer(), vehicle) then return feed end
end

