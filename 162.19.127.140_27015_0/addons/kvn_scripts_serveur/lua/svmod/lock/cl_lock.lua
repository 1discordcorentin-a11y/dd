-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/lock/cl_lock.lua





function SVMOD:SetLockState(value)
	local Vehicle = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(Vehicle) or not Vehicle:SV_IsDriverSeat() then return end

	if not value then
		value = false
	end

	net.Start("SV_SetLockState")
	net.WriteBool(value)
	net.SendToServer()
end


function SVMOD:SwitchLockState()
	local Vehicle = LocalPlayer():GetVehicle()
	if not SVMOD:IsVehicle(Vehicle) or not Vehicle:SV_IsDriverSeat() then return end

	net.Start("SV_SwitchLockState")
	net.SendToServer()
end
