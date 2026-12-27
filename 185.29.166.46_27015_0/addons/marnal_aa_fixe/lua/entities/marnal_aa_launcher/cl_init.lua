-- oink.industries
-- lua source: addons/marnal_aa_fixe/lua/entities/marnal_aa_launcher/cl_init.lua
include("shared.lua")
function ENT:Draw()
	local yaw, elevation = self:GetAimYaw(), self:GetElevation()
	if yaw ~= self.DrawnYaw or elevation ~= self.DrawnElevation then
		self.DrawnYaw, self.DrawnElevation = yaw, elevation
		self:ApplyPose()
		-- Sans cela, l'ombre garde la position de repos.
		self:MarkShadowAsDirty()
	end

	self:DrawModel()
end

