-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_restaurant_dish/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Plat du restaurant"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "Dish")
	self:NetworkVar("Int", 1, "Bites")
end

function ENT:IsShared()
	return Aeris.Restaurant.Config.Dishes[self:GetDish()].portions > 1
end

