-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/vehicles/sh_speed.lua








function SVMOD.Metatable:SV_GetSpeed()
	local veh = self
	if self:SV_IsPassengerSeat() then
		veh = self:SV_GetDriverSeat()
	end

	return math.Round(veh:GetVelocity():Length() / 10.936133)
end






function SVMOD.Metatable:SV_GetCachedSpeed()
	if not self.SV_SavedSpeed or not self.SV_SavedSpeedTime or CurTime() > self.SV_SavedSpeedTime then
		self.SV_SavedSpeed = self:SV_GetSpeed()
		self.SV_SavedSpeedTime = CurTime() + 0.2
	end

	return self.SV_SavedSpeed
end
