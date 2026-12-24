-- oink.industries
-- lua source: addons/laundry_job/lua/entities/clean_laundry_cart/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
 
ENT.PrintName = "Clean Laundry Cart"
ENT.Author = "vikR"
ENT.Category = "Laundry Job"
ENT.Contact = "none"
ENT.Spawnable = true
ENT.AdminSpawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "ClothesNumber")
end

