-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/fuel/sh_fuel.lua



hook.Add("SV_LoadVehicle", "SV_LoadVehicle_Fuel", function(veh)
	veh.SV_MaxFuel = veh.SV_Data.Fuel.Capacity or 50
	veh.SV_Fuel = veh.SV_MaxFuel
end)



function SVMOD.Metatable:SV_GetFuel()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_Fuel
	end
	return self.SV_Fuel
end



function SVMOD.Metatable:SV_GetMaxFuel()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_MaxFuel
	end
	return self.SV_MaxFuel
end



function SVMOD.Metatable:SV_GetPercentFuel()
	local MaxFuel = self:SV_GetMaxFuel()
	if MaxFuel == 0 then
		return 0
	end

	return self:SV_GetFuel() / MaxFuel * 100
end
