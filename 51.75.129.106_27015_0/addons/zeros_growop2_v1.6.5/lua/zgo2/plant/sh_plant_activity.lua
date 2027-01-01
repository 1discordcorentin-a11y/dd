-- oink.industries
-- lua source: addons/zeros_growop2_v1.6.5/lua/zgo2/plant/sh_plant_activity.lua
/*
    Addon id: 64edeaec-8955-454a-aac4-1d19d72ee4af
    Version: v1.6.5 (stable)
*/

zgo2 = zgo2 or {}
zgo2.Plant = zgo2.Plant or {}

/*

	Updates the players about activity change

*/
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 928f3356c5eae25411e38e7b1477f227693377a56c52a3d485de35400a57ce7a

if SERVER then
	util.AddNetworkString("zgo2.Plant.UpdateActivity")
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 57ee05763e1c85b121867369e5e7684f39b805285390f4a706f251d7186fe2df

	function zgo2.Plant.SendActivityList(ply)
		net.Start("zgo2.Plant.UpdateActivity")
		net.WriteUInt(table.Count(zgo2.config.Plants), 32)

		for k, v in pairs(zgo2.config.Plants) do
			net.WriteUInt(k, 10)
			net.WriteUInt(v.Activity or 0, 32)
		end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- e6ae5065f2dfdeeaada46b2f993869a302c8417648485c6d30d21f66e72c7c5a

		net.Send(ply)
	end

	net.Receive("zgo2.Plant.UpdateActivity", function(len,ply)
		zclib.Debug_Net("zgo2.Plant.UpdateActivity", len)
	    if zclib.Player.Timeout(nil,ply) == true then return end
		if not zclib.Player.IsAdmin(ply) then return end
		zgo2.Plant.SendActivityList(ply)
	end)
else
	function zgo2.Plant.RequestActivityList()
		net.Start("zgo2.Plant.UpdateActivity")
		net.SendToServer()
	end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- a0abb05d5bdb8603cb590cbf044402fa68852201f14b99b6f9b5f32e644497d4

	net.Receive("zgo2.Plant.UpdateActivity", function(len, ply)
		zclib.Debug_Net("zgo2.Plant.UpdateActivity", len)

		for i = 1, net.ReadUInt(32) do
			zgo2.config.Plants[ net.ReadUInt(10) ].Activity = net.ReadUInt(32) or 0
		end
	end)
end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561198300513464

