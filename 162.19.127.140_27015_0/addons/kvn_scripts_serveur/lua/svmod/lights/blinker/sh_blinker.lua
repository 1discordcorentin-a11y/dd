-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/lights/blinker/sh_blinker.lua





function SVMOD.Metatable:SV_GetLeftBlinkerState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.LeftBlinkers
	end
	return self.SV_States.LeftBlinkers
end



function SVMOD.Metatable:SV_GetRightBlinkerState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.RightBlinkers
	end
	return self.SV_States.RightBlinkers
end
