-- oink.industries
-- lua source: addons/gredwitch_base_fixed_3295886276/lua/entities/base_bomb/cl_init.lua
include("shared.lua")

function ENT:Draw()
    self:DrawModel()
	
	if WireAddon then Wire_Render(self.Entity) end
end
