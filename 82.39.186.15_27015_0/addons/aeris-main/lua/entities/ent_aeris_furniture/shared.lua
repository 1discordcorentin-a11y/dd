-- oink.industries
-- lua source: addons/aeris-main/lua/entities/ent_aeris_furniture/shared.lua
ENT.Type = "anim"
ENT.Base = "base_anim"
ENT.PrintName = "Meuble"
ENT.Author = "Aeris"
ENT.Spawnable = false
ENT.RenderGroup = RENDERGROUP_BOTH

function ENT:SetupDataTables()
	self:NetworkVar("Bool", 0, "Carried")
	self:NetworkVar("Float", 0, "PlacedAt")
	self:NetworkVar("String", 0, "HouseId")
	self:NetworkVar("String", 1, "ItemId")
end

