-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/lights/flashinglights/sh_flashinglights.lua





function SVMOD.Metatable:SV_GetFlashingLightsState()
	if self:SV_IsPassengerSeat() then
		return self:SV_GetDriverSeat().SV_States.FlashingLights
	end
	return self.SV_States.FlashingLights
end
