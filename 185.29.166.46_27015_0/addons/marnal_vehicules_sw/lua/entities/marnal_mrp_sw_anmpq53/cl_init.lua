-- oink.industries
-- lua source: addons/marnal_vehicules_sw/lua/entities/marnal_mrp_sw_anmpq53/cl_init.lua
include("shared.lua")
include("entities/lvs_tank_wheeldrive/modules/cl_tankview.lua")
function ENT:OnSpawn()
	self:CreateBonePoseParameter( "door", 4, Angle(0,0,0), Angle(0,-90,0), Vector(0,0,0), Vector(0,0,0) )
end
function ENT:TankViewOverride( ply, pos, angles, fov, pod )
	if ply == self:GetDriver() then
		if pod:GetThirdPersonMode() then
			local ID = self:LookupAttachment( "view" )
			local Attachment = self:GetAttachment( ID )
			if not Attachment then return pos, angles, fov end
			pos = Attachment.Pos+(Attachment.Ang:Up()*35)-(Attachment.Ang:Forward()*50)
		else
			local ID = self:LookupAttachment( "view" )
			local Attachment = self:GetAttachment( ID )
			if not Attachment then return pos, angles, fov end
			pos = Attachment.Pos+(Attachment.Ang:Forward()*10)
			angles = Attachment.Ang
		end
	end

	return pos, angles, fov
end
function ENT:UpdatePoseParameters( steer, speed_kmh, engine_rpm, throttle, brake, handbrake, clutch, gear, temperature, fuel, oil, ammeter )
	local Fold = self:GetFold()

	self:SetPoseParameter( "fold", self:QuickLerp( "fold", (Fold and 1 or 0), 10 ) )
end

