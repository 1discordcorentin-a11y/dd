-- oink.industries
-- lua source: addons/zeros_masterchef/lua/entities/zmc_gastank/cl_init.lua
include("shared.lua")

function ENT:DrawTranslucent()
	self:Draw()
end

function ENT:Draw()
	self:DrawModel()
end

/*
function ENT:OnRemove()
    for k,v in pairs(self:GetChildren()) do
    	if IsValid(v) and v.FlameObject then
			zclib.ClientModel.Remove(v)
		end
    end
end
*/

