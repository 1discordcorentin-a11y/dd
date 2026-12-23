-- oink.industries
-- lua source: addons/kvn_scripts_serveur/lua/autorun/lwcars_partmover.lua




local state = 1

local function LWCPartMover(car, time, bone)
	if state == 1 then state = 0
		timer.Destroy("LW" .. bone .. 0 .. tostring(car:EntIndex()))
		timer.Create("LW" .. bone .. 1 .. tostring(car:EntIndex()), time, 0, function()
		if !IsValid(car) then return end
			if car:GetPoseParameter(bone) >= 1 then
				car:SetPoseParameter(bone, 1)
			else
				car:SetPoseParameter(bone, car:GetPoseParameter(bone) + time)
			end
			if car:GetPoseParameter(bone) == 1 then timer.Destroy("LW" .. bone .. 1 .. tostring(car:EntIndex())) end
		end)
	else state = 1
		timer.Destroy("LW" .. bone .. 1 .. tostring(car:EntIndex()))
		timer.Create("LW" .. bone .. 0 .. tostring(car:EntIndex()), time, 0, function()
		if !IsValid(car) then return end
			if car:GetPoseParameter(bone) <= 0 then
				car:SetPoseParameter(bone, 0)
			else
				car:SetPoseParameter(bone, car:GetPoseParameter(bone) - time)
			end
			if car:GetPoseParameter(bone) == 0 then timer.Destroy("LW" .. bone .. 0 .. tostring(car:EntIndex())) end
		end)
	end
	
end


function LWCPartHook(time, bone, name, keyp, model)

	hook.Add("KeyPress", name..bone.."kp", function(ply, key)
		if ply:InVehicle() then if key != keyp then return end
			local car = ply:GetVehicle()
			
			if car:GetModel() == model then
				LWCPartMover(car, time, bone)
			end
		end	
	end)
	
end

