-- oink.industries
-- lua source: addons/aeris-main/lua/entities/inu_shockwave/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	local elevatedPos = self:GetPos() + Vector(0, 0, 15)
	self.fx = CreateParticleSystemNoEntity("[1]_shockwave_blast", elevatedPos)
	if IsValid(self.fx) then
		self.fx:StartEmission()
		self.fx:SetShouldDraw(true)
	end
end

function ENT:Draw()
	if IsValid(self.fx) then
		local elevatedPos = self:GetPos() + Vector(0, 0, 15)
		self.fx:SetControlPoint(0, elevatedPos)
	end
end

function ENT:OnRemove()
	if IsValid(self.fx) then
		if self.fx.StopEmissionAndDestroyImmediately then
			self.fx:StopEmissionAndDestroyImmediately()
		else
			self.fx:StopEmission()
		end
	end
end


