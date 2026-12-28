-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_restaurant_dish/cl_init.lua
include("shared.lua")

function ENT:Draw()
	Aeris.Restaurant:DrawDish(self:GetPos(), self:GetAngles(), self:GetDish(), self:GetBites())
end

function ENT:DrawTranslucent()
	Aeris.Restaurant:DrawDishSteam(self:GetPos(), self:GetDish(), self:GetBites())
end

