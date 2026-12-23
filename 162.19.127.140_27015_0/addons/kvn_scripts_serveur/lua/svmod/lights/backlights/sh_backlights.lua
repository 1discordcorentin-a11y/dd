-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/lights/backlights/sh_backlights.lua





function SVMOD.Metatable:SV_GetBackLightsState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.BackLights
	end
	return self.SV_States.BackLights
end
