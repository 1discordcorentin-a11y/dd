-- oink.industries
-- lua source: lua/entities/sodasprunk1/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"

ENT.PrintName = "Sprunk (Large)"
ENT.Author = "SaDow4100"
ENT.Contact = "Steam"
ENT.Purpose = "A large bottle of Sprunk"
ENT.Instructions = "E" 
ENT.Category = "Food"

ENT.Spawnable			= true
ENT.AdminSpawnable		= true

function ENT:SetupModel()

	self.Entity:SetModel("models/FoodNHouseholdItems/sprunk1.mdl")
	
end
