-- oink.industries
-- lua source: addons/aeris-main/lua/entities/garde_large/cl_init.lua
include("shared.lua")

function ENT:Initialize()
	self:EnableCustomCollisions(true)
	self:SetRenderMode(RENDERMODE_TRANSALPHA)
end

function ENT:Draw()
	self:DrawModel()
end

