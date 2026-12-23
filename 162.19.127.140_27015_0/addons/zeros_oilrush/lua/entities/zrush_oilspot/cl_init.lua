-- oink.industries
-- lua source: addons/zeros_oilrush/lua/entities/zrush_oilspot/cl_init.lua
include("shared.lua")


//----------------------------//
function ENT:Draw()
	self:DrawModel()
end

function ENT:DrawTranslucent()
	self:Draw()
end


function ENT:Think()
	self:SetNextClientThink( CurTime())
    return true
end

