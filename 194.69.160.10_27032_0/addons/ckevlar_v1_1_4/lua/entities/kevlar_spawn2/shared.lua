-- oink.industries
-- lua source: addons/ckevlar_v1_1_4/lua/entities/kevlar_spawn2/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
 
ENT.PrintName = "Spawn Argile"
ENT.Author = "vikR"
ENT.Category = "Kevlar Craft"
ENT.Contact = "none"
ENT.Spawnable = true
ENT.AdminSpawnable = false

function ENT:SetupDataTables()
	self:NetworkVar("Float", 0, "ClothesNumber")
end

