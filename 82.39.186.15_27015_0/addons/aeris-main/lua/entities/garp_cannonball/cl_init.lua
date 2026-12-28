-- oink.industries
-- lua source: addons/aeris-main/lua/entities/garp_cannonball/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self.particle = CreateParticleSystem(
		self,
		self.TrailParticle or "[1_alo_bomb_steel",
		PATTACH_ABSORIGIN_FOLLOW,
		0,
		vector_origin
	)

	if IsValid(self.particle) then
		self.particle:StartEmission()
	end
end

function ENT:OnRemove()
	if IsValid(self.particle) then
		self.particle:StopEmission()
		self.particle = nil
	end
end

function ENT:Draw()
	self:DrawModel()

	if IsValid(self.particle) then
		self.particle:Render()
	end
end

