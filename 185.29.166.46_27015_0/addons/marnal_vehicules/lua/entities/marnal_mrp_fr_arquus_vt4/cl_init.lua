-- oink.industries
-- lua source: addons/marnal_vehicules/lua/entities/marnal_mrp_fr_arquus_vt4/cl_init.lua
include("shared.lua")
function ENT:OnFrame()
	MarnalGlide.Frame(self)
end

function ENT:UpdatePoseParameters()
	if self.MarnalWheelBone == nil then self.MarnalWheelBone = self:LookupBone("volant") end
	local bone = self.MarnalWheelBone
	if bone then
		local steer = self:GetSteer()
		if self.MarnalLastSteer ~= steer then
			self.MarnalWheelAngle = self.MarnalWheelAngle or Angle()
			self.MarnalWheelAngle:SetUnpacked(0, 0, steer * 4)
			self:ManipulateBoneAngles(bone, self.MarnalWheelAngle)
			self.MarnalLastSteer = steer
		end
	end
end

function ENT:OnRemoved()
	MarnalGlide.RemoveVisuals(self)
end

