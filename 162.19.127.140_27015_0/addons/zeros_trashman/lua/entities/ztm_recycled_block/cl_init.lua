-- oink.industries
-- lua source: addons/zeros_trashman/lua/entities/ztm_recycled_block/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	ztm.f.EntList_Add(self)
end

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	self:DrawModel()
end

