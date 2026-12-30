-- oink.industries
-- lua source: addons/[tool]_advdupe2-14bae7d/lua/entities/gmod_contr_spawner/cl_init.lua
include( "shared.lua" )

function ENT:Draw(flags)
	self.BaseClass.Draw(self, flags)
	self.Entity:DrawModel(flags)
end

