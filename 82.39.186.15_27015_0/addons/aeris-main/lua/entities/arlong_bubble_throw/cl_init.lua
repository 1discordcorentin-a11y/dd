-- oink.industries
-- lua source: addons/aeris-main/lua/entities/arlong_bubble_throw/cl_init.lua
include("shared.lua")

local DEFAULT_PARTICLE = "[3]_water_aura"

function ENT:Initialize()
	local sParticle = self:GetParticle()
	if not sParticle or sParticle == "" then
		sParticle = DEFAULT_PARTICLE
	end

	self.particle = CreateParticleSystem(self, sParticle, PATTACH_ABSORIGIN_FOLLOW, 0, Vector(0, 0, 0))
	if IsValid(self.particle) then
		self.particle:StartEmission()
	end
end

function ENT:OnRemove()
	if IsValid(self.particle) then
		self.particle:StopEmission()
	end
end

function ENT:Draw()
	if IsValid(self.particle) then
		self.particle:Render()
	end
end

