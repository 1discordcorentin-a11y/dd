-- oink.industries
-- lua source: addons/cash_logistics_system/lua/entities/ubs_briefcase/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.AutomaticFrameAdvance = true

ENT.Spawnable = false
ENT.AdminSpawnable = false

if CLIENT then
	ENT.PrintName = "Briefcase"
	ENT.Category = "Cash Logistics System"
	ENT.Author = "Timmy"
	ENT.Contact	= "http://steamcommunity.com/id/alshulgin"
	ENT.Instructions = ""
end
