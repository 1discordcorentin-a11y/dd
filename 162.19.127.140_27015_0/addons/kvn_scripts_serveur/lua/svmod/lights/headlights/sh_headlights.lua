-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/lights/headlights/sh_headlights.lua





function SVMOD.Metatable:SV_GetHeadlightsState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.Headlights
	end

	return self.SV_States.Headlights
end
