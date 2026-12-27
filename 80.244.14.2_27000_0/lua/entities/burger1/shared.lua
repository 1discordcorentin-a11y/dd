-- oink.industries
-- lua source: lua/entities/burger1/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Burger"
ENT.Author = "SaDow4100"
ENT.Contact = "Steam"
ENT.Purpose = "A Burger"
ENT.Instructions = "E" 
ENT.Category = "Food"

ENT.Spawnable			= true
ENT.AdminSpawnable		= true

function ENT:SetupModel()

	self.Entity:SetModel("models/FoodNHouseholdItems/burgergtasa.mdl")
	
end
