-- oink.industries
-- lua source: addons/content_pr_lbdh/lua/autorun/client/viewpunch.lua
local PUNCH_DAMPING = 9
local PUNCH_SPRING_CONSTANT = 65

local vp_punch_angle = Angle()
local vp_punch_angle_velocity = Angle()
local vp_punch_angle_last = vp_punch_angle

hook.Add("Think", "viewpunch_think", function()
	local lp = LocalPlayer()

	if not vp_punch_angle:IsZero() or not vp_punch_angle_velocity:IsZero() then
		vp_punch_angle = vp_punch_angle + vp_punch_angle_velocity * FrameTime()
		local damping = 1 - (PUNCH_DAMPING * FrameTime())

		if damping < 0 then damping = 0 end

		vp_punch_angle_velocity = vp_punch_angle_velocity * damping
		
		local spring_force_magnitude = math.Clamp(PUNCH_SPRING_CONSTANT * FrameTime(), 0, 0.2 / FrameTime())
		
		vp_punch_angle_velocity = vp_punch_angle_velocity - vp_punch_angle * spring_force_magnitude
		
		vp_punch_angle.x = math.Clamp(vp_punch_angle.x, -89, 89)
		vp_punch_angle.y = math.Clamp(vp_punch_angle.y, -179, 179)
		vp_punch_angle.z = math.Clamp(vp_punch_angle.z, -89, 89)
	else
		vp_punch_angle:Zero()
		vp_punch_angle_velocity:Zero()
	end
	
	if vp_punch_angle:IsZero() and vp_punch_angle_velocity:IsZero() then return end
	
	lp:SetEyeAngles(lp:EyeAngles() + vp_punch_angle - vp_punch_angle_last)
	vp_punch_angle_last = vp_punch_angle
end)

function SetViewPunchAngles(angle)
	if not angle then print("[Local Viewpunch] SetViewPunchAngles called without an angle. wtf?") return end

	if LocalPlayer():InVehicle() then return end

	vp_punch_angle = angle
end

function SetViewPunchVelocity(angle)
	if not angle then print("[Local Viewpunch] SetViewPunchVelocity called without an angle. wtf?") return end

	if LocalPlayer():InVehicle() then return end

	vp_punch_angle_velocity = angle * 20
end

function Viewpunch(angle)
	if not angle then print("[Local Viewpunch] Viewpunch called without an angle. wtf?") return end

	if LocalPlayer():InVehicle() then return end
	
	vp_punch_angle_velocity = vp_punch_angle_velocity + angle * 20
end

function ViewPunch(angle)
	Viewpunch(angle)
end

function GetViewPunchAngles()
	return vp_punch_angle
end

function GetViewPunchVelocity()
	return vp_punch_angle_velocity
end


