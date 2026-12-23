-- oink.industries
-- lua source: addons/cash_logistics_system/lua/entities/ubs_safebox/shared.lua
ENT.Type = "anim"
ENT.Base = "base_gmodentity"
ENT.AutomaticFrameAdvance = true

ENT.Spawnable = true
ENT.AdminSpawnable = true

if CLIENT then
	ENT.PrintName = "Safe"
	ENT.Category = "Cash Logistics System"
	ENT.Author = "Timmy"
	ENT.Contact	= "http://steamcommunity.com/id/alshulgin"
	ENT.Instructions = ""
end
