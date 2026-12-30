-- oink.industries
-- lua source: addons/[wire]_wire_6ffacfd/lua/entities/gmod_wire_egp_hud/cl_init.lua
include("shared.lua")
include("huddraw.lua")

ENT.gmod_wire_egp_hud = true

function ENT:GetEGPMatrix()
	return Matrix()
end


function ENT:Initialize()
	self.RenderTable = {}
end

function ENT:GetEGPMatrix()
	return Matrix()
end

function ENT:EGP_Update() end

function ENT:DrawEntityOutline() end

function ENT:Draw(flags)
	self:DrawModel(flags)
	Wire_Render(self)
end

