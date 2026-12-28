-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_boss_portal/cl_init.lua
include("shared.lua")

function ENT:Draw()
end

function ENT:OnRemove()
	if not self.mZone then return end

	self.mZone:Destroy()
	self.mZone = nil
end

