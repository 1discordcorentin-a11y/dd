-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/seats/sh_seats.lua






function SVMOD.Metatable:SV_IsDriverSeat()

	return self.SV_Data ~= nil
end







function SVMOD.Metatable:SV_GetDriverSeat()
	local parent = self:GetParent()

	if IsValid(parent) and SVMOD:IsVehicle(parent) then
		return parent
	end

	return self
end







function SVMOD.Metatable:SV_IsPassengerSeat()

	return self.SV_Data == nil
end










function SVMOD.Metatable:SV_GetPassengerSeats()
	local passengerSeats = {}

	for _, child in ipairs(self:SV_GetDriverSeat():GetChildren()) do
		if child:GetClass() == "prop_vehicle_prisoner_pod" then
			table.insert(passengerSeats, child)
		end
	end

	return passengerSeats
end







function SVMOD.Metatable:SV_GetAllPlayers()
	local players = {}

	if IsValid(self:SV_GetDriverSeat():GetDriver()) then
		table.insert(players, self:SV_GetDriverSeat():GetDriver())
	end

	for _, veh in ipairs(self:SV_GetPassengerSeats()) do
		if IsValid(veh:GetDriver()) then
			table.insert(players, veh:GetDriver())
		end
	end

	return players
end
