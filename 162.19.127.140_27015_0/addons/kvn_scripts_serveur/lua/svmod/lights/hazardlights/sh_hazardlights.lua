-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/lights/hazardlights/sh_hazardlights.lua





function SVMOD.Metatable:SV_GetHazardLightsState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.HazardLights
	end
	return self.SV_States.HazardLights
end
