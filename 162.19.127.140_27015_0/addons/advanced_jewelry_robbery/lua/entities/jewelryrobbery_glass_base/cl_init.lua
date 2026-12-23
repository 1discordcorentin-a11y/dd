-- oink.industries
-- lua source: addons/advanced_jewelry_robbery/lua/entities/jewelryrobbery_glass_base/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	
	Jewelry_Robbery.ListGlass = Jewelry_Robbery.ListGlass or {}
	table.insert(Jewelry_Robbery.ListGlass, self)
	
end

function ENT:Draw()
	self:DrawModel()
end
