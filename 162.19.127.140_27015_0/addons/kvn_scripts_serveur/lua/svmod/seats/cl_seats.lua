-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/svmod/seats/cl_seats.lua
include("svmod/seats/sh_kaven_entry.lua")

hook.Add("PlayerBindPress", "SV_EnterExitVehicle", function(ply, bind, pressed)

	if not pressed or bind ~= "+use" then return end

	if ply:InVehicle() then






		if not SVMOD:IsVehicle(ply:GetVehicle()) then return end


		if CurTime() >= SVMOD.ShortcutTime then
			net.Start("SV_ExitVehicle")
			net.SendToServer()

			SVMOD.ShortcutTime = CurTime() + SVMOD.FCFG.ShortcutTime
		end

	else






		local veh = SVMOD:KavenEntryTarget(ply)


		if not SVMOD:IsVehicle(veh) then
			return
		end


		if veh.SV_PhysgunPickup then
			return true
		end



		if CurTime() >= SVMOD.ShortcutTime then
			net.Start("SV_EnterVehicle")
			net.SendToServer()

			SVMOD.ShortcutTime = CurTime() + SVMOD.FCFG.ShortcutTime
		end

	end


	return true
end)

hook.Add("PlayerBindPress", "SV_SwitchSeat", function(ply, bind, pressed)
	local veh = ply:GetVehicle()
	if not SVMOD:IsVehicle(veh) then
		return
	end


	if not pressed or not string.match(bind, "slot") then
		return
	end

	local SeatIndex = tonumber(string.Replace(bind, "slot", ""))
	if not isnumber(SeatIndex) then return end


	if CurTime() >= SVMOD.ShortcutTime then
		if veh:SV_IsDriverSeat() and ply:KeyDown(IN_WALK) then
			net.Start("SV_KickSeat")
			net.WriteUInt(SeatIndex, 4)
			net.SendToServer()

			SVMOD.SV_PlayerKickedFromSeat = true
		else
			net.Start("SV_SwitchSeat")
			net.WriteUInt(SeatIndex, 4)
			net.SendToServer()
		end

		SVMOD.ShortcutTime = CurTime() + SVMOD.FCFG.ShortcutTime
	end


	return true
end)

function SVMOD:CreateCSSeat(veh)
	local seat = ents.CreateClientProp()
	seat:SetModel("models/nova/jeep_seat.mdl")
	seat:SetParent(veh)
	seat:SetLocalPos(Vector(0, 0, 0))
	seat:SetLocalAngles(Angle(0, 0, 0))
	seat:Spawn()

	return seat
end

hook.Add("PhysgunPickup", "SV_DisableEnterOnPhysgunPickup", function(ply, ent)
	if SVMOD:IsVehicle(ent) then
		ent.SV_PhysgunPickup = true
	end
end)

hook.Add("PhysgunDrop", "SV_DisableEnterOnPhysgunDrop", function(ply, ent)
	if SVMOD:IsVehicle(ent) then
		ent.SV_PhysgunPickup = false
	end
end)
