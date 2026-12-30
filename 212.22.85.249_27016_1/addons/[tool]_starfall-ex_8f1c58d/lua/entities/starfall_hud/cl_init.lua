-- oink.industries
-- lua source: addons/[tool]_starfall-ex_8f1c58d/lua/entities/starfall_hud/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self.BaseClass.Initialize(self)

	net.Start("starfall_processor_link")
		net.WriteUInt(self:EntIndex(), 16)
	net.SendToServer()
end

function ENT:Draw()
	self:DrawModel()
end

