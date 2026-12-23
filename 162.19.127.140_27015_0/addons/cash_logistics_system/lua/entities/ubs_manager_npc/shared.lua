-- oink.industries
-- lua source: addons/cash_logistics_system/lua/entities/ubs_manager_npc/shared.lua
ENT.Type = "ai"
ENT.Base = "base_ai"
ENT.AutomaticFrameAdvance = true

ENT.Spawnable = false
ENT.AdminSpawnable = false

if CLIENT then
	ENT.PrintName = "Manager NPC"
	ENT.Category = "Cash Logistics System"
	ENT.Author = "Timmy"
	ENT.Contact	= "https://www.gmodstore.com/users/76561198144995316"
	ENT.Instructions = ""
end
