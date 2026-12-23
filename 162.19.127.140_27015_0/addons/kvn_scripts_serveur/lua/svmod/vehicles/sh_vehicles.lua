-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/vehicles/sh_vehicles.lua





function SVMOD:IsVehicle(veh)
	return IsValid(veh) and (veh.SV_IsEditMode or (veh.SV_GetDriverSeat and veh:SV_GetDriverSeat().SV_States ~= nil))
end

hook.Add("OnEntityCreated", "SV_LoadVehicle", function(ent)
	if not IsValid(ent) or not ent:IsVehicle() then return end

	if not SVMOD:GetAddonState() then

		return
	end


	if not SVMOD.Data then
		return
	end

	if SERVER then

		timer.Simple(FrameTime(), function()

			SVMOD:LoadVehicle(ent)
		end)
	else
		SVMOD:LoadVehicle(ent)
	end
end)

hook.Add("EntityRemoved", "SV_UnloadVehicle", function(ent)
	if SVMOD:IsVehicle(ent) then


		hook.Run("SV_UnloadVehicle", ent)
		hook.Run("SV_VehicleUnloaded", ent)
	end
end)

hook.Add("SV_Enabled", "SV_UpdateAndLoad", function()
	SVMOD:Data_Update(function()
		SVMOD:LoadAllVehicles()
	end)
end)

hook.Add("SV_Disabled", "SV_Unload", function()
	SVMOD:UnloadAllVehicles()
end)




function SVMOD:LoadVehicle(veh)
	if not IsValid(veh) or not veh:IsVehicle() then
		return
	end

	local data = SVMOD:GetData(veh:GetModel())

	if (veh.SV_IsEditMode or data) or veh:GetNW2Bool("SV_IsSeat", false) then
		if SERVER and data then
			local driver = veh:GetDriver()
			if IsValid(driver) then
				driver:ExitVehicle()
			end
		end


		for k, v in pairs(SVMOD.Metatable) do
			veh[k] = v
		end


		if veh:GetModel() ~= "models/nova/airboat_seat.mdl" then
			veh.SV_States = {
				Headlights = false,
				BackLights = false,
				LeftBlinkers = false,
				RightBlinkers = false,
				HazardLights = false,
				FlashingLights = false,
				Horn = false
			}

			if data then
				veh.SV_Data = SVMOD:DeepCopy(data)

				hook.Run("SV_LoadVehicle", veh)
				hook.Run("SV_VehicleLoaded", veh)
			end
		end
	end
end




function SVMOD:UnloadVehicle(veh)
	if IsValid(veh) then
		hook.Run("SV_UnloadVehicle", veh)
		hook.Run("SV_VehicleUnloaded", ent)


		for k, _ in pairs(SVMOD.Metatable) do
			veh[k] = nil
		end
	end
end



function SVMOD:LoadAllVehicles()
	for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
		if SERVER and IsValid(veh) then
			local ply = veh:GetDriver()
			if IsValid(ply) then
				ply:ExitVehicle()
			end
		end

		SVMOD:LoadVehicle(veh)
	end
end



function SVMOD:UnloadAllVehicles()
	for _, veh in ipairs(ents.FindByClass("prop_vehicle_jeep")) do
		if SVMOD:IsVehicle(veh) then
			if SERVER then
				for _, ply in ipairs(veh:SV_GetAllPlayers()) do
					ply:ExitVehicle()
				end
			end

			timer.Simple(FrameTime() * 4, function()
				SVMOD:UnloadVehicle(veh)
			end)
		end
	end
end
