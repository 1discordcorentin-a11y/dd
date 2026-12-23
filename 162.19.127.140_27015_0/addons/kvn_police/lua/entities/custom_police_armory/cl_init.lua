-- oink.industries
-- lua source: addons/kvn_police/lua/entities/custom_police_armory/cl_init.lua



include("shared.lua")

function ENT:Draw()
	local E = KAVEN and KAVEN.Essentials
	if E and isfunction(E.DessinerArmurerie) then return E.DessinerArmurerie(self) end
	self:DrawModel()
end

