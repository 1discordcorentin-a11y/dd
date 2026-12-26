-- oink.industries
-- lua source: addons/gredwitch_base_fixed_3295886276/lua/entities/base_rocket/cl_init.lua
include("shared.lua")

local CurTime = CurTime

function ENT:Think()
	if self:GetNWBool("Fired",false) then
		self.CurAng = self:GetVelocity():Angle()
		self.CurAng.r = CurTime()*360 * self.RotationalForce
		
		self:SetAngles(self.CurAng)
	end
end
