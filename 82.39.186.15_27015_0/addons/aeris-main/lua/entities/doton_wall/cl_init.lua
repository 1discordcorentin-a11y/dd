-- oink.industries
-- lua source: addons/aeris-main/lua/entities/doton_wall/cl_init.lua
include("shared.lua")

function ENT:Initialize()
    self:EnableCustomCollisions(true)
end

function ENT:Draw()
    self:DrawModel()
end

