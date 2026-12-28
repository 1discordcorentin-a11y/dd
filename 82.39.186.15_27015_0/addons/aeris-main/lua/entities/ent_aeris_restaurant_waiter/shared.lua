-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_restaurant_waiter/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Serveuse du restaurant"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.AutomaticFrameAdvance = true

ENT.Hands = {"R", "L"}

function ENT:SetupDataTables()
	self:NetworkVar("Int", 0, "RightDish")
	self:NetworkVar("Int", 1, "LeftDish")
	self:NetworkVar("Int", 2, "PutHand")
	self:NetworkVar("Float", 0, "PutStart")
	self:NetworkVar("Vector", 0, "PutPos")
end

