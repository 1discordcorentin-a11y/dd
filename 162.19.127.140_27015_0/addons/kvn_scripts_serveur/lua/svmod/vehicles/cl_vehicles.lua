-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/vehicles/cl_vehicles.lua
game.AddParticles("particles/fire_01.pcf")
PrecacheParticleSystem("smoke_small_01")

hook.Add("InitPostEntity", "SV_InitializeCS", function()
	SVMOD.ShortcutTime = CurTime()
end)

net.Receive("SV_PlayerEnteredVehicle", function()
	local veh = net.ReadEntity()

	hook.Run("SV_PlayerEnteredVehicle", LocalPlayer(), veh)
end)

net.Receive("SV_PlayerLeaveVehicle", function()
	local veh = net.ReadEntity()

	hook.Run("SV_PlayerLeaveVehicle", LocalPlayer(), veh)
end)

hook.Add("SV_LoadVehicle", "SV_GetVehicleStates", function(veh)
	net.Start("SV_GetVehicleStates")
	net.WriteEntity(veh)
	net.SendToServer()
end)
